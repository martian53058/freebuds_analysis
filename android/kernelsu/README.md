# FreeBuds Android Head Tracker — KernelSU bridge

This module is an experimental bridge, not a claim of ColorOS compatibility.
It exposes a Linux UHID head-tracker device only when explicitly started by the
companion app/service. It does not impersonate a Sony/Apple/Huawei device and
does not synthesize samples.

## Current implementation boundary

- Android HID Head Tracker 1.0 descriptor and UHID transport are implemented
  in the native bridge.
- The daemon accepts 13-byte AOSP report payloads over a permission-restricted
  abstract Unix SOCK_SEQPACKET endpoint. The app-side producer is a separate
  integration task; no APK-to-daemon link is claimed yet.
- The daemon rejects malformed reports and does not repeat samples.
- The Pro 3 pose source is currently about 29.6 Hz in the owner's report.
  Android's HID protocol requires support for at least 50 Hz. This module does
  not upsample or claim compliance with that minimum. ColorOS may reject the
  device or refuse to associate it with the FreeBuds audio route.
- UHID support, Sensor HAL dynamic HID discovery, SELinux permissions, UUID
  association, and actual Spatializer activation must be verified on the
  target ROM before system-wide head tracking can be claimed.

## Build

GitHub Actions cross-compiles arm64-v8a and packages the KernelSU module.
Install the ZIP in KernelSU only on a test device with a recoverable boot path.
The daemon is not auto-started; start it manually with root for diagnostics.
Uninstall the module to remove its files. No system partitions are modified.

## Protocol

The abstract socket name is `freebuds_headtracker_v1`. Each SOCK_SEQPACKET
message is exactly 13 bytes: six little-endian signed 16-bit values (rotation
vector scaled to ±pi, angular velocity scaled to ±32 rad/s) and an 8-bit
reference reset counter. No HID report ID is included in the socket payload.
