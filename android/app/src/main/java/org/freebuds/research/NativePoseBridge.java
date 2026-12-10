package org.freebuds.research;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.concurrent.atomic.AtomicReference;
import android.os.SystemClock;

final class NativePoseBridge implements AutoCloseable {
    private static final String BIN="/data/adb/modules/freebuds_hvs_headtracker/bin/freebuds-hid-bridge";
    private static final class Packet {
        final byte[] bytes;
        final long received;
        Packet(byte[] bytes,long received){this.bytes=bytes;this.received=received;}
    }
    private final AtomicReference<Packet> latest=new AtomicReference<>();
    private final NativePoseReport report;
    private final String address;
    private final Runnable ended;
    private volatile boolean closed;
    private Process process;
    NativePoseBridge(String address,NativePoseReport report,Runnable ended){
        if(!NativePoseReport.validAddress(address)) throw new IllegalArgumentException("Invalid paired address");
        this.address=address;this.report=report;this.ended=ended;
    }
    void start(){
        Thread t=new Thread(this::run,"native-pose-bridge");
        t.setDaemon(true);t.start();
    }
    void offer(float[] q,long seq,long received){
        if(closed)return;
        byte[] b=report.update(q,seq,received);
        if(b!=null)latest.set(new Packet(b,received));
    }
    private void run(){
        try{
            Process p;
            synchronized(this){
                if(closed)return;
                process=new ProcessBuilder("su","-c",BIN+" "+address).redirectErrorStream(true).start();
                p=process;
            }
            Thread drain=new Thread(()->{try(InputStream in=p.getInputStream()){byte[] buf=new byte[512];while(in.read(buf)!=-1){/* Never retain device data. */}}catch(IOException ignored){}},"native-pose-drain");
            drain.setDaemon(true);drain.start();
            try(OutputStream out=p.getOutputStream()){
                while(!closed&&p.isAlive()){
                    Packet next=latest.getAndSet(null);
                    if(next!=null&&HvsSession.freshReceipt(0,next.received,SystemClock.elapsedRealtimeNanos())){
                        out.write(next.bytes);out.flush();
                    }
                    Thread.sleep(5);
                }
            }
        }catch(IOException|SecurityException ignored){
            // Generic UI result only; process errors may contain the paired identity.
        }catch(InterruptedException e){Thread.currentThread().interrupt();}
        finally {close();ended.run();}
    }
    @Override public synchronized void close(){
        closed=true;latest.set(null);
        if(process!=null)process.destroy();
    }
}
