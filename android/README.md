# FreeBuds Pro 3 native HVS and Android head-tracker research

Dedicated Android experimental client for the owner's already-paired FreeBuds
Pro 3. No firmware changes, pairing bypass, address spoofing, or automatic HVS
activation. The app has three distinct paths: native HVS protocol observation,
an app-local AudioTrack renderer, and an optional experimental KernelSU UHID
bridge. None is a verified ColorOS system-wide spatial-audio solution.

## Build

GitHub Actions builds the debug APK, runs Android/JVM tests, and packages the
arm64 KernelSU module. With JDK 17 and Android SDK 35 installed, run
`gradle --no-daemon :app:testDebugUnitTest :app:assembleDebug` from
`android/`. A successful build is not real-device verification.

## Native HVS trial

1. Pair in Android settings, wear both earbuds, use a low-volume audio track.
   Open the app, grant Nearby devices permission and choose FreeBuds Pro 3.
2. Connect via standard SPP.
3. Tap the HVS start button and explicitly accept the experiment. The app sends
   only the previously tested 2B58 start candidate.
4. Observe the ACK, advancing sequence, quaternion norm and relative rotation.
   Keep the phone fixed and slowly turn the head.
5. Stop manually or wait for the 30-second stop attempt. A stop ACK is only a
   candidate because start/stop ACKs share a format. Link loss cannot guarantee
   that the earbud stopped; inspect the result and use official product controls
   if anything appears abnormal.
6. Query Android Spatializer capability under the actual audio route. This is
   diagnostic only; it does not inject a sensor or enable an OEM effect.
7. Review the local text log before sharing. No server uploads.

## App-local head-tracked audio

After a real HVS trial is active and fresh 2B59 poses are arriving, open
"本应用头部追踪音频实验". Select a local PCM16 stereo WAV, then explicitly
choose the yaw axis and sign from physical calibration.

This prototype processes only the selected file inside this app and outputs
through Android AudioTrack. It cannot spatialize Spotify, YouTube, games, calls
or other apps. The initial renderer is a diagnostic two-speaker stage model
(±30 degrees, equal-power panning, up to 0.65 ms interaural delay), not a full
HRTF renderer or commercial spatial-audio implementation. If HVS data becomes
older than 500 ms, playback stops rather than using stale or synthetic pose.

## Experimental KernelSU UHID bridge

This optional path is separate from the app-local renderer:

1. Install `FreeBuds-HeadTracker-KernelSU.zip` in KernelSU on a recoverable
   test device and reboot. The module does not auto-start a daemon.
2. Connect the paired FreeBuds Pro 3, manually start HVS and wait for ACK 0.
3. In the main screen choose "启动 KernelSU 系统头追桥接". Select the signed
   mapping for all three system axes and the firmware quaternion direction from
   physical calibration. No default mapping is assumed.
4. Approve the KernelSU Root prompt. The APK connects to an abstract
   SOCK_SEQPACKET socket; the daemon checks the peer UID and accepts only this
   app.
5. The daemon creates an AOSP HID head-tracker device after the first valid
   real pose packet. There is no 50 Hz source-rate gate; reports follow the
   actual HVS cadence and the host-requested HID interval. It removes the
   device only if no fresh sample arrives for 500 ms. Stop the bridge or stop
   HVS to destroy the device.
6. The module grants the Sensor HAL only the hidraw directory/device access
   needed for dynamic HID sensors. After starting the bridge, run
   `su -c /system/bin/freebuds-headtracker-diagnose` to check `/dev/hidraw*`,
   Dynamic Sensor HAL properties and `android.sensor.head_tracker(37)`
   registration. The ROM must already include `CONFIG_HIDRAW=y` and the
   Dynamic Sensor HAL; the module cannot add a missing vendor HAL.

**Low-rate compatibility mode:** the last reported real-device HVS stream was
about 29.6 Hz, below AOSP's 50 Hz target/requirement. The KernelSU daemon now
allows the HID device to be created and forwards genuine samples at that
actual cadence. It does not upsample, interpolate, duplicate or fabricate
poses. A ColorOS Sensor HAL or Spatializer may still reject or ignore a
sub-50 Hz source, so successful device creation is not proof of system-wide
spatial audio. The HVS packet has no independent sensor timestamp, so angular
velocity is estimated from monotonic packet arrival times; coalesced frames
with indistinguishable arrival times are skipped.

The HID descriptor uses a zero persistent UUID (standalone) and does not
spoof the FreeBuds Bluetooth identity. AOSP permits a standalone tracker to be
manually associated with an audio device, but ColorOS must still support
dynamic HID sensor discovery. The APK cannot inject a sensor into ColorOS's
proprietary Sensor HAL or force system Spatializer activation.

The supplied Sony ULT OP13 module was also inspected. It connects a real
Sony headset through Android's hidden Bluetooth HID Host profile and checks
whether SensorService registered type 37; it does not generate HID reports or
convert SPP quaternions. Its transferable pieces are the narrow
`hal_sensors_default` hidraw SELinux permission and diagnostic approach. The
Pro 3's own SHID descriptor is mouse/consumer control, not a head tracker.
See `research/2026-12-10-sony-ult-headtracker-op13-analysis.md`. A passing CI build proves only compilation and tests,
not system-wide audio behavior.

See `kernelsu/README.md` and `kernelsu/README-CAVEATS.md` for the module's
protocol, build and ROM limitations.
