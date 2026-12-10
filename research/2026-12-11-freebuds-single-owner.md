# FreeBuds Pro 3: unified head tracking and accessory-control candidate

## Findings

The supplied legacy 2.7.21 source archive (SHA-256 `28c34524b08b6fd57dd38c17caa7b8286c464adb447327ee4db636ab0cfb2cca`) is a tar archive despite the ZIP suffix. Static analysis only was used. Legacy radio control belongs to the Huawei backend injected into OPlus `com.oplus.melody`; closing or disabling just its separate preferences UI is not a supported clean cutover. The handset showed periods of valid HVS followed by transport closures with the route/Spatializer/head-tracker selection still valid. Those observations establish intermittent transport failure, not ownership attribution for every closure.

## Implemented

- The KernelSU backend serializes ordinary accessory operations on its existing live RFCOMM socket while head tracking is active. If a confirmed route is in standby, an explicit user action can briefly open the same managed transport for that operation without starting or decoding HVS. No periodic accessory radio polling. The lease prevents two copies of this module from driving the radio; it cannot disable external clients. Manual diagnostic/short trial operations holding the radio are reported busy instead of opening a second socket.
- WebUI adds L/R/case power and charge, ANC/off/transparency and four ANC strengths, wearing detection, multipoint enable, game low latency, quality-first mode, and documented EQ presets when the headset reports them. Fresh readback is required before issuing a setter and after it; no optimistic success, raw frame pass-through, fabricated capability, or automatic retransmission of a write. The matched current A2DP route and idle call state are rechecked.
- The previous OFF/FIXED head-tracker standby and audio configuration are preserved. Battery notifications during live HVS can update the local snapshot; they do not satisfy a solicited status command.

## Not equivalent to the legacy LSPosed module

- The legacy native ColorOS discovery animation, quick card, control-center battery and donor Detail/OneSpace layouts are injected app surfaces. This no-APK replacement provides its own WebUI and does not project fake model identity into those apps.
- Find-earbuds, wearing/fit measurement, individual multipoint peer connect/disconnect/forget, arbitrary EQ editor or additional opaque preset IDs, and host app/translation/white-noise integrations are not shipped in this candidate. Multipoint enable is not peer management. Findings vs support must be kept separate for every feature before adding a control.
- No changes to legacy LSPosed configuration, application data, system permissions, or firmware. Use the supported LSPosed manager for reversible disabling of the old module; keep it until the replacement behavior is verified.

## Candidate verification

44 protocol checks, 32 transport checks, 18 native head-tracking state checks, and 15 WebUI scenarios ran successfully. Android DEX, shell parsing and two identical packaging runs passed. ZIP digest `170a139f3e456c7a4b7b113ad29a2dd79dbaec54eb32c4a2339a4a2de6736d5e`, 180889 bytes. All 15 staged runtime file hashes matched the ZIP. No reboot or hot swap was performed.

Hardware acceptance still required: start with no competing legacy transport; query and verify capabilities; operate each supported ordinary setting, read it back and restore original values; interleave control operations with genuine head tracking and check the same socket owner; switch to OFF and Fixed and confirm no background HVS, then confirm real-frame recovery. Do not treat a valid ACK alone as confirmation.

## Hardware checkout and rc2

A single authorized reboot activated rc1. The original WebUI advisory lock initially failed on Android mksh with a close-on-exec file descriptor, incorrectly reporting busy before sending a command. rc2 explicitly inherits that descriptor; a second process was blocked during acquisition and could acquire after close. The verified shell-only fix was applied atomically without rebooting or changing the loaded Java backend.

After the shell fix, one real handset refresh returned verified L/R/case battery and charge state, ANC state and strength, wearing detection, multipoint enable, game latency, quality-first mode and EQ inventory. No setting was written. Both earbuds were reporting charging and no fresh poses were observed in that window, so simultaneous HVS frame delivery was not yet verified. The system Melody host appearing in the process list does not establish LSPosed injection; the owner reported the old module disabled before the reboot.

Replacement rc2 archive SHA-256 `bb88d28e63b8709f7074237df9ff5e953ca90e896b27bf41e74b9e45c3bed749`, 180977 bytes, reproducible; stage without a second reboot. The change is limited to shell descriptor inheritance and release metadata.

### Concurrent hardware acceptance

01:19 local: Android was in world-relative Head Tracking on the agreed FreeBuds media route. A full accessory GET refresh succeeded in the existing managed transport while genuine pose delivery continued. The local owner and bridge were unchanged; the SPP open counter was unchanged. Native delivered reports increased from 1 to 294 between telemetry samples 10.012 s apart, with no host suppression. The adjacent HVS raw snapshot showed 292 frames and 25 ms most-recent-frame age. This verifies concurrent readback, not writes or a complete legacy feature replacement. No user setting was changed.
