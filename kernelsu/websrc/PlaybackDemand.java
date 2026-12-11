package org.freebuds.research;

import android.content.Context;
import android.content.pm.PackageManager;
import android.media.AudioAttributes;
import android.media.AudioDeviceInfo;
import android.media.AudioManager;
import android.media.AudioPlaybackConfiguration;
import android.os.Handler;
import android.os.Looper;
import java.lang.reflect.Method;
import java.util.List;
import java.util.concurrent.TimeUnit;

/** Current renderer demand for an exact enrolled A2DP device, independent of HID presence. */
final class PlaybackDemand implements AutoCloseable {
  enum State { YES, NO, UNKNOWN }
  static final class Gate {
    private static final long GRACE=TimeUnit.MILLISECONDS.toNanos(500);
    private long lossSince;
    private boolean losing;
    boolean keep(State evidence,long now) {
      if(evidence==State.YES){losing=false;return true;}
      if(!losing){losing=true;lossSince=now;}
      return now-lossSince<GRACE;
    }
  }
  interface Probe { State read() throws Exception; }
  private final AudioManager audio;
  private final AudioManager.AudioPlaybackCallback callback;
  private final Object signal=new Object();
  private final Probe probe;
  private volatile long generation=1;
  private long checked, nextRefresh;
  private State snapshot=State.UNKNOWN;
  private boolean failureLogged;
  PlaybackDemand(Probe probe){this.audio=null;this.callback=null;this.probe=probe;}
  PlaybackDemand(Context context,String target) {
    audio=context==null?null:context.getSystemService(AudioManager.class);
    probe=()->readAndroid(context,audio,target);
    AudioManager.AudioPlaybackCallback cb=new AudioManager.AudioPlaybackCallback(){
      @Override public void onPlaybackConfigChanged(List<AudioPlaybackConfiguration> configs){changed();}
    };
    AudioManager.AudioPlaybackCallback registered=null;
    if(audio!=null)try{
      audio.registerAudioPlaybackCallback(cb,new Handler(Looper.getMainLooper()));registered=cb;
    }catch(RuntimeException|LinkageError e){
      System.out.println("hvs_demand_callback=unavailable");
    }
    callback=registered;
  }
  void changed(){
    synchronized(signal){generation++;signal.notifyAll();}
  }
  long generation(){return generation;}
  void awaitAfter(long version,long maxMillis)throws InterruptedException {
    synchronized(signal){if(version==generation)signal.wait(maxMillis);}
  }
  void awaitChange(long maxMillis)throws InterruptedException {awaitAfter(checked,maxMillis);}
  State refresh(){return refreshAt(System.nanoTime(),false);}
  State refreshNow(){return refreshAt(System.nanoTime(),true);}
  State refreshAt(long now,boolean force){
    long version=generation;
    if(!force&&version==checked&&now-nextRefresh<0)return snapshot;
    checked=version;
    try{snapshot=probe.read();}
    catch(Exception|LinkageError e){
      snapshot=State.UNKNOWN;
      if(!failureLogged){failureLogged=true;System.out.println("hvs_demand_query=unavailable");}
    }
    nextRefresh=now+TimeUnit.MILLISECONDS.toNanos(snapshot==State.UNKNOWN?1200:3000);
    return snapshot;
  }
  private static State readAndroid(Context context,AudioManager audio,String target)throws Exception{
    if(context==null||audio==null||context.checkPermission("android.permission.MODIFY_AUDIO_ROUTING",
          android.os.Process.myPid(),android.os.Process.myUid())!=PackageManager.PERMISSION_GRANTED)
      return State.UNKNOWN;
    List<AudioPlaybackConfiguration> players=audio.getActivePlaybackConfigurations();
    if(players==null)return State.UNKNOWN;
    if(players.isEmpty())return State.NO;
    Method active=AudioPlaybackConfiguration.class.getMethod("isActive");
    Method activeUid=AudioPlaybackConfiguration.class.getMethod("getClientUid");
    Method spatialized=AudioPlaybackConfiguration.class.getMethod("isSpatialized");
    Method rate=AudioPlaybackConfiguration.class.getMethod("getSampleRate");
    Method devices;
    boolean array=true;
    try{devices=AudioPlaybackConfiguration.class.getMethod("getAudioDeviceInfos");}
    catch(NoSuchMethodException e){devices=AudioPlaybackConfiguration.class.getMethod("getAudioDeviceInfo");array=false;}
    boolean uncertain=false;
    for(AudioPlaybackConfiguration player:players){
      if(!Boolean.TRUE.equals(active.invoke(player)))continue;
      int usage=player.getAudioAttributes().getUsage();
      boolean media=usage==AudioAttributes.USAGE_MEDIA||usage==AudioAttributes.USAGE_GAME||usage==AudioAttributes.USAGE_UNKNOWN;
      if((Integer)activeUid.invoke(player)<0){if(media)uncertain=true;continue;}
      boolean effect=Boolean.TRUE.equals(spatialized.invoke(player));
      if(!effect){
        if(media&&(Integer)rate.invoke(player)<=0)uncertain=true;
        continue;
      }
      Object routed=devices.invoke(player);
      if(array){
        if(!(routed instanceof List)||((List<?>)routed).isEmpty()){uncertain=true;continue;}
        for(Object device:(List<?>)routed) {
          State match=matchDevice(device,target);
          if(match==State.YES)return State.YES;
          if(match==State.UNKNOWN)uncertain=true;
        }
      }else{
        State match=matchDevice(routed,target);
        if(match==State.YES)return State.YES;
        if(match==State.UNKNOWN)uncertain=true;
      }
    }
    return uncertain?State.UNKNOWN:State.NO;
  }
  private static State matchDevice(Object item,String target){
    if(!(item instanceof AudioDeviceInfo))return State.UNKNOWN;
    AudioDeviceInfo device=(AudioDeviceInfo)item;
    if(device.getType()==AudioDeviceInfo.TYPE_UNKNOWN)return State.UNKNOWN;
    if(device.getType()!=AudioDeviceInfo.TYPE_BLUETOOTH_A2DP)return State.NO;
    String address=device.getAddress();
    if(!NativePoseReport.validAddress(address)||"00:00:00:00:00:00".equals(address))return State.UNKNOWN;
    return target.equalsIgnoreCase(address)?State.YES:State.NO;
  }
  @Override public void close(){
    if(callback!=null)try{audio.unregisterAudioPlaybackCallback(callback);}catch(RuntimeException ignored){}
    changed();
  }
  public static void main(String[] args){
    if(args.length!=1||!NativePoseReport.validAddress(args[0])){System.out.println("demand=USAGE");return;}
    try{
      Looper.prepareMainLooper();
      Context context=RouteDiagnostic.systemContext();
      AudioManager audio=context.getSystemService(AudioManager.class);
      System.out.println("demand="+readAndroid(context,audio,args[0]));
    }catch(Exception|LinkageError e){System.out.println("demand=ERROR_"+e.getClass().getSimpleName());}
    System.exit(0);
  }
}