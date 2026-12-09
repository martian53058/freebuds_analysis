package org.freebuds.research;

/** Local, bounded diagnostic history. No device identifiers are recorded. */
public final class SessionLog {
    private final int limit;
    private final StringBuilder rows=new StringBuilder();
    private long start;
    private int omitted;
    private long tx,rx;
    public SessionLog(int maxChars){if(maxChars<256)throw new IllegalArgumentException("limit");limit=maxChars;}
    public synchronized void reset(long now){start=now;rows.setLength(0);omitted=0;tx=0;rx=0;}
    public synchronized void add(long now,boolean transmit,byte[] bytes,int count){
        if(count<0||count>bytes.length)throw new IllegalArgumentException("count");
        if(transmit)tx+=count;else rx+=count;
        String prefix=(Math.max(0,now-start))+"ms "+(transmit?"TX":"RX")+" "+count+" bytes ";
        if(rows.length()+prefix.length()+2L*count+1>limit){omitted++;return;}
        rows.append(prefix);
        final String digits="0123456789ABCDEF";
        for(int i=0;i<count;i++){int b=bytes[i]&255;rows.append(digits.charAt(b>>4)).append(digits.charAt(b&15));}
        rows.append('\n');
    }
    public synchronized String snapshot(){
        return "FreeBuds RFCOMM diagnostic v0.2 (real socket only; synthetic excluded)\n"
            +"TX bytes="+tx+" RX bytes="+rx+" omitted chunks="+omitted+"\n"
            +rows;
    }
}
