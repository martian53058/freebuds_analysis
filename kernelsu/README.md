# FreeBuds Pro 3 — KernelSU WebUI head tracker

Experimental no-companion-APK system head-tracker bridge for OnePlus 13
PJZ110, Android 17 (SDK 37), ARM64. Open the module WebUI from KernelSU
Manager. No boot service, vendor overlay, Bluetooth identity spoofing, or
audio-policy file modification is installed.

## Integration path

- A root app_process backend initializes Android's normal Bluetooth framework
  wrapper and connects to the already bonded FreeBuds Pro 3 over SPP.
- It starts the previously tested HVS stream and parses genuine 2B59 pose
  frames using the repository's audited protocol decoder.
- The converter applies an explicit axis permutation and quaternion direction,
  then writes AOSP Head Tracker HID v1 reports to a native ARM64 UHID process.
- The HID Persistent Unique ID uses the Bluetooth identity address: eight
  zero octets, ASCII BT, then six identity-MAC octets.
- Each 14-byte report is flushed to the native process immediately. No pose
  interpolation, duplication, or fabricated timestamps are used.
- The WebUI can inspect the active A2DP route's tracker association and
  preference, and explicitly call Android's per-device
  Spatializer.setHeadTrackerEnabled(true, route) after the route has a tracker.

The real HVS stream observed on PJZ110 is approximately 27–29.6 Hz. The
module has no 50 Hz creation gate and forwards only fresh real samples. This
does not claim compliance with AOSP's 50 Hz head-tracker requirement, but
real-device tests have demonstrated that this ColorOS build can enumerate
and use the tracker at the observed lower rate.

## Install and use

1. Verify the device is OnePlus PJZ110, Android 17 / SDK 37, ARM64.
2. Install the v0.4.1 ZIP in KernelSU Manager. Reboot if KernelSU requests it.
3. Pair FreeBuds Pro 3 normally and select it as the active media output.
4. Open the FreeBuds module WebUI in KernelSU Manager.
5. Press **启动头部追踪**. The one-click profile is axes 1,2,3 with direct
   quaternion direction; this is a provisional mapping, not a completed
   physical wearing calibration. The session runs for at most five minutes.
6. Use **刷新系统状态** or **检查系统头追踪关联** during the session.
   If route_has_head_tracker=true but route_head_tracker_enabled=false,
   press **启用系统头追踪**. This calls the Android Spatializer per-device
   API and reports permission failures rather than changing permission policy.
7. Press **停止追踪** to send the HVS stop candidate and destroy the virtual
   sensor before removing/updating the module.

### Recovery after reboot or a stalled HVS stream

If the SPP connection succeeds but no live pose arrives, or the bridge times
out repeatedly, open **高级诊断与轴向试验** and press **重新连接耳机**.
This performs a normal Bluetooth disconnect/reconnect and can briefly
interrupt audio. Then start head tracking again.

The native UHID bridge now tolerates a 30-second no-pose gap without emitting
stale reports. If it exits after an idle timeout, the backend can recreate it
when a later valid pose arrives. Non-timeout UHID failures are not silently
restarted. The 5-minute HVS session remains bounded and can be stopped early.

## Real-device evidence and limitations

A v0.3/v0.4 live test on the owner's PJZ110 showed:
- SensorService dynamic sensor type 37.
- The exact FreeBuds A2DP route reported a head tracker.
- The per-device tracking preference could be enabled through
  Spatializer.setHeadTrackerEnabled.
- Spatializer reported the tracker available and actual
  HEAD_TRACKING_MODE_RELATIVE_WORLD.
- The native process logged first live pose delivery.
- A one-click v0.4 run received 1,159 genuine HVS frames at 29.6 Hz and
  forwarded 1,139 reports during a five-minute session; route capability and
  actual RELATIVE_WORLD mode were observed at multiple points.

There were also intermittent post-reboot v0.4 startup failures: one attempt
received 51 frames before timing out; after a normal Bluetooth reconnect,
another received 111 frames and 101 reports before timing out. This is why
v0.4.1 adds an explicit reconnect action, a longer native idle watchdog,
recoverable UHID idle-timeout restart, and better continuity counters.
Those v0.4.1 recovery changes have passed CI but still need a new live-device
acceptance run.

The recorded successful runs used a provisional axis mapping. Physical axis
calibration, subjective listening quality, latency, long-term stability,
and the Settings screen's visual switch state are not yet fully verified.
The module does not claim that every audio app or every ColorOS build will
use the sensor.

## Build

CI compiles the no-APK WebUI DEX against Android SDK 35, builds the ARM64
UHID bridge with Android NDK 27.3.13750724, validates shell/JavaScript and
source wiring tests, checks deterministic packaging, and uploads
dist/freebuds-hvs-headtracker.zip.
