# FreeBuds Pro 3 — experimental KernelSU UHID bridge

This is a diagnostic system-integration prototype, not a verified ColorOS
system-wide head-tracking solution. It does not change headset firmware,
impersonate a Sony/Apple/Huawei device, spoof the paired Bluetooth identity, or
synthesize/replay pose samples.

## What is implemented

- An AOSP Android Head Tracker 1.0 HID descriptor, including Feature Report 1
  (reporting state, power state, interval) and Feature Report 2 (protocol
  description and optional persistent UUID). The descriptor's interval logical
  values [0..63] map to physical [20..100] ms; logical zero is 20 ms, not a
  disabled interval. Reporting is disabled through the host's reporting/power
  state bits.
- A native arm64 UHID daemon with GET_REPORT / SET_REPORT handling and
  host-open/report-state/power-state gating.
- A root-only daemon launched on explicit user action from the Android app.
  The app requests KernelSU `su` authorization; the daemon checks the
  connecting process UID using `SO_PEERCRED`.
- A narrowly scoped `sepolicy.rule` allowing `hal_sensors_default` to access
  hidraw character devices for HID feature/input reports. The module does not
  grant broad device or Sensor HAL permissions.
- A read-only `/system/bin/freebuds-headtracker-diagnose` command that checks
  `/dev/uhid`, `/dev/hidraw*`, Dynamic Sensor HAL properties, SensorService
  head-tracker registration and relevant SELinux denials.
- An abstract Unix `SOCK_SEQPACKET` endpoint named
  `freebuds_headtracker_v1`. Each pose packet is exactly 13 bytes:
  three little-endian signed int16 rotation-vector components (±pi), three
  signed int16 angular-velocity components (±32 rad/s), and an 8-bit reference
  reset counter. The HID report ID is added by the daemon.
- Explicit three-axis signed-permutation and quaternion-direction calibration
  in the APK. The first sample establishes the reference and emits no report.
  Duplicate/non-increasing arrival times and stale gaps are not turned into
  synthetic motion.
- The daemon exposes the virtual HID device after the first valid real pose
  packet. There is no 50 Hz source-rate gate: reports follow the actual HVS
  packet cadence, subject only to the host-requested HID interval. If no fresh
  sample arrives for 500 ms, the device is removed as stale. No interpolation,
  sample duplication or synthetic timing is used.

## Hard blockers and limitations

The owner's latest real-device report measured about **29.6 Hz** for the
FreeBuds Pro 3 HVS stream. This is below the AOSP protocol's 50 Hz target/
requirement, but the bridge deliberately does **not** enforce that threshold:
it exposes the virtual HID device after the first valid pose and forwards
fresh samples at their real cadence. It does not upsample, repeat, or
interpolate samples to pretend to meet 50 Hz. A ColorOS sensor HAL or
Spatializer may still reject, ignore, or provide degraded behavior with a
sub-50 Hz source; allowing the device to be created does not guarantee that
system-wide spatial audio will activate.

The HVS frame provides a sequence counter and quaternion, but no independent
sensor timestamp. Angular velocity is estimated from monotonic Android packet
arrival times, not from a firmware timestamp. Buffered/coalesced frames with
non-increasing or too-close arrival times are skipped rather than assigned
invented timing.

The virtual tracker advertises an all-zero persistent UUID, which means
standalone. AOSP permits a standalone tracker to be manually associated with a
separate audio device; this does not impersonate the FreeBuds Bluetooth
identity. ColorOS must still have `CONFIG_HIDRAW=y`, an enabled Dynamic Sensor
HAL in its vendor sensor configuration, and compatible SELinux labels/domains.
The KernelSU module supplies only the narrow hidraw access rule; it cannot add
a missing vendor Dynamic Sensor HAL. ColorOS may still refuse the standalone
sensor or not associate it with the active FreeBuds audio route. The app's Spatializer query is diagnostic;
it cannot prove or force system-wide rendering.

## Build and install

GitHub Actions cross-compiles the native daemon for arm64-v8a and packages
`FreeBuds-HeadTracker-KernelSU.zip`. Install only on a test device with a
recoverable boot path. Reboot after installing the module. The module's
`service.sh` only records the binary path; it does not auto-start the daemon.
Open the companion APK, connect the already-paired FreeBuds Pro 3, manually
start HVS, wait for a successful ACK, complete the three-axis calibration, and
then explicitly start the KernelSU bridge. Approve the Root prompt only if you
intend to run this experiment.

The bridge closes on user stop, HVS stop, or connection teardown. Run
`su -c /system/bin/freebuds-headtracker-diagnose` to inspect whether the ROM
enumerates a type-37 sensor and whether hidraw access is denied. The module
does not modify system partitions and can be removed from KernelSU. Only the
narrow `hal_sensors_default` to `hidraw_device` rule is installed.

## IPC

The configured Android application UID is passed to the daemon as
`--uid APP_UID`. Other UIDs are rejected at connection time. A single
one-byte `0xFF` packet from that authorized app requests daemon shutdown.
