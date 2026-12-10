
package org.freebuds.research;

import java.io.ByteArrayOutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;

public final class AccessoryTransportTest {
  static final String ROUTE="AA:BB:CC:DD:EE:FF";
  static int checks;
  static void check(boolean ok,String message) {
    if(!ok)throw new AssertionError(message);
    checks++;
  }
  static Protocol.AccessoryState ev(int... vals) {
    byte[] body=new byte[vals.length];
    for(int i=0;i<vals.length;i++)body[i]=(byte)vals[i];
    Protocol.AccessoryState state=Protocol.accessoryReply(body);
    if(state==null)throw new AssertionError("bad fixture "+Arrays.toString(vals));
    return state;
  }
  static void tick(AccessoryTransport.Wire w,ByteArrayOutputStream tx,long now) throws Exception {
    w.tick(tx,now,true,()->true);
  }
  static byte[] take(ByteArrayOutputStream tx) {
    byte[] b=tx.toByteArray();tx.reset();return b;
  }
  static AccessoryTransport.Request req(String key,String op) {
    return AccessoryTransport.Request.parse(key+" 24000 "+ROUTE+" "+op,ROUTE,1000);
  }
  public static void main(String[] args) throws Exception {
    Path temp=Files.createTempDirectory("fb-test-");
    try {
      AccessoryTransport.Mailbox m=new AccessoryTransport.Mailbox(temp.toFile(),ROUTE);
      m.announce();
      check(m.get("accessory.owner",32).equals("ready\n"),"atomic owner marker");
      m.withdraw();
      check(!Files.exists(temp.resolve("accessory.owner")),"clean owner marker shutdown");
      try(AccessoryTransport.RadioLease primary=new AccessoryTransport.RadioLease(temp.toFile());
          AccessoryTransport.RadioLease secondary=new AccessoryTransport.RadioLease(temp.toFile())) {
        check(primary.acquired()&&!secondary.acquired(),"contending process cannot acquire radio");
      }
      try(AccessoryTransport.RadioLease next=new AccessoryTransport.RadioLease(temp.toFile())) {
        check(next.acquired(),"successor can acquire released radio");
      }
      check(req("batteryy","refresh -")!=null,"allowlist simple request");
      check(req("hairpins","raw aabb")==null,"no raw operation");
      check(req("oldroute","level 4")==null,"range check");
      check(AccessoryTransport.Request.parse("staleflag 1000 "+ROUTE+" refresh -",ROUTE,1000)==null,
          "expired request cannot wake the radio");
      check(AccessoryTransport.Request.parse("badroute 15000 AB:BB:CC:DD:EE:FF refresh -",ROUTE,1000)==null,
          "foreign route rejected");
      check(AccessoryTransport.Request.parse("longwait 45000 "+ROUTE+" refresh -",ROUTE,1000)==null,
          "overlong request lifetime rejected");
      check(req("portable","wear on").requested==1,"switch operation normalized");

      ByteArrayOutputStream tx=new ByteArrayOutputStream();
      AccessoryTransport.Wire live=new AccessoryTransport.Wire(m,null);
      tick(live,tx,1000);
      check(tx.size()==0,"standby/live owner never submits autonomous accessory traffic");
      m.put("accessory.request","batteryy 24000 "+ROUTE+" refresh -\n");
      tick(live,tx,1100);
      check(Arrays.equals(take(tx),Protocol.accessoryQuery(true))&&!m.pending(1100),"atomic claim and exactly one battery query");
      live.accept(ev(1,39,2,3,42,43,44));
      tick(live,tx,1200);
      check(tx.size()==0&&live.inFlight(),"battery notification updates cache but cannot complete request");
      live.accept(ev(1,8,2,3,90,88,76,3,3,1,0,1));
      tick(live,tx,1300);
      check(Arrays.equals(take(tx),Protocol.accessoryQuery(false)),"battery GET/reply then ANC GET, not simultaneous writes");
      live.accept(ev(0x2b,0x2a,1,2,2,1));tick(live,tx,1400);
      check(Arrays.equals(take(tx),Protocol.accessoryControlQuery("wear")),"optional fresh follow-up begins");
      live.accept(ev(0x2b,0x11,1,1,1));tick(live,tx,1500);
      check(Arrays.equals(take(tx),Protocol.accessoryControlQuery("dual")),"wear readback chains to dual");
      live.accept(ev(0x2b,0x2f,1,1,0));tick(live,tx,1600);
      check(Arrays.equals(take(tx),Protocol.accessoryControlQuery("game")),"dual then game");
      live.accept(ev(0x2b,0x6c,2,1,1));tick(live,tx,1700);
      check(Arrays.equals(take(tx),Protocol.accessoryControlQuery("quality")),"game then quality");
      live.accept(ev(0x2b,0xa3,2,1,0));tick(live,tx,1800);
      check(Arrays.equals(take(tx),Protocol.accessoryControlQuery("eq")),"quality then EQ");
      live.accept(ev(0x2b,0x4a,2,1,2,3,3,1,2,3));tick(live,tx,1900);
      check(!live.inFlight()&&m.get("accessory.result",200).contains("accessory_result=verified"),"complete readback confirmed");
      String state=m.get("accessory.state",1024);
      check(state.contains("battery_left=90")&&state.contains("charging_case=1")&&
          state.contains("eq_supported=1,2,3")&&state.contains("dual_connect=0"),"typed same-route cache agrees");
      AccessoryTransport.Mailbox another=new AccessoryTransport.Mailbox(temp.toFile(),"AA:BB:CC:DD:EE:00");
      check(another.cache.mode==-1&&another.cache.battery[0]==-1,"other route cannot reuse saved state");

      AccessoryTransport.Wire eq=new AccessoryTransport.Wire(m,req("noeqnine","eq 9"));
      tick(eq,tx,2100);
      check(Arrays.equals(take(tx),Protocol.accessoryControlQuery("eq")),"EQ preflight first");
      eq.accept(ev(0x2b,0x4a,2,1,2,3,3,1,2,3));tick(eq,tx,2200);
      check(tx.size()==0&&m.get("accessory.result",200).contains("eq_preset_unavailable"),"stale or unsupported EQ IDs never transmit a SET");

      AccessoryTransport.Wire mode=new AccessoryTransport.Wire(m,req("modeonce","anc transparency"));
      tick(mode,tx,3100);
      check(Arrays.equals(take(tx),Protocol.accessoryQuery(false)),"mode preflight first");
      mode.accept(ev(0x2b,0x2a,1,2,2,1));tick(mode,tx,3200);
      check(Arrays.equals(take(tx),Protocol.ancSetMode(2)),"one mode SET");
      tick(mode,tx,3220);
      check(tx.size()==0,"readback waits for headset briefly");
      tick(mode,tx,3350);
      check(Arrays.equals(take(tx),Protocol.accessoryQuery(false)),"one mode readback");
      mode.accept(ev(0x2b,0x2a,1,2,2,1));tick(mode,tx,3400);
      check(tx.size()==0&&mode.inFlight(),"mismatched result neither verifies nor writes again");
      tick(mode,tx,5550);
      check(tx.size()==0&&m.get("accessory.result",200).contains("readback_unconfirmed"),
          "ambiguous write never retransmitted");

      AccessoryTransport.Wire luck=new AccessoryTransport.Wire(m,req("routecut","game off"));
      tick(luck,tx,6100);
      take(tx);
      luck.accept(ev(0x2b,0x6c,2,1,1));
      luck.tick(tx,6200,false,()->false);
      check(tx.size()==0&&m.get("accessory.result",200).contains("route_changed"),"route drop after GET blocks SET");
      System.out.println("AccessoryTransportTest: "+checks+" checks passed");
    } finally {
      try(java.util.stream.Stream<Path> list=Files.list(temp)) {
        for(Path p:(Iterable<Path>)list::iterator)Files.deleteIfExists(p);
      }
      Files.delete(temp);
    }
  }
}

