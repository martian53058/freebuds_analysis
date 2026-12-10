package com.oai.huaweimelodycompat;

import android.net.LocalServerSocket;
import android.net.LocalSocket;
import android.os.SystemClock;
import org.freebuds.research.PoseRelayProtocol;
import java.io.DataInputStream;
import java.io.DataOutputStream;
import java.io.IOException;
import java.util.Objects;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicLong;

/** Only paired, selected FreeBuds + existing legacy session. No app/control IPC surface. */
final class LegacyHvsRelay {
    static final String ENDPOINT="com.oplus.melody.hvs.relay.v1";
    interface Radio extends LegacyPoseOwner.Radio {
        String currentBoundRoute();
        ExecutorService serialExecutor();
    }
    private final Radio radio;
    private final LegacyPoseOwner owner;
    private volatile Future<?> cleanup;
    LegacyHvsRelay(Radio radio){this.radio=Objects.requireNonNull(radio);owner=new LegacyPoseOwner(radio);}

    void start() {
        daemon("melody-hvs-relay",()->{
            try(LocalServerSocket listener=new LocalServerSocket(ENDPOINT)){
                for(;;){
                    try(LocalSocket socket=listener.accept()) {
                        PoseRelayProtocol.requirePeer(socket.getPeerCredentials().getUid(),0);
                        Future<?> previous=cleanup;
                        if(previous!=null&&!previous.isDone())continue;
                        serve(socket);
                    } catch(IOException ignored) {
                        // Relay errors never stop or reconnect the application's radio session.
                    }
                }
            } catch(IOException ignored) {
                // Existing Melody app and handlers are unaffected if the endpoint is unavailable.
            }
        });
    }
    void onVerifiedPayload(Object session,String route,byte[] payload) {
        if(owner.lease()!=null)owner.onFrame(session,route,payload,now());
    }
    private static long now(){return SystemClock.elapsedRealtimeNanos();}
    private static Thread daemon(String name,Runnable r) {
        Thread t=new Thread(r,name);t.setDaemon(true);t.start();return t;
    }
    private boolean bound(String route) {
        LegacyPoseOwner.Lease current=owner.lease();
        return route.equalsIgnoreCase(radio.currentBoundRoute()) &&
                (current==null||radio.heldSession(route)==current.handle);
    }
    private void serve(LocalSocket socket) throws IOException {
        socket.setSoTimeout(1800);
        DataInputStream in=new DataInputStream(socket.getInputStream());
        DataOutputStream out=new DataOutputStream(socket.getOutputStream());
        String route=radio.currentBoundRoute();
        if(route==null||radio.heldSession(route)==null)return;
        PoseRelayProtocol.ProviderLease lease;
        try{lease=new PoseRelayProtocol.ProviderLease(PoseRelayProtocol.parseRoute(route));}
        catch(IllegalArgumentException denied){return;}
        PoseRelayProtocol.Frame hello=PoseRelayProtocol.read(in);
        PoseRelayProtocol.write(out,lease.hello(hello));
        socket.setSoTimeout(0);
        final long nonce=hello.nonce;
        AtomicBoolean closed=new AtomicBoolean(false), radioWasRequested=new AtomicBoolean(false);
        AtomicLong deadline=new AtomicLong(now()+PoseRelayProtocol.LEASE_NANOS);
        ArrayBlockingQueue<PoseRelayProtocol.Frame> commands=new ArrayBlockingQueue<>(8);
        Thread reader=daemon("melody-hvs-relay-rx",()->{
            try {
                while(!closed.get()) {
                    PoseRelayProtocol.Frame f=PoseRelayProtocol.read(in);
                    if(f.nonce!=nonce||(f.kind!=PoseRelayProtocol.START&&f.kind!=PoseRelayProtocol.RENEW&&f.kind!=PoseRelayProtocol.STOP) ||
                            !commands.offer(f)) break;
                }
            } catch(IOException ignored) {}
            finally {closed.set(true);}
        });
        // A stalled receiver must not keep the speaker or HVS mode alive.
        Thread watchdog=daemon("melody-hvs-relay-watch",()->{
            while(!closed.get()&&now()<deadline.get()) {
                try{Thread.sleep(100);}catch(InterruptedException stop){break;}
            }
            closed.set(true);
            try{socket.close();}catch(IOException ignored){}
        });
        try {
            long checkAt=0;
            while(!closed.get()) {
                long n=now();
                if(n>=checkAt){
                    if(!bound(route))break;
                    checkAt=n+500_000_000L;
                }
                PoseRelayProtocol.Frame f=commands.poll(20,TimeUnit.MILLISECONDS);
                if(f!=null) {
                    n=now();
                    if(f.kind==PoseRelayProtocol.START) {
                        if(radioWasRequested.get())break; // one START generation per authenticated connection
                        lease.requestStart(f,bound(route),n);
                        deadline.set(n+PoseRelayProtocol.LEASE_NANOS);
                        radioWasRequested.set(true);
                        Future<Boolean> start=radio.serialExecutor().submit(()->
                            !closed.get()&&now()<deadline.get()&&bound(route)&&owner.start(route));
                        int status=PoseRelayProtocol.START_FAILED;
                        try {if(start.get(1500,TimeUnit.MILLISECONDS))status=PoseRelayProtocol.ACCEPTED;}
                        catch(Exception timeout){closed.set(true);break;}
                        PoseRelayProtocol.Frame ack=lease.completeStart(status,now());
                        PoseRelayProtocol.write(out,ack);
                        if(ack.status!=PoseRelayProtocol.ACCEPTED)break;
                    } else if(f.kind==PoseRelayProtocol.RENEW) {
                        if(!lease.renew(f,n))break;
                        deadline.set(n+PoseRelayProtocol.LEASE_NANOS);
                    } else if(f.kind==PoseRelayProtocol.STOP) {
                        lease.release();
                        int status=stopWithAck(radioWasRequested);
                        PoseRelayProtocol.write(out,lease.stop(f,status));
                        break;
                    }
                }
                n=now();
                if(lease.needsStop(n,true))break;
                for(int i=0;i<4;i++){
                    LegacyPoseOwner.Pose p=owner.takeFresh(n);
                    if(p==null)break;
                    PoseRelayProtocol.Frame frame=lease.frame(p.sequence,p.receiptNs,p.quaternion,n);
                    if(frame!=null)PoseRelayProtocol.write(out,frame);
                }
            }
        } catch(InterruptedException ex) {Thread.currentThread().interrupt();}
        finally {
            closed.set(true);
            try{socket.close();}catch(IOException ignored){}
            reader.interrupt();watchdog.interrupt();
            if(radioWasRequested.get())enqueueStop(radioWasRequested);
        }
    }
    private Future<?> enqueueStop(AtomicBoolean radioWasRequested) {
        if(radioWasRequested.compareAndSet(true,false)) {
            cleanup=radio.serialExecutor().submit(()->{owner.stop();return null;});
        }
        return cleanup;
    }
    private int stopWithAck(AtomicBoolean requested) {
        Future<?> stopping=enqueueStop(requested);
        if(stopping==null)return PoseRelayProtocol.ACCEPTED;
        try {stopping.get(1100,TimeUnit.MILLISECONDS);return PoseRelayProtocol.ACCEPTED;}
        catch(Exception blocked){return PoseRelayProtocol.START_FAILED;}
    }
}

