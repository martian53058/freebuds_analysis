package org.freebuds.research;
import android.content.Context;
import android.hardware.Sensor;
import android.hardware.SensorManager;
import android.media.AudioManager;
import android.media.AudioTrack;
import android.media.AudioDeviceInfo;
import android.media.AudioAttributes;
import android.media.AudioFormat;
import android.media.Spatializer;
import android.os.Looper;
import java.lang.reflect.Constructor;
import java.util.UUID;

public final class RouteDiagnostic {
  public static void main(String[] args) {
    if((args.length!=1&&!(args.length==2&&(args[1].equals("silent")||args[1].equals("enable")) ) )||!NativePoseReport.validAddress(args[0])){System.out.println("invalid_expected_route");System.exit(2);}
    try{
      Looper.prepareMainLooper();
      Class<?> cls=Class.forName("android.app.ActivityThread");
      Constructor<?> ctor=cls.getDeclaredConstructor();ctor.setAccessible(true);
      Context context=(Context)cls.getMethod("getSystemContext").invoke(ctor.newInstance());
      AudioManager audio=context.getSystemService(AudioManager.class);
      Spatializer s=audio.getSpatializer();
      boolean can=s.canBeSpatialized(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).build(),
          new AudioFormat.Builder().setEncoding(AudioFormat.ENCODING_PCM_16BIT).setSampleRate(48000)
          .setChannelMask(AudioFormat.CHANNEL_OUT_5POINT1).build());
      System.out.println("audio_spatial_enabled="+s.isEnabled()+" available="+s.isAvailable()+" tracker_available="+s.isHeadTrackerAvailable()+" can_spatialize_5_1="+can);
      if(args.length==2&&args[1].equals("silent")){
        playSilent(args[0]); return;
      }
      try {
        Class<?> ac=Class.forName("android.media.AudioDeviceAttributes");
        Object target=ac.getConstructor(int.class,int.class,String.class).newInstance(2,AudioDeviceInfo.TYPE_BLUETOOTH_A2DP,args[0]);
        Object has=Spatializer.class.getMethod("hasHeadTracker",ac).invoke(s,target);
        Object enabled=Spatializer.class.getMethod("isHeadTrackerEnabled",ac).invoke(s,target);
        System.out.println("route_has_tracker="+has+" route_tracker_enabled="+enabled);
        if(args.length==2&&args[1].equals("enable")){
          if(!Boolean.TRUE.equals(has)) {
            System.out.println("unchanged_route_has_no_recognized_tracker");
            System.exit(4);
          }
          if(!Boolean.TRUE.equals(enabled)){
            Spatializer.class.getMethod("setHeadTrackerEnabled",boolean.class,ac).invoke(s,true,target);
          }
          Object post=Spatializer.class.getMethod("isHeadTrackerEnabled",ac).invoke(s,target);
          System.out.println("route_tracker_enabled_after="+post);
          if(!Boolean.TRUE.equals(post))System.exit(5);
          return;
        }
      }catch(ReflectiveOperationException denied) {
        Throwable cause=denied.getCause();System.out.println("route_query_unavailable="+(cause==null?denied:cause).getClass().getSimpleName());
      }
      SensorManager manager=context.getSystemService(SensorManager.class);
      UUID expected=new UUID(0,0x4254000000000000L|Long.parseLong(args[0].replace(":",""),16));
      int count=0;
      for(Sensor sensor : manager.getDynamicSensorList(37)){
        UUID u=(UUID)Sensor.class.getMethod("getUuid").invoke(sensor);
        String name=sensor.getName();
        System.out.println("type37_owned_bridge="+name.equals("FreeBuds HVS Bridge")+
            " route_uuid_matches="+expected.equals(u)+" standalone_uuid="+new UUID(0,0).equals(u));
        count++;
      }
      System.out.println("dynamic_type37_count="+count);
    }catch(Throwable t){
      Throwable c=t.getCause(); System.out.println("diagnostic_error="+t.getClass().getSimpleName()+(c==null?"":":"+c.getClass().getSimpleName())); System.exit(3);
    }
  }
  private static void playSilent(String expected) {
    int mask=AudioFormat.CHANNEL_OUT_5POINT1, rate=48000;
    int bytes=AudioTrack.getMinBufferSize(rate,mask,AudioFormat.ENCODING_PCM_16BIT);
    if(bytes<=0)throw new IllegalStateException("PCM 5.1 unavailable");
    AudioTrack t=new AudioTrack.Builder().setAudioAttributes(new AudioAttributes.Builder()
      .setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build())
      .setAudioFormat(new AudioFormat.Builder().setSampleRate(rate).setChannelMask(mask)
          .setEncoding(AudioFormat.ENCODING_PCM_16BIT).build())
      .setTransferMode(AudioTrack.MODE_STREAM).setBufferSizeInBytes(Math.max(bytes,4*1152)).build();
    try{
      t.setVolume(0f);
      t.play();
      boolean reported=false;
      long end=System.nanoTime()+16_000_000_000L; byte[] zero=new byte[1152];
      while(System.nanoTime()<end){
        int n=t.write(zero,0,zero.length,AudioTrack.WRITE_BLOCKING);
        if(n<=0)break;
        AudioDeviceInfo route=t.getRoutedDevice();
        if(!reported&&route!=null){
          boolean matches=route.getType()==AudioDeviceInfo.TYPE_BLUETOOTH_A2DP&&expected.equalsIgnoreCase(route.getAddress());
          System.out.println("silent_pcm_active_route_matches="+matches);
          if(!matches) break;
          reported=true;
        }
      }
    }finally{try{t.stop();}finally{t.release();}}
  }
}
