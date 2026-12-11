package org.freebuds.research;

import android.content.Context;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.media.AudioAttributes;
import android.media.AudioDeviceInfo;
import android.media.AudioManager;
import android.net.Credentials;
import android.net.LocalSocket;
import android.net.LocalSocketAddress;
import android.os.Looper;
import android.os.SystemClock;
import java.io.Closeable;
import java.io.DataInputStream;
import java.io.DataOutputStream;
import java.io.IOException;
import java.security.SecureRandom;
import java.util.List;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicReference;

/** Optional client only. Not reached by normal v0.5.4 service setup.
 * No BluetoothDevice/BluetoothSocket or fallback raw transport exists here. */
public final class PoseRelayClient implements Closeable {
  public static final String ENDPOINT="com.oplus.melody.hvs.relay.v1";
  private static final String HOST_PACKAGE="com.oplus.melody";
  private static final int HANDSHAKE_MS=1800, ACK_MS=1200, STOP_MS=350;

  private final LocalSocket socket;
  private final DataInputStream input;
  private final DataOutputStream output;
  private final PoseRelayProtocol.Consumer state;
  private final PoseRelayProtocol.Frame startFrame;
  private final OwnerMailbox mailbox=new OwnerMailbox();
  private final AtomicReference<Exception> readerFailure=new AtomicReference<>();
  private final CountDownLatch stopAck=new CountDownLatch(1);
  private boolean requestedStart;
  private volatile boolean closed, running;
  private final Object txLock=new Object();
  private volatile boolean closing;
  private volatile boolean confirmedStop;
  private volatile long ownerTickNanos;
  private volatile Thread renewer;
  private static final long OWNER_QUIET_NS=2*PoseRelayProtocol.RENEW_NANOS;
  private final Context context;
  private final String route;

  private PoseRelayClient(LocalSocket socket,DataInputStream input,DataOutputStream output,
      PoseRelayProtocol.Consumer state,PoseRelayProtocol.Frame startFrame,Context ctx,String route) {
    this.socket=socket;this.input=input;this.output=output;this.state=state;
    this.startFrame=startFrame;this.context=ctx;this.route=route;
  }

  static int expectedHostUid(Context context) throws IOException {
    try {
      PackageManager pm=context.getPackageManager();
      android.content.pm.PackageInfo pkg=pm.getPackageInfo(HOST_PACKAGE,PackageManager.GET_SIGNING_CERTIFICATES);
      ApplicationInfo app=pkg.applicationInfo;
      android.content.pm.Signature[] signers=pkg.signingInfo==null?null:pkg.signingInfo.getApkContentsSigners();
      if(app==null||!HOST_PACKAGE.equals(app.packageName)||!app.enabled||app.uid<10000||
          signers==null||signers.length!=1)
        throw new IOException("Wireless Earphones app unavailable");
      byte[] digest=java.security.MessageDigest.getInstance("SHA-256").digest(signers[0].toByteArray());
      StringBuilder hex=new StringBuilder(64);
      for(byte b:digest)hex.append(String.format(java.util.Locale.ROOT,"%02x",b&255));
      if(!"c9305ee38a28e5ee0e469b7f66164af4dc680d6141b8f56a090e6de25578b651".contentEquals(hex))
        throw new IOException("Wireless Earphones app signer not trusted");
      return app.uid;
    } catch(PackageManager.NameNotFoundException|SecurityException|java.security.NoSuchAlgorithmException e) {
      throw new IOException("Original Wireless Earphones package not available",e);
    }
  }

  private static boolean exactMediaRoute(Context context,String address) throws IOException {
    try {
      AudioManager audio=context.getSystemService(AudioManager.class);
      if(audio==null||audio.getMode()!=AudioManager.MODE_NORMAL)return false;
      AudioAttributes attr=new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).build();
      Object routed=AudioManager.class.getMethod("getDevicesForAttributes",AudioAttributes.class)
          .invoke(audio,attr);
      if(!(routed instanceof List)||((List<?>)routed).size()!=1)return false;
      Object current=((List<?>)routed).get(0);
      Class<?> device=Class.forName("android.media.AudioDeviceAttributes");
      return ((Integer)device.getMethod("getType").invoke(current))==AudioDeviceInfo.TYPE_BLUETOOTH_A2DP&&
          address.equalsIgnoreCase((String)device.getMethod("getAddress").invoke(current));
    } catch(ReflectiveOperationException|RuntimeException e) {
      throw new IOException("Unable to verify enrolled media route",e);
    }
  }

  /** HELLO only; does not request a radio open or HVS start. The caller must
      separately prove native head tracking is selected before begin(). */
  public static PoseRelayClient hello(Context context,String address) throws IOException {
    byte[] route=PoseRelayProtocol.parseRoute(address);
    int uid=expectedHostUid(context);
    if(!exactMediaRoute(context,address))throw new IOException("Enrolled media route unavailable");
    LocalSocket s=new LocalSocket();
    CountDownLatch finished=new CountDownLatch(1);
    deadline(s,finished,HANDSHAKE_MS);
    boolean ok=false;
    try {
      s.connect(new LocalSocketAddress(ENDPOINT,LocalSocketAddress.Namespace.ABSTRACT));
      Credentials peer=s.getPeerCredentials();
      PoseRelayProtocol.requirePeer(peer==null?-1:peer.getUid(),uid);
      if(!exactMediaRoute(context,address))throw new IOException("Enrolled media route changed");
      s.setSoTimeout(ACK_MS);
      DataInputStream in=new DataInputStream(s.getInputStream());
      DataOutputStream out=new DataOutputStream(s.getOutputStream());
      SecureRandom random=new SecureRandom();
      long nonce;
      do {nonce=random.nextLong();}while(nonce==0);
      PoseRelayProtocol.Consumer machine=new PoseRelayProtocol.Consumer(nonce,route);
      PoseRelayProtocol.write(out,machine.hello());
      PoseRelayProtocol.Frame start=machine.start(PoseRelayProtocol.read(in));
      ok=true;
      return new PoseRelayClient(s,in,out,machine,start,context,address);
    } finally {
      finished.countDown();
      if(!ok)quietClose(s);
    }
  }

  /** Single owner thread; do not begin unless the validated native selector
      is world-relative head tracking. A false/rejected mode never opens HVS. */
  public boolean begin(boolean headTrackingSelected) throws IOException {
    if(closed||requestedStart||!headTrackingSelected)return false;
    if(!exactMediaRoute(context,route))return false;
    requestedStart=true;
    CountDownLatch finished=new CountDownLatch(1);
    deadline(socket,finished,ACK_MS);
    boolean ok=false;
    try {
      PoseRelayProtocol.write(output,startFrame);
      synchronized(state){running=state.startConfirmed(PoseRelayProtocol.read(input));}
      if(!running)return false;
      socket.setSoTimeout(0); // one designated RX owner from here
      ownerTickNanos=SystemClock.elapsedRealtimeNanos();
      Thread rx=new Thread(this::readLoop,"freebuds-relay-rx");
      rx.setDaemon(true);
      rx.start();
      Thread renew=new Thread(this::renewLoop,"freebuds-relay-renew");
      renew.setDaemon(true);
      renewer=renew;
      renew.start();
      ok=true;
      return true;
    } finally {
      finished.countDown();
      if(!ok)close();
    }
  }

  private void readLoop() {
    try {
      while(!Thread.currentThread().isInterrupted()) {
        PoseRelayProtocol.Frame f=PoseRelayProtocol.read(input);
        synchronized(state) {
          if(f.kind==PoseRelayProtocol.STOP_ACK&&closing) {
            confirmedStop=state.stopConfirmed(f);
            break;
          }
          if(f.kind!=PoseRelayProtocol.POSE)throw new IOException("Unexpected relay response");
          if(!closing&&state.acceptPose(f,SystemClock.elapsedRealtimeNanos()))mailbox.offer(f);
        }
      }
    } catch(IOException|RuntimeException e) {if(!closing)rememberFailure(e);}
    finally {stopAck.countDown();}
  }

  /** Call from the existing mode check loop, not a new ambient poller.
      Actual renderer inactivity alone is not user selection. */
  public boolean tick(boolean headTrackingSelected,boolean enrolledMediaStillCurrent) throws IOException {
    if(!running||closed)return false;
    if(!headTrackingSelected||!enrolledMediaStillCurrent) {
      close();
      return false;
    }
    Exception failure=readerFailure.get();
    if(failure!=null) {close();throw new IOException("Relay pose stream ended",failure);}
    ownerTickNanos=SystemClock.elapsedRealtimeNanos();
    return true;
  }

  static boolean ownerCurrent(long last,long now) {
    return now>=last && now-last<OWNER_QUIET_NS;
  }

  private void renewLoop() {
    try {
      // The provider's initial deadline starts before it finishes START.
      Thread.sleep(TimeUnit.NANOSECONDS.toMillis(PoseRelayProtocol.RENEW_NANOS)/2);
      while(!closing) {
        if(readerFailure.get()!=null){quietClose(socket);return;}
        if(!ownerCurrent(ownerTickNanos,SystemClock.elapsedRealtimeNanos()))
          throw new IOException("Relay control loop stopped advancing");
        CountDownLatch finished=new CountDownLatch(1);
        deadline(socket,finished,STOP_MS);
        try {
          synchronized(txLock) {
            if(closing)return;
            PoseRelayProtocol.Frame renew;
            synchronized(state){renew=state.renew();}
            PoseRelayProtocol.write(output,renew);
          }
        } finally {finished.countDown();}
        Thread.sleep(TimeUnit.NANOSECONDS.toMillis(PoseRelayProtocol.RENEW_NANOS));
      }
    } catch(InterruptedException stopped) {
      Thread.currentThread().interrupt();
    } catch(IOException|RuntimeException problem) {
      if(!closing){rememberFailure(problem);quietClose(socket);}
    }
  }

  private void rememberFailure(Exception problem) {
    readerFailure.compareAndSet(null,problem);
    mailbox.terminate();
  }

  /** Single owner: return for a pose, a terminal failure/close, or timeout. */
  public void awaitWork(long maxMillis) throws InterruptedException {
    mailbox.await(maxMillis);
  }

  static final class OwnerMailbox {
    private PoseRelayProtocol.Frame newest;
    private boolean terminal;

    synchronized void offer(PoseRelayProtocol.Frame frame) {
      if(terminal)return;
      newest=frame;
      notifyAll();
    }
    synchronized PoseRelayProtocol.Frame take() {
      PoseRelayProtocol.Frame result=newest;
      newest=null;
      return result;
    }
    synchronized void terminate() {
      terminal=true;
      newest=null;
      notifyAll();
    }
    synchronized void await(long maxMillis) throws InterruptedException {
      if(maxMillis<=0)return;
      long budget=TimeUnit.MILLISECONDS.toNanos(maxMillis);
      long began=System.nanoTime();
      while(newest==null&&!terminal) {
        long left=budget-(System.nanoTime()-began);
        if(left<=0)return;
        TimeUnit.NANOSECONDS.timedWait(this,left);
      }
    }
  }

  /** Latest-only mailbox: never accumulate old posture if the bridge is busy. */
  public PoseRelayProtocol.Frame takeLatest() {
    if(!running||closed)return null;
    PoseRelayProtocol.Frame frame=mailbox.take();
    return frame!=null&&PoseRelayProtocol.fresh(frame.elapsedNanos,SystemClock.elapsedRealtimeNanos())?frame:null;
  }

  @Override public void close() {
    if(closed)return;
    closed=true;
    closing=true;mailbox.terminate();
    Thread renew=renewer;
    if(renew!=null)renew.interrupt();
    try {
      if(running) {
        // Provider also stops on EOF/lease expiry; never let STOP-ACK hold the
        // app or Android renderer hostage if the existing owner disappeared.
        CountDownLatch finished=new CountDownLatch(1);
        deadline(socket,finished,STOP_MS);
        try {
          synchronized(txLock) {
            PoseRelayProtocol.Frame stop;
            synchronized(state){stop=state.stop();}
            PoseRelayProtocol.write(output,stop);
          }
          stopAck.await(STOP_MS,TimeUnit.MILLISECONDS);
        } finally {finished.countDown();}
      }
    } catch(IOException|IllegalStateException ignored) {}
      catch(InterruptedException e){Thread.currentThread().interrupt();}
    finally {
      running=false;
      quietClose(socket);
    }
  }

  public boolean confirmedStop(){return confirmedStop;}

  private static void deadline(LocalSocket socket,CountDownLatch finished,int ms) {
    Thread bound=new Thread(()->{
      try {if(!finished.await(ms,TimeUnit.MILLISECONDS))quietClose(socket);}
      catch(InterruptedException ignored){}
    },"freebuds-relay-deadline");
    bound.setDaemon(true);
    bound.start();
  }
  private static void quietClose(LocalSocket s) {
    try {s.close();}catch(IOException ignored){}
  }

  /** Dry-run app_process entry for integration: authentication, exact route,
      version and nonce only. Never calls begin() or sends a Bluetooth frame. */
  public static void main(String[] args) {
    if(args.length!=2||!"hello-only".equals(args[0])) {System.out.println("relay_preflight=usage");System.exit(2);}
    try {
      Looper.prepareMainLooper();
      Class<?> cls=Class.forName("android.app.ActivityThread");
      java.lang.reflect.Constructor<?> ctor=cls.getDeclaredConstructor();ctor.setAccessible(true);
      Context context=(Context)cls.getMethod("getSystemContext").invoke(ctor.newInstance());
      try(PoseRelayClient relay=hello(context,args[1])) {System.out.println("relay_preflight=authenticated");}
    } catch(Exception e) {
      System.out.println("relay_preflight="+e.getClass().getSimpleName());System.exit(4);
    }
  }
}

