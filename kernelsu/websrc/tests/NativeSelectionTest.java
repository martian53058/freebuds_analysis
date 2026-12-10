package org.freebuds.research;

import java.io.IOException;
import java.util.concurrent.TimeUnit;

public final class NativeSelectionTest {
  private static void check(boolean condition, String detail) {
    if(!condition) throw new AssertionError(detail);
  }
  private static long ms(long ms) { return TimeUnit.MILLISECONDS.toNanos(ms); }
  private static WebBackend.NativeSelection mode(boolean route,boolean spatial,boolean tracker,int desired) {
    return WebBackend.classifySelection(route,spatial,tracker,desired,1,2);
  }
  public static void main(String[] args) throws Exception {
    check(mode(true,false,true,1)==WebBackend.NativeSelection.OFF,"OFF beats stale world desired/device");
    check(mode(true,false,false,-1)==WebBackend.NativeSelection.OFF,"global OFF wins when both switches clear");
    check(mode(true,true,false,1)==WebBackend.NativeSelection.FIXED,"per-device false beats stale desired");
    check(mode(true,true,true,-1)==WebBackend.NativeSelection.FIXED,"fixed beats stale per-device true");
    check(mode(true,true,true,1)==WebBackend.NativeSelection.TRACKING,"world resumes HVS");
    check(mode(true,true,true,2)==WebBackend.NativeSelection.FIXED,"device-relative is not ColorOS Head tracking selection");
    check(mode(true,true,true,-2)==WebBackend.NativeSelection.UNKNOWN,"unsupported does not authorize HVS");
    check(mode(false,true,true,1)==WebBackend.NativeSelection.UNKNOWN,"different route never authorizes HVS");

    final WebBackend.NativeSelection[] observed={WebBackend.NativeSelection.OFF};
    final boolean[] fail={false};
    final int[] reads={0};
    WebBackend.ModeGate g=new WebBackend.ModeGate(()->{
      reads[0]++;
      if(fail[0]) throw new IOException();
      return observed[0];
    });
    check(!g.refreshAt(ms(1),false)&&reads[0]==1,"start dormant");
    check(!g.refreshAt(ms(998),false)&&reads[0]==1,"standby reads are capped");
    observed[0]=WebBackend.NativeSelection.TRACKING;
    check(g.refreshAt(ms(1501),false)&&reads[0]==2,"user selection resumes after one check");
    check(g.refreshAt(ms(1800),false)&&reads[0]==2,"active reads are capped");
    fail[0]=true;
    check(!g.refreshAt(ms(2251),false)&&g.mode==WebBackend.NativeSelection.UNKNOWN,"transient read failure closes gate");
    fail[0]=false;
    check(g.refreshAt(ms(2252),true),"forced pre-open check does not use stale value");
    observed[0]=WebBackend.NativeSelection.OFF;
    check(!g.refreshAt(ms(2253),true)&&!g.active(),"forced pre-send check honors shutdown immediately");
    final int[] transientReads={0};
    WebBackend.ModeGate transientPositive=new WebBackend.ModeGate(()->++transientReads[0]==1?
        WebBackend.NativeSelection.TRACKING : WebBackend.NativeSelection.FIXED);
    check(!transientPositive.confirmActivation(null)&&transientReads[0]==2,
          "intermediate positive while switching off to Fixed never activates");
    final int[] stableReads={0};
    WebBackend.ModeGate stablePositive=new WebBackend.ModeGate(()->{
      stableReads[0]++;
      return WebBackend.NativeSelection.TRACKING;
    });
    check(stablePositive.confirmActivation(null)&&stableReads[0]==2,"cold activation requires confirmed selection");
    check(stablePositive.confirmActivation(null)&&stableReads[0]==3,
          "transport recovery in selected mode does not repeat activation debounce");
    System.out.println("NativeSelectionTest: 18 checks passed");
  }
}
