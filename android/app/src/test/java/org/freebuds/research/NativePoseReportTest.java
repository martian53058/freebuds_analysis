package org.freebuds.research;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import org.junit.Test;
import static org.junit.Assert.*;

public class NativePoseReportTest {
    private static float[] z(double a){return new float[]{(float)Math.cos(a/2),0,0,(float)Math.sin(a/2)};}
    @Test public void producesAospReportAndSkipsBursts(){
        NativePoseReport r=new NativePoseReport(new int[]{1,2,3},false);
        assertNull(r.update(z(0),0xffffffffL,100_000_000));
        byte[] report=r.update(z(.10),0,134_000_000);
        assertEquals(14,report.length);
        ByteBuffer b=ByteBuffer.wrap(report).order(ByteOrder.LITTLE_ENDIAN);
        assertEquals(1,b.get());assertEquals(0,b.getShort());assertEquals(0,b.getShort());
        assertEquals(1043,b.getShort());assertEquals(0,b.getShort());assertEquals(0,b.getShort());
        assertEquals(-3012,b.getShort());assertEquals(0,b.get());
        assertNull(r.update(z(.12),1,134_000_000));
        assertNull(r.update(z(.13),3,168_000_000));
    }
    @Test public void ignoresQuaternionSignAndValidatesBoundary(){
        NativePoseReport r=new NativePoseReport(new int[]{1,2,3},true);
        assertNull(r.update(z(0),1,100_000_000));
        byte[] report=r.update(new float[]{-1,0,0,0},2,134_000_000);
        for(int i=1;i<report.length;i++)assertEquals(0,report[i]);
        assertTrue(NativePoseReport.validAddress("00:11:22:aB:CD:eF"));
        assertFalse(NativePoseReport.validAddress("00:11:22:AB:CD:EF;id"));
        assertFalse(NativePoseReport.validAddress("00:11:22:AB:CD:EF\n"));
        try{new NativePoseReport(new int[]{1,1,-3},false);fail();}catch(IllegalArgumentException expected){}
    }
    @Test public void webStartupWaitsForStillnessAndKeepsRealDeltas(){
        NativePoseReport r=new NativePoseReport(new int[]{1,2,3},false,true);
        long t=1_000_000_000L, seq=0;
        for(int i=0;i<12;i++){
            assertNull(r.update(z(i*.12),seq++,t));
            t+=34_000_000L;
        }
        assertFalse(r.hasNeutral());
        long steady=t;
        while(t-steady<306_000_000L){
            assertNull(r.update(z(.42),seq++,t));
            t+=34_000_000L;
        }
        assertNull(r.update(z(.42),seq++,t));
        assertTrue(r.hasNeutral());
        byte[] report=r.update(z(.52),seq,t+34_000_000L);
        assertNotNull(report);
        assertEquals(1043,ByteBuffer.wrap(report).order(ByteOrder.LITTLE_ENDIAN).getShort(5));
    }

    @Test public void coalescedReadFramesDoNotCreateFalseNeutralGaps(){
        NativePoseReport r=new NativePoseReport(new int[]{1,2,3},false,true);
        long t=1_000_000_000L, seq=0;
        for(int read=0;read<6;read++){
            for(int sibling=0;sibling<4;sibling++) assertNull(r.update(z(.42),seq++,t));
            t+=68_000_000L;
        }
        assertFalse("Six independent receive times are insufficient",r.hasNeutral());
        assertNull(r.update(z(.42),seq++,t));
        assertTrue(r.hasNeutral());
        assertNull("No velocity from equal-time siblings",r.update(z(.42),seq++,t));
        assertNotNull(r.update(z(.52),seq,t+34_000_000L));
    }

    @Test public void gapAndDuplicatePacketsCannotDefineAZeroPoint(){
        NativePoseReport r=new NativePoseReport(new int[]{1,2,3},false,true);
        for(int i=0;i<16;i++) assertNull(r.update(z(0),1,1_000_000_000L+i*34_000_000L));
        assertFalse(r.hasNeutral());
        for(int i=0;i<5;i++) assertNull(r.update(z(0),2+i,2_000_000_000L+i*34_000_000L));
        assertNull(r.update(z(0),7,3_000_000_000L));
        assertFalse(r.hasNeutral());
    }
    @Test public void keepsNeutralButResetsDerivativeAcrossRadioRestart(){
        NativePoseReport r=new NativePoseReport(new int[]{1,2,3},false,true);
        long t=1_000_000_000L;
        for(int i=0;i<11;i++){r.update(z(.4),i,t);t+=34_000_000L;}
        assertTrue(r.hasNeutral());
        r.resetAfterTransportGap();
        assertTrue(r.hasNeutral());
        t+=2_000_000_000L;
        assertNull(r.update(z(.6),1,t));
        byte[] report=r.update(z(.6),2,t+34_000_000L);
        assertNotNull(report);
        ByteBuffer b=ByteBuffer.wrap(report).order(ByteOrder.LITTLE_ENDIAN);
        assertEquals(2086,b.getShort(5),1);
        assertEquals(0,b.getShort(11));
    }
}
