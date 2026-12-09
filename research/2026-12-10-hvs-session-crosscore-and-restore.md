# Pro 3 native HVS: session ownership, second control, and controller route

## Goal and evidence boundary

Only native headset head tracking is in scope: activation, motion-dependent pose, mode restoration, and spatial audio on a non-Huawei Android phone. This checkpoint uses the already-uploaded Component 03 and 05 directly. Static observations below use Component 05 **source addresses** (base 0x10090000) and Component 03 **runtime addresses** (mapped through its embedded copy directory). Globals are RAM addresses. This is not a hardware success claim. No headset command was transmitted.

## HVS-ANDROID-019: exact 2B58 session ownership guard

* CONFIRMED_STATIC: dispatcher 0x10160C88 copies a 12-byte context from its first argument into RAM 0x002AC6C4 (0x10160CA2), before dispatching on body[1]. The context is not a separate TLV supplied by the HVS client.
* 0x1014EA9C copies six bytes from registry RAM 0x002ABEF7 only if registry byte +1 is nonzero. The call at 0x10164450 ignores the return code after zero-initializing the local six-byte buffer.
* Define S = saved HVS header first six bytes (0x002AC709), A = current registry identity, C = current command context first six bytes. For binary runtime and requested states, after successful parsing and before state update, the exact rejection condition at 0x101644B8..0x10164528 is **S == A && S != C && (runtime == 1 || requested == 1)**. The earlier summary “active identity must match current context” was too broad. A fresh activation is not unconditionally required to have A == C; that is a different check found in 2BA7.
* If global RAM 0x002AC5E8 byte 0 is 2, 0x101643E8..0x101643F6 returns ACK 1. Ownership rejection returns ACK 2. The accepted branch writes tag1 to 0x002AC708; enable copies all 12 bytes of current header to 0x002AC709, then returns ACK 0 (0x1016457A) before invoking the actual task event. Invalid parse or missing tag has no equivalent confirmed ACK. ACK 0 proves only handler acceptance, not rotation task activation.
* 0x101645D0 sends ID 0x811D, 12 bytes. Layout: byte0 = runtime equals 1, byte1 = saved header byte7, byte2..7 = saved header first six bytes, rest initially zero. This is an internal cross-core request, not an external frame or extra TLV.

## HVS-ANDROID-020: Component 03 produces active-session lifecycle events

* CONFIRMED_STATIC: Component 03 runtime 0xBE180, payload offset 0x7FDC0, constructs byte0 from its input state (5/6 normalized to 3, then helper 0xA0B30), copies six bytes of input identity to bytes1..6, sends ID 0x8400 at 0xBE1BA through 0xBDF74 -> 0xBD334 -> 0xBD29C. Its descriptor at payload offset 0xDEEC4 is ID 0x8400, length 8, selector 1. The eighth byte is not interpreted by this analysis.
* Component 05 internal event dispatch 0x10156534 indexes table source 0x100F7908, entry 0x8400 -> 0x10155691. At 0x101556B2, byte0 becomes the state parameter and the pointer advances one byte; 0x101556B6 calls registry manager 0x1014EC30 with identity and state. That manager updates per-peer record byte +0x15 and conditionally copies identities into the active registry. The producer and consumer now match in ID and layout.
* Component 03 callers include 0x9C3B8, 0x9CC76, 0x9DE38, 0x9DE68, 0xB82D0 (direct branches). 0x9CC76 handles event ID 0x1F5, passing record prefix and byte7 as input. This is connection/profile-related bookkeeping (INFERRED_STRONG). The six-byte record is consistent with a Bluetooth peer address; exact external event/profile semantics still need the producer above these callers. A normal first-party SPP connection may suffice, but that remains unproven. Do not fabricate/spoof identity or modify registry state.

## HVS-ANDROID-021: separate 2BA7 restore/desired-state control

* CONFIRMED_STATIC: phone-facing table row at Component 05 offset 0x67EE0 is 0xA7 -> 0x10164715, next to 0x58 and 0x5A. Handler 0x10164714 takes a tag1 from the same TLV parser. It compares six active registry bytes with current context at 0x10164782..0x10164794; on equal it stores tag1 byte into RAM **0x002AC715**, separate from runtime flag 0x002AC708.
* It calls 0x101641DC; that serializes a 12-byte internal record (type 0xF, length 8, value and six-byte context) and sends class3 ID 0x8128. Then event 0x5D, notification group/command 2B/A7 and response helper 0x10163968 are invoked. Numeric response arguments: 100000 if accepted, 100001 missing tag, 100005 peer mismatch; don't assign additional meanings beyond branches.
* 0x10164838 is the separate incoming synchronization-table handler for A7 (row offset 0x67D20); it writes the same desired byte and calls the 0x8128 helper. 2B58 has its own sync row offset 0x67D18 -> 0x101646A5, copying runtime byte and 12-byte header.
* **Operational role:** 0x10163BAC only when both state bytes are 1 and desired byte is 1 writes runtime flag 1 and invokes 0x10163AE8. Therefore A7 sets a *restore/desired* flag; 58 sets the immediate runtime flag. This does not yet prove settings persist across reboot or that *A7 alone* activates the stream immediately. No on-air A7 packet is validated. Keep A7 distinct from 58 and from any other product's spatial-audio mode opcode.

## HVS-ANDROID-022: additional actual-start/stream gates

* 0x10163AE8 permits event8=1 only with both bytes RAM 0x002ABE51 and 0x002ABE53 equal to 1, then tail-calls 0x10163A90. Value 0 does not require those two bytes. 0x10163A90 also requires RAM 0x002AC5E9 == 0 before sending event8. Successful enable may first send event11 with two-byte config (0x101639F0).
* State byte +3 is set to 1 for source event value 2 at 0x10156358..0x10156368, cleared for source value 1 at 0x10156298..0x101562A4 or value3 path 0x10156374..0x10156380. +1 is written at 0x10159656 and cleared at 0x101597D0. Physical meaning (wear/play/link/role) remains UNKNOWN; do not assume merely opening an RFCOMM socket satisfies them.
* Task38 normal record branch at 0x101640F0..0x1016418C: if either gate byte is != 1, replaces quaternion with [1,0,0,0], clears runtime flag and invokes stop helpers. Serialization requires block byte == 0, runtime flag 1, and role byte at RAM 0x002ABF32 == 2. An ACK 0 can coexist with no pose records or automatic stop.
* 0x10163B58 independently sends an eight-byte task38 message with byte6=1; do not confuse this with task37 event8. The connection state transitions call this helper (e.g. 0x101562A4).

## HVS-ANDROID-023: cross-core 0x811D receiver and controller command

* CONFIRMED_STATIC Component 03 payload 0xDED7C table row 0x811D -> runtime Thumb 0xBDC25. 0xBDC24 copies all 12 bytes, enqueues internal event 0x82 via 0xBD6F4 -> 0xC7794. Separate table row at payload 0xDF174 gives event0x82 -> 0x97B03, which tail-calls 0xA8370 for nonnull payload. Link between specific queue and handler table is INFERRED_STRONG; other unrelated tables also have ID 0x82.
* 0xA8370 treats byte2..7 as six-byte identity, runs lookup 0x9F54A and per-peer list lookup 0xA7BE0 (six-byte compare), then checks 0x9F5FE. Byte0 controls per-peer flags at offsets 0x4C/0x4D, selected by byte1==3 versus other. It builds a 14-byte descriptor with type 0x0D, subcommand 0x70 when byte1==3, otherwise 0x71; value at byte2 and six-byte peer identity at byte8..13. A handle is written at byte4..5 by 0x7F132..0x7F138.
* 0x90290 enqueues this record to 0x7F129; 0x7F128 calls 0x57854 with opcode **0xFC0B**, group 0xD, length14. This is strong evidence for controller-side vendor HCI/IPC control; 0x57854 packs the opcode and group in a request structure. It is not a public Bluetooth wire command for an Android app, and is not established as DSP audio rendering. The HVS control reaches beyond the ARM sensor task, into per-peer controller-side state.
* 0x8128 has Component03 table row offset 0xDEDE4 -> 0xBEE49; further tracing of type 0xF/len8 and audio processing pending.

## Recommendation and acceptance

The next hardware experiment must be scoped to the headset's native session: verify the 2B58 handler with actual live 2B59 sequence/quaternion stream; interpret A7 only after evidence on restore and readback. A controlled start/stop experiment must be user-approved, bounded, and must not silently convert any static candidate to verified commands. No raw private capture is published. Do not require a Huawei phone identity, fake a peer, alter device firmware or bypass a security check; use legitimate paired connection context.

Full system-level spatial audio requires establishing whether 0xFC0B subcommands and DSP/ANCHT perform rendering in the earbud, or whether the original phone consumes the quaternion and renders it. If the latter, non-Huawei Android requires its own compatible head-tracker integration with the spatializer, not merely a pose visualizer. No claim of hardware completion.

## Reproduction

Run from repository root:
```sh
python -m tools.trace_pro3_hvs_session --asm-dir disassembly/hvs_session > analysis/component05/hvs-session-crosscore.json
python -m unittest discover -s tests -p test_pro3_hvs_session.py -v
```
Capstone 5.0.6; exact component source paths appear in script. The six host tests exercise ownership, accepted-but-gated enable, disable, restore, role-dependent stream behavior, plus table extraction. Model deliberately abstracts parser/copy success and does not emulate hardware or send data. Source files are used directly, no custody comparison.

## Regression and framing correction

The newly inherited quaternion decoder exposed four failing modules because tests still expected the old ambiguous candidate_float_components key. Migrated consumers to quaternion_wxyz, corrected the synthetic fixture from scalar-last to scalar-first, and incremented the uint32 sequence per simulated frame. Also corrected the new offline SPP parser's header from a misleading little-endian interpretation to **5A + uint16 big-endian length + flag00 + body + CRC big-endian**. The two short 2B58 frames are unchanged; a frame longer than 255 bytes distinguishes these layouts. Added fragmented multi-byte-length, ACK branch and A7-value tests. Full bounded functional regression: 29 modules passed, 0 failed, 0 timed out, 0 omitted. This is host-only verification, not hardware execution.

## HVS-ANDROID-024: 2BA7 has a per-peer Component03 state counterpart

CONFIRMED_STATIC:
- Component03 0x8128 receiver at runtime 0xBEE48 dispatches on uint16 type via TBH at 0xBEE62. Table begins 0xBEE66; type 0xF jumps to **0xBEFD0**, requires length 8, copies eight payload bytes, queues event0xAA.
- Event table at payload 0xDF334 gives 0xAA -> 0x9833D (same table family as 0x82). Consumer 0x9833C compares byte0 against existing value via 0xA451C with identity pointer at byte1; on change invokes setter 0xA44B0. The getter extracts bits4..6 from per-peer record byte +0x3E, and setter inserts the three-bit field (accepts 0..7). It copies the modified 0x9A-byte peer record through 0xA1B5C and conditionally synchronizes it via 0xA2822. It also constructs a type0x2D message via 0xC09A8 (destination/transport unknown). This is a concrete second storage location for the A7 candidate, **not proven nonvolatile persistence**. Component03 queue selection remains strong inference.
- 0x841A producer at runtime 0xBE914 builds 4 bytes, first byte = supplied value; descriptor payload 0xDEF9C has length4. Caller 0xBB996 comes from case0 of event dispatcher at 0xBB916 and updates RAM 0x0001DD91/90 before notifying Component05. 05 table row 0x679D8 is 0x841A -> 0x1015627D. Its state values 1/2/3 write +2/+3 of 0x002ABE50 as described above. Physical meaning of the event is still not established.
- Gate1 setter at 0x10159640 is a callback from source table at 0x100E7EE0; it sets +1, sends class0x3C message ID0x32, and on success reaches the restore helper at 0x10159744. Together, the two independent gate event paths show why the desired flag matters during lifecycle changes. Callback source semantics require further analysis.
- No direct BL from the HVS handlers to ANCHT setter 0x1019F764 was observed; its five direct BL sites include the AT command lifecycle and parameter handlers. This bounded result does not exclude indirect calls or cross-core DSP paths. The controller-side state path does not prove spatial audio rendering location.

The extractor now emits the type-F jump-table target, 0x841A descriptor, and additional disassembly. Host tests exercise the table mappings and model behavior; hardware remains untested.
