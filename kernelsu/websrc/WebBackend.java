package org.freebuds.research;
import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothSocket;
import android.content.Context;
import android.media.AudioDeviceInfo;
import android.media.AudioManager;
import android.media.Spatializer;
import java.lang.reflect.Method;
import java.io.File;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.UUID;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;

public final class WebBackend {
  private static final UUID SPP=UUID.fromString("00001101-0000-1000-8000-00805f9b34fb");
  public static void main(String[] args) {
    try {
      android.os.Looper.prepareMainLooper();
      Class<?> init=Class.forName("android.bluetooth.BluetoothFrameworkInitializer");
      if(init.getMethod("getBluetoothServiceManager").invoke(null)==null){
        Class<?> manager=Class.forName("android.os.BluetoothServiceManager");
        init.getMethod("setBluetoothServiceManager",manager).invoke(null,manager.getConstructor().newInstance());
      }
    } catch (ReflectiveOperationException e) {
      System.out.println("bluetooth_process_initialization="+e.getClass().getSimpleName());
      System.exit(2);
    }
    // ActivityThread creates a Handler, so create its Context on this prepared
    // main Looper before any worker attempts to query AudioManager.
    Context candidate=null;
    if(args.length>0&&("start".equals(args[0])||"capture".equals(args[0])||"probe".equals(args[0])||"selection".equals(args[0]))) {
      try { candidate=RouteDiagnostic.systemContext(); }
      catch(Exception | LinkageError e) {
        System.out.println("hvs_selection_init_error="+e.getClass().getSimpleName());
      }
    }
    final Context selectionContext=candidate;
    new Thread(()->{
      try { run(args,selectionContext); System.exit(0); } catch (SelectionRequired expected) {
        System.out.println("hvs_error=head_tracking_not_selected");
        System.exit(4);
      } catch (Throwable e) {
        System.out.println("backend_error="+e.getClass().getSimpleName());
        if(e instanceof SecurityException) System.out.println("Bluetooth permission/attribution rejected; no permissions were changed");
        System.exit(2);
      }
    },"freebuds-web-session").start();
    android.os.Looper.loop();
  }
  private static void run(String[] a,Context selectionContext) throws Exception {
    boolean probe=a.length==2&&a[0].equals("probe");
    boolean identify=a.length==2&&a[0].equals("identify");
    boolean selection=a.length==2&&a[0].equals("selection");
    boolean reconnect=a.length==2&&a[0].equals("reconnect");
    boolean capture=a.length==3&&a[0].equals("capture");
    boolean managedPresence=a.length==10&&a[0].equals("start")&&a[9].equals("--managed-presence");
    boolean start=(a.length==8||a.length==9||managedPresence)&&a[0].equals("start");
    if((!probe&&!identify&&!selection&&!reconnect&&!capture&&!start)||!NativePoseReport.validAddress(a[1])) throw new IllegalArgumentException();
    int durationSeconds=a.length>=9?Integer.parseInt(a[8]):30;
    if(managedPresence&&durationSeconds!=0) throw new IllegalArgumentException();
    if(durationSeconds!=30&&durationSeconds!=300&&durationSeconds!=0) throw new IllegalArgumentException();
    NativePoseReport converter=start ?
        new NativePoseReport(new int[]{Integer.parseInt(a[2]),Integer.parseInt(a[3]),Integer.parseInt(a[4])},
            a[5].equals("inverse"),true) : null;
    BluetoothAdapter adapter=BluetoothAdapter.getDefaultAdapter();
    if(adapter==null){System.out.println("Bluetooth service unavailable in no-APK process");System.exit(3);}
    if(!adapter.isEnabled()){System.out.println("Bluetooth disabled or not visible to no-APK process");System.exit(3);}
    BluetoothDevice dev=adapter.getRemoteDevice(a[1]);
    String name=dev.getName();
    if(dev.getBondState()!=BluetoothDevice.BOND_BONDED||name==null||!name.toLowerCase(java.util.Locale.ROOT).contains("freebuds pro 3")) throw new IllegalStateException("Not a bonded FreeBuds Pro 3");
    String identityCandidate = null;
    try {
      Object value=BluetoothDevice.class.getMethod("getIdentityAddress").invoke(dev);
      if(value instanceof String && NativePoseReport.validAddress((String)value)
          && !((String)value).equals("00:00:00:00:00:00")) {
        identityCandidate=(String)value;
      }
    } catch (Exception identityError) {
      System.out.println("identity_lookup_error="+identityError.getClass().getSimpleName());
    }
    final String identityAddress = identityCandidate;
    if(selection) {
      System.out.println("hvs_selection="+(a[1].equalsIgnoreCase(identityAddress)?
          inspectSelection(a[1],selectionContext) : NativeSelection.UNKNOWN.label));
      return;
    }
    if(identify) {
      System.out.println("audio_route_address="+a[1]);
      System.out.println("identity_address="+(identityAddress==null?"unavailable":identityAddress));
      System.out.println("identity_matches_route="+(identityAddress!=null&&a[1].equalsIgnoreCase(identityAddress)));
      if(identityAddress==null) throw new IllegalStateException("Bluetooth identity address unavailable; refusing to guess the HID UUID");
      return;
    }
    if(reconnect) {
      java.lang.reflect.Method connect=BluetoothDevice.class.getMethod("connect");
      java.lang.reflect.Method disconnect=BluetoothDevice.class.getMethod("disconnect");
      java.lang.reflect.Method connected=BluetoothDevice.class.getMethod("isConnected");
      if(!Boolean.TRUE.equals(connected.invoke(dev)))throw new IllegalStateException("FreeBuds not connected");
      boolean started=false;
      try {
        Object status=disconnect.invoke(dev);
        started=status instanceof Integer&&Integer.valueOf(0).equals(status);
        System.out.println("disconnect_accepted="+started);
        if(started) {
          long deadline=System.nanoTime()+6_000_000_000L;
          while(Boolean.TRUE.equals(connected.invoke(dev))&&System.nanoTime()<deadline) Thread.sleep(200);
        }
      } finally {
        if(started) {
          Object status=connect.invoke(dev);
          System.out.println("reconnect_accepted="+Integer.valueOf(0).equals(status));
        }
      }
      return;
    }
    if(!probe&&!capture&&!reconnect&&identityAddress==null)
      throw new IllegalStateException("Bluetooth identity address unavailable; cannot associate the HID tracker with the active audio route safely");
    if(identityAddress!=null) {
      System.out.println("audio_route_address="+a[1]);
      System.out.println("head_tracker_identity_address="+identityAddress);
      System.out.println("identity_matches_route="+a[1].equalsIgnoreCase(identityAddress));
    }
    ModeGate gate=start||capture||probe ? new ModeGate(new AndroidSelection(a[1],selectionContext)) : null;
    if(gate!=null&&!managedPresence&&!gate.confirmActivation(null)) {
      reportTransport(gate.mode.label);
      throw new SelectionRequired();
    }
    long deadline=durationSeconds==0 ? Long.MAX_VALUE :
        System.nanoTime()+TimeUnit.SECONDS.toNanos(durationSeconds);
    File stopFile=probe?null:new File(a[capture?2:7]);
    File reconnectFile=managedPresence?new File(stopFile.getParentFile(),"transport-reset"):null;
    AtomicReference<Process> bridgeRef=new AtomicReference<>();
    AtomicBoolean healthy=new AtomicBoolean(), ownerReset=new AtomicBoolean();
    int retries=0, cooldowns=0;
    AtomicLong hostReportRequests=new AtomicLong();
    long lastHostWake=0;
    try {
      if(managedPresence) {
        if(stopRequested(stopFile)) return;
        if(!a[1].equalsIgnoreCase(identityAddress))
          throw new IllegalStateException("Enrolled media route does not match the bonded identity");
        // Presence describes the explicitly enrolled bonded sensor, not motion
        // freshness. Keep the native UHID device through transport recovery.
        Process bridge=new ProcessBuilder(a[6],identityAddress,"--managed-presence")
            .redirectErrorStream(true).start();
        bridgeRef.set(bridge);
        copyBridgeDiagnostics(bridge,hostReportRequests);
      }
      if(converter!=null) System.out.println("neutral_initialization=waiting_for_still_pose");
      while(System.nanoTime()<deadline&&!stopRequested(stopFile)){
        Process existing=bridgeRef.get();
        if(existing!=null&&!existing.isAlive()) break;
        if(gate!=null&&!gate.confirmActivation(stopFile)) {
          if(!managedPresence) break;
          // Park in this process without any RFCOMM socket, reader, or retry.
          // UHID remains registered so the system Settings option stays selectable.
          retries=0; cooldowns=0; lastHostWake=0;
          NativeSelection lastStandby=null;
          while(!stopRequested(stopFile)&&existing.isAlive()) {
            if(reconnectFile!=null)reconnectFile.delete();
            if(gate.refresh(false)&&gate.confirmActivation(stopFile)) break;
            if(stopRequested(stopFile)) break;
            if(lastStandby!=gate.mode) {
              lastStandby=gate.mode;
              reportTransport(lastStandby.label);
            }
            Thread.sleep(250);
          }
          if(stopRequested(stopFile)||!existing.isAlive()) break;
          if(reconnectFile!=null)reconnectFile.delete();
        }
        if(converter!=null) converter.resetAfterTransportGap();
        healthy.set(false);
        boolean recover;
        long requestsAtAttempt=hostReportRequests.get();
        if(managedPresence)reportTransport("connecting");
        try {
          recover=runTransport(dev,a,identityAddress,stopFile,converter,bridgeRef,
              healthy,probe,capture,retries>0,deadline,reconnectFile,ownerReset,gate);
        } catch(java.io.IOException|TimeoutException e) {
          if(probe||capture) throw e;
          System.out.println("hvs_transport_error="+e.getClass().getSimpleName());
          recover=true;
        }
        if(capture||probe||stopRequested(stopFile)||System.nanoTime()>=deadline) break;
        Process bridge=bridgeRef.get();
        if(bridge!=null && !bridge.isAlive()) break;
        if(gate!=null&&!gate.refresh(false)) {
          if(!managedPresence) {
            reportTransport(gate.mode.label);
            throw new SelectionRequired();
          }
          continue;
        }
        if(!recover&&!managedPresence) break;
        if(ownerReset.getAndSet(false)) { retries=0; cooldowns=0; continue; }
        if(healthy.get()) { retries=0; cooldowns=0; }
        boolean coolDown=++retries>2 || !recover;
        if(coolDown&&!managedPresence){
          System.out.println("hvs_recovery=budget_exhausted"); break;
        }
        if(coolDown){
          retries=0;
          cooldowns=Math.min(cooldowns+1,3);
          int delay=5+10*cooldowns;
          System.out.println("hvs_transport=waiting_in_backoff");
          System.out.println("hvs_recovery=holding_registered_sensor retry_in_seconds="+delay);
          long resumeAt=System.nanoTime()+TimeUnit.SECONDS.toNanos(delay);
          while(System.nanoTime()<resumeAt && !stopRequested(stopFile) && bridge.isAlive()){
            if(gate!=null&&!gate.refresh(false))break;
            if(consumeReconnect(reconnectFile))break;
            long t=System.nanoTime();
            if(hostReportRequests.get()!=requestsAtAttempt &&
                (lastHostWake==0 || t-lastHostWake>=TimeUnit.SECONDS.toNanos(12))) {
              lastHostWake=t;
              System.out.println("hvs_recovery=android_reporting_resumed");
              break;
            }
            Thread.sleep(150);
          }
        }else{
          System.out.println("hvs_recovery=reopening socket_retry="+retries+
              " keeping_sensor="+(bridge!=null));
          Thread.sleep(250);
        }
      }
    } finally {
      if(managedPresence)System.out.println("hvs_transport=ended");
      Process bridge=bridgeRef.get();
      if(bridge!=null){
        try{bridge.getOutputStream().close();}catch(Exception ignored){}
        bridge.destroy();
      }
    }
  }

  private static void reportTransport(String phase) {
    System.out.println("hvs_transport="+phase);
  }

  private static final class SelectionRequired extends Exception {}

  enum NativeSelection {
    TRACKING("tracking_selected"), OFF("standby_spatial_off"), FIXED("standby_fixed"),
    UNKNOWN("standby_unverified");
    final String label;
    NativeSelection(String label) { this.label=label; }
  }

  // Keep routing/capability, user preference and actual rendering separate.
  // In ColorOS OFF can leave desired mode and even the saved per-device toggle stale.
  static NativeSelection classifySelection(boolean currentRoute, boolean spatialEnabled,
      boolean deviceEnabled, int desired, int world, int deviceRelative) {
    if(!currentRoute)return NativeSelection.UNKNOWN;
    if(!spatialEnabled)return NativeSelection.OFF;
    if(!deviceEnabled)return NativeSelection.FIXED;
    // ColorOS's three-mode Settings calls this Head tracking only for WORLD.
    // DEVICE is dynamic in generic AOSP, but is not the selected ColorOS mode.
    return desired==world ? NativeSelection.TRACKING :
        desired==-1||desired==deviceRelative ? NativeSelection.FIXED : NativeSelection.UNKNOWN;
  }

  interface SelectionSource { NativeSelection read() throws Exception; }

  static final class ModeGate {
    private static final long ACTIVE_INTERVAL=TimeUnit.MILLISECONDS.toNanos(750);
    private static final long STANDBY_INTERVAL=TimeUnit.MILLISECONDS.toNanos(1500);
    private final SelectionSource reader;
    volatile NativeSelection mode=NativeSelection.UNKNOWN;
    private static final long CONFIRM_MS=500;
    private long nextRead;
    private boolean activationConfirmed;
    ModeGate(SelectionSource reader) { this.reader=reader; }
    boolean refresh(boolean force) { return refreshAt(System.nanoTime(),force); }
    boolean refreshAt(long now,boolean force) {
      if(!force&&nextRead!=0L&&now-nextRead<0)return active();
      try { mode=reader.read(); }
      catch(Exception | LinkageError ignored) { mode=NativeSelection.UNKNOWN; }
      if(!active())activationConfirmed=false;
      nextRead=now+(active()?ACTIVE_INTERVAL:STANDBY_INTERVAL);
      return active();
    }
    boolean confirmActivation(File stop) throws InterruptedException {
      if(stopRequested(stop)||!refresh(true))return false;
      if(!activationConfirmed) {
        // The Settings page writes global enable, route preference, then
        // desired mode separately. Do not wake HVS on the intermediate state.
        Thread.sleep(CONFIRM_MS);
        if(stopRequested(stop)||!refresh(true))return false;
        activationConfirmed=true;
      }
      return !stopRequested(stop);
    }
    boolean active() { return mode==NativeSelection.TRACKING; }
  }

  private static String inspectSelection(String route,Context context) {
    ModeGate gate=new ModeGate(new AndroidSelection(route,context));
    gate.refresh(true);
    return gate.mode.label;
  }

  private static final class AndroidSelection implements SelectionSource {
    private final String route;
    private final Context context;
    private AudioManager audio;
    private Spatializer spatial;
    private Class<?> attr;
    private Object target;
    private Method isDeviceEnabled, desiredMode;
    private int world, deviceRelative;
    AndroidSelection(String route,Context context) { this.route=route; this.context=context; }
    private void init() throws Exception {
      if(context==null)throw new IllegalStateException("Android Context unavailable");
      AudioManager a=context.getSystemService(AudioManager.class);
      if(a==null)throw new IllegalStateException("AudioManager unavailable");
      Spatializer s=a.getSpatializer();
      if(s==null)throw new IllegalStateException("Spatializer unavailable");
      Class<?> c=Class.forName("android.media.AudioDeviceAttributes");
      Object t=c.getConstructor(int.class,int.class,String.class)
          .newInstance(2,AudioDeviceInfo.TYPE_BLUETOOTH_A2DP,route);
      Method enabled=Spatializer.class.getMethod("isHeadTrackerEnabled",c);
      Method desired=Spatializer.class.getMethod("getDesiredHeadTrackingMode");
      int w=Spatializer.class.getField("HEAD_TRACKING_MODE_RELATIVE_WORLD").getInt(null);
      int d=Spatializer.class.getField("HEAD_TRACKING_MODE_RELATIVE_DEVICE").getInt(null);
      audio=a; spatial=s; attr=c; target=t; isDeviceEnabled=enabled;
      desiredMode=desired; world=w; deviceRelative=d;
    }
    @Override public NativeSelection read() throws Exception {
      if(audio==null)init();
      if(!RouteDiagnostic.matchesCurrentMedia(audio,attr,route))return NativeSelection.UNKNOWN;
      if(!spatial.isEnabled())return NativeSelection.OFF;
      if(!Boolean.TRUE.equals(isDeviceEnabled.invoke(spatial,target)))return NativeSelection.FIXED;
      // Deliberately no isHeadTrackerAvailable/getActualHeadTrackingMode here:
      // those are rendering/demand signals, not the user's saved selection.
      return classifySelection(true,true,true,(Integer)desiredMode.invoke(spatial),world,deviceRelative);
    }
  }

  private static final long RAW_GAP_NANOS=TimeUnit.MILLISECONDS.toNanos(2000);
  private static boolean consumeReconnect(File f) {
    if(f==null||!f.delete())return false;
    System.out.println("hvs_recovery=requested_by_owner");
    return true;
  }
  private static boolean stopRequested(File stopFile) {return stopFile!=null&&stopFile.isFile();}

  private static boolean runTransport(BluetoothDevice dev,String[] a,String identityAddress,
      File stopFile,NativePoseReport converter,AtomicReference<Process> bridgeRef,
      AtomicBoolean healthy,boolean probe,boolean capture,boolean quickRetry,long deadline,File reconnectFile,AtomicBoolean ownerReset,ModeGate gate) throws Exception {
    if(gate!=null&&!gate.refresh(true))return false;
    ExecutorService worker=Executors.newSingleThreadExecutor(r->{Thread t=new Thread(r);t.setDaemon(true);return t;});
    try(BluetoothSocket sock=dev.createRfcommSocketToServiceRecord(SPP)) {
      Future<?> open=worker.submit(()->{sock.connect();return null;});
      long connectDeadline=System.nanoTime()+TimeUnit.SECONDS.toNanos(quickRetry?4:12);
      try {
        while(!open.isDone()){
          if(System.nanoTime()>=deadline||stopRequested(stopFile)||
              (gate!=null&&!gate.refresh(false))) return false;
          if(consumeReconnect(reconnectFile)){ownerReset.set(true);return true;}
          if(System.nanoTime()>=connectDeadline) throw new TimeoutException("SPP connect");
          Thread.sleep(75);
        }
        open.get();
      } catch(ExecutionException e) {
        if(e.getCause() instanceof SecurityException) throw (SecurityException)e.getCause();
        if(e.getCause() instanceof java.io.IOException) throw (java.io.IOException)e.getCause();
        throw e;
      }
      if(stopRequested(stopFile)||(gate!=null&&!gate.refresh(true))) return false;
      System.out.println("spp_connected=true");
      if(probe) return false;
      {
        HvsSession trial=new HvsSession();
        if(!capture) System.out.println("neutral_initialization=waiting_for_still_pose");
        OutputStream out=sock.getOutputStream();
        trial.begin();
        long begin=System.nanoTime();
        long initialPoseDeadline=begin+TimeUnit.SECONDS.toNanos(quickRetry?5:12);
        boolean recover=false;
        AtomicBoolean stopping=new AtomicBoolean(false);
        AtomicReference<Throwable> readerProblem=new AtomicReference<>();
        AtomicLong forwarded=new AtomicLong(), rawPose=new AtomicLong(), dropped=new AtomicLong();
        AtomicLong lastRaw=new AtomicLong(), lastReport=new AtomicLong();
        AtomicLong maxRawGap=new AtomicLong(), maxReportGap=new AtomicLong();
        Future<?> reader=worker.submit(()->{
          try {
            InputStream in=sock.getInputStream(); byte[] buf=new byte[4096];
            Protocol.Parser p=new Protocol.Parser();
            for(int n;(n=in.read(buf))>=0;) {
              long now=System.nanoTime(); p.feed(buf,n);
              for(Protocol.HvsEvent e:p.hvsEvents){
                synchronized(trial) {
                  if(e.ack!=null) { trial.ack(e.ack); }
                  else if(!stopping.get()&&(gate==null||gate.active())) {
                    if("direct 5A / 2B59".equals(e.pose.route)) {
                      rawPose.incrementAndGet();
                      recordGap(now,lastRaw,maxRawGap);
                    }
                    if(!trial.pose(e.pose,now/1000000L)||System.nanoTime()-now>500000000L) continue;
                    boolean wasInitialized=converter!=null&&converter.hasNeutral();
                    byte[] report=converter==null?null:converter.update(e.pose.values,e.pose.seq(),now);
                    if(converter!=null&&!wasInitialized&&converter.hasNeutral())
                      System.out.println("neutral_initialized=true");
                    if(report!=null) {
                      Process bridge=bridgeRef.get();
                      if(bridge==null) {
                        bridge=new ProcessBuilder(a[6],identityAddress).redirectErrorStream(true).start();
                        bridgeRef.set(bridge);
                        copyBridgeDiagnostics(bridge);
                      }
                      if(bridge.isAlive()) {
                        OutputStream nativeInput=bridge.getOutputStream();
                        nativeInput.write(report);
                        // Process pipes are buffered in ART; a 14-byte frame
                        // must be flushed or it never reaches UHID in time.
                        nativeInput.flush();
                        if(forwarded.incrementAndGet()==1)
                          System.out.println("hvs_transport=receiving_real_poses");
                        recordGap(now,lastReport,maxReportGap);
                      }
                    } else if(converter!=null) {
                      dropped.incrementAndGet();
                    }
                  }
                }
              }
            }
          }catch(Throwable e){readerProblem.set(e);}
        });
        boolean attempted=false;
        long nextLiveness=begin+TimeUnit.SECONDS.toNanos(10);
        try {
          if(stopRequested(stopFile)||(gate!=null&&!gate.refresh(true))||stopRequested(stopFile))return false;
          reportTransport("waiting_for_real_pose");
          attempted=true;out.write(Protocol.hvsControl(true));out.flush();
          while(System.nanoTime()<deadline&&!stopRequested(stopFile)&&!reader.isDone()&&(bridgeRef.get()==null||bridgeRef.get().isAlive())) {
            if(gate!=null&&!gate.refresh(false))break;
            if(consumeReconnect(reconnectFile)){ownerReset.set(true);recover=true;break;}
            synchronized(trial){if(trial.phase==HvsSession.Phase.REJECTED)break;}
            long now=System.nanoTime(), raw=lastRaw.get();
            if(!capture&&now>=nextLiveness){
              nextLiveness=now+TimeUnit.SECONDS.toNanos(10);
              System.out.println("hvs_live_raw="+rawPose.get()+" reports_to_bridge="+forwarded.get()+
                  " report_filter_drops="+dropped.get()+
                  " last_raw_age_ms="+ageMillis(now,raw)+
                  " last_bridge_age_ms="+ageMillis(now,lastReport.get()));
            }
            String reason=capture?null:HvsSession.watchdog(now,initialPoseDeadline,
                raw,lastReport.get(),RAW_GAP_NANOS);
            if(reason!=null) {
              System.out.println("hvs_recovery="+reason);
              recover=true; break;
            }
            Thread.sleep(75);
          }
          if(!capture && reader.isDone()&&(gate==null||gate.active())){
            synchronized(trial){recover=trial.phase!=HvsSession.Phase.REJECTED;}
          }
        }finally{
          final long stoppedAt=System.nanoTime();
          stopping.set(true);
          System.out.println("hvs_transport=socket_closed_or_stopping");
          if(attempted) {
            synchronized(trial){trial.stop();}
            try{out.write(Protocol.hvsControl(false));out.flush();Thread.sleep(450);}
            catch(Exception e){System.out.println("stop_delivery_unconfirmed");}
          }
          synchronized(trial){
            System.out.println("hvs_frames="+trial.frames+" observed_hz="+String.format(java.util.Locale.ROOT,"%.1f",trial.rate())+
                " start_ack="+trial.startAck+" stop_ack_candidate="+trial.stopAck+
                " reports_to_bridge="+forwarded.get());
            System.out.println("hvs_raw_poses="+rawPose.get()+" report_filter_drops="+dropped.get()+
                " duplicate="+trial.duplicate+" reordered="+trial.reordered+" invalid_norm="+trial.invalidNorm+
                " raw_max_gap_ms="+TimeUnit.NANOSECONDS.toMillis(maxRawGap.get())+
                " bridge_max_gap_ms="+TimeUnit.NANOSECONDS.toMillis(maxReportGap.get())+
                " last_raw_age_ms="+ageMillis(stoppedAt,lastRaw.get())+
                " last_bridge_age_ms="+ageMillis(stoppedAt,lastReport.get()));
          }
          if(readerProblem.get()!=null)System.out.println("reader_error="+readerProblem.get().getClass().getSimpleName());
        }
        // A long healthy run earns a fresh retry budget; rapid drops do not.
        if(forwarded.get()>=250 && System.nanoTime()-begin>=10_000_000_000L) healthy.set(true);
        return recover;
      }
    } finally {
      // Closing the socket by try-with-resources releases the blocked reader.
      // Wait before letting a new reader touch the shared pose converter.
      worker.shutdownNow();
      if(!worker.awaitTermination(750,TimeUnit.MILLISECONDS))
        throw new IllegalStateException("Old Bluetooth worker failed to stop");
    }
  }

  private static void recordGap(long now, AtomicLong previous, AtomicLong maximum) {
    long then=previous.getAndSet(now);
    if(then!=0L) maximum.accumulateAndGet(now-then,Math::max);
  }
  private static long ageMillis(long now,long timestamp) {
    return timestamp==0L ? -1 : TimeUnit.NANOSECONDS.toMillis(Math.max(0L,now-timestamp));
  }
  private static void copyBridgeDiagnostics(Process bridge) {
    copyBridgeDiagnostics(bridge,null);
  }
  private static void copyBridgeDiagnostics(Process bridge,AtomicLong hostReportRequests) {
    Thread diagnostics=new Thread(()->{
      try(java.io.BufferedReader b=new java.io.BufferedReader(new java.io.InputStreamReader(bridge.getInputStream()))) {
        String line;
        while((line=b.readLine())!=null) {
          // Only the local native bridge can emit the Android host's request.
          // This wakes an already permitted retry, not a system preference change.
          if(hostReportRequests!=null && line.contains("native reporting on"))
            hostReportRequests.incrementAndGet();
          System.out.println("bridge: "+line);
        }
      }catch(Exception ignored){}
    },"freebuds-hid-diagnostics");
    diagnostics.setDaemon(true); diagnostics.start();
  }
}
