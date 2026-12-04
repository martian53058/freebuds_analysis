# Project status and handoff

Last updated: 2026-12-04

## Executive summary

The exact historical source archive has now been recovered locally and re-hashed. The archive SHA-256 matches the value already recorded in the repository. Components 03/04/05 were re-extracted from the Huawei block-compressed format; components 06/07/09/0A were re-extracted from the raw component area. All seven extracted component payloads match the SHA-256 values in the package component table.

The component-05 static-analysis findings can now be checked against a reproducible local ELF/disassembly. Component 07 is identified by the system `file` utility as LittleFS v2.0 (4096-byte blocks, 190 blocks). The previously puzzling repeated `9C F1 11 CB` records are SBC audio frames, not encrypted strings or model weights; CRC-validated contiguous runs from components 05 and 07 decode successfully with FFmpeg.

**Still unproven:** exact RTOS task-entry mapping, end-to-end head-tracking data flow, phone-side control protocol, MTS UART device binding, physical UART pads/voltage, and live hardware response.

## Target identity and verified hashes

| Field | Value | Status |
|---|---|---|
| Device | HUAWEI FreeBuds Pro 3 | project target |
| Firmware SKU | BTFT0018 | package metadata |
| Version | HarmonyOS 5.0.0.232 (F003H003C00) | version.txt |
| ZIP SHA-256 | `d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520` | re-hashed; matches historical value |
| Component 05 size | 1,307,384 bytes | extracted |
| Component 05 SHA-256 | `7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9` | package-table match |
| Component 07 SHA-256 | `fded9550641fbdc427458d145be31d850c9e62e013ff995ab3fdea77c26cab77` | package-table match |
| Component 09 SHA-256 | `60e924447ce68a21fc3fbc74927fe1bdd4e03eb98bd788682427d8bdb8091fe3` | package-table match |

Components 03, 04, 05, 06, 07, 09, and 0A are extracted and package-table hash-matched. Component 01 has not yet been extracted/reviewed.

## Confirmed static findings

1. Component 05 is an ARM ELF32 little-endian image, Thumb code, with `.text` mapped at `0x10090000`; executable payload size is `0x13F2F8`.
2. Strings: `sensors_data_task` at payload offset `0x1D03`; `rotation_perdict_task` at `0x1DF3`; `mts_upload_data_task` at `0x1E5D`; `mts_uart_service_task` at `0x1E8C`; `mts_uart_service` at `0x1EA2`; `LiteAIRotationPredict` at `0x621B1`.
3. The routine at payload offset `0x53B4C` reads four historical four-component samples, performs component-wise linear least-squares extrapolation, and normalizes the output. Quaternion interpretation is strongly supported by the surrounding quaternion math, but sample timebase and horizon remain unresolved.
4. Component 05 contains quaternion multiplication, norm/normalization and interpolation helpers near payload offsets `0x5435C`–`0x5472C`.
5. The `AT^TSENSOR` registration/handler and the two recorded read-only command branches are present. Sensor object IDs and output formatting are documented in `docs/interfaces/at-tsensor-uart.md`; physical sensor mapping/units remain unresolved.
6. Component 07 is LittleFS v2.0, block size 4096, block count 190.
7. Component 09 FSB Debug UART initialization sets device/channel ID **4**, opens `/sss`, and passes baud `0x1C200` (115200). This does not prove MTS uses the same device.

## SBC anomaly resolution

The repeated byte pattern `9C F1 11 CB` is an SBC frame header (sync, 48-kHz/16-block/mono/loudness/8-subband config, bitpool 17, CRC-8). The frame length is 42 bytes. A strict CRC scan found 227 valid candidates in component 05 and 1,474 in component 07. Largest physically contiguous runs were 103 frames in component 05 and 98 frames in component 07. FFmpeg decoded a 103-frame sample from component 05 and a 98-frame sample from component 07. These are audio resource frames, not encrypted text or neural-network weights.

## Immediate next steps

### P0 — finish resource extraction
- Use a read-only LittleFS parser to reconstruct logical files from component 07 metadata/CTZ chains.
- Compare reconstructed .sbc resources against their path names; do not concatenate physical flash runs.

### P1 — prove task entrypoints and data flow
- Find references to task-name strings and trace registration/task-create wrappers.
- Recover function pointer, stack, priority, parameters and scheduling.
- Trace sensor producer → AHRS → history buffer → predictor → transport consumer.

### P2 — predictor correctness
- Recover timestamp units, sample spacing, horizon, clamps, invalid-history fallback and quaternion sign-continuity handling.
- Build dynamic tests from the recovered exact math; compare against instruction-derived behavior.

### P3 — MTS / phone control
- Resolve component-05 external-call veneers and component-09 startup/UART driver functions.
- Prove the MTS service's actual UART device and baud; do not infer it from FSB debug UART.
- Trace BLE/custom transport and phone-side enable/control messages.

### P4 — hardware
- No USB-TTL connection until actual pads, ground, I/O voltage and tolerance are independently established.
- Only then validate read-only AT commands and determine integer scale using controlled orientation measurements.

## Handoff

Read `docs/EVIDENCE_LEDGER.md`, then `docs/OPEN_QUESTIONS.md`. The next highest-value firmware task is reconstructing component 07's LittleFS file tree, followed by tracing component-05 task creation and predictor data flow.
