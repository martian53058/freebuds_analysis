package org.freebuds.research;

import android.content.Context;
import android.media.AudioAttributes;
import android.media.AudioFormat;
import android.media.AudioTrack;
import android.net.Uri;
import android.os.Build;
import android.os.SystemClock;
import java.io.IOException;
import java.io.InputStream;

/** App-local PCM WAV player driven by fresh, live HVS pose samples. */
public final class HeadTrackedWavPlayer {
    public interface Listener{void onFinished(String message);}
    private final Context context;private final Uri uri;private final int yawAxis;private final float yawSign;private final Listener listener;
    private volatile boolean running;private volatile AudioTrack track;private Thread worker;
    public HeadTrackedWavPlayer(Context context,Uri uri,int yawAxis,float yawSign,Listener listener){
        this.context=context.getApplicationContext();this.uri=uri;this.yawAxis=yawAxis;this.yawSign=yawSign;this.listener=listener;
    }
    public synchronized void start(){
        if(worker!=null)throw new IllegalStateException("player already started");
        running=true;worker=new Thread(this::run,"freebuds-headtracked-wav");worker.start();
    }
    public void stop(){
        running=false;AudioTrack t=track;
        if(t!=null)try{t.pause();t.flush();}catch(IllegalStateException ignored){}
    }
    private void run(){
        AudioTrack local=null;String result="播放已停止";
        try(InputStream source=context.getContentResolver().openInputStream(uri);
            WavPcm16Reader wav=WavPcm16Reader.open(source)){
            HeadPoseBus.Snapshot first=HeadPoseBus.latest();
            if(!fresh(first))throw new IOException("HVS 姿态数据已过期；请返回并重新启动追踪");
            HeadTrackedStereoRenderer renderer=new HeadTrackedStereoRenderer(wav.sampleRate,yawAxis,yawSign,first.wxyz);
            int min=AudioTrack.getMinBufferSize(wav.sampleRate,AudioFormat.CHANNEL_OUT_STEREO,AudioFormat.ENCODING_PCM_16BIT);
            if(min<=0)throw new IOException("当前设备不支持该 PCM 输出格式");
            AudioAttributes.Builder attrs=new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC);
            if(Build.VERSION.SDK_INT>=32)attrs.setSpatializationBehavior(AudioAttributes.SPATIALIZATION_BEHAVIOR_NEVER);
            AudioFormat format=new AudioFormat.Builder().setSampleRate(wav.sampleRate).setEncoding(AudioFormat.ENCODING_PCM_16BIT).setChannelMask(AudioFormat.CHANNEL_OUT_STEREO).build();
            local=new AudioTrack.Builder().setAudioAttributes(attrs.build()).setAudioFormat(format)
                .setBufferSizeInBytes(Math.max(min*2,8192)).setTransferMode(AudioTrack.MODE_STREAM).build();
            track=local;local.play();
            short[] input=new short[512*2],output=new short[512*2];
            while(running){
                int frames=wav.readFrames(input,512);if(frames<=0){result="WAV 播放结束";break;}
                HeadPoseBus.Snapshot pose=HeadPoseBus.latest();
                if(!fresh(pose))throw new IOException("HVS 姿态流中断或超过 500 ms 未更新，已停止音频");
                renderer.process(input,output,frames,pose.wxyz);
                int offset=0,total=frames*2;
                while(running&&offset<total){
                    int n=local.write(output,offset,total-offset,AudioTrack.WRITE_BLOCKING);
                    if(n<0)throw new IOException("AudioTrack 写入失败："+n);
                    if(n==0)break;
                    offset+=n;
                }
            }
        }catch(Exception e){result="音频停止："+(e.getMessage()==null?e.getClass().getSimpleName():e.getMessage());}
        finally{
            running=false;
            if(local!=null){try{local.pause();local.flush();local.stop();}catch(IllegalStateException ignored){}local.release();}
            track=null;
            if(listener!=null)listener.onFinished(result);
        }
    }
    private static boolean fresh(HeadPoseBus.Snapshot s){
        return s!=null&&SystemClock.elapsedRealtimeNanos()-s.timestampNanos<=500_000_000L;
    }
}
