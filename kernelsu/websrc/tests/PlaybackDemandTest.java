package org.freebuds.research;

import java.util.concurrent.TimeUnit;

public final class PlaybackDemandTest {
  static void expect(boolean good,String note){if(!good)throw new AssertionError(note);}
  static long ms(long n){return TimeUnit.MILLISECONDS.toNanos(n);}
  public static void main(String[] args)throws Exception{
    final int[] probes={0};
    final PlaybackDemand.State[] current={PlaybackDemand.State.NO};
    try(PlaybackDemand demand=new PlaybackDemand(()->{probes[0]++;return current[0];})){
      expect(demand.refreshAt(ms(1),false)==PlaybackDemand.State.NO&&probes[0]==1,"initial stopped");
      current[0]=PlaybackDemand.State.YES;
      expect(demand.refreshAt(ms(10),false)==PlaybackDemand.State.NO&&probes[0]==1,"bounded cached snapshot");
      long epoch=demand.generation();
      demand.changed();
      demand.awaitAfter(epoch,50);
      expect(demand.refreshAt(ms(11),false)==PlaybackDemand.State.YES&&probes[0]==2,"callback wakes and refreshes");
      current[0]=PlaybackDemand.State.NO;
      expect(demand.refreshAt(ms(3011),false)==PlaybackDemand.State.NO&&probes[0]==3,"lost callback fallback reconciles");
      current[0]=PlaybackDemand.State.UNKNOWN;
      demand.changed();
      expect(demand.refreshAt(ms(3012),false)==PlaybackDemand.State.UNKNOWN,"unknown is not no or yes");
    }
    PlaybackDemand.Gate gate=new PlaybackDemand.Gate();
    expect(gate.keep(PlaybackDemand.State.YES,ms(1)),"confirmed stream");
    expect(gate.keep(PlaybackDemand.State.NO,ms(5)),"brief metadata transition retains lease only");
    expect(gate.keep(PlaybackDemand.State.YES,ms(499)),"short pause returns");
    expect(gate.keep(PlaybackDemand.State.UNKNOWN,ms(600))&&!gate.keep(PlaybackDemand.State.NO,ms(1100)),"unknown/negative are bounded");
    expect(gate.keep(PlaybackDemand.State.YES,ms(1200)),"reset on actual spatial track");
    System.out.println("PlaybackDemandTest: 10 checks passed");
  }
}