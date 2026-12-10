# First successful real-device native HVS activation and pose stream

## Evidence classification
CONFIRMED_RUNTIME (owner-reported v0.3 HVS application log, 2026-12-10). Hardware: paired FreeBuds Pro 3 on the owner's non-Huawei Android handset (OnePlus 13 / ColorOS 17 in project context). This supersedes the earlier *unknown* HVS wire/start/pose status for this tested configuration. The assistant did not independently operate hardware or receive an HCI trace; the log reports CRC-valid HVS frames only. No personal raw log is published.

- Start accepted, ACK 0 after 40 ms; first pose 57 ms after start.
- No pre-start pose. 886 valid-norm active samples, 885 advancing sequence steps, no duplicate, reordering, gap or invalid norm in the active window. Sequences 1–886 active, sequence 887 after the stop request. RX 28,406 bytes = 887 × 32 + 2 × 11, and TX 22 bytes, as reported.
- First pose at 4142 ms and last active pose at 34080 ms on the app monotonic relative clock: 885/29.938 = 29.56 Hz, consistent with ~30 Hz. These are host receive times, not independently measured sensor sampling or algorithm latency.
- Maximum relative quaternion rotation 102.5°. Independent selected sample decoding: first quaternion (1,0,0,0); sample at sequence 776 has w≈0.626229, quaternion norm≈1.00000005, shortest rotation≈102.455°. This supports scalar-first float32 layout and a real rotation stream. Axis alignment, action timestamps and exact physical angles remain unproven.
- Stop requested at 34088 ms; one remaining sample at +17 ms and ACK 0 candidate at +41 ms, then no more logged frames. Strong evidence for stop in this trial, not proof of indefinite stream cessation or reconnect/reboot behavior; post-ACK observation duration is not reported.
- Android Spatializer at query time: available=true, enabled=false, head tracker available=false. Since the system effect was disabled, false does not establish absence of compatible hardware in all configurations. It is not evidence that the earbud rendered spatial audio, either.

## Decision
Native activation and streaming are now empirically supported on the tested non-Huawei phone. Do not repeat firmware re-extraction or blindly try new private control commands. Prioritize the direct earbud rendering hypothesis (route A). The owner still needs to report whether the sound field remained spatially anchored during the actual trial and whether audio playback continued while the app was in foreground. A repeatable off/on/off comparison of the same sound, using normal product controls and the existing bounded trial, with the phone fixed and system spatialization disabled for isolation, would distinguish a pose stream from an audible native effect. If audio behavior is unchanged this does not exclude source-format or render-mode prerequisites. Coordinate calibration and sustained stop/reconnect testing remain open.

Aggregate-only record: analysis/component05/hvs-v03-real-device-summary.json. No raw capture, identifiers, credentials or personal logs are uploaded.
