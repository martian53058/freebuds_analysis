# OnePlus 13 native head tracker compatibility checkpoint (2026-12-10)

On the owner-authorized PJZ110 (Android 17, API 37, arm64), the existing KernelSU root context was available. The vendor Dynamic Sensor HAL and `/dev/uhid` were present. A short-lived, standalone test sensor using the published [AOSP head tracker HID descriptor](https://source.android.com/docs/core/interaction/sensors/head-tracker-hid-protocol) enumerated in SensorService as a dynamic `TYPE_HEAD_TRACKER` (type 37). This test used no vendor overlays, radio traffic, boot-time changes, SELinux changes, or module installation.

The supplied Sony module uses a native HID-capable headset; it is not a FreeBuds RFCOMM-pose converter. This work does not reuse or redistribute its binaries, overlays, or permissions.

Still unverified: audio-route association with the actual paired FreeBuds, HID report subscription, calibrated real pose forwarding, the actual system tracking mode, listening/latency, and reboot/rollback. Enumeration alone is not completion.

## Native bridge binary and module

[Module CI (aa5ab56)](https://github.com/martian53058/freebuds_analysis/actions/runs/48535628117)
built the arm64 bridge with the pinned NDK and produced byte-identical valid ZIPs.
The artifact digest was checked before a disposable copy of the actual CI binary
was exercised on the phone. SensorService enumerated `FreeBuds HVS Bridge` as
dynamic type 37, independently of the earlier platform-tool probe, and the
sensor disappeared after the process exited. No module was installed or
privileged setting changed by this test. The active FreeBuds A2DP route was
present, but system spatial audio and actual tracking were off; no audio
effect or live pose propagation is asserted. No identifiers or raw logs are
published.

## Authorized install and rate clarification

The owner-authorized installation succeeded via the device's KernelSU installer.
The expected executable and skip-mount marker were verified in the update slot.
The phone was not rebooted, so the module is staged, not active. This does not
change the audio acceptance status.

Native UHID creation does not wait for a measured 50 Hz source. The descriptor
advertises the protocol's interval range, but the bridge forwards only accepted
real samples and does not upsample. AOSP requires support for 50 Hz reports;
the observed upstream rate was about 29.6 Hz, which does not prove compliance
or successful spatial audio.

After a separately approved reboot, the phone returned online and Android reported boot complete. The bridge executable was present in KernelSU's active module directory and no disable or removal marker was set. The passive module was enabled, but the live pose-to-system-audio path was not tested after reboot.

The owner-authorized companion installation was confirmed on PJZ110: package `org.freebuds.research.ksu`, version `0.5-kernelsu-experimental`, and the app's main screen opened. KernelSU authorization for the app was not changed or verified. No live system audio acceptance was performed.

## First post-install audio-route check

The owner reported granting companion Root. The companion showed an SPP connection to the paired FreeBuds, and the system later reported spatialization level 1 on the active FreeBuds A2DP route. In a bounded no-pose check with the installed executable, SensorService registered the address-associated type-37 bridge, but the audio service did not select a head sensor (handle -1, head tracker unavailable, desired and actual modes disabled). An isolated no-pose standalone probe also registered without being selected. Both short-lived devices were removed after the tests. No fake motion was supplied, no live calibrated pose trial was observed, and the cause of failed selection is not established. This result does not test the minimum HVS rate.
