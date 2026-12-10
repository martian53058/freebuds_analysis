package org.freebuds.research;

/**
 * App-local head-tracked stereo-stage prototype.
 * Not a full HRTF renderer or Android system Spatializer. The left/right input
 * channels are treated as virtual speakers at +/-30 degrees with equal-power
 * panning and a simple 0.65 ms interaural delay. Axis and sign are explicit.
 */
public final class HeadTrackedStereoRenderer {
    private static final double HALF_STAGE=Math.PI/6.0;
    private static final double SMOOTH_SECONDS=0.035;
    private static final double ITD_SECONDS=0.00065;
    private final int sampleRate;
    private final int yawAxis;
    private final float yawSign;
    private float[] reference;
    private final DelayLine[][] delays;
    private boolean initialized;
    private double smoothedYaw;

    public HeadTrackedStereoRenderer(int sampleRate,int yawAxis,float yawSign,float[] referenceWxyz){
        if(sampleRate<8000||sampleRate>192000)throw new IllegalArgumentException("sample rate");
        if(yawAxis<0||yawAxis>2)throw new IllegalArgumentException("yaw axis");
        if(yawSign!=1.0f&&yawSign!=-1.0f)throw new IllegalArgumentException("yaw sign");
        this.sampleRate=sampleRate;this.yawAxis=yawAxis;this.yawSign=yawSign;
        int delayCapacity=Math.max(64,(int)Math.ceil(sampleRate*ITD_SECONDS)+3);
        this.delays=new DelayLine[][]{{new DelayLine(delayCapacity),new DelayLine(delayCapacity)},
                                      {new DelayLine(delayCapacity),new DelayLine(delayCapacity)}};
        this.reference=normalize(referenceWxyz);
    }
    public void recenter(float[] referenceWxyz){
        reference=normalize(referenceWxyz);initialized=false;smoothedYaw=0;
        for(DelayLine[] pair:delays)for(DelayLine line:pair)line.clear();
    }
    public double currentYawRadians(){return smoothedYaw;}
    public void process(short[] input,short[] output,int frames,float[] currentWxyz){
        if(input==null||output==null||frames<0||input.length<frames*2||output.length<frames*2)
            throw new IllegalArgumentException("stereo buffer");
        double target=yaw(normalize(currentWxyz));
        if(!initialized){smoothedYaw=target;initialized=true;}
        else{
            double dt=frames/(double)sampleRate;
            double alpha=1.0-Math.exp(-dt/SMOOTH_SECONDS);
            smoothedYaw=wrap(smoothedYaw+wrap(target-smoothedYaw)*alpha);
        }
        double leftAz=-HALF_STAGE-smoothedYaw,rightAz=HALF_STAGE-smoothedYaw;
        float pan0=(float)Math.sin(leftAz),pan1=(float)Math.sin(rightAz);
        float gL0=(float)Math.sqrt((1.0-pan0)*0.5),gR0=(float)Math.sqrt((1.0+pan0)*0.5);
        float gL1=(float)Math.sqrt((1.0-pan1)*0.5),gR1=(float)Math.sqrt((1.0+pan1)*0.5);
        float maxDelay=(float)(sampleRate*ITD_SECONDS);
        for(int i=0;i<frames;i++){
            float inL=input[i*2]/32768.0f,inR=input[i*2+1]/32768.0f;
            float l0=delays[0][0].process(inL,Math.max(0,pan0)*maxDelay);
            float r0=delays[0][1].process(inL,Math.max(0,-pan0)*maxDelay);
            float l1=delays[1][0].process(inR,Math.max(0,pan1)*maxDelay);
            float r1=delays[1][1].process(inR,Math.max(0,-pan1)*maxDelay);
            output[i*2]=toPcm(0.5f*(l0*gL0+l1*gL1));
            output[i*2+1]=toPcm(0.5f*(r0*gR0+r1*gR1));
        }
    }
    private double yaw(float[] q){
        float[] relative=multiply(q,conjugate(reference));
        if(relative[0]<0)for(int i=0;i<4;i++)relative[i]=-relative[i];
        double v=Math.sqrt((double)relative[1]*relative[1]+(double)relative[2]*relative[2]+(double)relative[3]*relative[3]);
        if(v<1e-10)return 0;
        double angle=2.0*Math.atan2(v,Math.max(-1.0,Math.min(1.0,relative[0])));
        return wrap(yawSign*angle*relative[yawAxis+1]/v);
    }
    private static float[] normalize(float[] q){
        if(q==null||q.length!=4)throw new IllegalArgumentException("WXYZ quaternion required");
        double n=0;for(float v:q){if(!Float.isFinite(v))throw new IllegalArgumentException("non-finite quaternion");n+=(double)v*v;}
        n=Math.sqrt(n);if(n<0.90||n>1.10)throw new IllegalArgumentException("quaternion norm");
        return new float[]{(float)(q[0]/n),(float)(q[1]/n),(float)(q[2]/n),(float)(q[3]/n)};
    }
    private static float[] conjugate(float[] q){return new float[]{q[0],-q[1],-q[2],-q[3]};}
    private static float[] multiply(float[] a,float[] b){
        float w=a[0],x=a[1],y=a[2],z=a[3],s=b[0],i=b[1],j=b[2],k=b[3];
        return new float[]{w*s-x*i-y*j-z*k,w*i+x*s+y*k-z*j,w*j-x*k+y*s+z*i,w*k+x*j-y*i+z*s};
    }
    private static double wrap(double a){while(a>Math.PI)a-=2*Math.PI;while(a< -Math.PI)a+=2*Math.PI;return a;}
    private static short toPcm(float v){float x=Math.max(-1.0f,Math.min(1.0f,v));return (short)Math.round(x*32767.0f);}
    private static final class DelayLine{
        private final float[] data;private int write;
        DelayLine(int size){data=new float[size];}
        float process(float sample,float delay){
            data[write]=sample;float d=Math.max(0,Math.min(data.length-2,delay));
            float pos=write-d;while(pos<0)pos+=data.length;
            int a=(int)pos,b=(a+1)%data.length;float f=pos-a;
            float result=data[a]*(1-f)+data[b]*f;write=(write+1)%data.length;return result;
        }
        void clear(){java.util.Arrays.fill(data,0);write=0;}
    }
}
