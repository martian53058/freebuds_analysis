package com.oai.huaweimelodycompat;

import java.util.Locale;
import java.util.concurrent.ArrayBlockingQueue;

/** Runs an optional HVS stream on a leased, existing legacy Session. No socket creation. */
final class LegacyPoseOwner {
    interface Radio {
        Object heldSession(String route);
        void posture(Object session, boolean enabled) throws Exception;
    }
    static final long MAX_AGE_NS = 250_000_000L;
    private final ArrayBlockingQueue<Pose> queue = new ArrayBlockingQueue<>(12);
    private final Radio radio;
    private volatile Lease active;
    private boolean hadSequence;
    private long lastSequence;
    static final class Lease {
        final String route;
        final Object handle;
        Lease(String route, Object handle) { this.route=route; this.handle=handle; }
    }
    static final class Pose {
        final long sequence, receiptNs;
        final float[] quaternion;
        Pose(long seq,long time,float[] q) { sequence=seq; receiptNs=time; quaternion=q; }
    }
    LegacyPoseOwner(Radio radio) { this.radio=radio; }

    // The caller puts start/stop on the legacy COMMANDS executor; onFrame never writes radio.
    boolean start(String route) throws Exception {
        if(route==null||!route.matches("(?i)([0-9A-F]{2}:){5}[0-9A-F]{2}"))return false;
        String bound=route.toUpperCase(Locale.ROOT);
        Object session=radio.heldSession(bound);
        if(session==null)return false;
        Lease prev=active;
        if(prev!=null)return prev.route.equals(bound)&&prev.handle==session;
        synchronized(this){ queue.clear(); hadSequence=false; }
        // Do not publish poses before the HVS start write succeeds. An immediate
        // response during the write is safely discarded; later frames wake the consumer.
        radio.posture(session,true);
        synchronized(this){ active=new Lease(bound,session); }
        return true;
    }
    void stop() throws Exception {
        Lease old;
        synchronized(this){ old=active; active=null; queue.clear(); hadSequence=false; }
        if(old!=null&&radio.heldSession(old.route)==old.handle)
            radio.posture(old.handle,false);
    }
    Lease lease() { return active; }

    /** Only call from the legacy CRC-checked direct payload callback. */
    synchronized void onFrame(Object session,String route,byte[] p,long receiptNs) {
        Lease current=active;
        if(current==null||current.handle!=session||!current.route.equalsIgnoreCase(route)||
                receiptNs<=0||p==null||p.length!=26||(p[0]&255)!=43||(p[1]&255)!=89||
                p[2]!=1||p[3]!=4||p[8]!=2||p[9]!=16)return;
        long seq=Integer.toUnsignedLong(le32(p,4));
        if(hadSequence){
            long advance=(seq-lastSequence)&0xffffffffL;
            if(advance==0||advance>=0x80000000L)return;
        }
        float[] q=new float[4];
        double sum=0;
        for(int i=0;i<4;i++){
            q[i]=Float.intBitsToFloat(le32(p,10+i*4));
            if(!Float.isFinite(q[i]))return;
            sum+=(double)q[i]*q[i];
        }
        if(sum<.75*.75||sum>1.25*1.25)return;
        hadSequence=true;
        lastSequence=seq;
        Pose next=new Pose(seq,receiptNs,q);
        if(!queue.offer(next)){queue.poll();queue.offer(next);}
    }
    Pose takeFresh(long nowNs) {
        for(Pose p;(p=queue.poll())!=null;)
            if(nowNs>=p.receiptNs&&nowNs-p.receiptNs<=MAX_AGE_NS)return p;
        return null;
    }
    private static int le32(byte[] p,int o) {
        return (p[o]&255)|((p[o+1]&255)<<8)|((p[o+2]&255)<<16)|((p[o+3]&255)<<24);
    }
}

