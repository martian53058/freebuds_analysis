package org.freebuds.research;

import java.util.Arrays;

public final class AccessoryProtocolTest {
  private static int checks;
  private static void check(boolean c,String label){ if(!c)throw new AssertionError(label); checks++; }
  private static byte[] b(int... vals){ byte[] out=new byte[vals.length];for(int i=0;i<vals.length;i++)out[i]=(byte)vals[i];return out;}
  private static byte[] cat(byte[] a,byte[] b){byte[] v=Arrays.copyOf(a,a.length+b.length);System.arraycopy(b,0,v,a.length,b.length);return v;}
  private static void rejected(Runnable test){try{test.run();throw new AssertionError("unsafe input accepted");}catch(IllegalArgumentException wanted){checks++;}}
  public static void main(String[] args){
    check(Protocol.hex(Protocol.accessoryQuery(false)).equals("5A0005002B2A0100427E"),"known ANC GET frame");
    check(Protocol.hex(Protocol.ancSetMode(0)).equals("5A0007002B0401020000D22D"),"known hardware OFF");
    check(Protocol.hex(Protocol.ancSetMode(1)).equals("5A0007002B04010201FFFFEC"),"known hardware ANC");
    check(Protocol.hex(Protocol.ancSetMode(2)).equals("5A0007002B04010202FFAABF"),"known hardware transparency");
    check(Arrays.equals(Protocol.ancSetLevel(3),Protocol.direct(b(43,4,1,2,1,3))),"ANC smart level frame");
    rejected(()->Protocol.ancSetMode(3));
    rejected(()->Protocol.ancSetLevel(-1));
    rejected(()->Protocol.ancSetLevel(4));
    check(Protocol.accessoryReply(b(43,42,1,2,3,1)).ancLevel==3,"mode+level read-back");
    check(Protocol.accessoryReply(b(43,42,1,2,255,0)).ancLevel==-1,"unknown level stays unknown");
    check(Protocol.accessoryReply(b(43,42,1,2,0,3))==null,"out-of-range main mode");
    check(Protocol.accessoryReply(b(43,42,1,2,0,0,1,2,3,1))==null,"ambiguous duplicate main mode");
    check(Protocol.accessoryReply(b(43,42,1,2,0,0,1))==null,"truncated TLV tail");
    Protocol.AccessoryState battery=Protocol.accessoryReply(b(1,8,2,3,88,95,255,3,3,1,0,255));
    check(Arrays.equals(battery.battery,new int[]{88,95,-1}),"right/left/case data with unknown");
    check(Arrays.equals(battery.charging,new int[]{1,0,-1}),"charging flags");
    check(Protocol.accessoryReply(b(1,8,2,3,88,95))==null,"truncated battery");
    check(Protocol.accessoryReply(b(1,39,3,3,0,1,1)).command==39,"battery push is distinguishable");
    Protocol.Parser parser=new Protocol.Parser();
    byte[] good=Protocol.direct(b(43,42,1,2,0,1)); byte[] bad=good.clone();bad[bad.length-1]^=2;
    parser.feed(bad,bad.length);
    check(parser.accessoryEvents.isEmpty()&&parser.badCrc==1,"bad CRC not reported");
    parser.feed(good,4);
    check(parser.accessoryEvents.isEmpty(),"partial response not reported");
    byte[] pose=Protocol.direct(Protocol.poseFixture(1,new float[]{0,0,0,1}));
    byte[] mixed=cat(Arrays.copyOfRange(good,4,good.length),pose);
    parser.feed(mixed,mixed.length);
    check(parser.accessoryEvents.size()==1&&parser.accessoryEvents.get(0).ancMode==1,"fragmented solicited response unified");
    check(parser.hvsEvents.size()==1&&parser.hvsEvents.get(0).pose.seq()==1,"interleaved headset pose preserved");
    String[] names={"wear","dual","game","quality","eq"};
    int[] set={0x10,0x2e,0x6c,0xa2,0x49}, get={0x11,0x2f,0x6c,0xa3,0x4a}, tag={1,1,2,2,2};
    for(int i=0;i<5;i++){
      check(Arrays.equals(Protocol.accessoryControlSet(names[i],1),Protocol.direct(b(43,set[i],1,1,1))),"known "+names[i]+" SET");
      check(Arrays.equals(Protocol.accessoryControlQuery(names[i]),Protocol.direct(b(43,get[i],i==2||i==4?2:1,i==3?1:0))),"known "+names[i]+" GET");
      check(Protocol.accessoryReply(b(43,get[i],tag[i],1,1)).controlValue==1,"confirmed "+names[i]);
    }
    check(Arrays.equals(Protocol.accessoryReply(b(43,74,2,1,1,3,6,1,2,3,2,255,9)).supportedPresets,new int[]{1,2,3,9}),"EQ list deduplicated");
    check(Protocol.accessoryReply(b(43,74,2,1,1)).supportedPresets==null,"unknown EQ inventory not invented");
    check(Protocol.accessoryReply(b(43,108,1,1,1))==null,"same-command SET echo not mistaken for game GET");
    check(Protocol.accessoryReply(b(43,163,2,1,9))==null,"invalid binary switch value");
    rejected(()->Protocol.accessoryControlSet("quality",2));
    rejected(()->Protocol.accessoryControlSet("eq",255));
    rejected(()->Protocol.accessoryControlSet("unknown",1));
    Protocol.Parser standby=new Protocol.Parser(false);
    byte[] merged=cat(pose,good);standby.feed(merged,merged.length);
    check(standby.poses==0&&standby.hvsEvents.isEmpty()&&standby.accessoryEvents.size()==1,"no pose decoding in accessory-only mode");
    System.out.println(checks+" accessory protocol checks passed");
  }
}
