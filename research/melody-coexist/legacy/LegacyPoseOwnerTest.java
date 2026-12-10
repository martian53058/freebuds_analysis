package com.oai.huaweimelodycompat;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;

public final class LegacyPoseOwnerTest {
    static final String TARGET="00:11:22:33:44:55", OTHER="66:77:88:99:AA:BB";
    static class Fake implements LegacyPoseOwner.Radio {
        Object session=new Object();
        int starts,stops;
        boolean fail;
        public Object heldSession(String route){return TARGET.equals(route)?session:null;}
        public void posture(Object obj,boolean on)throws Exception{
            if(fail)throw new java.io.IOException();
            if(obj!=session)throw new AssertionError("wrong session");
            if(on)starts++;else stops++;
        }
    }
    private static void check(boolean c){if(!c)throw new AssertionError();}
    static byte[] frame(long seq,float length){
        ByteBuffer b=ByteBuffer.allocate(26).order(ByteOrder.LITTLE_ENDIAN);
        b.put((byte)43).put((byte)89).put((byte)1).put((byte)4).putInt((int)seq)
         .put((byte)2).put((byte)16).putFloat(length).putFloat(0).putFloat(0).putFloat(0);
        return b.array();
    }
    public static void main(String[] a)throws Exception {
        Fake r=new Fake();
        LegacyPoseOwner o=new LegacyPoseOwner(r);
        long t=1_000_000_000L;
        check(!o.start(OTHER)&&r.starts==0);
        r.fail=true;try{o.start(TARGET);throw new AssertionError();}catch(java.io.IOException wanted){}
        check(o.lease()==null);
        r.fail=false; check(o.start(TARGET)&&o.start(TARGET)&&r.starts==1);
        o.onFrame(new Object(),TARGET,frame(1,1),t);check(o.takeFresh(t)==null);
        o.onFrame(r.session,OTHER,frame(1,1),t);check(o.takeFresh(t)==null);
        o.onFrame(r.session,TARGET,frame(1,Float.NaN),t);check(o.takeFresh(t)==null);
        o.onFrame(r.session,TARGET,frame(1,1),t);check(o.takeFresh(t).sequence==1);
        o.onFrame(r.session,TARGET,frame(1,1),t);check(o.takeFresh(t)==null);
        o.onFrame(r.session,TARGET,frame(2,1),t);check(o.takeFresh(t+LegacyPoseOwner.MAX_AGE_NS+1)==null);
        for(int i=3;i<100;i++)o.onFrame(r.session,TARGET,frame(i,1),t);
        check(o.takeFresh(t).sequence>=88);
        o.stop(); check(r.stops==1&&o.lease()==null&&o.takeFresh(t)==null);
        o.stop();check(r.stops==1);
        check(o.start(TARGET));Object old=r.session;r.session=new Object();
        o.onFrame(r.session,TARGET,frame(1,1),t);check(o.takeFresh(t)==null);
        o.stop();check(r.stops==1&&old!=r.session);
        System.out.println("LegacyPoseOwnerTest: bound session, no duplicate start, genuine payload, queue bound, stale rejection, no stop of a new session.");
    }
}
