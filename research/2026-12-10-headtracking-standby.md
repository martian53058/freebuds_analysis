# Selection-gated standby (v0.5.3-rc1)

## Regression and behavior

On the target ColorOS build, turning Spatial Audio off could leave both the device-level tracker preference and desired mode WORLD cached. In the previous build, the native bridge stopped reporting but the module kept receiving roughly 30 poses/s. This release separates the native HID registration (capability and Settings selectability) from the earbud RFCOMM/HVS transport.

For the selected, enrolled PJZ110 A2DP route, this ColorOS Settings implementation selects Head tracking only when the live Spatializer is enabled, the route's head-tracker preference is enabled, and the desired mode is WORLD. FIXED, OFF, missing/mismatched routes, and unreadable state never authorize HVS. The managed native HID remains registered without sending any poses during standby; nothing writes the system's selected mode. Missing input, actual rendering mode, and host report activity cannot replace user selection; pausing audio is not equivalent to selecting Fixed. A second positive snapshot after 500 ms guards non-atomic option changes. Negative snapshots stop transport without waiting for the positive debounce. Explicit probe, capture and test runs respect the same mode gate.

While parked there is no RFCOMM reader, HVS start/retry, or pose conversion. The process checks mode in-process at about 1.5 s intervals; the parent does lightweight stop checks and reduces expensive route dumps to about every 8 s in detected standby. On activation new samples are required; no replay or fabricated poses. Existing explicit pause/disable, legacy first-unlock rule and exact-route protection still apply.

## Verification

- Android SDK/JDK/D8 and pinned NDK build, shell parse, 18 host policy checks and 12 WebUI flows passed.
- The exact candidate's read-only worker was run on the target phone with a matching media route, live Spatializer OFF, route capability still present, per-device preference still true and desired mode still WORLD. Result: `hvs_selection=standby_spatial_off`. No Bluetooth transport was opened by the diagnostic, and no mode was changed.
- Two packaging runs were identical. ZIP SHA-256 `bba1b02b72c5b2e29798523a222f53f5812a82246944d62743ccdb87b254c02c`; 144712 bytes. Staged all 15 runtime files through KernelSU and verified their hashes against the ZIP. Active backend and boot ID remained unchanged.
- Still to verify on the rebooted target: Off and Fixed retain Settings capability while raw count stops, choosing Head tracking resumes genuine frames with the same HID, then pausing/resuming playback does not clear the choice. Check actual renderer/written counters only while playback is eligible. No power-consumption measurement yet.

### Authorized reboot checkpoint

A single authorized reboot completed. All 14 installed payload hashes checked against the ZIP, version v0.5.3-rc1 and current-boot service confirmed. The phone reported the enrolled target and the expected locked-before-first-unlock phase. At this checkpoint current route capability still reported present with Spatializer OFF; actual rendering was disabled. This is not a post-first-unlock stop/resume test.

### Post-unlock OFF check

After the first user unlock the enrolled route started directly in `standby_spatial_off`. Over two samples approximately 28 s apart, the native tracker remained registered and the route still reported tracker capability. There were zero connected HVS/SPP sessions, zero raw pose samples, and zero native deliveries. Fixed-to-tracking transition on the handset remains unverified; no system setting was changed during this check.
