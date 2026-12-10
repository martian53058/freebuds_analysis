package org.freebuds.research;

import android.content.Context;
import android.net.LocalSocket;
import android.net.LocalSocketAddress;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.TimeUnit;

/**
 * Explicitly authorized app-to-root bridge. The root daemon validates SO_PEERCRED
 * against this application's UID; no world-writable filesystem socket is used.
 */
public final class KernelSuBridge implements AutoCloseable {
    public interface LogListener { void onLog(String line); }

    private Process rootProcess;
    private LocalSocket socket;
    private OutputStream output;
    private volatile boolean closed;

    public synchronized void start(Context context, LogListener listener) throws IOException {
        if (isConnected()) return;
        closed = false;
        int appUid = context.getApplicationInfo().uid;
        if (appUid <= 0) throw new IOException("invalid application UID");

        String command = "DAEMON=$(cat /data/adb/freebuds-headtracker/daemon.path 2>/dev/null) && [ -x \"$DAEMON\" ] && exec \"$DAEMON\" --uid " + appUid;
        try {
            rootProcess = new ProcessBuilder("su", "-c", command)
                .redirectErrorStream(true)
                .start();
        } catch (IOException e) {
            throw new IOException("KernelSU su command unavailable", e);
        }

        final Process processForLog = rootProcess;
        Thread logThread = new Thread(() -> readDaemonLog(processForLog, listener), "freebuds-root-log");
        logThread.setDaemon(true);
        logThread.start();

        IOException last = null;
        long deadline = System.nanoTime() + TimeUnit.SECONDS.toNanos(30);
        while (System.nanoTime() < deadline && !closed) {
            try {
                if (rootProcess != null) {
                    try {
                        int exit = rootProcess.exitValue();
                        throw new IOException("root daemon exited before socket became ready (exit " + exit + ")");
                    } catch (IllegalThreadStateException stillRunning) {
                        // Expected while the foreground daemon is running.
                    }
                }
                LocalSocket candidate = new LocalSocket(LocalSocket.SOCKET_SEQPACKET);
                try {
                    candidate.connect(new LocalSocketAddress(
                        "freebuds_headtracker_v1", LocalSocketAddress.Namespace.ABSTRACT));
                    socket = candidate;
                    output = candidate.getOutputStream();
                    return;
                } catch (IOException e) {
                    try { candidate.close(); } catch (IOException ignored) { }
                    last = e;
                }
                Thread.sleep(100);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                throw new IOException("interrupted while waiting for root daemon", e);
            }
        }
        close();
        throw new IOException("root bridge socket did not become ready; approve the KernelSU prompt and verify the module is installed", last);
    }

    private static void readDaemonLog(Process process, LogListener listener) {
        try (BufferedReader reader = new BufferedReader(
                new InputStreamReader(process.getInputStream(), StandardCharsets.UTF_8))) {
            String line;
            while ((line = reader.readLine()) != null) {
                if (listener != null) listener.onLog(line);
            }
        } catch (IOException ignored) { }
    }

    public synchronized boolean isConnected() {
        return !closed && socket != null && socket.isConnected() && !socket.isClosed();
    }

    /** Sends exactly one fresh 13-byte AOSP payload; no queue or sample replay. */
    public synchronized void send(byte[] payload) throws IOException {
        if (payload == null || payload.length != 13) throw new IOException("invalid HID payload length");
        if (!isConnected() || output == null) throw new IOException("root bridge is not connected");
        output.write(payload);
        output.flush();
    }

    @Override public synchronized void close() {
        if (closed) return;
        closed = true;
        if (output != null) {
            try {
                output.write(new byte[] {(byte)0xFF});
                output.flush();
            } catch (IOException ignored) { }
        }
        if (socket != null) {
            try { socket.close(); } catch (IOException ignored) { }
        }
        if (rootProcess != null) {
            try {
                if (!rootProcess.waitFor(1500, TimeUnit.MILLISECONDS)) rootProcess.destroy();
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                rootProcess.destroy();
            }
        }
        output = null;
        socket = null;
        rootProcess = null;
    }
}
