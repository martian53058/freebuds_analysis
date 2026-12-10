package org.freebuds.research;

import org.junit.Test;
import static org.junit.Assert.*;

public class HeadTrackedStereoRendererTest {
    private static float[] z(double degrees){double h=Math.toRadians(degrees)*0.5;return new float[]{(float)Math.cos(h),0,0,(float)Math.sin(h)};}
    private static double[] energy(short[] pcm,int fromFrame,int toFrame){
        double l=0,r=0;for(int i=fromFrame;i<toFrame;i++){l+=Math.abs((int)pcm[i*2]);r+=Math.abs((int)pcm[i*2+1]);}return new double[]{l,r};
    }
    @Test public void centeredPoseKeepsSymmetricStage(){
        short[] in=new short[2048],out=new short[2048];for(int i=0;i<in.length;i++)in[i]=10000;
        HeadTrackedStereoRenderer renderer=new HeadTrackedStereoRenderer(48000,2,1,z(0));
        renderer.process(in,out,1024,z(0));double[] e=energy(out,256,1024);
        assertEquals(e[0],e[1],e[0]*0.015);
    }
    @Test public void positiveYawMovesStageToLeft(){
        short[] in=new short[2048],out=new short[2048];for(int i=0;i<in.length;i++)in[i]=10000;
        HeadTrackedStereoRenderer renderer=new HeadTrackedStereoRenderer(48000,2,1,z(0));
        renderer.process(in,out,1024,z(90));double[] e=energy(out,256,1024);
        assertTrue("positive yaw should move the anchored stage left",e[0]>e[1]*1.5);
    }
    @Test public void reverseSignMovesStageToRight(){
        short[] in=new short[2048],out=new short[2048];for(int i=0;i<in.length;i++)in[i]=10000;
        HeadTrackedStereoRenderer renderer=new HeadTrackedStereoRenderer(48000,2,-1,z(0));
        renderer.process(in,out,1024,z(90));double[] e=energy(out,256,1024);
        assertTrue("reversed yaw should move the stage right",e[1]>e[0]*1.5);
    }
    @Test public void invalidQuaternionAndBuffersFailClosed(){
        HeadTrackedStereoRenderer renderer=new HeadTrackedStereoRenderer(48000,2,1,z(0));
        try{renderer.process(new short[8],new short[8],4,new float[]{0,0,0,0});fail("invalid norm accepted");}catch(IllegalArgumentException expected){}
        try{renderer.process(new short[2],new short[2],4,z(0));fail("short buffer accepted");}catch(IllegalArgumentException expected){}
    }
    @Test public void recenterResetsRelativeYaw(){
        HeadTrackedStereoRenderer renderer=new HeadTrackedStereoRenderer(48000,2,1,z(0));
        renderer.recenter(z(45));short[] pcm=new short[128];for(int i=0;i<pcm.length;i++)pcm[i]=5000;
        renderer.process(pcm,new short[128],64,z(45));assertEquals(0,renderer.currentYawRadians(),1e-6);
    }
}
