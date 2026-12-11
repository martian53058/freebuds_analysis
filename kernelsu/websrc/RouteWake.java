package org.freebuds.research;

import android.content.Context;
import android.media.AudioAttributes;
import android.media.AudioDeviceCallback;
import android.media.AudioDeviceInfo;
import android.media.AudioManager;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import java.io.File;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.LinkOption;
import java.util.List;

/** Read-only route wake hint. No sensor, lease, Bluetooth socket or setting writes. */
public final class RouteWake {
  static final int READY=0, EXPIRED=5, UNAVAILABLE=6, CANCELLED=7;
  static final long BINDER_FALLBACK_MS=8000, CANCEL_CHECK_MS=1500, EVENT_COALESCE_MS=250;
  static final long WINDOW_MS=45000;

  enum Route { MATCH, OTHER, UNKNOWN }

  // Both unknown/ambiguous and failed observations are inert. In "leave"
  // mode they do not clear the user's manual pause.
  static boolean ready(Route route,boolean leave) { return leave?route==Route.OTHER:route==Route.MATCH; }

  /** A callback may race the initial query or the transition to wait. Record
      each wake generation before querying, so an event during the query remains pending. */
  static final class Signals {
    private long generation=1, seen;
    private long nextBinder, nextEvent;
    synchronized void change(){ generation++; notifyAll(); }
    synchronized boolean reserve(long now){
      if(now<nextBinder&&(seen==generation||now<nextEvent))return false;
      seen=generation;
      nextBinder=now+BINDER_FALLBACK_MS;
      nextEvent=now+EVENT_COALESCE_MS;
      return true;
    }
    synchronized long delay(long now){
      long next=seen==generation?nextBinder:Math.min(nextBinder,nextEvent);
      return Math.max(0,next-now);
    }
    synchronized void await(long now,long cap) throws InterruptedException {
      long duration=Math.min(cap,delay(now));
      if(duration>0)wait(duration);
    }
  }

  static Route classify(int count,int type,String address,String target) {
    if(count!=1||type<=0)return Route.UNKNOWN;
    if(type!=AudioDeviceInfo.TYPE_BLUETOOTH_A2DP)return Route.OTHER;
    if(address==null||!NativePoseReport.validAddress(address)||"00:00:00:00:00:00".equals(address))
      return Route.UNKNOWN;
    return target.equalsIgnoreCase(address)?Route.MATCH:Route.OTHER;
  }

  private static final class Reader {
    final AudioManager audio;
    final AudioAttributes media = new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).build();
    final java.lang.reflect.Method devices, type, address;
    Reader(Context context) throws ReflectiveOperationException {
      audio=context.getSystemService(AudioManager.class);
      if(audio==null)throw new IllegalStateException("AudioManager unavailable");
      Class<?> attr=Class.forName("android.media.AudioDeviceAttributes");
      devices=AudioManager.class.getMethod("getDevicesForAttributes",AudioAttributes.class);
      type=attr.getMethod("getType");address=attr.getMethod("getAddress");
    }
    Route read(String target) {
      try {
        Object result=devices.invoke(audio,media);
        if(!(result instanceof List)||((List<?>)result).size()!=1)return Route.UNKNOWN;
        Object first=((List<?>)result).get(0);
        return classify(1,(Integer)type.invoke(first),(String)address.invoke(first),target);
      } catch(ReflectiveOperationException | RuntimeException e) {return Route.UNKNOWN;}
    }
  }

  private static boolean cancelled(File state,File module,String target) {
    if(new File(module,"disable").exists()||new File(module,"remove").exists()||
        new File(state,"auto-reset").exists())return true;
    java.nio.file.Path path=new File(state,"auto-target").toPath();
    try {
      if(!Files.isRegularFile(path,LinkOption.NOFOLLOW_LINKS)||Files.size(path)>40)return true;
      return !target.equalsIgnoreCase(new String(Files.readAllBytes(path),StandardCharsets.US_ASCII).trim());
    } catch(java.io.IOException | SecurityException e){ return true; }
  }

  private static int waitForRoute(Reader reader,Handler main,String target,File module,File state,boolean leave)
      throws InterruptedException {
    Signals signal=new Signals();
    AudioDeviceCallback callback=new AudioDeviceCallback(){
      @Override public void onAudioDevicesAdded(AudioDeviceInfo[] items){signal.change();}
      @Override public void onAudioDevicesRemoved(AudioDeviceInfo[] items){signal.change();}
    };
    boolean registered=false;
    try {
      try {reader.audio.registerAudioDeviceCallback(callback,main);registered=true;}
      catch(RuntimeException|LinkageError ignored) { /* Keep the bounded Binder-only path. */ }
      long deadline=SystemClock.elapsedRealtime()+WINDOW_MS;
      long unknownSince=-1;
      while(true) {
        if(cancelled(state,module,target))return CANCELLED;
        long now=SystemClock.elapsedRealtime();
        if(now>=deadline)return EXPIRED;
        if(signal.reserve(now)) {
          Route route=reader.read(target);
          if(cancelled(state,module,target))return CANCELLED;
          if(ready(route,leave))return READY;
          // Empty or ambiguous results are not proof of a different route.
          // Several failures indicate the ROM may need the shell fallback.
          if(route==Route.UNKNOWN){
            if(unknownSince<0)unknownSince=now;
            else if(now-unknownSince>=2*BINDER_FALLBACK_MS)return UNAVAILABLE;
          } else unknownSince=-1;
        }
        signal.await(SystemClock.elapsedRealtime(),Math.min(CANCEL_CHECK_MS,Math.max(1,deadline-SystemClock.elapsedRealtime())));
      }
    } finally {
      if(registered)try {reader.audio.unregisterAudioDeviceCallback(callback);}
        catch(RuntimeException | LinkageError ignored){}
    }
  }

  public static void main(String[] args) {
    if(args.length!=4||!NativePoseReport.validAddress(args[0])||
        !("enter".equals(args[3])||"leave".equals(args[3])))System.exit(UNAVAILABLE);
    try {
      // ActivityThread constructs a Handler, so initialize the existing
      // diagnostic system Context on this prepared Looper thread only.
      Looper.prepareMainLooper();
      Handler main=new Handler(Looper.getMainLooper());
      Reader reader=new Reader(RouteDiagnostic.systemContext());
      Thread waiter=new Thread(()->{
        try{System.exit(waitForRoute(reader,main,args[0],new File(args[1]),new File(args[2]),"leave".equals(args[3])));}
        catch(InterruptedException|RuntimeException|LinkageError error){System.exit(UNAVAILABLE);}
      },"freebuds-route-wake");
      waiter.start();
      Looper.loop();
    } catch(Exception | LinkageError error){System.exit(UNAVAILABLE);}
  }
}

