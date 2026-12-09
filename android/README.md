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
