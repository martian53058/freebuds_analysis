# Android-native route: app-local head-tracked audio prototype

Date: 2026-12-10

## Decision

Keep the unprivileged native Android application as the primary user-facing client. A separate, optional KernelSU experiment now exposes a standalone AOSP HID head tracker through UHID when the real HVS source meets the protocol rate requirement. It does not inject into the proprietary Sensor HAL, impersonate the headset's SHID interface, modify firmware, or reverse-engineer Huawei AI Life (explicitly excluded by the owner).

The first practical audio route is an app-local renderer: the app receives the real FreeBuds Pro 3 HVS pose stream over the already validated paired RFCOMM/SPP connection, decodes a user-selected PCM16 stereo WAV file, applies a simple head-tracked stereo-stage transform, and writes PCM through Android AudioTrack to the currently selected audio route. This works without Huawei system services, but only for audio played by this app.

## Evidence that supports the route

- The owner-reported v0.3 test on a non-Huawei Android handset confirmed native HVS start ACK 0, 886 active quaternion samples, 885 advancing sequence steps, about 29.6 Hz, no active gaps/duplicates/reordering, 102.5 degrees maximum relative rotation, and a stop response. See research/2026-12-10-hvs-v03-real-device-result.md. This is a user-supplied runtime report, not a raw HCI capture independently inspected by the assistant.
- The current playback codec is owner-reported as LDAC. The earlier negative listening comparison remains: music played but no audible HVS off/on difference was heard. Codec alone does not establish the render partition.
- The Pro 3 SHID descriptor is mouse/Consumer controls, not an AOSP head-tracker report. The supplied Sony ULT OP13 ZIP was inspected: its DEX connects a real Sony headset through Android's hidden Bluetooth HID Host profile and checks SensorService/Spatializer; it does not create UHID or translate SPP quaternions. Its useful transferable pieces are the hidraw SELinux permissions and diagnostics. See research/2026-12-10-sony-ult-headtracker-op13-analysis.md.
- Android's public Spatializer API exposes capability/availability/state queries, including isHeadTrackerAvailable(); it does not expose an API for an ordinary application to inject an arbitrary external quaternion sensor.
- AOSP's system head-tracking architecture requires OEM platform configuration, a dynamic TYPE_HEAD_TRACKER sensor from the Sensor HAL, and a conforming Bluetooth/USB HID head-tracker interface. An ordinary APK cannot register that HAL sensor on an unmodified phone.

## Architecture

1. HVS transport: reuse the existing native Java RFCOMM/SPP connection and the validated bounded 2B58 start/stop trial. Keep explicit consent and the 30-second automatic stop attempt.
2. Pose handoff: publish only CRC-valid direct 2B59 WXYZ poses to a process-local, immutable snapshot bus. Timestamp with Android monotonic time at receipt; do not call packet-burst receive time a sensor timestamp.
3. Calibration: require the tester to select the yaw axis (X/Y/Z) and direction. Firmware-to-phone coordinate axes and sign have not yet been calibrated, so the app intentionally has no default.
4. Audio source: user selects a local PCM16 stereo WAV through Android's Storage Access Framework. The parser accepts RIFF/WAVE PCM format 1, two channels, 16 bits, and sample rates 8–192 kHz. Unsupported codecs/channels fail closed.
5. Renderer: the first prototype treats L/R as two virtual speakers at +/-30 degrees. It applies equal-power panning, a simple maximum 0.65 ms interaural delay, and a 35 ms yaw smoothing constant. This is a diagnostic stereo-stage model, not a measured HRTF, not full 3D binaural rendering, and not a commercial-quality spatializer.
6. Output: AudioTrack streams the rendered PCM to Android's current media route. The app requests SPATIALIZATION_BEHAVIOR_NEVER where supported to avoid double-processing. The user must route output to FreeBuds Pro 3 in normal Android audio settings.

## Hard boundaries

- The app does not capture, reroute, or modify Spotify, YouTube, games, calls, or arbitrary system audio. It only plays the selected file itself.
- This is not system-wide Android head tracking. Making all applications use the FreeBuds pose requires an OEM/ROM-level Sensor HAL + standard HID implementation or another supported platform integration; ordinary public app APIs do not provide this injection point.
- The renderer has no HRTF dataset, elevation, front/back discrimination, individualized pinna model, or measured Bluetooth end-to-end latency. It is a controlled proof of data-to-audio coupling only.
- Firmware axes, handedness and the exact mapping from earbud coordinates to listener coordinates remain unknown. User-selected calibration is mandatory; do not silently assume Z is yaw.
- HVS test remains bounded to one 30-second trial per connection. If the stream becomes stale for more than 500 ms, the app stops playback instead of rendering with an invented pose.
- No new undocumented headset commands, firmware changes, pairing bypasses, or AI Life analysis are introduced.

## Build and validation

The Android workflow is triggered by changes under android/. It runs :app:testDebugUnitTest and :app:assembleDebug, and uploads a debug APK when successful. Added JVM tests cover symmetric center stage, yaw direction, sign reversal, invalid quaternion/buffer rejection, recentering, PCM16 WAV parsing, unsupported formats and truncated headers.

A passing host test proves only parser/math behavior. It does not prove real-time audio latency, calibrated axes, audible externalization, or end-to-end hardware behavior.

## Next steps

1. Run the updated APK on the owner's ordinary Android phone while the previously validated HVS stream is active.
2. Use a known test WAV with distinct left/right impulses or tones; manually identify which quaternion component tracks yaw and which sign corresponds to rightward head motion.
3. Confirm the virtual stereo stage moves opposite head rotation and remains anchored in the room. Record subjective and preferably loopback/measurement results.
4. Measure pose-to-AudioTrack-to-Bluetooth end-to-end latency and tune smoothing and buffering only from measurements.
5. Replace the simple panner with a licensed SOFA/HRTF dataset and partitioned convolution once axis calibration and the basic pipeline are stable.
6. For the optional KernelSU path, run the diagnostic command and confirm that the ROM's Dynamic Sensor HAL registers type 37. Keep system-wide integration as a ROM/OEM-dependent path; do not claim that the app-local prototype solves arbitrary third-party audio.

## Android references

- AOSP spatial audio architecture: https://source.android.com/docs/core/audio/spatial
- AOSP head-tracker HID protocol: https://source.android.com/docs/core/interaction/sensors/head-tracker-hid-protocol
- Android Spatializer API: https://developer.android.com/reference/android/media/Spatializer
- Android spatial audio guidance: https://developer.android.com/media/grow/spatial-audio
- Android AudioTrack API: https://developer.android.com/reference/android/media/AudioTrack
