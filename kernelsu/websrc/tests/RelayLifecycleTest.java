package org.freebuds.research;

import java.io.IOException;
import java.io.OutputStream;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

public final class RelayLifecycleTest {
  private static int checks;
  private static void check(boolean ok,String message){checks++;if(!ok)throw new AssertionError(message);}
  private static long ms(int n){return TimeUnit.MILLISECONDS.toNanos(n);}
  public static void main(String[] args)throws Exception {
    final WebBackend.NativeSelection[] current={WebBackend.NativeSelection.TRACKING};
    final boolean[] failing={false};
    WebBackend.ModeGate gate=new WebBackend.ModeGate(()->{
      if(failing[0])throw new IOException("system query unavailable");
      return current[0];
    });
    check(gate.confirmActivation(null),"cold confirmed");
    long base=System.nanoTime();
    failing[0]=true;
    check(!gate.refreshAt(base,true)&&gate.retainRelayAt(base),"unknown suspends submission but retains live relay");
    check(gate.retainRelayAt(base+ms(1999))&&!gate.retainRelayAt(base+ms(2000)),"retention is bounded");
    failing[0]=false;
    check(gate.refreshAt(base+ms(100),true),"same route resumes without restarting relay");
    current[0]=WebBackend.NativeSelection.OTHER_ROUTE;
    check(!gate.refreshAt(base+ms(101),true)&&!gate.retainRelayAt(base+ms(101)),"confirmed other route ends lease");
    failing[0]=true;
    check(!gate.refreshAt(base+ms(102),true)&&!gate.retainRelayAt(base+ms(102)),"unknown cannot revive prior lease");
    for(WebBackend.NativeSelection mode:new WebBackend.NativeSelection[]{WebBackend.NativeSelection.OFF,
        WebBackend.NativeSelection.FIXED,WebBackend.NativeSelection.COMMUNICATION}){
      final WebBackend.NativeSelection[] selection={WebBackend.NativeSelection.TRACKING};
      WebBackend.ModeGate explicit=new WebBackend.ModeGate(()->selection[0]);
      check(explicit.confirmActivation(null),"confirmed before stop");
      selection[0]=mode;
      long n=System.nanoTime();
      check(!explicit.refreshAt(n,true)&&!explicit.retainRelayAt(n),"explicit stop takes precedence: "+mode);
    }
    CountDownLatch entered=new CountDownLatch(1),release=new CountDownLatch(1);
    OutputStream blocked=new OutputStream(){
      @Override public void write(int value)throws IOException {
        entered.countDown();
        try{if(!release.await(5,TimeUnit.SECONDS))throw new IOException("test latch timeout");}
        catch(InterruptedException stop){Thread.currentThread().interrupt();throw new IOException(stop);}
      }
    };
    WebBackend.RelayNativeSink sink=new WebBackend.RelayNativeSink(blocked);
    try{
      long t=ms(100);
      sink.offer(new byte[]{42},t);
      check(entered.await(1,TimeUnit.SECONDS),"writer entered fake blocking pipe");
      sink.offer(new byte[]{43},t+ms(100));
      check(sink.busyDrops==1&&sink.written==0,"no queued stale report and no success counted");
      sink.check(t+ms(999));
      boolean stalled=false;
      try{sink.check(t+ms(1000));}catch(WebBackend.MelodySinkFailure expected){stalled=true;}
      check(stalled,"supervisor observes blocked output while sink cannot return");
      release.countDown();
      long until=System.nanoTime()+TimeUnit.SECONDS.toNanos(1);
      while(sink.inFlight()&&System.nanoTime()<until)Thread.sleep(1);
      sink.check(t+ms(1100));
      check(sink.written==1,"only actually finished write counted");
    }finally{release.countDown();sink.shutdown();}
    System.out.println("RelayLifecycleTest: "+checks+" checks passed");
  }
}
