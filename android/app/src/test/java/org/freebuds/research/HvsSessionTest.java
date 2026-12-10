package org.freebuds.research;
import org.junit.Test;
import static org.junit.Assert.*;
import java.util.*;

public class HvsSessionTest {
    private static Protocol.Pose pose(int seq, double angle){
        double a=Math.toRadians(angle/2);
        byte[] b=Protocol.direct(Protocol.poseFixture(seq,new float[]{(float)Math.cos(a),0,0,(float)Math.sin(a)}));
        return new Protocol.Parser().feed(b,b.length).get(0);
    }
    @Test public void onlyAcknowledgedAdvancingSamplesCanBePublished(){
        HvsSession t=new HvsSession();
        assertFalse(t.pose(pose(1,0),0));
        t.begin();
        assertFalse(t.pose(pose(0xfffffffe,0),10));
        t.ack(0);
        assertTrue(t.pose(pose(0xffffffff,5),20));
        assertTrue(t.pose(pose(0,10),30));
        assertFalse(t.pose(pose(0,15),40));
        assertFalse(t.pose(pose(0xffffffff,15),50));
        t.stop();
        assertFalse(t.pose(pose(1,20),60));
        t.ack(0);
        assertFalse(t.pose(pose(2,25),70));
    }
    @Test public void receiptMustBeFromCurrentTrialAndStillFresh(){
        assertFalse(HvsSession.freshReceipt(10,9,11));
        assertFalse(HvsSession.freshReceipt(10,12,11));
        assertTrue(HvsSession.freshReceipt(10,11,500_000_011));
        assertFalse(HvsSession.freshReceipt(10,11,500_000_012));
    }
    @Test public void watchdogDistinguishesUpstreamAndBridgeProgress(){
        assertNull(HvsSession.watchdog(99,100,0,0,40));
        assertEquals("no_initial_raw_pose",HvsSession.watchdog(100,100,0,0,40));
        assertEquals("no_initial_bridge_report",HvsSession.watchdog(100,100,99,0,40));
        assertEquals("raw_stream_stalled",HvsSession.watchdog(150,100,110,115,40));
        assertEquals("bridge_input_stalled",HvsSession.watchdog(150,100,149,110,40));
        assertNull(HvsSession.watchdog(150,100,149,111,40));
    }
    @Test public void commandBytes(){
        assertEquals("5A0006002B580101014209",Protocol.hex(Protocol.hvsControl(true)));
        assertEquals("5A0006002B580101005228",Protocol.hex(Protocol.hvsControl(false)));
    }
    @Test public void ackOnlyDoesNotProveMotion(){
        HvsSession t=new HvsSession();t.begin();assertEquals("start ACK 0",t.ack(0));
        assertFalse(t.motionObserved());t.stop();t.ack(0);assertEquals(HvsSession.Phase.STOP_ACK_CANDIDATE,t.phase);
    }
    @Test public void directFramesAndWrappedSequence(){
        HvsSession t=new HvsSession();t.pose(pose(0,0),0);assertEquals(1,t.preStart);
        t.begin();t.ack(0);
        for(int i=0;i<6;i++)t.pose(pose(0xfffffffe+i,i*5),i*20);
        assertEquals(5,t.advancing);assertEquals(0,t.missing);assertEquals(50,t.rate(),0.001);
        assertTrue(t.motionObserved());assertEquals(25,t.maxAngle,.01);
        t.stop();t.pose(pose(8,50),130);assertEquals(1,t.postStop);
    }
    @Test public void signFlipNotMotionAndDuplicates(){
        HvsSession t=new HvsSession();t.begin();
        for(int i=0;i<8;i++)t.pose(pose(i,i%2==0?0:360),i*10);
        t.pose(pose(7,90),90);assertEquals(1,t.duplicate);assertFalse(t.motionObserved());
        t.pose(pose(2,90),100);assertEquals(1,t.reordered);
        t.pose(pose(10,0),110);assertEquals(2,t.missing);
    }
    @Test public void parserEventsOrderedAndCrcBound(){
        byte[] ack=Protocol.direct(new byte[]{0x2b,0x58,2,1,0});
        byte[] f=Protocol.direct(Protocol.poseFixture(7,new float[]{1,0,0,0}));
        byte[] both=new byte[ack.length+f.length];
        System.arraycopy(ack,0,both,0,ack.length);System.arraycopy(f,0,both,ack.length,f.length);
        Protocol.Parser p=new Protocol.Parser();p.feed(both,2);assertTrue(p.hvsEvents.isEmpty());
        p.feed(Arrays.copyOfRange(both,2,both.length),both.length-2);
        assertEquals(2,p.hvsEvents.size());assertEquals(Integer.valueOf(0),p.hvsEvents.get(0).ack);
        assertEquals(7,p.hvsEvents.get(1).pose.seq());
        ack[8]^=1;p.feed(ack,ack.length);assertTrue(p.hvsEvents.isEmpty());
    }
    @Test public void rejectAndStopTimeout(){
        HvsSession t=new HvsSession();t.begin();t.ack(2);assertEquals(HvsSession.Phase.REJECTED,t.phase);
        t.stop();t.uncertain();assertFalse(t.motionObserved());assertEquals(HvsSession.Phase.UNCERTAIN,t.phase);
    }
}
