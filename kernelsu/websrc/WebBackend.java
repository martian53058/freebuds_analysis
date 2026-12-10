package org.freebuds.research;
import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothSocket;
import java.io.File;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.IOException;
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
    new Thread(()->{
      try { run(args); System.exit(0); } catch (Throwable e) {
        System.out.println("backend_error="+e.getClass().getSimpleName());
        if(e instanceof SecurityException) System.out.println("Bluetooth permission/attribution rejected; no permissions were changed");
        System.exit(2);
      }
    },"freebuds-web-session").start();
    android.os.Looper.loop();
  }
  private static void run(String[] a) throws Exception {
    boolean probe=a.length==2&&a[0].equals("probe");
    boolean identify=a.length==2&&a[0].equals("identify");
    boolean reconnect=a.length==2&&a[0].equals("reconnect");
    boolean capture=a.length==3&&a[0].equals("capture");
    boolean start=(a.length==8||a.length==9)&&a[0].equals("start");
    if((!probe&&!identify&&!reconnect&&!capture&&!start)||!NativePoseReport.validAddress(a[1])) throw new IllegalArgumentException();
    int durationSeconds=a.length==9?Integer.parseInt(a[8]):30;
    if(durationSeconds!=30&&durationSeconds!=300) throw new IllegalArgumentException();
    NativePoseReport converter=(probe||capture||identify||reconnect)?null:new NativePoseReport(new int[]{Integer.parseInt(a[2]),Integer.parseInt(a[3]),Integer.parseInt(a[4])},a[5].equals("inverse"));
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
          boolean accepted=Integer.valueOf(0).equals(status);
          System.out.println("reconnect_accepted="+accepted);
          if(accepted) {
            long reconnectDeadline=System.nanoTime()+10_000_000_000L;
            while(!Boolean.TRUE.equals(connected.invoke(dev))&&System.nanoTime()<reconnectDeadline)
              Thread.sleep(200);
            System.out.println("reconnect_connected="+Boolean.TRUE.equals(connected.invoke(dev)));
          }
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
    ExecutorService worker=Executors.newSingleThreadExecutor(r->{Thread t=new Thread(r);t.setDaemon(true);return t;});
    try(BluetoothSocket sock=dev.createRfcommSocketToServiceRecord(SPP)) {
      Future<?> open=worker.submit(()->{sock.connect();return null;});
      try {open.get(12,TimeUnit.SECONDS);} catch(ExecutionException e) {
        if(e.getCause() instanceof SecurityException) throw (SecurityException)e.getCause(); throw e;
      }
      System.out.println("spp_connected=true");
      if(probe) return;
      File stopFile=new File(a[capture?2:7]);
      AtomicReference<Process> bridgeRef=new AtomicReference<>();
      try {
        HvsSession trial=new HvsSession();
        OutputStream out=sock.getOutputStream();
        trial.begin();
        long begin=System.nanoTime();
        long deadline=begin+TimeUnit.SECONDS.toNanos(durationSeconds);
        long initialPoseDeadline=begin+TimeUnit.SECONDS.toNanos(12);
        AtomicBoolean stopping=new AtomicBoolean(false);
        AtomicReference<Throwable> readerProblem=new AtomicReference<>();
        AtomicLong forwarded=new AtomicLong();
        AtomicLong bridgeStarts=new AtomicLong();
        Future<?> reader=worker.submit(()->{
          try {
            InputStream in=sock.getInputStream(); byte[] buf=new byte[4096];
            Protocol.Parser p=new Protocol.Parser();
            for(int n;(n=in.read(buf))>=0;) {
              p.feed(buf,n);
              for(Protocol.HvsEvent e:p.hvsEvents){
                long receivedNanos=System.nanoTime();
                synchronized(trial) {
                  if(e.ack!=null) { trial.ack(e.ack); }
                  else if(!stopping.get()&&trial.pose(e.pose,receivedNanos/1000000L)&&System.nanoTime()-receivedNanos<=500000000L) {
                    byte[] report=converter==null?null:converter.update(e.pose.values,e.pose.seq(),receivedNanos);
                    if(report!=null) {
                      Process bridge=bridgeRef.get();
                      if(bridge==null || !bridge.isAlive()) {
                        if(bridge!=null) {
                          int exit=bridge.exitValue();
                          System.out.println("native_bridge_exit_code="+exit);
                          if(exit!=5) throw new IllegalStateException("native bridge exited unexpectedly: "+exit);
                          System.out.println("native_bridge_restart=idle_timeout");
                        }
                        bridge=new ProcessBuilder(a[6],identityAddress).redirectErrorStream(true).start();
                        bridgeRef.set(bridge);
                        bridgeStarts.incrementAndGet();
                        copyBridgeDiagnostics(bridge);
                      }
                      if(bridge.isAlive()) {
                        try {
                          OutputStream nativeInput=bridge.getOutputStream();
                          nativeInput.write(report);
                          // Process pipes are buffered in ART; a 14-byte frame
                          // must be flushed or it never reaches UHID in time.
                          nativeInput.flush();
                          forwarded.incrementAndGet();
                        } catch(IOException pipeError) {
                          if(!bridge.isAlive()&&bridge.exitValue()==5) {
                            bridgeRef.compareAndSet(bridge,null);
                            System.out.println("native_bridge_restart=idle_timeout");
                          } else {
                            throw pipeError;
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }catch(Throwable e){readerProblem.set(e);}
        });
        boolean attempted=false;
        try {
          if(stopFile.isFile())return;
          attempted=true;out.write(Protocol.hvsControl(true));out.flush();
          while(System.nanoTime()<deadline&&!stopFile.isFile()&&!reader.isDone()) {
            Process activeBridge=bridgeRef.get();
            if(activeBridge!=null&&!activeBridge.isAlive()&&activeBridge.exitValue()!=5) {
              System.out.println("native_bridge_stopped=exit_"+activeBridge.exitValue());
              break;
            }
            if(!capture&&System.nanoTime()>=initialPoseDeadline&&bridgeRef.get()==null) {
              System.out.println("No valid live pose received; stopping");
              break;
            }
            synchronized(trial){if(trial.phase==HvsSession.Phase.REJECTED)break;}
            Thread.sleep(100);
          }
        }finally{
          stopping.set(true);
          if(attempted) {
            synchronized(trial){trial.stop();}
            try{out.write(Protocol.hvsControl(false));out.flush();Thread.sleep(450);}
            catch(Exception e){System.out.println("stop_delivery_unconfirmed");}
          }
          synchronized(trial){
            System.out.println("hvs_frames="+trial.frames+" observed_hz="+String.format(java.util.Locale.ROOT,"%.1f",trial.rate())+
                " start_ack="+trial.startAck+" stop_ack_candidate="+trial.stopAck+
                " advancing="+trial.advancing+" missing="+trial.missing+" duplicate="+trial.duplicate+
                " reordered="+trial.reordered+" invalid_norm="+trial.invalidNorm+
                " reports_to_bridge="+forwarded.get()+" bridge_starts="+bridgeStarts.get());
          }
          if(readerProblem.get()!=null)System.out.println("reader_error="+readerProblem.get().getClass().getSimpleName());
        }
      }finally{
        Process bridge=bridgeRef.get();
        if(bridge!=null){
        try{bridge.getOutputStream().close();}catch(Exception ignored){}
        bridge.destroy();
        }
      }
    }finally{worker.shutdownNow();}
  }
  private static void copyBridgeDiagnostics(Process bridge) {
    Thread diagnostics=new Thread(()->{
      try(java.io.BufferedReader b=new java.io.BufferedReader(new java.io.InputStreamReader(bridge.getInputStream()))) {
        String line; while((line=b.readLine())!=null) System.out.println("bridge: "+line);
      }catch(Exception ignored){}
    },"freebuds-hid-diagnostics");
    diagnostics.setDaemon(true); diagnostics.start();
  }
}
