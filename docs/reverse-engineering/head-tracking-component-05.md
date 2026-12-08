# Component 05 — head-tracking findings

**Superseded cross-image attribution (2026-12-09):** 0x2032 is strongly inferred HCI LE Set PHY in component03. The earlier component03-to-component05 sensor edge is withdrawn. See the latest class3/commu report in research/2026-12-09-class3-commu-and-component03-correction.md. Historical text follows.


**Firmware identity:** exact BTFT0018 archive and component-05 payload hashes have been revalidated. Static facts below are tied to this revision. Task execution and end-to-end hardware behavior remain unproven.

## Native image and startup mapping

Component 05 is a raw ARM Thumb image, not a native ELF. A synthetic ELF wrapper is used only for disassembly tooling.

- Component-05 payload size: 1,307,384 bytes.
- SHA-256: 7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9.
- Source-image mapping used by the disassembler: 0x10090000.
- Startup Thumb pointer at payload offset 0x4: 0x101CE131; code begins 0x101CE130.

Startup copy table:
- 0x10094650 → 0x00080188, length 0x52AB8 (copied code region).
- 0x100901E0 → 0x20001000, length 0x4470 (initialized data).
- BSS clear: 0x20005500..0x2000F818.

The predictor code is inside the copied code region. Copy-derived execution addresses (not runtime-PC verified):
- payload 0x53950 → 0x000CF488;
- payload 0x53B4C → 0x000CF684;
- payload 0x53F14 → 0x000CFA4C;
- payload 0x4EAA8 → 0x000CA5E0;
- payload 0x53D7C → 0x000CF8B4;
- payload 0x549F8 → 0x000D0530.

Do not reuse the earlier provisional 0x20054xxx mapping; it was based on misreading the BSS-clear literal as a code-copy destination.

## Task and module strings

| String | Payload offset | RAM address after initialized-data copy |
|---|---:|---:|
| sensors_data_task | 0x1D03 | 0x20002B23 |
| rotation_perdict_task | 0x1DF3 | 0x20002C13 |
| mts_upload_data_task | 0x1E5D | 0x20002C7D |
| mts_uart_service_task | 0x1E8C | 0x20002CAC |
| mts_uart_service | 0x1EA2 | 0x20002CC2 |
| LiteAIRotationPredict | 0x621B1 | source-image string |

Pointer references to these names exist in the copied initialized-data region at payload offsets 0x30A8, 0x32AC, 0x31B0, 0x335C, 0x3204, 0x3394, 0x3228 and 0x33AC. The surrounding tables contain additional numeric fields. Their structure and task-creation consumer have not yet been proven.

## Predictor and AHRS

- Sensor ingestion/processing candidate: payload offset 0x53950.
- Four-sample predictor: payload offset 0x53B4C.
- Sensor filtering: payload offset 0x53F14.
- Postprocess: payload offset 0x53D7C.
- Correction/relocalization candidate: payload offset 0x549F8.

The wrapper at payload offset 0x4EAA8 calls 0x53B4C, then branches to 0x53D7C. The predictor reads four historical four-component samples, fits each component by linear least squares, and normalizes the result. Quaternion interpretation is strongly supported by the adjacent multiply, norm, normalization and interpolation helper cluster around 0x5435C–0x5472C.

Unknowns: timebase, sample spacing, horizon, q/-q sign handling, invalid-history fallback, axis convention, and the final output consumer.

## Newly discovered external command candidate: AT^HT

The `AUDIO_AT_CMDS` group descriptor at payload offset 0x66B20 points to a command table beginning at payload offset 0x9519C.

The `AT^HT` entry at payload offset 0x95130 is:

| Field | Value |
|---|---|
| command-name pointer | 0x100F3A0D |
| command string | `AT^HT` at payload offset 0x63A0D |
| type field | 2 |
| handler Thumb pointer | 0x101AAB6D |
| handler instruction address | 0x101AAB6C |

First-pass handler behavior:
- rejects a null input;
- calls parser/helper at 0x101CE718;
- branches based on a return value of 0 or 1;
- on the value-1 path builds a three-byte record `[1,0,0]` and calls state/property helper 0x101C03C8;
- on the value-0 path calls helper 0x101C042C;
- generic `\r\nERROR\r\n` and `\r\nOK\r\n` response strings are present in the handler's control paths.

This is a high-priority candidate for the external head-tracking control interface, but the command name alone does not prove that interpretation. The exact accepted syntax, semantics of 0/1, property key, persistence, and downstream effects are unresolved.

## Separate raw sensor command

The `SENSOR_CMD` group contains `AT^TSENSOR`. The two previously recovered read-only combinations return three signed 32-bit integers. This is raw sensor access, not proof that the head-tracking feature is enabled or that the predicted orientation is exported.

## Next analysis

1. Resolve AT^HT parser/helper and property/state helpers.
2. Trace AT^HT side effects into the predictor task and output pipeline.
3. Decode the task-name pointer tables and find the task-create consumer.
4. Trace the predicted quaternion into MTS/Bluetooth/DSP output.
5. Determine the phone-side control and consumption protocol.


## Task-table correction (2026-12-05)

The previous interpretation of the table at payload offset 0x31B0 as a four-entry [name, stack, entry pointer] table is withdrawn. The actual arrays are metadata at 0x2FF4 (48 × 12 bytes), stack sizes at 0x3234 (48 × 8 bytes), and runtime handle/state at 0x318 (48 × 16 bytes). None stores the task entrypoint. The generic create wrapper at 0x100A0248 receives the task index in r0, the entry Thumb pointer in r1, and an additional argument/attributes pointer in r2.

The task-name/stack associations are confirmed (including index 47's mismatch: metadata name mts_uart_service_task, stack-table name mts_uart_service). Direct create callsites have been mapped for indices 0,1,2,3,5,9,10,13,16,19,28. The four target indices 15,37,44,47 still have no proven entrypoint. Accordingly, 0x53950, 0x53B4C, 0xF8288 and 0xF85C8 must be treated as code-analysis leads, not task entrypoints.


## Task-entry mapping and MTS response path (2026-12-05)

The indexed task-create wrapper at 0x100A0248 receives the task entry pointer separately in r1. Twelve direct callers have been mapped, including index34 daemon_thread_task. All 12 entry pointers fall inside component05's copy destination 0x00080188..0x000D2C40 and inverse-map to valid component05 Thumb code using source = 0x10094650 + (entry_code - 0x00080188). Do not attribute these pointers to component03 or component09 by their numeric prefixes.

The target indices 15 sensors_data_task, 37 rotation_perdict_task, 44 mts_upload_data_task and 47 mts_uart_service_task still have no proven create caller. Separate direct thread-create calls create app, rpc and log_task, while daemon_thread_task dispatches a three-slot callback table at 0x20005760.

The MTS service-loop candidate at 0x101885C8 calls upload helper 0x10188288. It also dispatches through external tables at 0x002B4210 and 0x002B3EAC; no direct AudioCmdProcess call is present, but an indirect route cannot be ruled out.

The AT^HT response veneer 0x101CECB8 targets Thumb pointer 0x0008ACD5. Through the component05 copy map this resolves to source 0x1009F19C, which wraps the internal queue writer 0x1009F0D0. The physical transport is unknown. Component09 has a separate image at an overlapping numeric address; do not conflate the two.


## AT response output-path correction (2026-12-05)

The response veneer at 0x101CECB8 points to Thumb address 0x0008ACD5, code 0x0008ACD4. This address is inside component-05's startup-copied code region (source 0x10094650 → destination 0x00080188), mapping to source function 0x1009F19C / payload offset 0xF19C. It is not a component-09 function. That function calls the chunked writer at 0x1009F0D0 and output sink 0x1009EFF4. The sink uses runtime selector 0x2000112C and callback table 0x20006138. The channel-0xAA callback registered by commu_task is 0x00080EE5, mapping to source 0x100953AC; it builds a six-byte header plus payload and calls 0x100952C0. The header template at 0x20005520 and active selector remain unknown.

## Cross-component sensor callback

Component03 payload offset 0x92CE8 contains message ID 0x2032 with callback pointer 0x000CF489. Through the component-05 copy map this is source function 0x100E3950, which updates sensor history and calls the filter/quaternion helpers. This is a cross-component callback link; it does not prove that 0x100E3950 is an RTOS task entrypoint.

The function 0x1009F5CC maps to copy destination 0x0008B104 and is task index 9 `manufacture_task`, not `mts_uart_service_task`.


## 2026-12-06: verified control-chain call graph

See research/2026-12-06-component05-at-ht-static-callchain.md and the generated disassembly in disassembly/component_05/at_ht_control/. The exact input component is the uploaded and hash-verified firmware/components/component_05.bin.xz.

The correct set_ht_dl global store helper is 0x101BEB28 (three instructions); its literal at 0x101BEB30 is 0x002A4EB8. The previous global address 0x5837B8B8 is withdrawn. The hardware bitfield helper is 0x101BA164, with base literal 0x58379000 plus 0x2380 and mask 0x8000.
