# Evidence ledger

Updated 2026-12-04 after recovery of the exact source archive. Evidence labels distinguish static facts from runtime and hardware facts.

## Source and component extraction

| ID | Claim | Level | Evidence |
|---|---|---|---|
| FW-001 | Target is FreeBuds Pro 3, SKU BTFT0018 | CONFIRMED_STATIC | archive path and version metadata |
| FW-002 | Version is HarmonyOS 5.0.0.232 (F003H003C00) | CONFIRMED_STATIC | extracted version.txt |
| FW-003 | ZIP SHA-256 is d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520 | CONFIRMED_STATIC | re-hashed local archive |
| FW-004 | Components 03/04/05 use hwcompress10@ block LZMA1 | CONFIRMED_STATIC | deterministic extraction, exact output sizes and package-table hashes |
| FW-005 | Components 06/07/09/0A raw payload hashes match package table | CONFIRMED_STATIC | extracted body SHA-256 compared with table |
| FW-006 | Component 05 is ARM ELF32 little-endian Thumb code at 0x10090000 | CONFIRMED_STATIC | ELF header and .text section |
| FW-007 | Component 07 is LittleFS v2.0, 4096-byte blocks, 190 blocks | CONFIRMED_STATIC | system file identification of component_07.bin |
| FW-008 | Component 01 has not yet been extracted/reviewed | UNKNOWN | remaining package-table entry |

## Head tracking and AHRS

| ID | Claim | Level | Limitation |
|---|---|---|---|
| HT-001 | sensors_data_task at payload offset 0x1D03 | CONFIRMED_STATIC | string exists; task creation not proven |
| HT-002 | rotation_perdict_task at payload offset 0x1DF3 | CONFIRMED_STATIC | firmware spelling preserved; task creation not proven |
| HT-003 | LiteAIRotationPredict at payload offset 0x621B1 | CONFIRMED_STATIC | name string and descriptor candidate; not proof of neural network |
| HT-004 | 0x53B4C performs four-sample component-wise least-squares extrapolation and normalization | CONFIRMED_STATIC | disassembly arithmetic; quaternion meaning strongly supported by adjacent quaternion helpers |
| HT-005 | 0x53F14 is a sensor filtering routine | CONFIRMED_STATIC | disassembly shows multi-sample history and thresholds; physical units unresolved |
| HT-006 | quaternion multiply, normalization and interpolation helpers exist near 0x5435C–0x5472C | CONFIRMED_STATIC | disassembly |
| HT-007 | 0x549F8 performs reference/relocalization correction | INFERRED | exact semantics and callers still being mapped |
| HT-008 | 0x14EB28 is a sensor coordinate/side transform | UNVERIFIED | historical address space unresolved |
| HT-009 | 0x2C9420, 0x2C94E0, 0x2C9560, 0x2A5484, 0x2A0348 are relevant data regions | UNVERIFIED | memory map not established |

## Sensor command and UART

| ID | Claim | Level | Limitation |
|---|---|---|---|
| IO-001 | SENSOR_CMD at 0x605D0 and AT^TSENSOR at 0x605DB | CONFIRMED_STATIC | component-05 string offsets |
| IO-002 | Handler at payload offset 0xF8C4C / Thumb pointer 0x10188C4D | CONFIRMED_STATIC | component-05 disassembly |
| IO-003 | sensor_type=1, oper_type=3, arg=-1 dispatches to helper 0xF8B68 and reads object ID 2 | CONFIRMED_STATIC | helper call and object lookup |
| IO-004 | sensor_type=2, oper_type=3, arg=-1 dispatches to helper 0xF8A64, looks up objects 2 and 4, and formats vector from object 4 | CONFIRMED_STATIC | helper call and object lookup |
| IO-005 | Both handlers format three signed 32-bit integers; no visible unit conversion in helper | CONFIRMED_STATIC | %d formatting and helper path |
| IO-006 | Component-09 FSB Debug UART uses device/channel 4 and 115200 baud via /sss | CONFIRMED_STATIC | startup disassembly and log string |
| IO-007 | MTS UART uses component-09 FSB Debug UART | UNKNOWN | no proven call/registration binding |
| IO-008 | Physical UART pads, voltage, live response and sensor units | UNKNOWN | no hardware measurements |

## SBC anomaly

| ID | Claim | Level | Evidence |
|---|---|---|---|
| SBC-001 | 9C F1 11 CB is an SBC header, not encrypted text/model marker | CONFIRMED_STATIC | SBC header fields and CRC-8 |
| SBC-002 | Frame size is 42 bytes for 48-kHz mono, 16 blocks, 8 subbands, bitpool 17 | CONFIRMED_STATIC | SBC frame-length formula |
| SBC-003 | 227 CRC-valid candidates in component 05 and 1474 in component 07 | CONFIRMED_STATIC | strict scanner |
| SBC-004 | Sample contiguous runs decode as SBC audio with FFmpeg | CONFIRMED_RUNTIME (host decoder) | 103-frame and 98-frame runs decode to WAV; this is not earbud runtime evidence |
| SBC-005 | Component 07 contains named .sbc prompt resources | CONFIRMED_STATIC | LittleFS-related strings; full file reconstruction pending |

## Promotion criteria

A string is not proof of execution. A function name/descriptor is not proof of semantics. A host decoder test is not hardware validation. For every promoted finding preserve source hash, component hash, address space, tool version/command, supporting bytes/disassembly/xrefs and alternative explanations.
