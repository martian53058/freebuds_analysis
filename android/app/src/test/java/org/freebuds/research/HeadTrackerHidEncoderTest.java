package org.freebuds.research;

import org.junit.Test;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import static org.junit.Assert.*;

public class HeadTrackerHidEncoderTest {
    private static float[] z(double radians) {
        double h = radians / 2.0;
        return new float[] {(float)Math.cos(h), 0, 0, (float)Math.sin(h)};
    }

    private static short value(byte[] payload, int offset) {
        return ByteBuffer.wrap(payload).order(ByteOrder.LITTLE_ENDIAN).getShort(offset);
    }

    @Test public void directionAndAngularVelocityAreEncodedFromRealSamples() {
        HeadTrackerHidEncoder encoder = new HeadTrackerHidEncoder(
            new int[] {1,2,3}, HeadTrackerHidEncoder.Direction.HEAD_TO_REFERENCE);
        assertNull(encoder.update(z(0), 1_000_000_000L));
        byte[] report = encoder.update(z(0.2), 1_100_000_000L);
        assertNotNull(report);
        assertEquals(13, report.length);
        assertEquals(Math.round(-0.2 / Math.PI * 32767), value(report, 4));
        assertEquals(Math.round(2.0 / 32.0 * 32767), value(report, 10));
    }

    @Test public void signedPermutationAppliesAxialVectorDeterminant() {
        HeadTrackerHidEncoder encoder = new HeadTrackerHidEncoder(
            new int[] {-1,2,3}, HeadTrackerHidEncoder.Direction.REFERENCE_TO_HEAD);
        assertNull(encoder.update(new float[] {1,0,0,0}, 0));
        byte[] report = encoder.update(new float[] {(float)Math.cos(0.1),0,0,(float)Math.sin(0.1)}, 100_000_000L);
        assertNotNull(report);
        // Reflection in X also flips the other two components of an axial vector.
        assertEquals(0, value(report, 0));
        assertEquals(0, value(report, 2));
        assertEquals(Math.round(-0.2 / Math.PI * 32767), value(report, 4));
    }

    @Test public void duplicateOrBurstArrivalTimestampsDoNotCreateReports() {
        HeadTrackerHidEncoder encoder = new HeadTrackerHidEncoder(
            new int[] {1,2,3}, HeadTrackerHidEncoder.Direction.REFERENCE_TO_HEAD);
        assertNull(encoder.update(z(0), 1_000_000_000L));
        assertNull(encoder.update(z(0.01), 1_000_000_000L));
        assertNull(encoder.update(z(0.02), 1_002_000_000L));
        assertNotNull(encoder.update(z(0.2), 1_100_000_000L));
    }

    @Test public void recenterIncrementsResetCounterWithoutFabricatingFirstVelocity() {
        HeadTrackerHidEncoder encoder = new HeadTrackerHidEncoder(
            new int[] {1,2,3}, HeadTrackerHidEncoder.Direction.REFERENCE_TO_HEAD);
        encoder.update(z(0), 1_000_000_000L);
        assertNotNull(encoder.update(z(0.1), 1_100_000_000L));
        encoder.recenter();
        assertNull(encoder.update(z(0.3), 1_200_000_000L));
        byte[] report = encoder.update(z(0.4), 1_300_000_000L);
        assertNotNull(report);
        assertEquals(1, report[12] & 0xff);
    }

    @Test public void staleGapAndInvalidQuaternionFailClosed() {
        HeadTrackerHidEncoder encoder = new HeadTrackerHidEncoder(
            new int[] {1,2,3}, HeadTrackerHidEncoder.Direction.REFERENCE_TO_HEAD);
        assertNull(encoder.update(z(0), 1_000_000_000L));
        assertNull(encoder.update(z(0.5), 1_600_000_000L));
        assertNotNull(encoder.update(z(0.6), 1_700_000_000L));
        try {
            encoder.update(new float[] {0,0,0,0}, 1_800_000_000L);
            fail("zero quaternion accepted");
        } catch (IllegalArgumentException expected) { }
    }

    @Test public void invalidAxisMappingsAreRejected() {
        try {
            new HeadTrackerHidEncoder(new int[] {1,1,3},
                HeadTrackerHidEncoder.Direction.REFERENCE_TO_HEAD);
            fail("duplicate axis accepted");
        } catch (IllegalArgumentException expected) { }
    }
}
