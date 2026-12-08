# Task 38 (ux_task_hvs) and candidate head-pose message 0x2B/0x59

Date 2026-12-09. Input `firmware/components/component_05.bin`, pinned at `2969c7241e539b8feed3e741e539b8742d0e51ff`, SHA-256 `7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9`. Previous internal AT ingress checkpoint CI 48118276481 completed successfully.

## Static downstream path

The conditional task37 copy path at 0x1018ACB8 (16 bytes to RAM 0x002B4280) continues on success to 0x1018ADA2, copying a further 12 bytes into RAM 0x002B4294. Later source 0x1018AEB6 loads RAM record base 0x002B427C; thus the 16-byte field is at record+4. At 0x1018AEC0 it places the word saved from the predictor wrapper's output parameter at record+0x14. Further branch math/packing contains literal 1000.0 at 0x1018B0CC; its exact semantics are unresolved. Source 0x1018AF58..0x1018AF70 initializes an eight-byte queue envelope, stores subtype 0 at sp+0x2A and pointer to record at sp+0x24, calls veneer 0x101CE768 with r0=0x26 (decimal 38). This is a conditional internal queue-send path, not evidence that it runs.

Important limitation: the statically initialized LiteAIRotationPredict gate at descriptor +0x24 returns 1 only for argument 1; the explicit type-2 event caller at 0x1018AC94 passes 0. A subsequent raw analysis resolved the event-4 back-edge: 0x1018AD70 sets r4=1 and 0x1018AD72 branches to the gate at 0x1018AC8C. Thus the default gate is statically reachable after event 4. Real delivery and task38 send conditions remain untested. See research/2026-12-09-event4-gate-and-pc-hvs-model.md.

Tag 0xB branch of task37 (0x1018B05E) stores a byte into RAM 0x002B42B0; under state checks it calls descriptor +0x30 at 0x1018B09E with r0=0, r1=pointer to queue data at sp+0x70, r2=2. Tag 8 enters a different configuration/state path starting 0x1018AF82; no direct live publication proof from it.

## Task 38 receiver

Prior task-create scan identified index 38, metadata name ux_task_hvs, create call source 0x10163928 and entry Thumb pointer 0x10164061. Its entry at 0x10164060 waits on queue index 38 via 0x101CE638 at 0x1016407E. It examines subtype byte sp+0x12 (the producer's offset +6) and pointer at sp+0x0C (producer offset 0). It reads word [record+0x14] and passes it to 0x10163FF0 at 0x101640B4. Several conditions govern sending; a branch at 0x10164110 copies a 16-byte constant (first word 0x3F800000, remaining zero) into record+4. The path at 0x1016418C passes the record pointer to 0x10163E64. No assertion that every record is sent, that the field is always a unit quaternion, or that a real phone receives it.

## Internal message serialization

Source 0x10163E64 builds two 8-byte field descriptors on the stack. At source 0x10163EC4 it invokes 0x10160FA4 with group r0=0x2B, command r1=0x59, r2=descriptor list, r3=2, additional pointer to output length. The fields are:

| Type | Length | Data source |
|---:|---:|---|
| 0x01 | 4 | record + 0 |
| 0x02 | 16 | record + 4 |

0x10160FA4 first calls 0x10160F4C to build field nodes, then gets serialized length, allocates length+2, writes group and command bytes at 0x1016102A/2C, then calls 0x10141556 to serialize the field nodes at buffer+2. Source 0x10141556 writes the field type byte, base-128 length bytes (lengths 4/16 are one byte each) and copies raw field bytes via checked-copy veneer 0x101CE6A8 at 0x101415DC. Thus the fixed short internal body for this path is 26 bytes:

```
2B 59 01 04 <4 opaque bytes> 02 10 <16 raw bytes>
```

The 16 bytes correspond to the record field fed by the conditional predictor wrapper. INFERRED: four little-endian IEEE-754 float components of an orientation quaternion. The scalar component position, sign convention, coordinate frame and first field's meaning remain unresolved. The tool exposes raw bytes and floats as a candidate interpretation, without assuming component names or orientation convention.

Source 0x10163E64 calls 0x10163CC4 at 0x10163EDC with generated data and size. That helper builds additional framing and calls 0x1014D12C at 0x10163E04 with transport-class argument 3; lower helper calls veneers 0x101CE2C8/0x101CE310. The on-air framing, characteristic/UUID, actual destination and connection mode remain UNKNOWN. Do not send this internal body directly over Bluetooth as if it were a validated protocol.

## Offline decoder and validation

tools/decode_hvs_pose_body.py decodes/encodes exactly the canonical 26-byte internal body fixture, checks structure, and reports four raw candidate floats without imposing component ordering. Tests cover round-trip, malformed messages, exact raw byte anchors, and (in the subsequent checkpoint) integration with the existing predictor output. It does not initiate a connection, send commands, emulate full firmware, or claim hardware validation. The next gate is to confirm actual runtime delivery and task38 send conditions and trace 0x1014D12C lower message dispatch to actual external interface, stage component03/04, and validate live hardware.
