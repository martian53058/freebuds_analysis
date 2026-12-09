# FreeBuds Pro 3 HVS: SPP route, pose format and HID profile

Date: 2026-12-10  
Target: HUAWEI FreeBuds Pro 3, BTFT0018, HarmonyOS 5.0.0.232 (F003H003C00).  
Scope: static analysis of the owner-provided firmware images and public Android protocol implementation. No undocumented command was transmitted, no firmware was patched or flashed, and no HarmonyOS phone was used.

## Executive findings

1. The best Android control candidate is a Pro 3 SPP/RFCOMM command body 2B 58 01 01 01 (enable) / 2B 58 01 01 00 (disable). Full candidate frames with the Pro 3 outer framing and CRC are listed below. This is INFERRED_STRONG, not a live hardware result.
2. The 2B 58 handler has a six-byte session identity guard. The identity is not an explicit TLV in the request; it is compared against the current internal session context. The session registry producer is not yet traced.
3. The 2B 59 output record is now much better understood: tag 1 is a uint32 little-endian frame sequence counter; tag 2 is a four-float quaternion in scalar-first w,x,y,z order. The quaternion order is a high-confidence static inference from the predictor's identity initialization [1,0,0,0] and the output-copy path.
4. Component 03 does contain a real HID service called SHID EAR (UUID 0x1124), but its 80-byte report descriptor is a mouse/consumer-control device, not an Android head-tracker sensor.
5. Therefore an app-level Android controller/pose reader is plausible; system-wide Android Spatializer integration is a separate problem and cannot be obtained merely by reading SPP bytes in an ordinary app.

## 1. SPP/RFCOMM evidence and the HVS bridge

Component 03 contains a static SDP Serial Port service record at payload offset 0x31441:
- UUID 00001101-0000-1000-8000-00805F9B34FB
- RFCOMM channel 1

The public HuaweiPods implementation provides a cross-project anchor for the Pro 3 command path:
- HuaweiL2capAncController.kt uses SPP_UUID 0x1101 with createRfcommSocketToServiceRecord.
- HuaweiAncPackets.kt defines the modern FreeBuds ANC query body 2B 2A 01 00, producing the known frame 5A0005002B2A0100427E.
- DeviceCapabilities.kt enables ANC state readback for the Pro 3 route.
- HuaweiRfcommResponseParser.kt parses the corresponding 2B2A response.

In Component 05, 2B2A and 2B58 are entries in the same 69-entry command dispatcher. Both handlers use serializer 0x10160FA4 and generic reply 0x1015DBAC. The 2B59 pose sender also reaches the same class3 lower-message helper 0x1014D12C used by the command/reply path.

**Conclusion:** the HVS 2B58 control, its acknowledgement, and likely 2B59 pose notifications use the same Pro 3 phone-facing SPP/RFCOMM route as the known 2B2A read. Confidence is INFERRED_STRONG. A live 2B58/2B59 capture is still required to prove it.

## 2. 2B58 enable/disable candidate and session gate

Command table entry:
- group/command: 2B/58
- handler: 0x101643D0 (Thumb pointer 0x101643D1)
- request TLV: tag 1, length 1, value 1 or 0
- response: 2B/58, tag 2, length 1
- state RAM: 0x002AC708
- accepted path can signal event 8 to task 37.

Candidate body and full SPP frames:
- enable body: 2B58010101
- enable frame: 5A0006002B580101014209
- disable body: 2B58010100
- disable frame: 5A0006002B580101005228

The outer framing follows the known Pro 3 format: 5A, flags 00, uint16 little-endian length, group, command, TLVs, CRC16/XMODEM big-endian. The length field is body length plus one, matching the existing Pro 3 packet builder/parser. CRC values have been checked against the known 2B2A query frame.

**These are static candidates only. No write was sent.**

### Session precondition

The 2B58 handler:
- calls 0x1014EA9C to obtain a six-byte identity from the session registry at RAM 0x002ABEF4;
- obtains the current context through getter 0x1015C454, which returns RAM 0x002AC6C4;
- compares six bytes before proceeding;
- does not parse a separate six-byte token from the 2B58 TLV body.

The registry manager is 0x1014EC30. Its only direct caller found in this image is 0x101556B6, reached from an internal event handler at 0x1015568E. This looks like session lifecycle bookkeeping, but the event producer and exact identity semantics remain unresolved. It may be a connection-bound peer/session identity; do not assume it is a Bluetooth MAC until the producer is traced.

The ACK tag-2 values seen in static branches include 0, 1 and 2; their meanings are not assigned. An ACK alone must not be treated as proof that head tracking is running.

## 3. 2B5A status/capability candidate and the 2BB4 model boundary

The 2B5A handler returns three one-byte TLVs:
- tag 1 = 1
- tag 2 = 1
- tag 3 = 1

Their meanings are unknown. A read-only query candidate, not transmitted, is:
5A0005002B5A01009A76

The Pro 3 2BB4 handler at 0x1015DA34 checks tag-1 value 0x0D. No 0x18 branch was identified in that handler. The 2BB4/feature-0x18 spatial-mode mapping documented for FreeBuds 7/7i/FreeClip 2 must not be copied to Pro 3 without model-specific evidence.

## 4. 2B59 pose record: sequence counter plus scalar-first quaternion

The task-37 producer writes a record at RAM 0x002B427C:
- offset 0, bytes 0..3: frame sequence counter
- offset 4, bytes 4..19: four float32 quaternion
- offset 20: status word (not serialized by the 2B59 TLVs)
- offset 24, RAM 0x002B4294: additional three-float vector (not serialized by the 2B59 TLVs)

The sequence counter lives at 0x002B42A4, is incremented at 0x1018ACAA, and is copied into the record at 0x1018AEC0. Therefore tag 1, length 4 is a uint32 little-endian sequence number, not an arbitrary opaque float.

The 16-byte quaternion is produced through wrapper 0x100DEAA8 and function 0x100E3B4C. That function performs four-component VFP rotation math and initializes the identity rotation as [1.0, 0.0, 0.0, 0.0]. It copies the four components in that order. This supports a scalar-first quaternion convention:
- q[0] = w
- q[1] = x
- q[2] = y
- q[3] = z

Internal 2B59 body:
2B 59 01 04 <sequence uint32 LE> 02 10 <w,x,y,z float32 LE>

Candidate complete SPP frame shape:
5A 00 1B 00 2B 59 01 04 <sequence uint32 LE> 02 10 <16 quaternion bytes> <CRC16/XMODEM BE>

The additional three-float vector at 0x002B4294 is not present in the serialized 2B59 fields; its semantics are still unknown. Quaternion coordinate frame, axis mapping, sign convention during motion, sample rate, time scale and prediction horizon require a real movement capture.

## 5. Component 03 SHID EAR HID profile

The Component 03 image contains the string SHID EAR at raw payload offset 0x51917. The associated profile initialization begins at runtime address 0x8FCE0. Its registration path calls the generic service registration function 0x8C260 with service class UUID 0x1124 (HID). The profile configures HID Control and Interrupt PSM values 0x0011 and 0x0013.

The profile copies an 80-byte HID report descriptor from runtime address 0x8FFC6 (raw payload offset 0x51C06). Descriptor hex:

05010902A1010901A10085020509190129031500250195037501810295017505810105010930093109381581257F750895038106C08503050C09E909EA0A24020A2302950475018102950175048101C0

Decoded report structure:
- Report ID 2: Generic Desktop Mouse/Pointer collection; buttons 1-3; relative X, Y and Wheel, each signed 8-bit.
- Report ID 3: Consumer-page controls including usages 0xE9, 0xEA, 0x0224 and 0x0223.

This is a real HID service, but **not** an Android head-tracker HID descriptor. It has no Sensor Usage Page 0x20, no Custom Value 1 usage 0xE1, and no AOSP head-tracker descriptor string. Searches across the available component images 03/04/05/06/07/09/0A found no AOSP descriptor string or 05 20 09 E1 descriptor prefix. This negative search is limited to the available extracted images; it does not prove absence from omitted or runtime-generated components.

## 6. Android integration boundary

AOSP's Bluetooth head-tracker HID protocol uses the Sensors usage page (0x20), Custom Value 1 (0xE1), and the descriptor string #AndroidHeadTracker#1.0. AOSP spatial-audio documentation requires a system-recognized head-tracker path and OEM/system support.

The existing SHID EAR mouse/consumer descriptor cannot be interpreted by Android's Spatializer as a head tracker. A normal APK can still:
1. connect to the earbud's SPP service;
2. issue a validated 2B58 control after the session gate is understood;
3. receive and decode 2B59 sequence/quaternion frames;
4. use the quaternion for an app-specific spatial renderer or visualization.

For system-wide Spatializer tracking, a separate privileged/system bridge (for example a supported OEM sensor/HID path) or a firmware change that exposes the correct sensor HID descriptor and reports would be required. Merely reading SPP in an ordinary app does not register a system head-tracker sensor.

AOSP references:
- https://source.android.com/docs/core/interaction/sensors/head-tracker-hid-protocol
- https://source.android.com/docs/core/audio/implement-spatial-audio

## 7. Next stage — continue without a HarmonyOS phone

1. Trace the producer/registration path for the six-byte session identity and determine whether SPP connection automatically satisfies the 2B58 session gate.
2. Trace the class3/mailbox route and its receiving core; preserve the strong SPP inference but do not call it live-confirmed.
3. Use the read-only Pro 3 SPP decoder added at tools/decode_pro3_hvs_spp.py to inspect future raw RFCOMM captures; no command sending is implemented.
4. When the owner explicitly performs a controlled hardware test, first capture read-only 2B5A/2B2A behavior, then test 2B58 enable/ACK and 2B59 pose, then disable and reconnect. Do not blindly replay a candidate frame.
5. With a live movement capture, resolve quaternion axes, handedness, reference frame, output rate and prediction horizon.

No undocumented write was sent. No firmware was modified or flashed. Hardware end-to-end progress remains 0%.
