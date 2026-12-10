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
}
