# Component 05 — AT/HT control-chain static revalidation

Date: 2026-12-06. Device: FreeBuds Pro 3 BTFT0018, firmware HarmonyOS 5.0.0.232 (F003H003C00).

## Input and reproduction

- Repository input: firmware/components/component_05.bin.xz
- Upload commit: dcc9144df12b5f68c3142323aa41092cd8d71707
- Compressed size/SHA-256: 660,232 bytes / d8ab9a0f33517a67f7b1745fe55c9cd6f976cc0f4dbff7758c6f474a5ef17157
- Decompressed size/SHA-256: 1,307,384 bytes / 7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9
- Tool: Capstone 5.0.6, ARM Thumb little-endian.
- Successful dynamic CI run 47614094564: 11 passed, 0 failed, 0 timed out, 0 unrun. Component04 real-image test remains skipped because component04 is not uploaded.

Canonical source mapping base is 0x10090000. Source payload offset = address - 0x10090000. Copied-code RAM pointers require separate inverse mapping: 0x10094650 -> 0x00080188, length 0x52AB8.

## AT^HT

Top-level entry at payload offset 0x95130: name pointer 0x100F3A0D (AT^HT string at payload 0x63A0D), type 2, handler Thumb pointer 0x101AAB6D; code address 0x101AAB6C, payload offset 0x11AB6C.

The handler calls parser veneer 0x101CE718. Its literal Thumb pointer 0x0008F7DD inverse-maps to source stub 0x100A3CA4. That stub sets r2=10 and r1=0, then branches to wrapper 0x100BBFC4, which branches to numeric parser core 0x100BBECC.

Parser result 1 forms record [1,0,0] and calls 0x101C03C8. Result 0 calls 0x101C042C. The value-1 path calls 0x1017FAF8 with key 0x401, then shared state routine 0x1019F764; on a zero return it also reaches thunk 0x1019F7B0. The value-0 path reaches 0x1019F7B6, which forms [6,0,0], calls 0x101C0560, then 0x1019F4AC and 0x101C0D2C, before calling 0x1017FAF8 with key 0x404.

These are distinct internal lifecycle paths. Start/stop is plausible but not hardware proven. Shared state routine 0x1019F764 references structure base 0x002A3ED0, field offset 0xC8.

## AT^AUDIO

The AT^AUDIO entry at payload 0x95124 has handler Thumb pointer 0x101AB455; thunk 0x101AB454 branches to dispatcher 0x101AB168.

Tokenizer veneer 0x101CE408 loads 0x000A79FD, inverse-mapped to source thunk 0x100BBEC4, which branches to 0x100BBE74. The dispatcher resolves module and subcommand entries and invokes the command-entry handler indirectly via BLX r3 at 0x101AB356. A second BLX r3 at 0x101AB3C6 has a different pointer source and remains unassigned.

## audio_manager: ancht_set_param

Handler 0x101A0BFC, payload 0x110BFC, splits three tokens, parses them, checks p1<=5 and p2<=10, narrows p3 to one byte, packs [p1,p2,p3] and calls 0x1019F764. Parameter meanings remain unknown.

## cc0401: set_ht_dl

Handler 0x101BBE84, payload 0x12BE84, accepts only 0/1. It calls store helper 0x101BEB28; the helper's literal at 0x101BEB30 is 0x002A4EB8. It then calls bitfield helper 0x101BA164 with base parameter 0x2380 and mask 0x8000. The helper's base literal is 0x58379000, so the register address is 0x5837B380. Input 1 supplies zero (clears bit 15); input 0 supplies one (sets bit 15).

The previous global address 0x5837B8B8 is withdrawn. The verified address is 0x002A4EB8. The hardware bit's purpose remains unknown.

## AT response

Response veneer 0x101CECB8 loads Thumb pointer 0x0008ACD5, which inverse-maps to source function 0x1009F19C, payload 0xF19C. It wraps queue writer 0x1009F0D0 and an output sink/callback selector. This is the AT response path, not proof of the phone-facing pose telemetry path or physical transport.

## Evidence and limits

CONFIRMED_STATIC: command-table pointers, source mapping, parser veneer chains, AT^HT branch records and helpers, AT^AUDIO tokenization/indirect handler dispatch, ANCHT parameter ranges and record order, set_ht_dl global store and register bit operation, AT response queue path.

INFERRED: AT^HT value 1 likely starts and value 0 likely stops the feature; set_ht_dl likely controls an HT-related downlink gate.

UNKNOWN: external AT byte ingress, whether MTS UART/SPP/BLE is the actual tunnel, set_ht_dl bit business meaning, pose packet format/frequency/units/frame/phone consumer, task entrypoints 15/37/44/47.

## Next stage HT-AT-INGRESS-02

1. Scan component05 direct xrefs to 0x100A0248, 0x100B5184, 0x100B8664, 0x101AB168 and 0x100952C0.
2. Find the generic AT command input-buffer producer and distinguish top-level command-table dispatch from nested AT^AUDIO module dispatch.
3. Resolve MTS event tables 0x002B4210 and 0x002B3EAC and the four unresolved task entrypoints without guessing.
4. Only after a concrete component03 dependency is established, upload component03 as the next layer and trace SPP/Bluetooth receive callbacks.
5. Do not send AT^HT or AT^AUDIO to hardware until transport and preconditions are established.
