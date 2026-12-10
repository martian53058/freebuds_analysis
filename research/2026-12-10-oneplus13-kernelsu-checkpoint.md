# OnePlus 13 native head tracker compatibility checkpoint (2026-12-10)

On the owner-authorized PJZ110 (Android 17, API 37, arm64), the existing KernelSU root context was available. The vendor Dynamic Sensor HAL and `/dev/uhid` were present. A short-lived, standalone test sensor using the published [AOSP head tracker HID descriptor](https://source.android.com/docs/core/interaction/sensors/head-tracker-hid-protocol) enumerated in SensorService as a dynamic `TYPE_HEAD_TRACKER` (type 37). This test used no vendor overlays, radio traffic, boot-time changes, SELinux changes, or module installation.

The supplied Sony module uses a native HID-capable headset; it is not a FreeBuds RFCOMM-pose converter. This work does not reuse or redistribute its binaries, overlays, or permissions.

Still unverified: audio-route association with the actual paired FreeBuds, HID report subscription, calibrated real pose forwarding, the actual system tracking mode, listening/latency, and reboot/rollback. Enumeration alone is not completion.
