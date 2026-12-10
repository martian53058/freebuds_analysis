package org.freebuds.research;
import android.content.Context;
import android.hardware.Sensor;
import android.hardware.SensorManager;
import android.media.AudioManager;
import android.media.AudioAttributes;
import android.media.AudioFormat;
import android.media.Spatializer;
import android.os.Looper;
import java.lang.reflect.Constructor;
import java.util.UUID;

public final class RouteDiagnostic {
  public static void main(String[] args) {
    if(args.length!=1||!NativePoseReport.validAddress(args[0])){System.out.println("invalid_expected_route");System.exit(2);}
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
}
