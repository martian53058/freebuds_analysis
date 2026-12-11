package org.freebuds.research;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.regex.Pattern;

/** Converts calibrated live HVS samples to AOSP reference-to-head reports. */
final class NativePoseReport {
    private static final Pattern MAC = Pattern.compile("(?:[0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}");
    static boolean validAddress(String address) { return address != null && MAC.matcher(address).matches(); }
    private final int[] axes;
    private final int determinant;
    private final boolean invert, stableStart;
    private static final double STILL_DOT=Math.cos(Math.toRadians(1.5));
    private double[] anchor;
    private long anchorTime, anchorLast, anchorSeq;
    private int anchorSamples;
    private double[] reference, previous;
    private long previousTime, previousSeq;
    NativePoseReport(int[] mapping, boolean headToReference) {
        this(mapping,headToReference,false);
    }
    NativePoseReport(int[] mapping, boolean headToReference, boolean stableStart) {
        if (mapping == null || mapping.length != 3) throw new IllegalArgumentException("3 signed axes required");
        axes = mapping.clone();
        int used = 0, d = 1;
        for (int i=0;i<3;i++) {
            int a=Math.abs(axes[i]); if (a<1 || a>3 || (used&(1<<a))!=0) throw new IllegalArgumentException("Unique signed axes required");
            used|=1<<a;
            if(axes[i]<0) d=-d;
            for(int j=0;j<i;j++) if(Math.abs(axes[j])>a) d=-d;
        }
        determinant=d; invert=headToReference; this.stableStart=stableStart;
    }
    byte[] update(float[] sample, long sequence, long receivedNanos) {
        if(sample==null || sample.length!=4) return null;
        double n=0;
        for(float v:sample) n+=(double)v*v;
        n=Math.sqrt(n);
        if(!Double.isFinite(n)||n<.90||n>1.10) return null;
        double[] q={sample[0]/n,sample[1]/n,sample[2]/n,sample[3]/n};
        if(invert) q=conjugate(q);
        if(reference==null) {
            if(stableStart && !observeNeutral(q,sequence,receivedNanos)) return null;
            reference=q;
        }
        double[] old=previous; long dt=receivedNanos-previousTime;
        long step=(sequence-previousSeq)&0xffffffffL;
        // Reject stale observations before they can replace the velocity baseline.
        if(old!=null && (receivedNanos<previousTime || step==0 || step>=0x80000000L)) return null;
        previous=q; previousTime=receivedNanos; previousSeq=sequence;
        // Use the real interval between accepted producer observations; a latest-only
        // reader may coalesce one or two intermediate samples. The angular rate
        // is the measured average over that short interval, not interpolated poses.
        // Skip burst siblings and timing outliers rather than inventing timing or a zero rate.
        if(old==null || step>3 || dt<15_000_000L || dt>90_000_000L) return null;
        double[] rotation=transform(rotvec(multiply(q,conjugate(reference))));
        double[] velocity=transform(rotvec(multiply(q,conjugate(old))));
        ByteBuffer b=ByteBuffer.allocate(14).order(ByteOrder.LITTLE_ENDIAN).put((byte)1);
        for(double v:rotation) b.putShort((short)Math.round(32767*v/Math.PI));
        for(double v:velocity) {
            double rate=-v/(dt/1e9); if(Math.abs(rate)>32) return null;
            b.putShort((short)Math.round(32767*rate/32));
        }
        return b.put((byte)0).array();
    }
    /** A signed-quaternion-safe stillness check; never invents a pose. */
    private boolean observeNeutral(double[] q,long sequence,long now) {
        if(anchor!=null && now<anchorLast) return false;
        double dot=0;
        if(anchor!=null) for(int i=0;i<4;i++) dot+=anchor[i]*q[i];
        if(anchor==null || now-anchorLast>180_000_000L || Math.abs(dot)<STILL_DOT) {
            anchor=q; anchorTime=now; anchorLast=now; anchorSeq=sequence; anchorSamples=1;
            return false;
        }
        long step=(sequence-anchorSeq)&0xffffffffL;
        if(step==0 || step>=0x80000000L) return false;
        // Coalescing may hide one or two samples, but the observed stillness
        // still needs seven independent times and at least 300 ms.
        if(step>3 || (step>1 && now-anchorLast>90_000_000L)) {
            anchor=q; anchorTime=now; anchorLast=now; anchorSeq=sequence; anchorSamples=1;
            return false;
        }
        anchorSeq=sequence;
        // RFCOMM coalescing gives siblings the same receipt time. They establish
        // sequence continuity and stillness, not independent time observations.
        if(now==anchorLast) return false;
        anchorLast=now; anchorSamples++;
        return now-anchorTime>=300_000_000L && anchorSamples>=7;
    }
    boolean hasNeutral() { return reference!=null; }
    /** A new radio stream can reset sequence/time. Keep only the known neutral. */
    void resetAfterTransportGap() {
        previous=null; previousTime=0; previousSeq=0;
        anchor=null; anchorSamples=0; anchorTime=0; anchorLast=0; anchorSeq=0;
    }

    private double[] transform(double[] v) {
        double[] out=new double[3];
        for(int i=0;i<3;i++) out[i]=determinant*Integer.signum(axes[i])*v[Math.abs(axes[i])-1];
        return out;
    }
    private static double[] conjugate(double[] q) {return new double[]{q[0],-q[1],-q[2],-q[3]};}
    private static double[] multiply(double[] a,double[] b) {
        double w=a[0],x=a[1],y=a[2],z=a[3],s=b[0],i=b[1],j=b[2],k=b[3];
        return new double[]{w*s-x*i-y*j-z*k,w*i+x*s+y*k-z*j,w*j-x*k+y*s+z*i,w*k+x*j-y*i+z*s};
    }
    private static double[] rotvec(double[] q) {
        double n=Math.sqrt(q[1]*q[1]+q[2]*q[2]+q[3]*q[3]);
        double s=q[0]<0?-1:1, a=n<1e-12?0:s*2*Math.atan2(n,s*q[0])/n;
        return new double[]{q[1]*a,q[2]*a,q[3]*a};
    }
}
