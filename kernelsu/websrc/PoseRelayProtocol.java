
package org.freebuds.research;

import java.io.DataInputStream;
import java.io.DataOutputStream;
import java.io.IOException;
import java.util.Arrays;

/** Shared local wire only. Either side MUST authenticate the Linux peer UID
 * before reading/writing any frame, and the provider owns the existing radio.
 * Never put an RF frame, filesystem path, raw command, identity token or
 * caller-chosen package name on this interface. */
public final class PoseRelayProtocol {
  private PoseRelayProtocol() {}
  public static final int MAGIC=0x46424856, VERSION=1;
  public static final int HELLO=1, HELLO_ACK=2, START=3, START_ACK=4,
      RENEW=5, STOP=6, STOP_ACK=7, POSE=8;
  public static final int ACCEPTED=0, ROUTE_UNAVAILABLE=1, BUSY=2, START_FAILED=3;
  public static final long LEASE_NANOS=3_000_000_000L;
  public static final long RENEW_NANOS=1_000_000_000L;
  public static final long MAX_POSE_AGE_NANOS=350_000_000L;
  private static final int ROUTE_BYTES=6, POSE_BYTES=28;

  public static byte[] parseRoute(String address) {
    if(address==null||!address.matches("(?i)[0-9a-f]{2}(:[0-9a-f]{2}){5}"))
      throw new IllegalArgumentException("Invalid enrolled Bluetooth identity");
    byte[] out=new byte[ROUTE_BYTES];
    String[] octets=address.split(":");
    int or=0;
    for(int i=0;i<out.length;i++){out[i]=(byte)Integer.parseInt(octets[i],16);or|=out[i]&255;}
    if(or==0)throw new IllegalArgumentException("Empty enrolled Bluetooth identity");
    return out;
  }

  /** Check pinned Android identity; UID 0 is used looking toward KernelSU only. */
  public static void requirePeer(int actualUid,int expectedUid) throws IOException {
    if(expectedUid<0||actualUid!=expectedUid)throw new IOException("Relay peer identity mismatch");
  }

  public static final class Frame {
    public final int kind, status;
    public final long nonce, sequence, elapsedNanos;
    private final byte[] address;
    private final float[] quaternion;
    private Frame(int kind,int status,long nonce,byte[] address,long sequence,
        long elapsedNanos,float[] quaternion) {
      this.kind=kind;this.status=status;this.nonce=nonce;this.sequence=sequence;
      this.elapsedNanos=elapsedNanos;this.address=address==null?null:address.clone();
      this.quaternion=quaternion==null?null:quaternion.clone();
    }
    public boolean matches(byte[] route) {return address!=null&&Arrays.equals(address,route);}
    public float[] quaternion() {return quaternion==null?null:quaternion.clone();}
  }

  private static boolean routeKind(int kind) {return kind==HELLO||kind==HELLO_ACK;}
  private static boolean ackKind(int kind) {return kind==START_ACK||kind==STOP_ACK;}
  private static int expectedLength(int kind) throws IOException {
    switch(kind) {
      case HELLO:case HELLO_ACK:return ROUTE_BYTES;
      case START_ACK:case STOP_ACK:return 1;
      case START:case RENEW:case STOP:return 0;
      case POSE:return POSE_BYTES;
      default:throw new IOException("Relay frame type unsupported");
    }
  }

  public static Frame routeMessage(int kind,long nonce,byte[] route) {
    if(!routeKind(kind)||nonce==0||route==null||route.length!=ROUTE_BYTES)
      throw new IllegalArgumentException("Bad relay route message");
    return new Frame(kind,-1,nonce,route,-1,-1,null);
  }
  public static Frame command(int kind,long nonce) {
    if((kind!=START&&kind!=RENEW&&kind!=STOP)||nonce==0)
      throw new IllegalArgumentException("Bad relay command");
    return new Frame(kind,-1,nonce,null,-1,-1,null);
  }
  public static Frame response(int kind,long nonce,int status) {
    if(!ackKind(kind)||nonce==0||status<ACCEPTED||status>START_FAILED)
      throw new IllegalArgumentException("Bad relay status");
    return new Frame(kind,status,nonce,null,-1,-1,null);
  }
  private static boolean validQuaternion(float[] q) {
    if(q==null||q.length!=4)return false;
    double norm=0;
    for(float f:q){if(!Float.isFinite(f))return false; norm+=(double)f*f;}
    return norm>=0.49&&norm<=1.69;
  }
  public static Frame pose(long nonce,long seq,long elapsed,float[] quaternion) {
    if(nonce==0||seq<0||seq>0xffffffffL||elapsed<=0||!validQuaternion(quaternion))
      throw new IllegalArgumentException("Bad relay pose");
    return new Frame(POSE,-1,nonce,null,seq,elapsed,quaternion);
  }

  /** Big-endian; declared length MUST equal the known length for its type.
      Stream reader has a bounded socket timeout separate from this codec. */
  public static Frame read(DataInputStream in) throws IOException {
    if(in.readInt()!=MAGIC||in.readUnsignedByte()!=VERSION)throw new IOException("Relay protocol mismatch");
    int kind=in.readUnsignedByte(), length=in.readUnsignedShort();
    if(length!=expectedLength(kind))throw new IOException("Relay size mismatch");
    long nonce=in.readLong();
    if(nonce==0)throw new IOException("Relay nonce missing");
    if(routeKind(kind)) {
      byte[] addr=new byte[ROUTE_BYTES];in.readFully(addr);
      return routeMessage(kind,nonce,addr);
    }
    if(ackKind(kind)) {
      int status=in.readUnsignedByte();
      if(status>START_FAILED)throw new IOException("Relay status unsupported");
      return response(kind,nonce,status);
    }
    if(kind==POSE) {
      long seq=Integer.toUnsignedLong(in.readInt()), elapsed=in.readLong();
      float[] q={in.readFloat(),in.readFloat(),in.readFloat(),in.readFloat()};
      try{return pose(nonce,seq,elapsed,q);}
      catch(IllegalArgumentException e){throw new IOException("Invalid relay pose",e);}
    }
    return command(kind,nonce);
  }

  public static void write(DataOutputStream out,Frame f) throws IOException {
    out.writeInt(MAGIC);
    out.writeByte(VERSION);
    out.writeByte(f.kind);
    out.writeShort(expectedLength(f.kind));
    out.writeLong(f.nonce);
    if(routeKind(f.kind))out.write(f.address);
    if(ackKind(f.kind))out.writeByte(f.status);
    if(f.kind==POSE){
      out.writeInt((int)f.sequence);
      out.writeLong(f.elapsedNanos);
      for(float sample:f.quaternion)out.writeFloat(sample);
    }
    out.flush();
  }

  /** A provider reserves one lease for one authenticated peer and one pairing.
      Caller still owns serial HVS start/stop on its existing RFCOMM Session.
      Expiry, EOF, and actual route loss all require exactly one graceful stop. */
  public static final class ProviderLease {
    private final byte[] route;
    private long nonce, deadline;
    private boolean pendingStart, streaming, cleanupRequired;
    public ProviderLease(byte[] validBoundRoute) {
      if(validBoundRoute==null||validBoundRoute.length!=ROUTE_BYTES)throw new IllegalArgumentException();
      route=validBoundRoute.clone();
    }
    public Frame hello(Frame f) throws IOException {
      if(nonce!=0||f.kind!=HELLO||!f.matches(route))throw new IOException("Relay route mismatch");
      nonce=f.nonce;
      return routeMessage(HELLO_ACK,nonce,route);
    }
    public void requestStart(Frame f,boolean routeStillBound,long now) throws IOException {
      requireKind(f,START);
      if(!routeStillBound||streaming||pendingStart||cleanupRequired||now<0)throw new IOException("Relay start not allowed");
      pendingStart=true;
      // Keep the cleanup obligation even after ambiguous or expired START.
      cleanupRequired=true;
      deadline=now+LEASE_NANOS;
    }
    public Frame completeStart(int status,long now) throws IOException {
      if(!pendingStart)throw new IOException("Relay start not pending");
      pendingStart=false;
      streaming=status==ACCEPTED&&now<deadline;
      return response(START_ACK,nonce,streaming?ACCEPTED:status==ACCEPTED?START_FAILED:status);
    }
    public boolean renew(Frame f,long now) throws IOException {
      requireKind(f,RENEW);
      if(!streaming||now>=deadline)return false;
      deadline=now+LEASE_NANOS;
      return true;
    }
    public boolean needsStop(long now,boolean actualRouteStillBound) {
      return cleanupRequired&&(!actualRouteStillBound||now>=deadline||(!pendingStart&&!streaming));
    }
    public boolean release() {
      boolean had=cleanupRequired;
      cleanupRequired=false;pendingStart=false;streaming=false;deadline=0;
      return had;
    }
    public Frame stop(Frame f,int confirmedStatus) throws IOException {
      requireKind(f,STOP);
      if(cleanupRequired)throw new IOException("Stop the HVS owner before acknowledging");
      return response(STOP_ACK,nonce,confirmedStatus);
    }
    public Frame frame(long seq,long sourceElapsed,float[] realPose,long now) {
      if(!streaming||now>=deadline||!fresh(sourceElapsed,now)||seq<0||seq>0xffffffffL||!validQuaternion(realPose))return null;
      return pose(nonce,seq,sourceElapsed,realPose);
    }
    private void requireKind(Frame f,int expected) throws IOException {
      if(nonce==0||f==null||f.kind!=expected||f.nonce!=nonce)
        throw new IOException("Relay command outside this session");
    }
  }

  /** Same kernel CLOCK_BOOTTIME across processes. Never replace producer time
      with the local read time, and always discard older/duplicate samples. */
  static boolean fresh(long stamp,long now) {
    return stamp>0&&stamp<=now&&now-stamp<=MAX_POSE_AGE_NANOS;
  }
  public static final class Consumer {
    private final long nonce;
    private final byte[] route;
    private long lastSeq=-1,lastTimestamp;
    private boolean helloAccepted,startPending,running,stopPending;
    public Consumer(long nonce,byte[] route) {
      if(nonce==0||route==null||route.length!=ROUTE_BYTES)throw new IllegalArgumentException();
      this.nonce=nonce;this.route=route.clone();
    }
    public Frame hello() {return routeMessage(HELLO,nonce,route);}
    public Frame start(Frame ack) throws IOException {
      if(helloAccepted||ack.kind!=HELLO_ACK||ack.nonce!=nonce||!ack.matches(route))
        throw new IOException("Relay handshake mismatch");
      helloAccepted=true;startPending=true;
      return command(START,nonce);
    }
    public boolean startConfirmed(Frame ack) throws IOException {
      if(!startPending||ack.kind!=START_ACK||ack.nonce!=nonce)
        throw new IOException("Relay start response mismatch");
      startPending=false;
      running=ack.status==ACCEPTED;
      if(!running){lastSeq=-1;lastTimestamp=0;}
      return running;
    }
    public Frame renew() {
      if(!running)throw new IllegalStateException("No active relay");
      return command(RENEW,nonce);
    }
    public Frame stop() {
      if(!helloAccepted||stopPending)throw new IllegalStateException("No accepted relay");
      running=false;startPending=false;stopPending=true;lastSeq=-1;lastTimestamp=0;return command(STOP,nonce);
    }
    public boolean stopConfirmed(Frame ack) throws IOException {
      if(!stopPending||ack.kind!=STOP_ACK||ack.nonce!=nonce)
        throw new IOException("Relay stop response mismatch");
      stopPending=false;
      return ack.status==ACCEPTED;
    }
    public boolean acceptPose(Frame f,long now) {
      if(!running||f.kind!=POSE||f.nonce!=nonce||!fresh(f.elapsedNanos,now))return false;
      if(lastSeq>=0){
        long delta=(f.sequence-lastSeq)&0xffffffffL;
        if(delta==0||delta>=0x80000000L||f.elapsedNanos<lastTimestamp)return false;
      }
      lastSeq=f.sequence;lastTimestamp=f.elapsedNanos;return true;
    }
  }
}

