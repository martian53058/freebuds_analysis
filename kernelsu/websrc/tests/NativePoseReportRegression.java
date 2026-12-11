package org.freebuds.research;
import java.nio.*;
final class NativePoseReportRegression {
  private static float[] yaw(double deg) {
    double r=Math.toRadians(deg)*0.5;
    return new float[]{(float)Math.cos(r),0,(float)Math.sin(r),0};
  }
  private static void check(boolean v,String m){if(!v)throw new AssertionError(m);}
  private static void same(byte[] a,byte[] b,String m){check(a!=null&&java.util.Arrays.equals(a,b),m);}
  private static long t(int millis){ return millis*1000000L; }
  public static void main(String[] ignored) {
    NativePoseReport good=new NativePoseReport(new int[]{1,2,3},false);
    good.update(yaw(20),100,t(100));
    byte[] expected=good.update(yaw(24),101,t(133));
    for (int i=0;i<3;i++) {
      NativePoseReport r=new NativePoseReport(new int[]{1,2,3},false);
      r.update(yaw(20),100,t(100));
      if(i==0) check(r.update(yaw(43),100,t(110))==null,"drop duplicate");
      if(i==1) check(r.update(yaw(43),99,t(105))==null,"drop reordered");
      if(i==2) check(r.update(yaw(43),101,t(90))==null,"drop backwards time");
      same(expected,r.update(yaw(24),101,t(133)),"reject stale sample without poisoning velocity");
    }
    good.resetAfterTransportGap();
    check(good.hasNeutral(),"neutral survives stream reset");
    check(good.update(yaw(24),7,t(1500))==null,"first new pose is baseline only");
    byte[] resumed=good.update(yaw(25),8,t(1533));
    check(resumed!=null,"resume after rebase");
    int rot=ByteBuffer.wrap(resumed).order(ByteOrder.LITTLE_ENDIAN).getShort(3);
    check(Math.abs(rot-910)<3,"resumed rotation still relative to original 20 degrees, got "+rot);
    NativePoseReport wrapping=new NativePoseReport(new int[]{1,2,3},false);
    wrapping.update(yaw(20),0xffffffffL,t(100));
    same(expected,wrapping.update(yaw(24),0,t(133)),"accept u32 wrap");
    System.out.println("PASS: stale baseline, same-space reconnect and u32 wrap");
  }
}
