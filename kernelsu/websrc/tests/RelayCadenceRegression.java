package org.freebuds.research;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;

final class RelayCadenceRegression {
  static void require(boolean yes,String msg) {if(!yes)throw new AssertionError(msg);}
  static long ms(long ms) {return ms*1_000_000L;}
  static float[] yaw(int degrees) {
    double rad=Math.toRadians(degrees)/2;
    return new float[]{(float)Math.cos(rad),0,(float)Math.sin(rad),0};
  }
  public static void main(String[] args) throws Exception {
    byte[] route=PoseRelayProtocol.parseRoute("02:00:00:00:00:01");
    PoseRelayProtocol.Consumer c=new PoseRelayProtocol.Consumer(17,route);
    c.start(PoseRelayProtocol.routeMessage(PoseRelayProtocol.HELLO_ACK,17,route));
    c.startConfirmed(PoseRelayProtocol.response(PoseRelayProtocol.START_ACK,17,PoseRelayProtocol.ACCEPTED));
    NativePoseReport report=new NativePoseReport(new int[]{1,2,3},false,true);
    for(int i=1;i<=12;i++)report.update(yaw(0),i,ms(i*33));
    require(report.hasNeutral(),"consecutive still neutral");
    NativePoseReport coalescedStart=new NativePoseReport(new int[]{1,2,3},false,true);
    for(int i=2;i<=12;i+=2)coalescedStart.update(yaw(0),i,ms(i*33));
    require(!coalescedStart.hasNeutral(),"still needs seven observed samples");
    coalescedStart.update(yaw(0),14,ms(14*33));
    require(coalescedStart.hasNeutral(),"stable neutral does not starve at half cadence");
    int delivered=0;
    // Producer supplies authentic observations; oldest in every pair is overwritten.
    for(int i=14;i<=24;i+=2) {
      long t=ms(i*33);
      PoseRelayProtocol.Frame prior=PoseRelayProtocol.pose(17,i-1,t-ms(33),yaw(i-13));
      PoseRelayProtocol.Frame latest=PoseRelayProtocol.pose(17,i,t,yaw(i-12));
      require(c.acceptPose(prior,t)&&c.acceptPose(latest,t),"producer order");
      byte[] b=report.update(latest.quaternion(),latest.sequence,latest.elapsedNanos);
      require(b!=null,"coalesced fresh pair still yields output");
      int velocity=ByteBuffer.wrap(b).order(ByteOrder.LITTLE_ENDIAN).getShort(9);
      int want=(int)Math.round(-Math.toRadians(2)/.066*32767/32);
      require(Math.abs(velocity-want)<=1,"rate uses measured 66ms");
      delivered++;
    }
    require(delivered==6,"each coalesced interval delivered");
    require(report.update(yaw(45),28,ms(24*33+76))==null,"larger sequence gap not bridged");
    require(report.update(yaw(49),30,ms(24*33+76+95))==null,"long time gap not bridged");
    require(!c.acceptPose(PoseRelayProtocol.pose(17,25,ms(25*33),yaw(6)),ms(25*33+351)),
        "stale relay pose not accepted");
    require(PoseRelayClient.ownerCurrent(ms(4000),ms(5500)),"renew can run despite delayed owner");
    require(!PoseRelayClient.ownerCurrent(ms(4000),ms(6000)),"dead owner cannot renew indefinitely");
    require(!PoseRelayClient.ownerCurrent(ms(4000),ms(3999)),"reject reverse clock");
    System.out.println("RelayCadenceRegression: pass");
  }
}
