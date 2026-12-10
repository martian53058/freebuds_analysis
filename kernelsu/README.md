# FreeBuds Pro 3 — KernelSU WebUI head tracker

Experimental system head-tracker bridge for OnePlus 13 PJZ110, Android 17
(SDK 37), ARM64. This version uses the KernelSU Manager WebUI and does not
require the companion APK. It does not install a boot service, replace vendor
files, impersonate a Bluetooth peer, or modify system audio policy.

## What the module does

1. The WebUI starts a root app_process backend and initializes the normal
   Android Bluetooth framework wrapper without changing caller identity or
   permissions.
2. It connects over SPP to the already bonded FreeBuds Pro 3, sends the
   previously tested HVS start request, and parses real HVS pose frames.
3. The Java converter applies the user-selected signed axis permutation and
   quaternion direction, then emits AOSP Head Tracker HID v1 reports.
4. The native ARM64 bridge creates a local UHID sensor and receives 14-byte
   reports through a flushed process pipe. Its Persistent Unique ID uses the
   Bluetooth identity address (eight zero octets, ASCII BT, then six identity
   MAC octets), not an assumed transient connection address.
5. The WebUI can query the active A2DP route's hasHeadTracker and
   isHeadTrackerEnabled state, and explicitly call
   Spatializer.setHeadTrackerEnabled(true, route) after Android has
   associated the virtual sensor with that route.

Only real pose samples are forwarded. The bridge does not interpolate,
duplicate or fabricate samples. The observed HVS rate has been about
27–29.6 Hz; this is below the AOSP 50 Hz head-tracker target/requirement and
does not claim protocol rate compliance.

## Install and operate

1. Confirm the device is OnePlus PJZ110, Android 17 / SDK 37, ARM64. Install
   the ZIP in KernelSU Manager and reboot if KernelSU requests it.
2. Pair FreeBuds Pro 3 normally and select it as the active media output.
3. Open this module's WebUI in KernelSU Manager.
4. Run **蓝牙身份地址检查** and confirm an identity address is returned.
5. Enter a physically calibrated signed axis permutation and quaternion
   direction. No guessed default mapping is supplied.
6. Press **启动 30 秒试验**. This starts HVS and creates the virtual HID
   sensor after the first convertible real pose.
7. While that session is still running, press **检查系统头追踪关联**.
   The diagnostic commands intentionally do not acquire the HVS session lock,
   so they can run concurrently. Wait and retry if asynchronous discovery has
   not completed yet.
8. If route_has_head_tracker=true and
   route_head_tracker_enabled=false, press **启用系统头追踪**. This calls
   Android's per-device Spatializer API; it does not edit Settings databases
   or bypass permissions. A permission denial is reported rather than patched.
9. Use **刷新系统状态** to inspect SensorService and Spatializer state.
   Press **结束试验** to send the HVS stop candidate and destroy the virtual
   sensor.

The HVS trial is bounded to 30 seconds in this release. It is a validation
session, not an always-on background tracker. Keep the WebUI open while
running it. status and stop remain available independently.

## Real-device evidence already recorded

On the owner's PJZ110, a previous v0.3 build completed a bounded native
integration trial. SensorService enumerated dynamic type 37; the active
FreeBuds route was associated with the tracker; the per-device head-tracker
preference was enabled through Android's Spatializer API; the Spatializer
reported the tracker available and actual mode
HEAD_TRACKING_MODE_RELATIVE_WORLD; and the native bridge logged its first
live pose delivered. One test forwarded 808 reports from 821 genuine HVS
poses at 27.9 Hz on a muted 48 kHz PCM 5.1 stream routed to FreeBuds A2DP.

A post-reboot live check of v0.3 again observed dynamic type 37, host reporting,
first live pose delivery and actual RELATIVE_WORLD mode while forwarding
806 reports from 821 genuine frames at 27.4 Hz.

These tests establish that the system integration path can work on this
firmware. They used a provisional axis mapping, so they do not establish
physical axis calibration, perceived audio quality, latency, full-time
stability, or AOSP 50 Hz compliance. The v0.3.1 identity/route-control UI
changes in this package passed CI but have not yet had a separate live-device
acceptance run.

## Build

From the repository root, CI compiles the WebUI DEX against Android SDK 35,
builds the ARM64 UHID bridge with Android NDK 27.3.13750724, validates shell
and Java build inputs, and packages dist/freebuds-hvs-headtracker.zip.

The late-start service only waits for an explicit WebUI request; it does not start Bluetooth or tracking on boot. This keeps the virtual sensor worker out of the WebUI app freezer group. In this build startup waits for a steady real pose, and the dedicated recenter button uses the Android Spatializer request without changing the axis mapping.
