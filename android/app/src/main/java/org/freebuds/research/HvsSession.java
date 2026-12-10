package org.freebuds.research;

/** Observations from one user-initiated trial. Not proof of renderer integration. */
public final class HvsSession {
    public enum Phase { IDLE, START_REQUESTED, OBSERVING, STOP_REQUESTED, STOP_ACK_CANDIDATE, REJECTED, UNCERTAIN }
    public Phase phase=Phase.IDLE;
    public Integer startAck,stopAck;
    public long frames, advancing, duplicate, reordered, missing, invalidNorm, postStop, preStart;
    public long firstMs=-1,lastMs=-1, lastSeq=-1;
    public double maxAngle;
    private float[] reference;
    private boolean stopIssued;
    public void begin(){
        if(phase!=Phase.IDLE) throw new IllegalStateException("one trial per connection");
        phase=Phase.START_REQUESTED;
    }
    public boolean active(){return phase==Phase.START_REQUESTED||phase==Phase.OBSERVING||phase==Phase.REJECTED||phase==Phase.UNCERTAIN;}
    public void stop(){if(active()){phase=Phase.STOP_REQUESTED;stopIssued=true;}}
    public void uncertain(){phase=Phase.UNCERTAIN;}
    public String ack(int code){
        if(phase==Phase.START_REQUESTED||phase==Phase.OBSERVING){
            if(startAck!=null)return "extra ACK";
            startAck=code;
            phase=code==0?Phase.OBSERVING:Phase.REJECTED;
            return "start ACK "+code;
        }
        if(phase==Phase.STOP_REQUESTED){
            stopAck=code;
            phase=code==0?Phase.STOP_ACK_CANDIDATE:Phase.UNCERTAIN;
            return "stop ACK candidate "+code;
        }
        return "unsolicited ACK "+code;
    }
    public boolean pose(Protocol.Pose p,long now){
        if(!"direct 5A / 2B59".equals(p.route))return false;
        if(phase==Phase.IDLE){preStart++;return false;}
        if(stopIssued){postStop++;return false;}
        if(phase!=Phase.START_REQUESTED&&phase!=Phase.OBSERVING)return false;
        double norm=p.norm();
        if(!Double.isFinite(norm)||norm<0.90||norm>1.10){invalidNorm++;return false;}
        frames++;
        long seq=p.seq();
        if(lastSeq>=0){
            long delta=(seq-lastSeq)&0xffffffffL;
            if(delta==0){duplicate++;return false;}
            if(delta>=0x80000000L){reordered++;return false;}
            advancing++;missing+=delta-1;
        }
        lastSeq=seq;
        if(reference==null){reference=p.values.clone();firstMs=now;}
        lastMs=now;
        double dot=0,n=0;
        for(int i=0;i<4;i++){dot+=(double)reference[i]*p.values[i];n+=(double)reference[i]*reference[i];}
        double cos=Math.min(1,Math.abs(dot)/(Math.sqrt(n)*norm));
        maxAngle=Math.max(maxAngle,2*Math.acos(cos)*180/Math.PI);
        return phase==Phase.OBSERVING;
    }
    // Receipt is a Bluetooth host observation, not an earbud sensor timestamp.
    static boolean freshReceipt(long startedNanos,long receiptNanos,long nowNanos){
        return receiptNanos>=startedNanos&&nowNanos>=receiptNanos&&nowNanos-receiptNanos<=500_000_000L;
    }
    // A CRC-valid raw frame need not advance the calibrated native input stream.
    public static String watchdog(long now,long initialDeadline,long lastRaw,long lastReport,long maxGap) {
        if(lastRaw!=0&&now-lastRaw>=maxGap)return "raw_stream_stalled";
        if(lastReport!=0&&now-lastReport>=maxGap)return "bridge_input_stalled";
        if(lastReport==0&&now>=initialDeadline)
            return lastRaw==0?"no_initial_raw_pose":"no_initial_bridge_report";
        return null;
    }
    public double rate(){return lastMs>firstMs?advancing*1000.0/(lastMs-firstMs):0;}
    public boolean motionObserved(){return advancing>=4&&maxAngle>=10;}
}
