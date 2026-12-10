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
6. Android's public HID protocol targets/requires at least 50 Hz, while the
   last reported real-device HVS rate is about 29.6 Hz. The bridge deliberately
   does not enforce a 50 Hz gate: it exposes UHID after the first valid real
   sample and forwards new samples at their actual cadence. No interpolation,
   sample duplication or synthetic 50 Hz stream is used. ColorOS may still
   reject, ignore or degrade a sub-50 Hz tracker; UHID creation alone does
   not establish system Spatializer support. A 500 ms no-fresh-sample watchdog
   remains to remove a stale device.
7. ColorOS may disable dynamic HID sensor discovery or require OEM Sensor HAL
   configuration and SELinux policy. Do not add broad SELinux allow rules to
   bypass that. The app cannot inject an arbitrary sensor into a proprietary
   Sensor HAL or force Spatializer activation.
8. The ROM must have `CONFIG_HIDRAW=y` and Dynamic Sensor HAL enabled in its
   vendor sensor HAL configuration. KernelSU cannot safely retrofit a missing
   vendor HAL into a production ROM. Run
   `su -c /system/bin/freebuds-headtracker-diagnose` to inspect hidraw nodes,
   type-37 registration, properties and recent SELinux denials.
9. The Android Spatializer API result is diagnostic only. A visible virtual
   HID device would still not prove that system-wide spatial rendering works.
10. The supplied Sony ULT OP13 module is a Bluetooth HID Host connector for a
    headset that already emits AOSP head-tracker HID reports; it does not
    convert SPP quaternions or create UHID. Its useful transferable pieces are
    the hidraw SELinux permissions and diagnostics. The Pro 3's existing SHID
    descriptor is mouse/consumer controls, so connecting that profile alone
    cannot create a head-tracker sensor. See
    `research/2026-12-10-sony-ult-headtracker-op13-analysis.md`.
