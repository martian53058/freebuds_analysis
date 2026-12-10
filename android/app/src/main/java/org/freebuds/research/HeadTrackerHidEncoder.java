package org.freebuds.research;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;

/**
 * Converts real HVS WXYZ samples into the AOSP Head Tracker 1.0 input payload.
 * Mapping and quaternion direction are mandatory calibration inputs. The first
 * sample establishes the reference and intentionally emits no fabricated rate.
 *
 * Payload: rx,ry,rz (int16 scaled to +/-pi), vx,vy,vz (int16 scaled to +/-32
 * rad/s), and an 8-bit reference reset counter. The HID report ID is added by
 * the root UHID daemon, not included here.
 */
public final class HeadTrackerHidEncoder {
    public enum Direction { REFERENCE_TO_HEAD, HEAD_TO_REFERENCE }

    private final int[] mapping;
    private final Direction direction;
    private float[] reference;
    private float[] previous;
    private long previousTimeNs = -1;
    private int resetCounter;

    public HeadTrackerHidEncoder(int[] signedAxisMapping, Direction direction) {
        if (signedAxisMapping == null || signedAxisMapping.length != 3 || direction == null)
            throw new IllegalArgumentException("explicit three-axis mapping and direction required");
        boolean[] used = new boolean[3];
        for (int value : signedAxisMapping) {
            int axis = Math.abs(value);
            if (axis < 1 || axis > 3 || used[axis - 1])
                throw new IllegalArgumentException("signed axis permutation required");
            used[axis - 1] = true;
        }
        this.mapping = signedAxisMapping.clone();
        this.direction = direction;
    }

    /** Reset the reference frame; the next real sample becomes the new origin. */
    public synchronized void recenter() {
        reference = null;
        previous = null;
        previousTimeNs = -1;
        resetCounter = (resetCounter + 1) & 0xff;
    }

    /**
     * @return 13-byte AOSP HID input payload, or null when a velocity cannot be
     *         measured reliably from two distinct monotonic arrival times.
     */
    public synchronized byte[] update(float[] rawWxyz, long arrivalTimeNs) {
        if (arrivalTimeNs < 0) throw new IllegalArgumentException("monotonic timestamp required");
        float[] q = normalize(rawWxyz);
        if (direction == Direction.HEAD_TO_REFERENCE) q = conjugate(q);

        if (reference == null) {
            reference = q.clone();
            previous = q.clone();
            previousTimeNs = arrivalTimeNs;
            return null;
        }
        if (arrivalTimeNs <= previousTimeNs) return null;

        double dt = (arrivalTimeNs - previousTimeNs) / 1_000_000_000.0;
        if (dt < 0.005) return null; // likely multiple buffered frames, not a measured interval
        if (dt > 0.5) {
            previous = q.clone();
            previousTimeNs = arrivalTimeNs;
            return null; // do not bridge a stale-data gap with invented motion
        }

        float[] relative = multiply(q, conjugate(reference));
        float[] delta = multiply(q, conjugate(previous));
        double[] rotation = axisTransform(rotationVector(relative), mapping);
        double[] deltaRotation = rotationVector(delta);
        double[] velocity = new double[] {
            -deltaRotation[0] / dt, -deltaRotation[1] / dt, -deltaRotation[2] / dt
        };
        velocity = axisTransform(velocity, mapping);

        previous = q.clone();
        previousTimeNs = arrivalTimeNs;

        double rotationNorm = norm(rotation);
        double velocityNorm = norm(velocity);
        if (rotationNorm > Math.PI + 1e-6 || velocityNorm > 32.0 + 1e-6) return null;
        return pack(rotation, velocity, resetCounter);
    }

    private static byte[] pack(double[] rotation, double[] velocity, int reset) {
        ByteBuffer out = ByteBuffer.allocate(13).order(ByteOrder.LITTLE_ENDIAN);
        for (double value : rotation) out.putShort(scale(value, Math.PI));
        for (double value : velocity) out.putShort(scale(value, 32.0));
        out.put((byte) reset);
        return out.array();
    }

    private static short scale(double value, double bound) {
        if (!Double.isFinite(value) || Math.abs(value) > bound + 1e-6)
            throw new IllegalArgumentException("physical value outside HID range");
        double normalized = Math.max(-1.0, Math.min(1.0, value / bound));
        return (short) Math.round(normalized * 32767.0);
    }

    private static double[] axisTransform(double[] v, int[] map) {
        int[] p = new int[3];
        int negatives = 0;
        for (int i = 0; i < 3; i++) {
            p[i] = Math.abs(map[i]) - 1;
            if (map[i] < 0) negatives++;
        }
        int inversions = 0;
        for (int i = 0; i < 3; i++)
            for (int j = i + 1; j < 3; j++)
                if (p[i] > p[j]) inversions++;
        int determinant = ((inversions + negatives) & 1) == 0 ? 1 : -1;
        double[] out = new double[3];
        for (int i = 0; i < 3; i++) out[i] = determinant * (map[i] > 0 ? 1 : -1) * v[p[i]];
        return out;
    }

    private static double[] rotationVector(float[] input) {
        float[] q = input.clone();
        if (q[0] < 0) for (int i = 0; i < 4; i++) q[i] = -q[i];
        double v = Math.sqrt((double) q[1] * q[1] + (double) q[2] * q[2] + (double) q[3] * q[3]);
        if (v < 1e-12) return new double[] {0, 0, 0};
        double angle = 2.0 * Math.atan2(v, q[0]);
        return new double[] {q[1] * angle / v, q[2] * angle / v, q[3] * angle / v};
    }

    private static float[] normalize(float[] q) {
        if (q == null || q.length != 4) throw new IllegalArgumentException("WXYZ quaternion required");
        double n = 0;
        for (float value : q) {
            if (!Float.isFinite(value)) throw new IllegalArgumentException("non-finite quaternion");
            n += (double) value * value;
        }
        n = Math.sqrt(n);
        if (n < 0.90 || n > 1.10) throw new IllegalArgumentException("unexpected quaternion norm");
        return new float[] {(float)(q[0]/n), (float)(q[1]/n), (float)(q[2]/n), (float)(q[3]/n)};
    }

    private static float[] conjugate(float[] q) {
        return new float[] {q[0], -q[1], -q[2], -q[3]};
    }

    private static float[] multiply(float[] a, float[] b) {
        float w=a[0], x=a[1], y=a[2], z=a[3], s=b[0], i=b[1], j=b[2], k=b[3];
        return new float[] {
            w*s-x*i-y*j-z*k, w*i+x*s+y*k-z*j,
            w*j-x*k+y*s+z*i, w*k+x*j-y*i+z*s
        };
    }

    private static double norm(double[] v) {
        return Math.sqrt(v[0]*v[0] + v[1]*v[1] + v[2]*v[2]);
    }
}
