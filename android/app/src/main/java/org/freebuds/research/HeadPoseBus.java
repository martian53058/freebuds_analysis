package org.freebuds.research;

import java.util.concurrent.atomic.AtomicReference;

/** Process-local handoff of verified live HVS poses to the app-local audio renderer. */
public final class HeadPoseBus {
    public static final class Snapshot {
        public final float[] wxyz;
        public final long timestampNanos;
        private Snapshot(float[] q,long t){wxyz=q;timestampNanos=t;}
    }
    private static final AtomicReference<Snapshot> LATEST=new AtomicReference<>();
    private HeadPoseBus(){}
    public static void publish(float[] q,long timestampNanos){
        if(q==null||q.length!=4||timestampNanos<0)return;
        double n=0;
        for(float v:q){if(!Float.isFinite(v))return;n+=(double)v*v;}
        n=Math.sqrt(n);
        if(n<0.90||n>1.10)return;
        LATEST.set(new Snapshot(q.clone(),timestampNanos));
    }
    public static Snapshot latest(){return LATEST.get();}
    public static void clear(){LATEST.set(null);}
}
