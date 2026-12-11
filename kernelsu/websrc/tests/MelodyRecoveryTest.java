
package org.freebuds.research;

public final class MelodyRecoveryTest {
  static long ms(long value){return value*1_000_000L;}
  static int checks;
  static void check(boolean pass,String description){if(!pass)throw new AssertionError(description);checks++;}
  public static void main(String[] args){
    WebBackend.MelodyRecovery r=new WebBackend.MelodyRecovery();
    long[] waits={120,450,1100,2500,5000,8000,8000};
    for(long wait:waits)check(r.afterLoss(false)==wait,"bounded escalating delay "+wait);
    check(r.afterLoss(true)==120,"truly healthy session restores fast first recovery");
    check(r.afterLoss(false)==450,"subsequent failure escalates immediately");
    r.reset();
    check(r.afterLoss(false)==120,"new explicitly selected session resets only its own budget");

    long base=ms(30000);
    WebBackend.MelodyRecovery.Attempt noFrame=new WebBackend.MelodyRecovery.Attempt(base);
    check(noFrame.timeout(base+ms(1599))==null,"allow initial transport settling");
    check("startup_no_pose".equals(noFrame.timeout(base+ms(1600))),"separate expired initial delivery");
    check(noFrame.ageMillis(base+ms(1600))==1600&&!noFrame.isHealthy(),"empty start cannot be healthy");

    WebBackend.MelodyRecovery.Attempt stalls=new WebBackend.MelodyRecovery.Attempt(base);
    stalls.fresh(base+ms(375));
    check(stalls.timeout(base+ms(1524))==null,"active stream tolerates ordinary frame jitter");
    check("stream_stalled".equals(stalls.timeout(base+ms(1525))),"active stream uses short stale gap");
    check(stalls.ageMillis(base+ms(1525))==1150&&!stalls.isHealthy(),"one real sample is not a healthy stream");

    WebBackend.MelodyRecovery.Attempt burst=new WebBackend.MelodyRecovery.Attempt(base);
    for(int i=0;i<110;i++)burst.fresh(base+ms(i*5));
    check(!burst.isHealthy(),"even many frames in a short burst cannot clear backoff");
    WebBackend.MelodyRecovery.Attempt uneven=new WebBackend.MelodyRecovery.Attempt(base);
    for(int i=0;i<10;i++){
      for(int j=0;j<12;j++)uneven.fresh(base+ms(i*850+j*33));
    }
    check(!uneven.isHealthy(),"discontinuous bursts do not clear backoff");
    WebBackend.MelodyRecovery.Attempt steady=new WebBackend.MelodyRecovery.Attempt(base);
    for(int i=0;i<90;i++)steady.fresh(base+ms(i*33));
    check(!steady.isHealthy(),"3 s of continuity required");
    for(int i=90;i<100;i++)steady.fresh(base+ms(i*33));
    check(steady.isHealthy(),"genuine stable run clears failure streak");
    check("stream_stalled".equals(steady.timeout(base+ms(99*33+1150))),"stable run still detects later loss");
    check(r.afterLoss(steady.isHealthy())==120,"fast retry after a new stable period");
    System.out.println("MelodyRecoveryTest: "+checks+" checks passed");
  }
}

