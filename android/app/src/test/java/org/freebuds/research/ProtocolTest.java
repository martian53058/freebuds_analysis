package org.freebuds.research;
import org.junit.Test;
import static org.junit.Assert.*;
import java.util.*;
public class ProtocolTest {
    @Test public void crcVector(){byte[] s="123456789".getBytes(java.nio.charset.StandardCharsets.US_ASCII);assertEquals(0x31c3,Protocol.crc(s,s.length));}
    @Test public void splitAndMultipleFrames(){
        byte[] f=Protocol.direct(Protocol.poseFixture(123,new float[]{1,0,0,0}));
        Protocol.Parser p=new Protocol.Parser();
        for(int i=0;i<f.length;i++){List<Protocol.Pose> ps=p.feed(new byte[]{f[i]},1);assertEquals(i==f.length-1?1:0,ps.size());}
        byte[] two=new byte[f.length*2];System.arraycopy(f,0,two,0,f.length);System.arraycopy(f,0,two,f.length,f.length);
        assertEquals(2,p.feed(two,two.length).size());assertEquals(3,p.poses);
    }
    @Test public void badCrcAndNoiseRecovery(){
        byte[] f=Protocol.direct(Protocol.poseFixture(7,new float[]{1,0,0,0})),bad=f.clone();bad[14]^=1;
        Protocol.Parser p=new Protocol.Parser();p.feed(new byte[]{1,2,0x5a,0,0},5);assertTrue(p.feed(bad,bad.length).isEmpty());
        assertEquals(1,p.feed(f,f.length).size());assertTrue(p.badCrc>0);assertTrue(p.badLength>0);
    }
    @Test public void decodeOpaqueAndFloats(){byte[] f=Protocol.direct(Protocol.poseFixture(0x12345678,new float[]{.5f,.5f,.5f,.5f}));Protocol.Pose p=new Protocol.Parser().feed(f,f.length).get(0);assertEquals("78563412",Protocol.hex(p.opaque));assertEquals(1,p.norm(),1e-7);}
    @Test public void malformedAndNonFinite(){byte[] f=Protocol.direct(Protocol.poseFixture(0,new float[]{Float.NaN,0,0,0}));Protocol.Parser p=new Protocol.Parser();assertTrue(p.feed(f,f.length).isEmpty());assertEquals(1,p.invalidPose);}
    @Test public void controlFixtureNotPose(){Protocol.Parser p=new Protocol.Parser();byte[] f=Protocol.direct(Protocol.controlFixture(true));assertEquals("2B58010101",Protocol.hex(Protocol.controlFixture(true)));assertEquals("2B58010100",Protocol.hex(Protocol.controlFixture(false)));assertTrue(p.feed(f,f.length).isEmpty());assertEquals(1,p.other);}
    @Test public void documentedReadQueriesAndResponses(){
        assertArrayEquals(Protocol.direct(new byte[]{1,8,1,0,2,0,3,0}),Protocol.readQuery(true));
        assertArrayEquals(Protocol.direct(new byte[]{0x2b,0x2a,1,0,2,0}),Protocol.readQuery(false));
        Protocol.Parser p=new Protocol.Parser();byte[] f=Protocol.direct(new byte[]{1,8,1,1,64,2,3,16,32,48,3,3,0,1,0});
        p.feed(f,f.length);assertEquals(1,p.readReplies);assertTrue(p.lastReadReply.contains("16/32/48"));
        f=Protocol.direct(new byte[]{0x2b,0x2a,1,2,3,1});p.feed(f,f.length);assertEquals(2,p.readReplies);assertTrue(p.lastReadReply.contains("mode=1"));
        f=Protocol.direct(new byte[]{1,8,1,8,64});p.feed(f,f.length);assertEquals(2,p.readReplies);
    }
    @Test public void independentReadRepliesAndLog(){
        Protocol.Parser p=new Protocol.Parser();byte[] b=Protocol.direct(new byte[]{1,8,1,1,63,2,3,63,65,43});
        byte[] a=Protocol.direct(new byte[]{0x2b,0x2a,1,2,3,1});
        byte[] both=new byte[b.length+a.length];System.arraycopy(b,0,both,0,b.length);System.arraycopy(a,0,both,b.length,a.length);p.feed(both,both.length);
        assertTrue(p.lastBatteryReply.contains("63/65/43"));assertTrue(p.lastAncReply.contains("mode=1"));
        SessionLog log=new SessionLog(256);log.reset(100);log.add(110,true,new byte[]{1,2},2);log.add(125,false,new byte[]{(byte)0xff},1);
        log.add(150,false,new byte[256],256);
        String s=log.snapshot();assertTrue(s.contains("10ms TX 2 bytes 0102"));assertTrue(s.contains("25ms RX 1 bytes FF"));assertTrue(s.contains("omitted chunks=1"));assertTrue(s.contains("RX bytes=257"));
        log.reset(200);assertFalse(log.snapshot().contains("0102"));
    }
    @Test public void nested(){byte[] body=Protocol.poseFixture(0,new float[]{1,0,0,0});byte[] f=new byte[47];f[0]=0x5a;f[2]=42;f[5]=(byte)0x83;f[17]=26;System.arraycopy(body,0,f,19,26);int crc=Protocol.crc(f,45);f[45]=(byte)(crc>>8);f[46]=(byte)crc;assertEquals(1,new Protocol.Parser().feed(f,f.length).size());}
}
