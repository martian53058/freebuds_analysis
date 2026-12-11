package org.freebuds.research;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.content.Context;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.media.AudioAttributes;
import android.media.AudioDeviceInfo;
import android.media.AudioFormat;
import android.media.AudioManager;
import android.media.Spatializer;
import android.os.Looper;
import java.lang.reflect.Constructor;
import java.util.UUID;
import java.util.List;

/** Route diagnostics and explicit Android head-tracker controls. */
public final class RouteDiagnostic {
  private static void initBluetoothFramework() throws Exception {
    Class<?> init=Class.forName("android.bluetooth.BluetoothFrameworkInitializer");
    if(init.getMethod("getBluetoothServiceManager").invoke(null)==null) {
      Class<?> manager=Class.forName("android.os.BluetoothServiceManager");
      init.getMethod("setBluetoothServiceManager",manager).invoke(null,manager.getConstructor().newInstance());
    }
  }

  static Context systemContext() throws Exception {
    Class<?> cls=Class.forName("android.app.ActivityThread");
    Constructor<?> ctor=cls.getDeclaredConstructor();
    ctor.setAccessible(true);
    return (Context)cls.getMethod("getSystemContext").invoke(ctor.newInstance());
  }

  private static boolean invokeBoolean(Spatializer s, String name, Class<?>[] types, Object... args) throws Exception {
    return Boolean.TRUE.equals(Spatializer.class.getMethod(name,types).invoke(s,args));
  }

  private static int invokeIntIfPresent(Spatializer s, String name) {
    try {
      Object v=Spatializer.class.getMethod(name).invoke(s);
      return v instanceof Integer ? ((Integer)v).intValue() : -1;
    } catch(Throwable ignored) { return -1; }
  }

  private static void inspectSettingsMediaDevice(AudioManager audio, Spatializer spatializer,
      Class<?> deviceClass, String targetAddress) {
    try {
      AudioAttributes media=new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).build();
      Object result=AudioManager.class.getMethod("getDevicesForAttributes",AudioAttributes.class).invoke(audio,media);
      if(!(result instanceof List)||((List<?>)result).isEmpty()) {
        System.out.println("settings_media_route_present=false");
        return;
      }
      Object first=((List<?>)result).get(0);
      int type=(Integer)deviceClass.getMethod("getType").invoke(first);
      String address=(String)deviceClass.getMethod("getAddress").invoke(first);
      System.out.println("settings_media_route_type="+type);
      System.out.println("settings_media_route_matches_freebuds="+targetAddress.equalsIgnoreCase(address));
      boolean supported=invokeBoolean(spatializer,"hasHeadTracker",new Class<?>[]{deviceClass},first);
      System.out.println("settings_media_route_head_tracker_supported="+(supported&&(type==8||type==26||type==30)));
    } catch(Exception e) {
      System.out.println("settings_media_route_diagnostic_error="+e.getClass().getSimpleName());
    }
  }

  private static int actualTrackingMode(Spatializer spatializer) {
    int mode=invokeIntIfPresent(spatializer,"getHeadTrackingMode");
    return mode!=-1 ? mode : invokeIntIfPresent(spatializer,"getActualHeadTrackingMode");
  }

  enum MediaRoute { MATCHED, OTHER, UNKNOWN }

  static MediaRoute observeMedia(AudioManager audio,Class<?> deviceClass,String target) throws Exception {
    AudioAttributes media=new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).build();
    Object devices=AudioManager.class.getMethod("getDevicesForAttributes",AudioAttributes.class).invoke(audio,media);
    if(!(devices instanceof List)||((List<?>)devices).isEmpty())return MediaRoute.UNKNOWN;
    Object first=((List<?>)devices).get(0);
    if(first==null)return MediaRoute.UNKNOWN;
    int type=(Integer)deviceClass.getMethod("getType").invoke(first);
    if(type==AudioDeviceInfo.TYPE_UNKNOWN)return MediaRoute.UNKNOWN;
    if(type!=AudioDeviceInfo.TYPE_BLUETOOTH_A2DP)return MediaRoute.OTHER;
    String address=(String)deviceClass.getMethod("getAddress").invoke(first);
    if(!NativePoseReport.validAddress(address)||"00:00:00:00:00:00".equals(address))return MediaRoute.UNKNOWN;
    return target.equalsIgnoreCase(address)?MediaRoute.MATCHED:MediaRoute.OTHER;
  }

  static boolean matchesCurrentMedia(AudioManager audio,Class<?> deviceClass,String target) throws Exception {
    return observeMedia(audio,deviceClass,target)==MediaRoute.MATCHED;
  }

  private static void listAppLabels() throws Exception {
    Looper.prepareMainLooper();
    PackageManager pm=systemContext().getPackageManager();
    if(pm==null) throw new IllegalStateException("Package manager unavailable");
    int count=0;
    for(ApplicationInfo app:pm.getInstalledApplications(0)) {
      String pkg=app.packageName;
      if(!app.enabled || pkg==null || !pkg.matches("[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*)+") || pkg.length()>190)
        continue;
      String label=pkg;
      try {
        CharSequence value=pm.getApplicationLabel(app);
        if(value!=null) {
          String clean=value.toString().replaceAll("[\\p{Cntrl}\\p{Cf}]+"," ").trim();
          if(!clean.isEmpty())label=clean.substring(0,Math.min(clean.length(),120));
        }
      } catch(RuntimeException ignored) {}
      System.out.println("APP\t"+pkg+"\t"+label);
      if(++count>=1000)break;
    }
  }

  public static void main(String[] args) {
    if(args.length==1&&"apps-labels".equals(args[0])) {
      try{listAppLabels();}catch(Throwable e){
        System.out.println("apps_labels_error="+e.getClass().getSimpleName());System.exit(3);
      }
      return;
    }
    if(args.length!=2 || !("check".equals(args[0]) || "formats".equals(args[0]) || "enable".equals(args[0]) || "disable-tracking".equals(args[0]) || "recenter".equals(args[0]))
        || !NativePoseReport.validAddress(args[1])) {
      System.out.println("usage: RouteDiagnostic check|formats|enable|disable-tracking|recenter A2DP_MAC");
      System.exit(2);
    }
    boolean enable="enable".equals(args[0]), disable="disable-tracking".equals(args[0]), recenter="recenter".equals(args[0]);
    String route=args[1];
    try {
      Looper.prepareMainLooper();
      initBluetoothFramework();
      BluetoothAdapter adapter=BluetoothAdapter.getDefaultAdapter();
      if(adapter==null || !adapter.isEnabled()) throw new IllegalStateException("Bluetooth unavailable");
      BluetoothDevice dev=adapter.getRemoteDevice(route);
      if(dev.getName()==null||!dev.getName().toLowerCase(java.util.Locale.ROOT).contains("freebuds pro 3"))
        throw new IllegalStateException("Not a FreeBuds Pro 3");
      if(dev.getBondState()!=BluetoothDevice.BOND_BONDED)
        throw new IllegalStateException("Active audio route is not a bonded Bluetooth device");
      Object identityValue=BluetoothDevice.class.getMethod("getIdentityAddress").invoke(dev);
      if(!(identityValue instanceof String) || !NativePoseReport.validAddress((String)identityValue)
          || "00:00:00:00:00:00".equals(identityValue))
        throw new IllegalStateException("Bluetooth identity address unavailable");
      String identity=(String)identityValue;
      UUID expectedUuid=new UUID(0,0x4254000000000000L|Long.parseLong(identity.replace(":",""),16));

      Context context=systemContext();
      AudioManager audio=context.getSystemService(AudioManager.class);
      if(audio==null) throw new IllegalStateException("AudioManager unavailable");
      Spatializer spatializer=audio.getSpatializer();
      if(spatializer==null) throw new IllegalStateException("Spatializer unavailable");
      Class<?> attributesClass=Class.forName("android.media.AudioDeviceAttributes");
      Constructor<?> ctor=attributesClass.getConstructor(int.class,int.class,String.class);
      Object target=ctor.newInstance(2,AudioDeviceInfo.TYPE_BLUETOOTH_A2DP,route);
      if("formats".equals(args[0])) {
        if(!matchesCurrentMedia(audio,attributesClass,route)||!route.equalsIgnoreCase(identity)) {
          System.out.println("format_probe_error=route_mismatch");
          System.exit(4);
        }
        AudioAttributes media=new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).build();
        for(int rate:new int[]{44100,48000,88200,96000,176400,192000}) {
          for(int channels:new int[]{2,6}) {
            try {
              AudioFormat format=new AudioFormat.Builder().setEncoding(AudioFormat.ENCODING_PCM_24BIT_PACKED)
                  .setSampleRate(rate).setChannelMask(channels==2?AudioFormat.CHANNEL_OUT_STEREO:AudioFormat.CHANNEL_OUT_5POINT1)
                  .build();
              System.out.println("pcm24_"+rate+"_"+channels+"ch="+spatializer.canBeSpatialized(media,format));
            } catch(IllegalArgumentException ignored) {
              System.out.println("pcm24_"+rate+"_"+channels+"ch=false");
            }
          }
        }
        return;
      }
      boolean has=invokeBoolean(spatializer,"hasHeadTracker",new Class<?>[]{attributesClass},target);
      boolean trackerEnabled=invokeBoolean(spatializer,"isHeadTrackerEnabled",new Class<?>[]{attributesClass},target);

      System.out.println("audio_route_address="+route);
      System.out.println("bluetooth_identity_address="+identity);
      System.out.println("identity_matches_route="+route.equalsIgnoreCase(identity));
      System.out.println("expected_headtracker_uuid="+expectedUuid);
      System.out.println("spatializer_enabled="+spatializer.isEnabled());
      System.out.println("spatializer_available="+spatializer.isAvailable());
      System.out.println("can_spatialize_pcm_5_1="+spatializer.canBeSpatialized(
          new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).build(),
          new AudioFormat.Builder().setEncoding(AudioFormat.ENCODING_PCM_16BIT).setSampleRate(48000)
              .setChannelMask(AudioFormat.CHANNEL_OUT_5POINT1).build()));
      inspectSettingsMediaDevice(audio, spatializer, attributesClass, route);
      System.out.println("route_has_head_tracker="+has);
      System.out.println("route_head_tracker_enabled="+trackerEnabled);
      System.out.println("head_tracker_available_for_active_spatializer="+spatializer.isHeadTrackerAvailable());
      System.out.println("actual_head_tracking_mode="+actualTrackingMode(spatializer));
      System.out.println("desired_head_tracking_mode="+invokeIntIfPresent(spatializer,"getDesiredHeadTrackingMode"));

      if(recenter) {
        int actual=actualTrackingMode(spatializer);
        int world=Spatializer.class.getField("HEAD_TRACKING_MODE_RELATIVE_WORLD").getInt(null);
        int device=Spatializer.class.getField("HEAD_TRACKING_MODE_RELATIVE_DEVICE").getInt(null);
        if(audio.getMode()!=AudioManager.MODE_NORMAL || !has || !trackerEnabled ||
            !spatializer.isHeadTrackerAvailable() || (actual!=world&&actual!=device) ||
            !matchesCurrentMedia(audio,attributesClass,route)) {
          System.out.println("recenter_skipped=not_actively_tracking_this_freebuds_route");
          System.exit(4);
        }
        if(!FreshPoseCheck.isFreshNow()) {
          System.out.println("recenter_skipped=waiting_for_fresh_head_pose");
          System.exit(4);
        }
        int latestMode=actualTrackingMode(spatializer);
        if(!matchesCurrentMedia(audio,attributesClass,route) || audio.getMode()!=AudioManager.MODE_NORMAL
            || !spatializer.isEnabled() || !spatializer.isHeadTrackerAvailable()
            || (latestMode!=1 && latestMode!=2)) {
          System.out.println("recenter_skipped=tracking_route_changed");
          System.exit(4);
        }
        Spatializer.class.getMethod("recenterHeadTracker").invoke(spatializer);
        System.out.println("recenter_request_sent=true");
      }

      if(enable||disable) {
        if(!has || audio.getMode()!=AudioManager.MODE_NORMAL ||
            !route.equalsIgnoreCase(identity) || !matchesCurrentMedia(audio,attributesClass,route)) {
          System.out.println("enable_skipped=system_has_not_associated_a_head_tracker_with_this_route");
          System.exit(4);
        }
        Spatializer.class.getMethod("setHeadTrackerEnabled",boolean.class,attributesClass)
            .invoke(spatializer,enable,target);
        Thread.sleep(500);
        boolean after=invokeBoolean(spatializer,"isHeadTrackerEnabled",new Class<?>[]{attributesClass},target);
        System.out.println("tracker_preference_call=accepted");
        System.out.println("route_head_tracker_enabled_after="+after);
        System.out.println("head_tracker_available_after="+spatializer.isHeadTrackerAvailable());
        System.out.println("actual_head_tracking_mode_after="+actualTrackingMode(spatializer));
      }
    } catch(Throwable t) {
      Throwable cause=t.getCause();
      Throwable report=cause==null?t:cause;
      System.out.println("route_diagnostic_error="+report.getClass().getSimpleName());
      if(report instanceof SecurityException)
        System.out.println("permission_note=system audio head-tracker control was denied; no permission policy was changed");
      System.exit(3);
    }
  }
}
