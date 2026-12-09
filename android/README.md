# FreeBuds Pro 3 — Android research client 0.1

Native Android app; no root, hidden Bluetooth APIs, firmware flashing, telemetry or background services. Android 8+; choose the already-paired headset, connect using standard SDP SerialPort UUID, receive and decode two candidate 0x5A formats, and export bounded raw RFCOMM reception locally. Android 12+ asks for BLUETOOTH_CONNECT only. Only explicitly requested, documented read-only battery (01 08) and ANC status (2B 2A) requests are transmitted. Their valid replies establish a transport handshake, not HVS activation. No undocumented write is implemented. External evidence: https://github.com/silverpoetry/HyperEars/blob/main/docs/huawei-freebuds-protocol.md.

Offline model enables/disables synthetic pose emission and shows internal HVS candidate control bodies and wrapped candidate frames without transmitting them. Real incoming frames are separately identified as actual bytes with unverified pose semantics. Four values remain in raw order; do not assume WXYZ or axis mapping. The app does not integrate with Android system Spatializer or claim working spatial audio. Hardware acceptance requires actual HVS captures, session establishment, enable/disable, recenter, axis calibration and audio behavior testing.

Build with JDK 17, Android SDK 35, Gradle 8.9 and AGP 8.7.3:
```sh
cd android
gradle :app:testDebugUnitTest :app:assembleDebug
```
CI builds and publishes the debug APK under Actions → Android research client → Artifacts. Install APK manually only after build succeeds.

Research: ../research/2026-12-10-pro3-spp-binding.md, ../tools/receive_hvs_candidate.py, ../tools/hvs_control_fixture.py. Source files consumed directly under the repository's owner rule; CRC validation applies only to the live/fixture protocol, not source artifacts.


## 2026-12-10 — Android 0.1 build successful
- Android CI run 48350148305: successful JVM protocol tests, Android Gradle debug assembly and Android unit tests; artifact `FreeBuds-HT-research-debug` (ID 16308627013): https://github.com/martian53058/freebuds_analysis/actions/runs/48350148305 . Artifact retention 30 days; all source/Gradle files committed permanently, so rebuild is reproducible. Requires login to download Actions artifact.
- Python functional CI run 48350148332: success. DSP local tests: 2/2 passed.
- APK is a research client, NOT a completed headset head-tracking solution: documented battery/ANC read probes, SPP connect/receive, candidate HVS parser, offline enable/disable simulation, local capture export. Actual HVS Bluetooth service, activation, coordinates, timing, audio/spatializer and end-to-end testing remain unverified (no headset/capture). No undocumented write issued; no claim of hardware success.
- Stop treating source custody as a gate; use current repository sources directly. Current next research task is external HVS transport/activation/axis semantics and DSP cross-core route, followed by paired-device experiments.


## 2026-12-10 — first owner-reported real Pro3 SPP test
**CONFIRMED_RUNTIME (owner screenshot, not raw packet inspection):** the v0.1 research Android app has successfully received a valid public-protocol battery response from an actual HUAWEI FreeBuds Pro 3: overall 63%, left 63%, right 65%, case 43%. Therefore the Android standard SPP UUID connection and direct 5A battery request/response implementation have real-device support. Screenshot also shows offline simulation; v0.1 intentionally disconnects SPP when simulation starts, so its four quaternion-like values are synthetic, not headset telemetry. ANC response, link timing and true HVS commands are not established by this screenshot. Raw RX file was provided but not readable in this session; no fabricated contents, no public raw log upload. Await owner-provided readable bytes or pasted hex.

v0.2 diagnostics separate live connection, battery, ANC and pose from simulation, preserve both independent read responses, and offer bounded text TX/RX capture with relative local timestamps for explicit user copying. No new headset commands or undocumented writes. Raw export retains a snapshot before Android leaves the foreground. New local analyzer tools/analyze_rfcomm_capture.py decodes CRC-valid frames and retains opcode/field evidence for owner-provided captures. Host tests are separate from physical verification. Next: inspect raw capture or v0.2 text log and obtain an official HVS off/on motion capture before sending unproven HVS controls.
