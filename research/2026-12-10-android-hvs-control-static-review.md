# Android-only HVS control path — firmware static review

Date: 2026-12-10  
Target: HUAWEI FreeBuds Pro 3, firmware family BTFT0018 / HarmonyOS 5.0.0.232 (F003H003C00).  
Scope: static firmware evidence only. No undocumented Bluetooth command was transmitted, no firmware was modified or flashed, and no HarmonyOS phone was used.

## Executive result

The firmware contains a substantially stronger Android-control candidate than the old AT command:

- **HVS control candidate:** internal command `0x2B/0x58`, with TLV tag 1, length 1, value 0/1. The handler is `0x101643D0`; it has session/state guards, changes HVS state, and signals task 37. Its response is `0x2B/0x58`, tag 2, length 1.
- **Pose-output candidate:** internal `0x2B/0x59`, with tag 1 length 4 and tag 2 length 16. The 16-byte field is likely four float32 orientation components, but the component order, coordinate frame, units, timestamp and semantics of tag 1 are unresolved.
- **Possible capability/status query:** `0x2B/0x5A`; its handler returns three one-byte fields, all set to 1. The meaning of those fields is unknown.
- **Separate diagnostic AT path:** `AT^HT=0/1` is a valid static parser/handler candidate, but its ingress is an internal commu/AT queue. No evidence yet makes it the Android SPP control interface.

The phone-side HVS command path shares the same serializer and generic reply path as the known ANC `0x2B/0x2A` command. This makes `0x2B/0x58` the best current Android-control candidate. It is **not yet a proven on-air SPP command**. The missing proof is the physical bridge between the HVS class-3 commu route and the Pro3 SPP service.

## 1. Diagnostic AT^HT path — distinct from the Android HVS candidate

Source: `research/2026-12-09-component05-at-ingress-registry.md`, `analysis/component05/at-ingress-registry.json`, and `disassembly/component_05/at_ht_control/disassembly/`.

- The `AUDIO_AT_CMDS` table has a row at component-05 source address `0x10125130`: name pointer `0x100F3A0D` (`AT^HT`), type 2, handler Thumb pointer `0x101AAB6D` (instruction address `0x101AAB6C`).
- The shared AT parser `0x1009F274` scans the command prefix until `=` or CR, then passes the argument pointer to the registered handler. The parser dispatch is reached by task 9.
- The `AT^HT` handler calls the decimal numeric parser (core `0x100BBECC`, base 10). Its 1 and 0 branches enter different internal lifecycle helpers: `0x101C03C8` and `0x101C042C`. The first uses key `0x401` and shared state routine `0x1019F764`; the second uses key `0x404` and helper `0x1019F7B6`.
- The task-9 ingress accepts internal selectors AA/AB/AC. The AA callback `0x10094B2C` strips a six-byte internal header and forwards the remainder to the AT parser.

**Interpretation:** `AT^HT=1` and `AT^HT=0` are supported as command-string candidates by the parser and branch structure. The selector/queue path is internal; its physical origin is unknown. This must not be sent over RFCOMM as if it were a documented SPP command, and it must not be conflated with the HVS `0x2B/0x58` handler.

## 2. HVS enable/disable candidate — 0x2B/0x58

Sources: `research/2026-12-09-hvs-control-and-mailbox.md`, `analysis/component05/hvs-control-mailbox.json`, `research/2026-12-10-pro3-spp-binding.md`, `analysis/component05/pro3-spp-binding.json`, `disassembly/component_05/spp_binding/dispatch.asm`, `hvs_ack.asm`.

- The 69-entry command table contains command `0x58` at payload offset `0x67ED8`, handler Thumb pointer `0x101643D1` (instruction address `0x101643D0`).
- The common dispatcher `0x10160C88` selects the handler by the second byte of the command body. The HVS handler skips the first two bytes, parses TLVs, and retrieves tag 1.
- Tag 1's first byte is stored at RAM `0x002AC708`. The handler checks current state, a six-byte session identity/context, and additional state/template conditions. A nonzero path can copy a 12-byte contextual header into RAM `0x002AC709`.
- The handler builds an internal request with ID `0x811D`; under further state checks it calls `0x10163AE8` / `0x10163B58`.
- `0x10163AE8` can send a one-byte tag-8 event to task 37. Task 37 explicitly handles values 1 and 0 in separate state/reset branches. This is strong static evidence that the HVS control value gates the rotation/prediction path.
- The handler constructs an acknowledgement using group/command `0x2B/0x58`, tag 2, length 1. Its response shares serializer `0x10160FA4` and generic reply `0x1015DBAC` with the independently known ANC `0x2B/0x2A` command. The observed internal acknowledgement arguments include 1, 2 and 0; their exact user-visible meanings are not assigned.

**Best current request-body candidate:** `2B 58 01 01 01` to enable and `2B 58 01 01 00` to disable. These are internal command bodies recovered from the handler, not validated over-air frames. Do not transmit them until the external framing, session preconditions and route are established.

## 3. 0x2B/0x5A — fixed three-field response

The command-table handler at `0x10164904` does not parse request data. It constructs a response for `0x2B/0x5A` with three one-byte TLVs (tags 1, 2 and 3), each set to 1, then uses the same serializer and generic reply path.

Predicted internal response body:
`2B 5A 01 01 01 02 01 01 03 01 01`

This is a capability/status-query candidate, not proof that the fields mean “head tracking supported”, “enabled”, “recenter”, or any other specific feature. The next step is to trace the request origin and compare the response with the `0x2B/0x58` session guards.

## 4. Pose output — 0x2B/0x59

Sources: `research/2026-12-09-hvs-pose-output-serialization.md`, `research/2026-12-09-event4-gate-and-pc-hvs-model.md`, `analysis/component05/hvs-pose-output.json`, `analysis/component05/rotation-task-path.json`, `disassembly/component_05/spp_binding/hvs_pose.asm`, `hvs_route.asm`.

- Task 37 can conditionally copy 16 bytes into the HVS output record and queue it to task 38 (`ux_task_hvs`). The event-4 back-edge makes the default output gate statically reachable with argument 1; actual runtime event delivery is not demonstrated.
- Task 38 conditionally calls the HVS sender. The serializer at `0x10163E64` constructs group/command `0x2B/0x59` with two fields: tag 1 length 4 (opaque four bytes) and tag 2 length 16.
- Internal body shape: `2B 59 01 04 <4 opaque bytes> 02 10 <16 bytes>`.
- The 16-byte field is inferred to contain four little-endian float32 orientation components because it is copied from the predictor output record. It is not yet proven that all four are a unit quaternion, nor which component is scalar, nor the sign convention, axes, reference frame, units or prediction horizon.
- The HVS sender adds a 12-byte context/header and calls the class-3 lower-message path. It selects internal IDs `0x8300` or `0x8307` depending on the context byte. This is internal message construction, not a verified Bluetooth packet.

## 5. SPP evidence and the missing bridge

- Component 03 contains a static SDP Serial Port service record at payload offset `0x31441`: UUID `00001101-0000-1000-8000-00805F9B34FB`, RFCOMM channel 1. See `analysis/component05/pro3-spp-binding.json`.
- Component 03 also contains the strings `SppSvrStart`, `Tws_Open_Spp_Server` and `Tws_Open_Spp_Client`. A direct Thumb call reaches the `SppSvrStart`-named routine. This supports the existence of an SPP service implementation but does not identify the HVS data callback.
- The owner's Android test has already connected to the actual Pro3 over SPP and received a valid battery response. That proves the standard SPP link and known public reads work on this headset; it does not prove HVS writes or pose delivery use the same path.
- The HVS acknowledgement and pose sender use a class-3 candidate node at RAM `0x002A4F98`, callback source `0x101C29A0`, and frame builder `0x101C274C`. The candidate callback handles IDs `0x8300` and `0x8307`. Its lower route proceeds through component-05 commu helpers and an indirect callback table at RAM `0x200078A8`; the known candidate backend uses mailbox/status MMIO `0x52000030/0x52000034`. The receiving peer and physical endpoint remain unknown.
- Therefore the current evidence does **not** yet prove that class-3 HVS traffic is forwarded through the SPP server, even though the SPP service and phone-facing command table coexist in the firmware.

## 6. The supplied RFCOMM capture

The supplied `pro3-rfcomm_1.bin` is a 101-byte RX-only capture containing six CRC-valid frames. It contains no `0x2B/0x58` control, `0x2B/0x59` pose, or `0x2B/0x5A` response. It is a useful basic SPP baseline, but it cannot identify the HVS activation or pose transport. It also contains no phone-to-earbud TX bytes.

## 7. Next static work — no HarmonyOS phone required

1. Trace class-3 node registration/activation and callback table population from `0x101C29A0` / `0x200078A8` to the actual SPP send callback, or prove that the route terminates elsewhere.
2. Trace component-03 SPP receive callbacks back into component-05 ingress and determine whether they can produce the internal command body consumed by the `0x2B/0x58` dispatcher.
3. Resolve the six-byte session identity and the precise state/template preconditions for `0x2B/0x58`; determine whether `0x2B/0x5A` is required before it.
4. Map the `0x8300/0x8307` context header and the exact external framing. Keep the nested internal commu envelope distinct from the direct public SPP `0x5A` frames used by battery/ANC.
5. Continue the component-04 ANCHT/DSP cross-core search only where it can explain the ARM HVS path; current evidence does not establish that the DSP is required to activate or serialize pose output.
6. Only after static route/framing is resolved, add an explicit experimental Android control path with raw TX/RX logging and strict user-triggered controls. Hardware acceptance must separately verify enable, acknowledgement, movement-dependent pose, disable and reconnect.

## Evidence boundary

CONFIRMED_STATIC: command-table rows, handler TLV layouts, internal task/event path, serializer fields, generic reply path, static SPP SDP record and class-3 callback candidate.  
INFERRED_STRONG: `0x2B/0x58` is the best phone-side enable/disable candidate; `0x2B/0x59` is orientation output; tag-2's 16 bytes are four float32 orientation values.  
UNKNOWN: actual HVS on-air request frame, SPP-to-HVS ingress bridge, class-3 physical peer, session token meaning, `0x2B/0x5A` field semantics, pose axes/order/units/timing and real-device head-tracking operation.

No undocumented command was sent and no firmware was changed.


## 8. External cross-project lead: 0x2B/0xB4 spatial-audio mode

A targeted review of the public HuaweiPods repository found a separate, newer-model feature family:

- FreeBuds 7i controller queries spatial mode using `5A000A002BB4010118020003009B3F`.
- It writes spatial mode using `2B B4`, feature TLV tag 1 = `0x18`, then tag 2 = mode: `0` off, `1` head tracking, `2` fixed.
- The same controller queries head-motion gesture state using feature `0x0B`, tag 2, and maps it separately from spatial mode.
- FreeBuds 7 adaptation notes describe the same `2B B4` feature 0x18 mode mapping, and state that write + state readback were tested on FreeBuds 7.
- FreeClip 2 also has a corresponding implementation and capture-backed test fixtures.

**Crucial model boundary:** the inspected HuaweiPods route table/controller has no matching FreeBuds Pro 3 spatial-audio mode controller or verified Pro 3 `2B B4 / feature 0x18` capture. The public implementation documents Pro 3 for ANC and other settings, but its 2BB4 spatial-mode proof is for 7 / 7i / FreeClip 2 / Pro 5 families. This is a high-value hypothesis to investigate in Pro 3 firmware, not a command to send to Pro 3. Do not copy the FreeBuds 7 packet to Pro 3 without a Pro 3-specific code path or real capture.

This is an important additional search target: inspect the Pro 3 command table for 0x2B/0xB4 and related feature dispatch, and determine whether Pro 3's older/internal 0x2B/0x58 HVS handler is a separate generation of the spatial mode mechanism or the same feature exposed through a different route.

## 9. Android OS delivery boundary

AOSP defines a Bluetooth/USB HID head-tracker protocol for Android 13+ and explains that the Android device must be configured to support that HID head tracker. For Bluetooth spatial audio, pose must be reported over the HID protocol when head tracking is enabled. Therefore there are two separate Android-side deliverables:

1. **Vendor control/telemetry:** activate the Pro 3 HVS session and retrieve its pose over the actual earbud transport.
2. **Android spatializer integration:** expose the pose through an Android-compatible head-tracker path (potentially HID over Bluetooth, or a supported OEM dynamic sensor path). A normal app reading an SPP socket and drawing a quaternion does not automatically make Android's system spatializer consume it.

AOSP references:
- https://source.android.com/docs/core/interaction/sensors/head-tracker-hid-protocol
- https://source.android.com/docs/core/audio/implement-spatial-audio

This makes the final requirement broader than merely parsing `2B59`: the Android host must receive pose in a system-recognized head-tracker interface, and device/OEM support for that interface must be checked separately.


## Follow-up report

The next-stage analysis has expanded this initial static review. See research/2026-12-10-pro3-hvs-spp-hid-pose-format.md for the Pro 3 SPP/RFCOMM binding, six-byte session guard, sequence-counter and scalar-first quaternion recovery, and SHID EAR HID descriptor analysis.
