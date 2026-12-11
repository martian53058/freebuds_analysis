package org.freebuds.research;
import java.io.StringReader;
public final class FreshPoseCheckTest {
  private static void eq(boolean want,boolean actual) {
    if(want!=actual) throw new AssertionError();
  }
  private static long parse(String s)throws Exception { return FreshPoseCheck.latest(new StringReader(s)); }
  public static void main(String[] args)throws Exception {
    String h="FreeBuds HVS Bridge: last 2 events\n";
    String a="\t 1 (ts=17.1234, wall=02:40:00.027) 0, 0\n";
    String b="\t 2 (ts=17.156004004, wall=02:40:00.067) 0, 0\n";
    long last=parse(h+a+b);
    eq(true,last==17_156_004_004L);
    eq(true,FreshPoseCheck.fresh(last,last+120_000_000L));
    eq(false,FreshPoseCheck.fresh(last,last+120_000_001L));
    eq(false,FreshPoseCheck.fresh(last,last-1));
    eq(true,parse(a+b)==-1);
    eq(true,parse(h+a+"Other sensor\n"+b)==-1);
    eq(true,parse(h+a+b+h+a+b)==-1);
    eq(true,parse(h+a)==-1);
    System.out.println("FreshPoseCheckTest: 8 checks passed");
  }
}