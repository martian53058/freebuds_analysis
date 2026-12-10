# Known limitations before handset acceptance

1. The native descriptor follows the public Android Head Tracker 1.0 example.
   Feature Report 1 and Feature Report 2 GET/SET handling are implemented, but
   they have not yet been validated against ColorOS's HID host.
2. The virtual tracker's persistent UUID is all zeros (standalone). It does not
   claim the Bluetooth identity of the paired FreeBuds, and automatic audio
   route association is unresolved.
3. The daemon requires /dev/uhid and a kernel with UHID support. It is started
   only after explicit KernelSU authorization from the APK; the module never
   auto-starts it.
4. APK-to-root IPC, SO_PEERCRED UID checking, explicit 3-axis calibration,
   quaternion conversion, lifecycle shutdown and a 13-byte report producer are
   implemented. End-to-end handset validation remains outstanding.
5. The HVS frames do not contain an independent sensor timestamp. Angular
   velocity is estimated from monotonic packet-arrival times; coalesced frames
   with too-close timestamps are skipped. This is not a hardware timestamp.
6. Android's public HID protocol requires at least 50 Hz. The last reported
   real-device HVS rate is about 29.6 Hz. The daemon requires 101 consecutive
   samples at >=50 Hz and a maximum 40 ms inter-packet gap before exposing
   UHID. The current measured stream therefore will not expose the device.
   No interpolation, sample duplication or synthetic 50 Hz stream is used.
7. ColorOS may disable dynamic HID sensor discovery or require OEM Sensor HAL
   configuration and SELinux policy. Do not add broad SELinux allow rules to
   bypass that. The app cannot inject an arbitrary sensor into a proprietary
   Sensor HAL or force Spatializer activation.
8. The Android Spatializer API result is diagnostic only. A visible virtual
   HID device would still not prove that system-wide spatial rendering works.
