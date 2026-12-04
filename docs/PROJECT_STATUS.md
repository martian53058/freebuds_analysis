# Project status and handoff

Last updated: 2026-12-04

## Executive summary
The project investigates earbud-side FreeBuds Pro 3 head tracking and phone-side enable/control. Historical analysis identifies component 05 as the main IMU/AHRS and rotation-prediction candidate. Strings, function offsets, data-region addresses, and an AT^TSENSOR handler were recorded.

**Current confidence:** useful static-analysis leads exist, but the original firmware archive was unavailable in this bootstrap session. All inherited binary-level findings remain **UNVERIFIED** until the exact binary is restored and independently checked. No real-earbud UART response or physical pinout is confirmed.

## Target identity

| Field | Recorded value | Status |
|---|---|---|
| Device | HUAWEI FreeBuds Pro 3 | Historical context |
| Firmware SKU | BTFT0018 | UNVERIFIED |
| Reported version | 5.0.0.232 | UNVERIFIED |
| ZIP | update_accessory_fw.zip | Historical source name |
| ZIP SHA-256 | d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520 | UNVERIFIED until re-hashed |
| Component 05 payload | 1,307,384 bytes | UNVERIFIED |
| Architecture | ARM Thumb-2 | UNVERIFIED |

## Recovered findings
1. Candidate task strings: sensors_data_task, rotation_perdict_task (firmware spelling preserved), LiteAIRotationPredict.
2. Predictor at component-05 payload offset 0x53B4C reportedly performs four-point component-wise linear least-squares quaternion extrapolation, followed by normalization.
3. Other reported offsets: 0x53950 attitude update, 0x53F14 AHRS fusion, 0x549F8 reference/static/relocalization.
4. 0x14EB28 was described as sensor coordinate/side transformation, but address space is unresolved. Do not assume it is a component-05 offset.
5. Historical data-region addresses: 0x2C9420, 0x2C94E0, 0x2C9560, 0x2A5484, 0x2A0348. Their memory map is not established.
6. AT^TSENSOR handler and vector-read branches are documented in docs/interfaces/at-tsensor-uart.md.
7. Component-09 FSB Debug UART reportedly uses device index 0 and 115200 baud. This does not prove the MTS service uses that UART.

## Not done
- Reacquire and hash exact ZIP.
- Reproduce package parsing and component extraction.
- Verify component-05 boundaries, load address, architecture, and disassembly.
- Recover xrefs and call graph for candidate task strings.
- Prove task creation, scheduling, and data flow into predictor.
- Resolve address spaces and globals.
- Recover MTS UART registration and transport binding.
- Identify phone-side enable/control messages.
- Validate interface on real hardware with electrically safe user-operated measurements.

## Immediate next steps
### P0 — restore source
Obtain exact update_accessory_fw.zip and compare SHA-256. If different, treat as a new firmware revision.

### P1 — reproduce static analysis
Build deterministic extractor reporting package entries, component sizes, hashes, compression, load addresses, and output hashes.

### P2 — trace task/data flow
For each candidate task string, locate references, task-create wrapper, function pointer, stack/priority/period arguments, and buffer producers/consumers. Confirm whether predictor output reaches Bluetooth or host reporting.

### P3 — phone control
Search command handlers, BLE/GATT/custom transport tables, feature flags, and message dispatch. Do not infer a control command from a task name.

### P4 — hardware
Only after pads, voltage, ground, and UART routing are established, perform read-only tests. The probe is a starting point, not proof of wiring or baud.

## Handoff
Start with docs/OPEN_QUESTIONS.md. The highest-value next action is restoring the exact source ZIP so inherited offsets can be revalidated.
