package org.freebuds.research;

import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicReference;

final class RelayMailboxWakeRegression {
  private static void check(boolean ok,String why){if(!ok)throw new AssertionError(why);}
  private static void assertWake(PoseRelayClient.OwnerMailbox box,Runnable action)throws Exception {
    CountDownLatch entered=new CountDownLatch(1), done=new CountDownLatch(1);
    AtomicReference<Throwable> error=new AtomicReference<>();
    Thread waiter=new Thread(()->{
      entered.countDown();
      try{box.await(5000);}catch(Throwable t){error.set(t);}finally{done.countDown();}
    });
    waiter.setDaemon(true);waiter.start();
    check(entered.await(1,TimeUnit.SECONDS),"waiter ran");
    action.run();
    if(!done.await(1,TimeUnit.SECONDS)){waiter.interrupt();throw new AssertionError("lost wake");}
    check(error.get()==null,"unexpected wait exception");
  }
  public static void main(String[] args)throws Exception {
    PoseRelayClient.OwnerMailbox box=new PoseRelayClient.OwnerMailbox();
    PoseRelayProtocol.Frame one=PoseRelayProtocol.pose(1,1,1,new float[]{1,0,0,0});
    PoseRelayProtocol.Frame two=PoseRelayProtocol.pose(1,2,2,new float[]{1,0,0,0});
    box.offer(one);
    assertWake(box,()->{});
    box.offer(two);
    check(box.take()==two&&box.take()==null,"latest-only unchanged");
    for(int i=0;i<100;i++){
      assertWake(box,()->box.offer(one));
      check(box.take()==one,"wakeup does not consume");
    }
    long began=System.nanoTime();
    box.await(40);
    long waited=TimeUnit.NANOSECONDS.toMillis(System.nanoTime()-began);
    check(waited>=35&&waited<1000,"empty mailbox honors budget");
    assertWake(box,box::terminate);
    assertWake(box,()->{});
    box.offer(two);
    check(box.take()==null,"terminal rejects later pose");
    System.out.println("RelayMailboxWakeRegression: pass");
  }
}
