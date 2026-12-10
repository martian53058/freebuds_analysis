package org.freebuds.research;

import org.junit.Test;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import static org.junit.Assert.*;

public class WavPcm16ReaderTest {
    private static void ascii(ByteArrayOutputStream o,String s){for(byte b:s.getBytes(java.nio.charset.StandardCharsets.US_ASCII))o.write(b);}
    private static void u16(ByteArrayOutputStream o,int v){o.write(v&255);o.write((v>>8)&255);}
    private static void u32(ByteArrayOutputStream o,int v){o.write(v&255);o.write((v>>8)&255);o.write((v>>16)&255);o.write((v>>24)&255);}
    private static byte[] wav(int channels,int bits,int format,short... samples)throws Exception{
        ByteArrayOutputStream o=new ByteArrayOutputStream();int data=samples.length*2;
        ascii(o,"RIFF");u32(o,36+data);ascii(o,"WAVE");ascii(o,"fmt ");u32(o,16);u16(o,format);u16(o,channels);u32(o,48000);u32(o,48000*channels*bits/8);u16(o,channels*bits/8);u16(o,bits);ascii(o,"data");u32(o,data);
        for(short s:samples)u16(o,s);return o.toByteArray();
    }
    @Test public void readsPcm16StereoFrames()throws Exception{
        byte[] bytes=wav(2,16,1,(short)1,(short)-2,(short)300,(short)-400);
        try(WavPcm16Reader r=WavPcm16Reader.open(new ByteArrayInputStream(bytes))){
            assertEquals(48000,r.sampleRate);short[] out=new short[8];
            assertEquals(2,r.readFrames(out,4));assertArrayEquals(new short[]{1,-2,300,-400},new short[]{out[0],out[1],out[2],out[3]});
            assertEquals(0,r.readFrames(out,4));
        }
    }
    @Test public void rejectsNonPcmOrMono()throws Exception{
        for(byte[] bytes:new byte[][]{wav(2,16,3,(short)1,(short)2),wav(1,16,1,(short)1)}){
            try{WavPcm16Reader.open(new ByteArrayInputStream(bytes));fail("unsupported format accepted");}catch(IOException expected){}
        }
    }
    @Test public void rejectsTruncatedHeader(){
        try{WavPcm16Reader.open(new ByteArrayInputStream(new byte[]{1,2,3}));fail("truncated header accepted");}catch(IOException expected){}
    }
}
