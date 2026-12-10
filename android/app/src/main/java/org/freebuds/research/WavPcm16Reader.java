package org.freebuds.research;

import java.io.Closeable;
import java.io.EOFException;
import java.io.IOException;
import java.io.InputStream;

/** Bounded streaming reader for little-endian PCM16 stereo RIFF/WAVE files. */
public final class WavPcm16Reader implements Closeable {
    public final int sampleRate;
    private final InputStream input;
    private long remaining;
    private final byte[] scratch=new byte[512*4];
    private WavPcm16Reader(InputStream in,int rate,long dataBytes){input=in;sampleRate=rate;remaining=dataBytes;}
    public static WavPcm16Reader open(InputStream in)throws IOException{
        if(in==null)throw new IOException("cannot open WAV");
        try{
            byte[] riff=new byte[12];readFully(in,riff,0,12);
            if(!ascii(riff,0,"RIFF")||!ascii(riff,8,"WAVE"))throw new IOException("not RIFF/WAVE");
            boolean haveFmt=false;int rate=0,channels=0,bits=0,format=0,align=0;
            while(true){
                byte[] h=new byte[8];readFully(in,h,0,8);
                String id=new String(h,0,4,java.nio.charset.StandardCharsets.US_ASCII);
                long size=u32(h,4);
                if("fmt ".equals(id)){
                    if(size<16||size>65536)throw new IOException("invalid fmt chunk");
                    byte[] f=new byte[16];readFully(in,f,0,16);
                    format=u16(f,0);channels=u16(f,2);rate=(int)u32(f,4);align=u16(f,12);bits=u16(f,14);
                    skipFully(in,size-16+(size&1));haveFmt=true;
                }else if("data".equals(id)){
                    if(!haveFmt)throw new IOException("data precedes fmt");
                    if(format!=1||channels!=2||bits!=16||align!=4)throw new IOException("only PCM16 stereo WAV is supported");
                    if(rate<8000||rate>192000)throw new IOException("unsupported sample rate");
                    return new WavPcm16Reader(in,rate,size);
                }else skipFully(in,size+(size&1));
            }
        }catch(IOException|RuntimeException e){try{in.close();}catch(IOException ignored){}throw e;}
    }
    public int readFrames(short[] destination,int maxFrames)throws IOException{
        if(destination==null||maxFrames<0||destination.length<maxFrames*2)throw new IllegalArgumentException("destination");
        int frames=(int)Math.min(maxFrames,remaining/4);if(frames==0)return 0;
        int wanted=frames*4,read=0;
        while(read<wanted){
            int n=input.read(scratch,read,wanted-read);
            if(n<0)break;
            if(n==0){int one=input.read();if(one<0)break;scratch[read++]=(byte)one;}
            else read+=n;
        }
        if((read&3)!=0)throw new EOFException("truncated PCM frame");
        remaining-=read;
        for(int i=0;i<read/2;i++)destination[i]=(short)((scratch[i*2]&255)|((scratch[i*2+1]&255)<<8));
        return read/4;
    }
    private static boolean ascii(byte[] b,int off,String s){for(int i=0;i<s.length();i++)if(b[off+i]!=(byte)s.charAt(i))return false;return true;}
    private static int u16(byte[] b,int i){return (b[i]&255)|((b[i+1]&255)<<8);}
    private static long u32(byte[] b,int i){return ((long)b[i]&255)|(((long)b[i+1]&255)<<8)|(((long)b[i+2]&255)<<16)|(((long)b[i+3]&255)<<24);}
    private static void readFully(InputStream in,byte[] b,int off,int len)throws IOException{
        while(len>0){int n=in.read(b,off,len);if(n<0)throw new EOFException("truncated WAV header");if(n==0)continue;off+=n;len-=n;}
    }
    private static void skipFully(InputStream in,long n)throws IOException{
        while(n>0){long k=in.skip(n);if(k>0){n-=k;continue;}if(in.read()<0)throw new EOFException("truncated WAV chunk");n--;}
    }
    @Override public void close()throws IOException{input.close();}
}
