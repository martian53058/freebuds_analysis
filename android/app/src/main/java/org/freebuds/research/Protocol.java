package org.freebuds.research;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/** Static-evidence-based candidates, not a verified headset wire protocol. */
public final class Protocol {
    private Protocol() {}
    public static final int MAX = 4096;
    public static int crc(byte[] b, int n) {
        int c=0;
        for(int i=0;i<n;i++){
            c^=(b[i]&255)<<8;
            for(int bit=0;bit<8;bit++) c=((c&0x8000)!=0 ? (c<<1)^0x1021 : c<<1)&0xffff;
        }
        return c;
    }
    public static byte[] direct(byte[] body) {
        if(body.length<2||body.length>MAX-1) throw new IllegalArgumentException("length");
        byte[] frame=new byte[body.length+6]; int length=body.length+1;
        frame[0]=0x5a; frame[1]=(byte)(length>>8); frame[2]=(byte)length;
        System.arraycopy(body,0,frame,4,body.length);
        int c=crc(frame,frame.length-2);
        frame[frame.length-2]=(byte)(c>>8);frame[frame.length-1]=(byte)c;
        return frame;
    }
    public static byte[] readQuery(boolean battery){
        return direct(battery?new byte[]{1,8,1,0,2,0,3,0}:new byte[]{0x2b,0x2a,1,0,2,0});
    }
    /** Only externally documented read responses; unknown fields are not interpreted. */
    public static String readReply(byte[] body){
        if(body.length<4)return null;
        boolean battery=body[0]==1&&(body[1]==8||body[1]==0x27);
        boolean anc=body[0]==0x2b&&body[1]==0x2a;
        if(!battery&&!anc)return null;
        StringBuilder s=new StringBuilder();int i=2;
        while(i+2<=body.length){
            int tag=body[i++]&255,n=body[i++]&255;
            if(n>body.length-i)return null;
            if(battery&&tag==1&&n==1&&(body[i]&255)<=100)s.append("整机 ").append(body[i]&255).append("% ");
            if(battery&&tag==2&&n==3&&(body[i]&255)<=100&&(body[i+1]&255)<=100&&(body[i+2]&255)<=100)
                s.append("左/右/盒 ").append(body[i]&255).append("/").append(body[i+1]&255).append("/").append(body[i+2]&255).append("% ");
            if(anc&&tag==1&&n==2&&(body[i+1]&255)<=2)s.append("ANC mode=").append(body[i+1]&255).append(" level=").append(body[i]&255);
            i+=n;
        }
        return i==body.length&&s.length()>0?s.toString():null;
    }
    public static byte[] hvsControl(boolean on){return direct(controlFixture(on));}
    public static byte[] controlFixture(boolean on){return new byte[]{0x2b,0x58,1,1,(byte)(on?1:0)};}
    public static byte[] poseFixture(int index,float[] q){
        if(q.length!=4)throw new IllegalArgumentException("four values");
        ByteBuffer b=ByteBuffer.allocate(26).order(ByteOrder.LITTLE_ENDIAN);
        b.put(new byte[]{0x2b,0x59,1,4}).putInt(index).put(new byte[]{2,16});
        for(float x:q)b.putFloat(x);
        return b.array();
    }
    public static final class Pose {
        public final byte[] opaque; public final float[] values;public final String route;
        Pose(byte[] b,String route){
            this.route=route;
            if(b.length!=26||b[0]!=0x2b||b[1]!=0x59||b[2]!=1||b[3]!=4||b[8]!=2||b[9]!=16)
                throw new IllegalArgumentException("TLV structure");
            opaque=Arrays.copyOfRange(b,4,8);
            ByteBuffer v=ByteBuffer.wrap(b,10,16).order(ByteOrder.LITTLE_ENDIAN);
            values=new float[4];for(int i=0;i<4;i++){values[i]=v.getFloat();if(!Float.isFinite(values[i]))throw new IllegalArgumentException("nonfinite");}
        }
        public long seq(){return Integer.toUnsignedLong(ByteBuffer.wrap(opaque).order(ByteOrder.LITTLE_ENDIAN).getInt());}
        public double norm(){double n=0;for(float x:values)n+=(double)x*x;return Math.sqrt(n);}
    }
    /** CRC-valid direct 5A HVS events, in arrival order; nested IPC is not live evidence. */
    public static final class HvsEvent {
        public final Pose pose;
        public final Integer ack;
        public final byte[] frame;
        HvsEvent(Pose pose,Integer ack,byte[] frame){this.pose=pose;this.ack=ack;this.frame=frame;}
    }
    public static final class Parser {
        private final byte[] buffer=new byte[MAX+5];private int used;
        public long valid, poses, invalidPose, badCrc, badLength, discarded, other, readReplies;
        public String lastReadReply,lastBatteryReply,lastAncReply;
        public final List<HvsEvent> hvsEvents=new ArrayList<>();
        public List<Pose> feed(byte[] chunk,int length){
            if(length<0||length>chunk.length)throw new IllegalArgumentException("length");
            List<Pose> output=new ArrayList<>();hvsEvents.clear();
            for(int i=0;i<length;i++){
                buffer[used++]=chunk[i];
                while(used>0){
                    if(buffer[0]!=0x5a){discarded++;consume(1);continue;}
                    if(used<3)break;
                    int n=((buffer[1]&255)<<8)|(buffer[2]&255);
                    if(n<3||n>MAX){badLength++;consume(1);continue;}
                    int total=n+5;if(used<total)break;
                    int actual=((buffer[total-2]&255)<<8)|(buffer[total-1]&255);
                    if(crc(buffer,total-2)!=actual){badCrc++;consume(1);continue;}
                    valid++;
                    try {
                        if(buffer[3]==0&&buffer[4]==0x2b&&buffer[5]==0x59){
                            Pose pose=new Pose(Arrays.copyOfRange(buffer,4,total-2),"direct 5A / 2B59");
                            output.add(pose);poses++;
                            hvsEvents.add(new HvsEvent(pose,null,Arrays.copyOf(buffer,total)));
                        }else if(buffer[3]==0&&buffer[4]==0x2b&&buffer[5]==0x58&&n==6&&buffer[6]==2&&buffer[7]==1){
                            hvsEvents.add(new HvsEvent(null,buffer[8]&255,Arrays.copyOf(buffer,total)));
                        }else if(n>=16&&(buffer[3]&2)==0&&buffer[5]==(byte)0x83&&(buffer[6]==0||buffer[6]==7)){
                            int m=(buffer[17]&255)|((buffer[18]&255)<<8);
                            if(total-2!=19+m)throw new IllegalArgumentException("inner length");
                            output.add(new Pose(Arrays.copyOfRange(buffer,19,total-2),"nested commu / 83xx"));poses++;
                        }else {
                        other++;
                        if(buffer[3]==0){String reply=readReply(Arrays.copyOfRange(buffer,4,total-2));if(reply!=null){lastReadReply=reply;readReplies++;if(buffer[4]==1)lastBatteryReply=reply;else if(buffer[4]==0x2b)lastAncReply=reply;}}
                    }
                    }catch(IllegalArgumentException e){invalidPose++;}
                    consume(total);
                }
            }
            return output;
        }
        private void consume(int n){used-=n;System.arraycopy(buffer,n,buffer,0,used);}
        public String summary(){return "frames="+valid+" poses="+poses+" CRC errors="+badCrc+" invalid pose="+invalidPose+" other="+other;}
    }
    public static String hex(byte[] b){StringBuilder s=new StringBuilder();for(byte x:b)s.append(String.format(java.util.Locale.ROOT,"%02X",x&255));return s.toString();}
}
