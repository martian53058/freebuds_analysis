package org.freebuds.research;
import java.io.*;
import java.util.Arrays;

public final class PoseRelayProtocolTest {
  private static final byte[] ROUTE=PoseRelayProtocol.parseRoute("12:34:56:78:9A:BC");
  private static final float[] Q={1f,0f,0f,0f};
  private static final long NONCE=0x12345678ABCDEF01L, T=10_000_000_000L;
  private static int checks;
  interface Try {void run() throws Exception;}
  static void check(boolean pass,String msg) {
    if(!pass)throw new AssertionError(msg);
    checks++;
  }
  static void fails(Try op,String msg) throws Exception {
    try{op.run();}catch(IOException|IllegalArgumentException|IllegalStateException good){checks++;return;}
    throw new AssertionError(msg);
  }
  static byte[] encode(PoseRelayProtocol.Frame f) throws Exception {
    ByteArrayOutputStream b=new ByteArrayOutputStream();
    PoseRelayProtocol.write(new DataOutputStream(b),f);return b.toByteArray();
  }
  static PoseRelayProtocol.Frame decode(byte[] b) throws Exception {
    return PoseRelayProtocol.read(new DataInputStream(new ByteArrayInputStream(b)));
  }
  static PoseRelayProtocol.Frame roundtrip(PoseRelayProtocol.Frame f) throws Exception {
    return decode(encode(f));
  }
  public static void main(String[] args) throws Exception {
    PoseRelayProtocol.requirePeer(0,0);
    fails(()->PoseRelayProtocol.requirePeer(10013,0),"ordinary app is not expected root relay");
    fails(()->PoseRelayProtocol.requirePeer(10013,10014),"unrelated app is not legacy host");
    fails(()->PoseRelayProtocol.parseRoute("00:00:00:00:00:00"),"reject zero route");
    PoseRelayProtocol.Consumer buyer=new PoseRelayProtocol.Consumer(NONCE,ROUTE);
    PoseRelayProtocol.ProviderLease owner=new PoseRelayProtocol.ProviderLease(ROUTE);
    check(owner.frame(1,T,Q,T)==null,"no poses before opt-in");
    byte[] hello=encode(buyer.hello());
    check(hello.length==22&&hello[0]==0x46&&hello[1]==0x42&&hello[2]==0x48&&hello[3]==0x56&&
        hello[4]==1&&hello[5]==1&&hello[6]==0&&hello[7]==6,"exact big-endian hello frame");
    byte[] corrupt=hello.clone();corrupt[7]=7;
    final byte[] badLength=corrupt;
    fails(()->decode(badLength),"reject unbounded frame length");
    corrupt=hello.clone();corrupt[5]=90;
    final byte[] unknown=corrupt;
    fails(()->decode(unknown),"reject unknown frame kind");
    fails(()->decode(Arrays.copyOf(hello,21)),"reject partial hello");
    fails(()->owner.hello(PoseRelayProtocol.routeMessage(1,NONCE,
        PoseRelayProtocol.parseRoute("02:34:56:78:9A:BC"))),"do not cross pairing");
    PoseRelayProtocol.Frame goodAck=owner.hello(roundtrip(buyer.hello()));
    fails(()->buyer.start(PoseRelayProtocol.routeMessage(2,NONCE+1,ROUTE)),"nonce mismatch");
    PoseRelayProtocol.Frame start=buyer.start(roundtrip(goodAck));
    fails(()->owner.requestStart(start,false,T),"route loss cancels before start");
    owner.requestStart(roundtrip(start),true,T);
    check(owner.frame(1,T,Q,T)==null,"no reports until HVS START confirmed");
    check(!owner.renew(PoseRelayProtocol.command(5,NONCE),T+1),"no renew before start confirmed");
    check(buyer.startConfirmed(roundtrip(owner.completeStart(0,T+2))),"confirmed session");
    check(owner.frame(1,T,new float[]{Float.NaN,0,0,0},T+3)==null,"drop invalid float, don't crash provider");
    check(owner.frame(1,T,Q,T+350_000_001L)==null,"provider drops stale poses");
    PoseRelayProtocol.Frame first=owner.frame(0xfffffffeL,T+3,Q,T+4);
    check(encode(first).length==44,"exact pose size");
    check(buyer.acceptPose(roundtrip(first),T+5),"real first relay pose");
    check(!buyer.acceptPose(roundtrip(first),T+6),"duplicates never forward");
    check(buyer.acceptPose(roundtrip(owner.frame(0,T+7,Q,T+8)),T+9),"unsigned sequence wraps");
    check(!buyer.acceptPose(roundtrip(owner.frame(0xffffffffL,T+10,Q,T+11)),T+12),"out-of-order report discarded");
    check(!buyer.acceptPose(PoseRelayProtocol.pose(NONCE+1,1,T+13,Q),T+14),"wrong-session report discarded");
    check(!buyer.acceptPose(PoseRelayProtocol.pose(NONCE,1,T+100_000_000,Q),T+15),"future timestamp discarded");
    check(!buyer.acceptPose(PoseRelayProtocol.pose(NONCE,1,T+1,Q),T+1_000_000_000),"consumer drops delayed samples");
    check(owner.renew(roundtrip(buyer.renew()),T+1_000_000_000L),"valid heartbeat extends active lease");
    check(!owner.needsStop(T+3_999_999_999L,true)&&owner.needsStop(T+4_000_000_000L,true),"bounded lost-peer expiry");
    check(owner.needsStop(T+1_000_000_001L,false),"wrong route requires immediate release");
    PoseRelayProtocol.Frame stop=buyer.stop();
    fails(()->owner.stop(stop,0),"cannot ack before owner stop");
    check(owner.release()&&!owner.release(),"stop is exactly once");
    check(buyer.stopConfirmed(roundtrip(owner.stop(stop,0))),"ack only after release");
    check(!buyer.acceptPose(PoseRelayProtocol.pose(NONCE,1,T+12,Q),T+13),"no poses after stop");

    PoseRelayProtocol.ProviderLease expired=new PoseRelayProtocol.ProviderLease(ROUTE);
    expired.hello(PoseRelayProtocol.routeMessage(1,NONCE,ROUTE));
    expired.requestStart(PoseRelayProtocol.command(3,NONCE),true,T);
    check(expired.completeStart(0,T+3_000_000_000L).status==3,"past-deadline hardware confirmation rejected");
    check(expired.needsStop(T+3_000_000_001L,true)&&expired.release(),"ambiguous START retains radio cleanup obligation");
    System.out.println("PoseRelayProtocolTest: "+checks+" checks passed");
  }
}

