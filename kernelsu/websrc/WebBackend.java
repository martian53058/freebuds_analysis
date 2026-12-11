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
    if(args.length>0&&("start".equals(args[0])||"capture".equals(args[0])||"probe".equals(args[0])||"selection".equals(args[0])||"accessory-serve".equals(args[0]))) {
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
    boolean accessory=a.length==2&&a[0].equals("accessory-serve");
    boolean selection=a.length==2&&a[0].equals("selection");
    boolean reconnect=a.length==2&&a[0].equals("reconnect");
    boolean capture=a.length==3&&a[0].equals("capture");
    boolean melodyRelay=a.length==10&&a[0].equals("start")&&a[9].equals("--melody-relay");
    boolean managedPresence=melodyRelay||(a.length==10&&a[0].equals("start")&&a[9].equals("--managed-presence"));
    boolean start=(a.length==8||a.length==9||managedPresence)&&a[0].equals("start");
    if((!probe&&!identify&&!selection&&!accessory&&!reconnect&&!capture&&!start)||!NativePoseReport.validAddress(a[1])) throw new IllegalArgumentException();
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
    File stateDir=new File(AccessoryTransport.STATE);
    java.nio.file.Path relayOpt=stateDir.toPath().resolve("melody-relay");
    boolean relayConfigured=java.nio.file.Files.isRegularFile(relayOpt,java.nio.file.LinkOption.NOFOLLOW_LINKS);
    if(relayConfigured!=melodyRelay) {
      System.out.println("hvs_error="+(relayConfigured?"wireless_earphones_owns_connection":"relay_not_enabled"));
      return;
    }
    try(AccessoryTransport.RadioLease radio=new AccessoryTransport.RadioLease(stateDir)) {
    if(!radio.acquired()) {
      System.out.println("transport_owner=busy");
      return;
    }
    if(accessory) {
      AccessoryTransport.Mailbox mailbox=new AccessoryTransport.Mailbox(stateDir,a[1]);
      AccessoryRoute route=new AccessoryRoute(selectionContext,a[1]);
      if(!a[1].equalsIgnoreCase(identityAddress)){
        AccessoryTransport.Request req=mailbox.claim(android.os.SystemClock.elapsedRealtime());
        mailbox.result(req,"error","route_unverified");
      } else {
        runAccessoryOnce(dev,mailbox,route,null);
      }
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
    if(melodyRelay) {
      if(!a[1].equalsIgnoreCase(identityAddress))throw new IllegalStateException("Unverified relay route");
      runMelodyRelayOnly(selectionContext,a[1],a[6],new File(a[7]),converter,gate);
      return; // no direct RFCOMM or accessory mailbox in relay mode
    }
    if(gate!=null&&!managedPresence&&!gate.confirmActivation(null)) {
      reportTransport(gate.mode.label);
      throw new SelectionRequired();
    }
    long deadline=durationSeconds==0 ? Long.MAX_VALUE :
        System.nanoTime()+TimeUnit.SECONDS.toNanos(durationSeconds);
    File stopFile=probe?null:new File(a[capture?2:7]);
    File reconnectFile=managedPresence?new File(stopFile.getParentFile(),"transport-reset"):null;
    AccessoryTransport.Mailbox mailbox=managedPresence?new AccessoryTransport.Mailbox(stateDir,a[1]):null;
    AccessoryRoute accessoryRoute=managedPresence?new AccessoryRoute(selectionContext,a[1]):null;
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
        try {mailbox.announce();} catch(java.io.IOException ignored) {}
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
            if(mailbox.pending(android.os.SystemClock.elapsedRealtime()))
              runAccessoryOnce(dev,mailbox,accessoryRoute,stopFile);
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
              healthy,probe,capture,retries>0,deadline,reconnectFile,ownerReset,gate,mailbox,accessoryRoute);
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
            if(mailbox.pending(android.os.SystemClock.elapsedRealtime()))
              runAccessoryOnce(dev,mailbox,accessoryRoute,stopFile);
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
      if(managedPresence) {
        mailbox.withdraw();
        System.out.println("hvs_transport=ended");
      }
      Process bridge=bridgeRef.get();
      if(bridge!=null){
        try{bridge.getOutputStream().close();}catch(Exception ignored){}
        bridge.destroy();
      }
    }
    }
  }

  private static void runMelodyRelayOnly(Context context,String route,String bridgePath,File stopFile,
      NativePoseReport converter,ModeGate gate) throws Exception {
    if(stopRequested(stopFile))return;
    Process bridge=new ProcessBuilder(bridgePath,route,"--managed-presence").redirectErrorStream(true).start();
    copyBridgeDiagnostics(bridge);
    RelayNativeSink sink=new RelayNativeSink(bridge.getOutputStream());
    File reconnectFile=new File(stopFile.getParentFile(),"transport-reset");
    String state="";
    long count=0,converted=0,conversionDrops=0,nextLog=0;
    MelodyRecovery retry=new MelodyRecovery();
    try(PlaybackDemand demand=new PlaybackDemand(context,route)) {
      while(bridge.isAlive()&&!stopRequested(stopFile)) {
        long now=relayNow();
        long wake=demand.generation();
        sink.check(now);
        if(!gate.confirmActivation(stopFile)) {
          retry.reset();
          if(!state.equals(gate.mode.label)) {
            state=gate.mode.label;reportTransport(state);
          }
          if(stopRequested(stopFile))break;
          demand.awaitAfter(wake,500);
          continue;
        }
        PlaybackDemand.State wanted=demand.refresh();
        if(wanted!=PlaybackDemand.State.YES) {
          retry.reset();
          String phase=wanted==PlaybackDemand.State.NO?"standby_no_spatial_track":"standby_playback_unverified";
          if(!phase.equals(state)){state=phase;reportTransport(state);}
          demand.awaitChange(500);
          continue;
        }
        consumeReconnect(reconnectFile); // opening a fresh provider already fulfills the request
        state="standby_relay_waiting";
        reportTransport(state);
        // Discard previous timing/sequence, not the known neutral or native HID registration.
        converter.resetAfterTransportGap();
        MelodyRecovery.Attempt attempt=null;
        String loss="hello_error";
        boolean ownerReset=false,demandEnded=false;
        try(PoseRelayClient relay=PoseRelayClient.hello(context,route)) {
          loss="start_error";
          if(!relay.begin(!stopRequested(stopFile)&&gate.refresh(true)&&demand.refreshNow()==PlaybackDemand.State.YES)) {
            loss="start_rejected";
          } else {
            loss=null;
            attempt=new MelodyRecovery.Attempt(relayNow());
            long lastWritten=sink.written;
            long lastOutput=relayNow();
            boolean paused=false;
            PlaybackDemand.Gate demandGate=new PlaybackDemand.Gate();
            while(bridge.isAlive()&&!stopRequested(stopFile)&&gate.refreshForRelay()) {
              now=relayNow();
              sink.check(now);
              if(consumeReconnect(reconnectFile)){ownerReset=true;break;}
              loss="ipc_transport_error";
              if(!relay.tick(true,true))break;
              loss=null;
              PoseRelayProtocol.Frame frame=relay.takeLatest();
              PlaybackDemand.State evidence=demand.refresh();
              if(!demandGate.keep(evidence,now)){demandEnded=true;break;}
              if(!gate.active()||evidence!=PlaybackDemand.State.YES) {
                // Unknown is not authorization to publish. Keep only the leased
                // transport while checking again; drain rather than queue poses.
                if(!paused) {
                  paused=true;
                  state=!gate.active()?gate.mode.label:evidence==PlaybackDemand.State.NO
                      ?"standby_no_spatial_track":"standby_playback_unverified";
                  reportTransport(state);
                }
              } else {
                if(paused) {
                  paused=false;
                  converter.resetAfterTransportGap();
                  attempt=new MelodyRecovery.Attempt(now);
                  lastOutput=now;
                  lastWritten=sink.written;
                }
                if(frame!=null) {
                  attempt.fresh(now);count++;
                  byte[] report=converter.update(frame.quaternion(),frame.sequence,frame.elapsedNanos);
                  if(report==null)conversionDrops++;
                  else {
                    converted++;
                    sink.offer(report,now);
                  }
                }
                if(sink.written>lastWritten) {
                  lastWritten=sink.written;
                  lastOutput=now;
                  if(!"receiving_real_poses".equals(state)){
                    state="receiving_real_poses";reportTransport(state);
                  }
                }
                loss=attempt.timeout(now);
                if(loss!=null)break;
                if(attempt.frames>0 && now-lastOutput>=MelodyRecovery.STREAM_GAP_NS &&
                    !"pose_output_unavailable".equals(state)) {
                  state="pose_output_unavailable";reportTransport(state);
                }
              }
              if(now>=nextLog) {
                long age=frame==null?-1:TimeUnit.NANOSECONDS.toMillis(Math.max(0,now-frame.elapsedNanos));
                System.out.println("hvs_relay_real="+count+" reports_to_bridge="+sink.written+
                    " converted="+converted+" conversion_drops="+conversionDrops+
                    " sink_busy_drops="+sink.busyDrops+" last_raw_age_ms="+age);
                nextLog=now+TimeUnit.SECONDS.toNanos(10);
              }
              relay.awaitWork(100);
            }
          }
        } catch(MelodySinkFailure local) {
          // A local blocked/dead pipe must not be misdiagnosed as radio data loss.
          throw local;
        } catch(java.io.IOException unavailable) {
          // No raw-RFCOMM fallback even if authentication or policy rejects.
          if(loss==null)loss="ipc_transport_error";
        }
        if(stopRequested(stopFile)||!bridge.isAlive())break;
        if(demandEnded){System.out.println("hvs_demand=relay_paused");retry.reset();continue;}
        if(ownerReset){retry.reset();continue;}
        if(!gate.refresh(true)||demand.refresh()!=PlaybackDemand.State.YES){retry.reset();continue;}
        if(loss==null)loss="ipc_transport_end";
        long delay=retry.afterLoss(attempt!=null&&attempt.isHealthy());
        System.out.println("hvs_relay_outcome="+loss+
            " attempt_frames="+(attempt==null?0:attempt.frames)+
            " gap_ms="+(attempt==null?-1:attempt.ageMillis(relayNow()))+
            " retry_ms="+delay);
        state="waiting_in_backoff";
        reportTransport(state);
        long until=relayNow()+TimeUnit.MILLISECONDS.toNanos(delay);
        while(!stopRequested(stopFile)&&bridge.isAlive()&&gate.refresh(false)&&demand.refresh()==PlaybackDemand.State.YES) {
          if(reconnectFile.isFile())break; // next iteration consumes it at open
          long remaining=until-relayNow();
          if(remaining<=0)break;
          Thread.sleep(Math.min(125,Math.max(1,TimeUnit.NANOSECONDS.toMillis(remaining))));
        }
      }
    } catch(MelodySinkFailure failure) {
      System.out.println("hvs_relay_outcome="+(failure.getCause()==null?"bridge_output_stalled":"bridge_output_error"));
      throw failure;
    } finally {
      System.out.println("hvs_relay_end_real="+count+" reports_to_bridge="+sink.written);
      // A blocked Java pipe can hold its close monitor. Kill the child first
      // when a write is stuck so no late frame or blocked writer survives.
      if(sink.inFlight())bridge.destroyForcibly();
      sink.shutdown();
      if(!bridge.waitFor(350,TimeUnit.MILLISECONDS))bridge.destroyForcibly();
    }
  }

  /** At most one in-flight HID write: no growing queue and no stale replay. */
  static final class RelayNativeSink {
    private static final long LIMIT_NS=TimeUnit.SECONDS.toNanos(1);
    private final OutputStream output;
    private final ExecutorService writer=Executors.newSingleThreadExecutor(task->{
      Thread thread=new Thread(task,"freebuds-hid-writer");
      thread.setDaemon(true);return thread;
    });
    private Future<?> pending;
    private long offered;
    volatile long written;
    long busyDrops;
    RelayNativeSink(OutputStream output){this.output=output;}
    boolean inFlight(){return pending!=null&&!pending.isDone();}
    void check(long now) throws MelodySinkFailure, InterruptedException {
      if(pending==null)return;
      if(!pending.isDone()){
        if(now-offered>=LIMIT_NS)throw new MelodySinkFailure(null);
        return;
      }
      try{pending.get();}
      catch(ExecutionException failure){throw new MelodySinkFailure(failure.getCause());}
      pending=null;
    }
    void offer(byte[] report,long now) {
      if(pending!=null){busyDrops++;return;}
      offered=now;
      pending=writer.submit(()->{output.write(report);output.flush();written++;return null;});
    }
    void shutdown() {
      writer.shutdownNow();
      // If a write hasn't returned, its owner process is already being killed;
      // don't try to take the stream lock from the supervisor.
      if(!inFlight())try{output.close();}catch(java.io.IOException ignored){}
    }
  }

  private static long relayNow(){return android.os.SystemClock.elapsedRealtimeNanos();}

  static final class MelodySinkFailure extends java.io.IOException {
    MelodySinkFailure(Throwable cause){super(cause);}
  }

  /** Consumer retry policy: distinguish a radio pose drought from a dead IPC.
      Repeated short/empty attempts cannot repeatedly reset the retry budget. */
  static final class MelodyRecovery {
    private static final long[] DELAYS_MS={120,450,1100,2500,5000,8000};
    static final long STARTUP_NS=TimeUnit.MILLISECONDS.toNanos(1600);
    static final long STREAM_GAP_NS=TimeUnit.MILLISECONDS.toNanos(1150);
    private static final long HEALTHY_NS=TimeUnit.MILLISECONDS.toNanos(3000);
    private static final long HEALTHY_GAP_NS=TimeUnit.MILLISECONDS.toNanos(400);
    private static final int HEALTHY_FRAMES=30;
    private int failures;
    long afterLoss(boolean healthyBeforeLoss) {
      if(healthyBeforeLoss)reset();
      long next=DELAYS_MS[failures];
      if(failures<DELAYS_MS.length-1)failures++;
      return next;
    }
    void reset(){failures=0;}

    static final class Attempt {
      final long began;
      long last,streakStart;
      int frames,streakFrames;
      boolean healthy;
      Attempt(long now){began=now;}
      void fresh(long now) {
        if(frames==0||now-last>HEALTHY_GAP_NS){streakStart=now;streakFrames=0;}
        last=now;frames++;streakFrames++;
        if(streakFrames>=HEALTHY_FRAMES&&now-streakStart>=HEALTHY_NS)healthy=true;
      }
      String timeout(long now) {
        if(frames==0)return now-began>=STARTUP_NS?"startup_no_pose":null;
        return now-last>=STREAM_GAP_NS?"stream_stalled":null;
      }
      boolean isHealthy(){return healthy;}
      long ageMillis(long now){return TimeUnit.NANOSECONDS.toMillis(Math.max(0,now-(frames==0?began:last)));}
    }
  }

  private static void reportTransport(String phase) {
    System.out.println("hvs_transport="+phase);
  }

  private static final class SelectionRequired extends Exception {}

  enum NativeSelection {
    TRACKING("tracking_selected"), OFF("standby_spatial_off"), FIXED("standby_fixed"),
    OTHER_ROUTE("waiting_original_media"), COMMUNICATION("paused_communication"),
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
    private static final long UNCERTAIN_RETRY=TimeUnit.MILLISECONDS.toNanos(250);
    private static final long RETAIN_NS=TimeUnit.SECONDS.toNanos(2);
    private long nextRead,unknownSince;
    private boolean activationConfirmed, holdingUnknown;
    ModeGate(SelectionSource reader) { this.reader=reader; }
    boolean refresh(boolean force) { return refreshAt(System.nanoTime(),force); }
    boolean refreshAt(long now,boolean force) {
      if(!force&&nextRead!=0L&&now-nextRead<0)return active();
      NativeSelection previous=mode;
      try { mode=reader.read(); }
      catch(Exception | LinkageError ignored) { mode=NativeSelection.UNKNOWN; }
      if(mode==NativeSelection.UNKNOWN&&activationConfirmed) {
        if(previous!=NativeSelection.UNKNOWN){unknownSince=now;holdingUnknown=true;}
        if(!retainRelayAt(now)){activationConfirmed=false;holdingUnknown=false;}
      } else {
        holdingUnknown=false;
        if(!active())activationConfirmed=false;
      }
      nextRead=now+(active()?ACTIVE_INTERVAL:holdingUnknown?UNCERTAIN_RETRY:STANDBY_INTERVAL);
      return active();
    }
    boolean refreshForRelay() {
      long now=System.nanoTime();
      refreshAt(now,false);
      return retainRelayAt(now);
    }
    boolean retainRelayAt(long now) {
      return active() || (mode==NativeSelection.UNKNOWN && activationConfirmed &&
          holdingUnknown && now-unknownSince<RETAIN_NS);
    }
    boolean confirmActivation(File stop) throws InterruptedException {
      if(stopRequested(stop)||!refresh(false))return false;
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
      RouteDiagnostic.MediaRoute selection=RouteDiagnostic.observeMedia(audio,attr,route);
      if(selection==RouteDiagnostic.MediaRoute.OTHER)return NativeSelection.OTHER_ROUTE;
      if(selection!=RouteDiagnostic.MediaRoute.MATCHED)return NativeSelection.UNKNOWN;
      if(audio.getMode()!=AudioManager.MODE_NORMAL)return NativeSelection.COMMUNICATION;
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

  private interface CancelConnect { boolean cancelled() throws Exception; }

  // All RFCOMM sockets use this bounded opener under the process-wide radio
  // lease, regardless of whether the wire is carrying real HVS or a one-shot.
  private static boolean connectTransport(BluetoothSocket socket,ExecutorService worker,
      long timeoutMs,CancelConnect cancel) throws Exception {
    if(cancel.cancelled())return false;
    Future<?> open=worker.submit(()->{socket.connect(); return null;});
    long deadline=System.nanoTime()+TimeUnit.MILLISECONDS.toNanos(timeoutMs);
    try {
      while(!open.isDone()) {
        if(cancel.cancelled())return false;
        if(System.nanoTime()>=deadline)throw new TimeoutException("SPP connect");
        Thread.sleep(75);
      }
      open.get();
      return !cancel.cancelled();
    } catch(ExecutionException e) {
      if(e.getCause() instanceof SecurityException)throw (SecurityException)e.getCause();
      if(e.getCause() instanceof java.io.IOException)throw (java.io.IOException)e.getCause();
      throw e;
    }
  }

  private static final class AccessoryRoute {
    final Context context;
    final String route;
    AudioManager audio;
    Class<?> attr;
    long nextRead;
    boolean match;
    AccessoryRoute(Context context,String route){this.context=context;this.route=route;}
    boolean current(boolean force) {
      long now=android.os.SystemClock.elapsedRealtime();
      if(!force&&now<nextRead)return match;
      nextRead=now+750;
      try {
        if(context==null)return false;
        if(attr==null)attr=Class.forName("android.media.AudioDeviceAttributes");
        if(audio==null)audio=context.getSystemService(AudioManager.class);
        match=audio!=null&&audio.getMode()==AudioManager.MODE_NORMAL&&
            RouteDiagnostic.matchesCurrentMedia(audio,attr,route);
      } catch(Exception | LinkageError e) { match=false; }
      return match;
    }
  }

  /** Runs only for a live explicit request, never sends HVS start/stop, and
      closes its one SPP connection before head tracking can reacquire it. */
  private static void runAccessoryOnce(BluetoothDevice dev,AccessoryTransport.Mailbox mailbox,
      AccessoryRoute route,File stopFile) {
    if(stopRequested(stopFile))return;
    long now=android.os.SystemClock.elapsedRealtime();
    if(!mailbox.pending(now))return;
    AccessoryTransport.Request job=null;
    AccessoryTransport.Wire wire=null;
    ExecutorService worker=null;
    try {
      job=mailbox.claim(now);
      if(job==null)return;
      if(!route.current(true)) { mailbox.result(job,"error","route_unverified"); return; }
      final AccessoryTransport.Request req=job;
      worker=Executors.newSingleThreadExecutor(r->{Thread t=new Thread(r,"freebuds-accessory-rx");t.setDaemon(true);return t;});
      try(BluetoothSocket socket=dev.createRfcommSocketToServiceRecord(SPP)) {
        long budget=Math.min(AccessoryTransport.CONNECT_MS,req.deadline-android.os.SystemClock.elapsedRealtime());
        if(budget<=0 || !connectTransport(socket,worker,budget,()->stopRequested(stopFile)||
            android.os.SystemClock.elapsedRealtime()>=req.deadline||!route.current(false))||
            stopRequested(stopFile)||!route.current(true)) {
          mailbox.result(job,"error","route_or_request_expired");
          return;
        }
        wire=new AccessoryTransport.Wire(mailbox,job);
        final AccessoryTransport.Wire receiver=wire;
        Future<?> rx=worker.submit(()->{
          try {
            InputStream in=socket.getInputStream();
            byte[] buf=new byte[4096];
            Protocol.Parser parser=new Protocol.Parser(false);
            for(int n;(n=in.read(buf))>=0;) {
              parser.feed(buf,n);
              for(Protocol.AccessoryState state:parser.accessoryEvents)receiver.accept(state);
            }
          } catch(java.io.IOException ignored) {}
        });
        OutputStream out=socket.getOutputStream();
        do {
          if(stopRequested(stopFile)||!route.current(false)) {
            wire.close("route_changed");
            return;
          }
          boolean active=wire.tick(out,android.os.SystemClock.elapsedRealtime(),false,
              ()->!stopRequested(stopFile)&&route.current(true));
          if(!active)return;
          if(rx.isDone()) {wire.close("transport_ended");return;}
          Thread.sleep(65);
        } while(wire.inFlight());
      }
    } catch(Exception error) {
      try {
        if(wire!=null)wire.close("transport_failed");
        else mailbox.result(job,"error",error instanceof TimeoutException?"connect_timeout":"transport_failed");
      } catch(java.io.IOException ignored) {}
    } finally {
      if(worker!=null){
        worker.shutdownNow();
        try {worker.awaitTermination(750,TimeUnit.MILLISECONDS);}
        catch(InterruptedException stopped){Thread.currentThread().interrupt();}
      }
      if(job!=null)mailbox.nextAccessoryWindow=android.os.SystemClock.elapsedRealtime()+AccessoryTransport.WINDOW_GAP_MS;
    }
  }

  private static boolean runTransport(BluetoothDevice dev,String[] a,String identityAddress,
      File stopFile,NativePoseReport converter,AtomicReference<Process> bridgeRef,
      AtomicBoolean healthy,boolean probe,boolean capture,boolean quickRetry,long deadline,File reconnectFile,AtomicBoolean ownerReset,ModeGate gate,AccessoryTransport.Mailbox mailbox,AccessoryRoute accessoryRoute) throws Exception {
    if(gate!=null&&!gate.refresh(true))return false;
    ExecutorService worker=Executors.newSingleThreadExecutor(r->{Thread t=new Thread(r);t.setDaemon(true);return t;});
    try(BluetoothSocket sock=dev.createRfcommSocketToServiceRecord(SPP)) {
      try {
        if(!connectTransport(sock,worker,quickRetry?4000:12000,()->{
          if(System.nanoTime()>=deadline||stopRequested(stopFile)||
              (gate!=null&&!gate.refresh(false))) return true;
          if(consumeReconnect(reconnectFile)){ownerReset.set(true);return true;}
          return false;
        })) return ownerReset.get();
      } catch(TimeoutException e) { throw e; }
      if(stopRequested(stopFile)||(gate!=null&&!gate.refresh(true))) return false;
      System.out.println("spp_connected=true");
      if(probe) return false;
      {
        HvsSession trial=new HvsSession();
        if(!capture) System.out.println("neutral_initialization=waiting_for_still_pose");
        OutputStream out=sock.getOutputStream();
        AccessoryTransport.Wire wire=mailbox==null?null:new AccessoryTransport.Wire(mailbox,null);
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
              if(wire!=null)for(Protocol.AccessoryState state:p.accessoryEvents)wire.accept(state);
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
            if(wire!=null)wire.tick(out,android.os.SystemClock.elapsedRealtime(),true,
                ()->!stopRequested(stopFile)&&accessoryRoute.current(true));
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
          if(wire!=null)wire.close("transport_ended");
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

/** Root-private, single-slot bridge between WebUI callers and the enrolled radio owner. */
final class AccessoryTransport {
  static final String STATE="/data/adb/freebuds_hvs_webui";
  static final class RadioLease implements AutoCloseable {
    final java.io.RandomAccessFile file;
    final java.nio.channels.FileLock lock;
    RadioLease(File state) throws java.io.IOException {
      file=new java.io.RandomAccessFile(new File(state,"accessory.rfcomm.lock"),"rw");
      java.nio.channels.FileLock acquired=null;
      try { acquired=file.getChannel().tryLock(); }
      catch(java.nio.channels.OverlappingFileLockException busy) {}
      catch(java.io.IOException failure){file.close();throw failure;}
      lock=acquired;
    }
    boolean acquired(){return lock!=null;}
    @Override public void close() throws java.io.IOException {
      try { if(lock!=null)lock.release(); }
      finally {file.close();}
    }
  }
  static final int CONNECT_MS=4200, REPLY_MS=2200, AFTER_SET_MS=150, WINDOW_GAP_MS=1200;
  private static final int MAX_REQUEST=192, MAX_STATE=1024, CONTROL_REFRESH_REPLY_MS=900;
  private static final String[] CONTROLS={"wear","dual","game","quality","eq"};
  private static final String[] CONTROL_KEYS={"wear_detection","dual_connect","game_low_latency","high_quality","eq_preset"};
  private static int controlIndex(String key) {
    for(int i=0;i<CONTROLS.length;i++)if(CONTROLS[i].equals(key))return i;
    return -1;
  }

  static final class Request {
    final String token, op;
    final int requested;
    final long deadline;
    Request(String token, String op, int requested, long deadline) {
      this.token=token; this.op=op; this.requested=requested; this.deadline=deadline;
    }
    static Request parse(String line, String route, long now) {
      String[] w=line.trim().split(" ");
      if(w.length!=5||!w[0].matches("[A-Za-z0-9]{8,64}")||
          !w[1].matches("[0-9]{1,15}")||!route.equalsIgnoreCase(w[2]))return null;
      long deadline=Long.parseLong(w[1]);
      if(deadline<=now||deadline-now>25000L)return null;
      int value;
      switch(w[3]) {
        case "refresh": if(!"-".equals(w[4]))return null; value=-1; break;
        case "anc": if("off".equals(w[4]))value=0;
                    else if("anc".equals(w[4]))value=1;
                    else if("transparency".equals(w[4]))value=2;
                    else return null; break;
        case "level": if(!w[4].matches("[0-3]"))return null; value=w[4].charAt(0)-'0'; break;
        case "wear": case "dual": case "game": case "quality":
          if("on".equals(w[4])||"1".equals(w[4]))value=1;
          else if("off".equals(w[4])||"0".equals(w[4]))value=0;
          else return null; break;
        case "eq": if(!w[4].matches("[1239]"))return null; value=w[4].charAt(0)-'0'; break;
        default: return null;
      }
      return new Request(w[0],w[3],value,deadline);
    }
  }

  static final class Mailbox {
    final java.nio.file.Path dir;
    final String route;
    final Cache cache;
    long nextAccessoryWindow;
    Mailbox(File state, String route) {
      this.dir=state.toPath(); this.route=route;
      this.cache=new Cache(this);
    }
    private java.nio.file.Path path(String s) { return dir.resolve(s); }
    boolean pending(long now) {
      return now>=nextAccessoryWindow&&java.nio.file.Files.isRegularFile(path("accessory.request"),
          java.nio.file.LinkOption.NOFOLLOW_LINKS);
    }
    void announce() throws java.io.IOException { put("accessory.owner","ready\n"); }
    void withdraw() {
      try { java.nio.file.Files.deleteIfExists(path("accessory.owner")); }
      catch(java.io.IOException ignored) {}
    }
    String get(String file, int limit) throws java.io.IOException {
      java.nio.file.Path p=path(file);
      if(!java.nio.file.Files.isRegularFile(p,java.nio.file.LinkOption.NOFOLLOW_LINKS)||
          java.nio.file.Files.size(p)>limit)return "";
      return new String(java.nio.file.Files.readAllBytes(p),java.nio.charset.StandardCharsets.US_ASCII);
    }
    void put(String file, String value) throws java.io.IOException {
      java.nio.file.Path tmp=java.nio.file.Files.createTempFile(dir,".accessory-",".tmp");
      try {
        java.nio.file.Files.write(tmp,value.getBytes(java.nio.charset.StandardCharsets.US_ASCII));
        java.nio.file.Files.move(tmp,path(file),java.nio.file.StandardCopyOption.ATOMIC_MOVE,
            java.nio.file.StandardCopyOption.REPLACE_EXISTING);
      } finally { java.nio.file.Files.deleteIfExists(tmp); }
    }
    Request claim(long now) throws java.io.IOException {
      java.nio.file.Path original=path("accessory.request"), claimed=path("accessory.claim");
      try {
        java.nio.file.Files.move(original,claimed,java.nio.file.StandardCopyOption.ATOMIC_MOVE,
            java.nio.file.StandardCopyOption.REPLACE_EXISTING);
      } catch(java.nio.file.NoSuchFileException skipped) { return null; }
      try { return Request.parse(get("accessory.claim",MAX_REQUEST),route,now); }
      finally { java.nio.file.Files.deleteIfExists(claimed); }
    }
    void result(Request req,String result,String reason) throws java.io.IOException {
      if(req==null)return;
      put("accessory.result","accessory_token="+req.token+"\naccessory_result="+result+
          "\naccessory_error="+reason+"\n");
    }
  }

  /** Keep cached state typed and route bound. In particular absent case/charge fields
      are not synthesized by polling Android or represented as zero. */
  static final class Cache {
    final Mailbox m;
    int mode=-1, level=-1;
    final int[] battery={-1,-1,-1}, charging={-1,-1,-1};
    final int[] controls={-1,-1,-1,-1,-1};
    int[] eqPresets=null;
    long batteryTime, ancTime, controlsTime;
    boolean dirty;
    Cache(Mailbox m) {
      this.m=m;
      try {
        String[] rows=m.get("accessory.state",MAX_STATE).split("\n");
        if(rows.length==0||!rows[0].equals("accessory_route="+m.route))return;
        for(int i=1;i<rows.length;i++){
          String[] kv=rows[i].split("=",2);
          if(kv.length!=2)continue;
          if("eq_supported".equals(kv[0])&&kv[1].matches("[0-9]{1,3}(,[0-9]{1,3}){0,31}")) {
            String[] presets=kv[1].split(",");
            eqPresets=new int[presets.length];
            for(int j=0;j<presets.length;j++)eqPresets[j]=Integer.parseInt(presets[j]);
            continue;
          }
          if(!kv[1].matches("[0-9]{1,15}"))continue;
          long v=Long.parseLong(kv[1]);
          switch(kv[0]) {
            case "anc_mode": if(v<=2)mode=(int)v; break;
            case "anc_level": if(v<=3)level=(int)v; break;
            case "anc_sample_elapsed_ms": ancTime=v; break;
            case "controls_sample_elapsed_ms": controlsTime=v; break;
            case "wear_detection": if(v<=1)controls[0]=(int)v; break;
            case "dual_connect": if(v<=1)controls[1]=(int)v; break;
            case "game_low_latency": if(v<=1)controls[2]=(int)v; break;
            case "high_quality": if(v<=1)controls[3]=(int)v; break;
            case "eq_preset": if(v<=255)controls[4]=(int)v; break;
            case "battery_sample_elapsed_ms": batteryTime=v; break;
            case "battery_left": if(v<=100)battery[0]=(int)v; break;
            case "battery_right": if(v<=100)battery[1]=(int)v; break;
            case "battery_case": if(v<=100)battery[2]=(int)v; break;
            case "charging_left": if(v<=1)charging[0]=(int)v; break;
            case "charging_right": if(v<=1)charging[1]=(int)v; break;
            case "charging_case": if(v<=1)charging[2]=(int)v; break;
          }
        }
      } catch(java.io.IOException ignored) {}
    }
    private boolean assign(int[] values,int[] input,int cap) {
      boolean have=false;
      if(input!=null)for(int i=0;i<Math.min(3,input.length);i++){
        values[i]=input[i]>=0&&input[i]<=cap?input[i]:-1;have=true;
      }
      return have;
    }
    void observe(Protocol.AccessoryState event,long now) {
      if(event.service==1) {
        boolean have=assign(battery,event.battery,100)|assign(charging,event.charging,1);
        if(have){batteryTime=now;dirty=true;}
      } else if(event.service==0x2b&&event.command==0x2a&&event.ancMode>=0) {
        mode=event.ancMode;
        if(event.ancLevel>=0)level=event.ancLevel;
        ancTime=now;dirty=true;
      } else if(event.service==0x2b) {
        for(int i=0;i<CONTROLS.length;i++){
          if(event.command!=Protocol.accessoryControlReplyCommand(CONTROLS[i]))continue;
          if(event.controlValue>=0)controls[i]=event.controlValue;
          if(i==4&&event.supportedPresets!=null)eqPresets=event.supportedPresets.clone();
          if(event.controlValue>=0||event.supportedPresets!=null){controlsTime=now;dirty=true;}
          break;
        }
      }
    }
    private void line(StringBuilder b, String k, long v) {
      if(v>=0)b.append(k).append('=').append(v).append('\n');
    }
    void refreshFile() throws java.io.IOException {
      if(!dirty)return;
      StringBuilder b=new StringBuilder("accessory_route=").append(m.route).append('\n');
      if(batteryTime>0)line(b,"battery_sample_elapsed_ms",batteryTime);
      if(ancTime>0)line(b,"anc_sample_elapsed_ms",ancTime);
      if(controlsTime>0)line(b,"controls_sample_elapsed_ms",controlsTime);
      line(b,"anc_mode",mode); line(b,"anc_level",level);
      for(int i=0;i<CONTROLS.length;i++)line(b,CONTROL_KEYS[i],controls[i]);
      if(eqPresets!=null&&eqPresets.length>0){
        b.append("eq_supported=");
        for(int i=0;i<eqPresets.length;i++){if(i>0)b.append(',');b.append(eqPresets[i]);}
        b.append('\n');
      }
      String[] labels={"left","right","case"};
      for(int i=0;i<3;i++){line(b,"battery_"+labels[i],battery[i]);line(b,"charging_"+labels[i],charging[i]);}
      m.put("accessory.state",b.toString());
      dirty=false;
    }
  }

  /** One instance per open socket. The only transmitter is its Java owner thread.
      The existing HVS reader dispatches CRC-checked accessory events into this state. */
  static final class Wire {
    private static final int BATTERY=1, ANC_READ=2, LEVEL_PRECHECK=3, SET=4, SET_READBACK=5,
        CONTROL_REFRESH=6, CONTROL_PREFLIGHT=7;
    final Mailbox m;
    final java.util.ArrayDeque<Protocol.AccessoryState> inbox=new java.util.ArrayDeque<>();
    private Request job;
    private int phase, refreshIndex, controlsOK;
    private long tickAt;
    private boolean waiting, batteryOK, ancOK;
    Wire(Mailbox m,Request job) {
      this.m=m; this.job=job;
      if(job!=null)start(job);
    }
    synchronized void accept(Protocol.AccessoryState state) {
      if(inbox.size()==32)inbox.removeFirst();
      inbox.addLast(state);
    }
    private synchronized Protocol.AccessoryState pop() { return inbox.pollFirst(); }
    private void start(Request req) {
      job=req; waiting=false; batteryOK=false; ancOK=false; tickAt=0; refreshIndex=0; controlsOK=0;
      phase="refresh".equals(job.op)?BATTERY:controlIndex(job.op)>=0?CONTROL_PREFLIGHT:LEVEL_PRECHECK;
    }
    boolean inFlight() { return job!=null; }
    private boolean matchesControl(Protocol.AccessoryState event,String key) {
      return event.service==0x2b&&event.command==Protocol.accessoryControlReplyCommand(key);
    }
    private static boolean supports(int[] ids,int value) {
      if(ids!=null)for(int id:ids)if(id==value)return true;
      return false;
    }
    private void nextControl() {
      if(++refreshIndex>=CONTROLS.length) {
        boolean full=batteryOK&&ancOK&&controlsOK==CONTROLS.length;
        boolean any=batteryOK||ancOK||controlsOK>0;
        finish(full?"verified":any?"partial":"error",full?"none":"some_states_unavailable");
      } else {waiting=false;tickAt=0;}
    }
    boolean tick(OutputStream out,long now,boolean acceptQueue,java.util.function.BooleanSupplier ownRoute)
        throws java.io.IOException {
      if(job==null&&acceptQueue&&m.pending(now)){
        try {Request req=m.claim(now);if(req!=null)start(req);}
        catch(java.io.IOException ignored) {}
      }
      Protocol.AccessoryState ev;
      while((ev=pop())!=null) {
        m.cache.observe(ev,now);
        if(job==null||!waiting||now>=job.deadline)continue;
        if(phase==BATTERY&&ev.service==1&&ev.command==8&&ev.battery!=null&&
            java.util.Arrays.stream(ev.battery).anyMatch(v->v>=0)) {
          batteryOK=true; phase=ANC_READ; waiting=false; tickAt=0;
        } else if(phase==CONTROL_REFRESH&&matchesControl(ev,CONTROLS[refreshIndex])&&ev.controlValue>=0) {
          controlsOK++;
          nextControl();
        } else if(phase==CONTROL_PREFLIGHT&&matchesControl(ev,job.op)) {
          if("eq".equals(job.op)&&!supports(ev.supportedPresets,job.requested))
            finish("error","eq_preset_unavailable");
          else if(ev.controlValue<0)continue; // no positive feature state yet
          else if(ev.controlValue==job.requested)finish("verified","none");
          else {phase=SET;waiting=false;tickAt=0;}
        } else if(phase==SET_READBACK&&controlIndex(job.op)>=0&&matchesControl(ev,job.op)) {
          if(ev.controlValue==job.requested)finish("verified","none");
        } else if(ev.service==0x2b&&ev.command==0x2a) {
          if(phase==ANC_READ){ancOK=true;phase=CONTROL_REFRESH;waiting=false;tickAt=0;}
          else if(phase==LEVEL_PRECHECK) {
            if("level".equals(job.op)&&ev.ancMode!=1)finish("error","anc_not_enabled");
            else if("level".equals(job.op)&&ev.ancLevel<0)continue;
            else if(("anc".equals(job.op)?ev.ancMode:ev.ancLevel)==job.requested)
              finish("verified","none");
            else {phase=SET;waiting=false;tickAt=0;}
          } else if(phase==SET_READBACK&&controlIndex(job.op)<0) {
            boolean equal="anc".equals(job.op)?ev.ancMode==job.requested:
                ev.ancMode==1&&ev.ancLevel==job.requested;
            if(equal)finish("verified","none");
          }
        }
      }
      persistCache();
      if(job==null)return false;
      if(now>=job.deadline){finish("error","request_expired");return false;}
      if(waiting&&now>=tickAt) {
        if(phase==BATTERY){phase=ANC_READ;waiting=false;}
        else if(phase==ANC_READ){phase=CONTROL_REFRESH;waiting=false;}
        else if(phase==CONTROL_REFRESH){nextControl();if(job==null)return false;}
        else {finish("error",phase==SET_READBACK?"readback_unconfirmed":"reply_timeout"); return false;}
      }
      if(waiting||now<tickAt)return true;
      // Check the bound route again just before a real command, not only at
      // socket-open time or on an older cached route observation.
      if(!ownRoute.getAsBoolean()){close("route_changed");return false;}
      byte[] command;
      switch(phase) {
        case BATTERY: command=Protocol.accessoryQuery(true); break;
        case ANC_READ: case LEVEL_PRECHECK: command=Protocol.accessoryQuery(false); break;
        case CONTROL_REFRESH: command=Protocol.accessoryControlQuery(CONTROLS[refreshIndex]); break;
        case CONTROL_PREFLIGHT: command=Protocol.accessoryControlQuery(job.op); break;
        case SET_READBACK:
          command=controlIndex(job.op)>=0?Protocol.accessoryControlQuery(job.op):Protocol.accessoryQuery(false); break;
        case SET:
          command="anc".equals(job.op)?Protocol.ancSetMode(job.requested):
              "level".equals(job.op)?Protocol.ancSetLevel(job.requested):Protocol.accessoryControlSet(job.op,job.requested);
          break;
        default: throw new IllegalStateException();
      }
      out.write(command); out.flush();
      if(phase==SET){phase=SET_READBACK;tickAt=now+AFTER_SET_MS;}
      else {waiting=true;tickAt=now+(phase==CONTROL_REFRESH?CONTROL_REFRESH_REPLY_MS:REPLY_MS);}
      return true;
    }
    void close(String reason) {
      if(job!=null)finish(batteryOK||ancOK||controlsOK>0?"partial":"error",reason);
    }
    private void persistCache() {
      try {m.cache.refreshFile();} catch(java.io.IOException ignored) {}
    }
    private void finish(String result,String reason) {
      Request complete=job;
      job=null;waiting=false;
      persistCache();
      try {m.result(complete,result,reason);} catch(java.io.IOException ignored) {}
    }
  }
}

