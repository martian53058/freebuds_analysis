# Evidence ledger

This ledger separates inherited historical notes from independently reproduced facts.

## Firmware identity

| ID | Claim | Level | Limitation |
|---|---|---|---|
| FW-001 | Target is FreeBuds Pro 3, SKU BTFT0018 | UNVERIFIED | Historical context; package unavailable for re-check |
| FW-002 | ZIP SHA-256 d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520 | UNVERIFIED | Recompute from original archive |
| FW-003 | Component 05 payload is 1,307,384 bytes | UNVERIFIED | Verify package table and extraction |
| FW-004 | Component 05 is ARM Thumb-2 | UNVERIFIED | Verify image and disassembly |

## Head tracking and AHRS

| ID | Claim | Level | Address-space limitation |
|---|---|---|---|
| HT-001 | sensors_data_task at offset 0x1D03 | UNVERIFIED | Reported component-05 payload offset; string does not prove task creation |
| HT-002 | rotation_perdict_task at offset 0x1DF3 | UNVERIFIED | Original spelling preserved; reported payload offset |
| HT-003 | LiteAIRotationPredict at offset 0x621B1 | UNVERIFIED | Reported payload offset |
| HT-004 | 0x53B4C performs four-sample component-wise quaternion least-squares extrapolation then normalization | UNVERIFIED | Historical semantic summary; recover bytes/xrefs |
| HT-005 | 0x53950, 0x53F14, 0x549F8 are attitude/AHRS/reference paths | UNVERIFIED | Function boundaries, callers and exact semantics unknown |
| HT-006 | 0x14EB28 is a sensor coordinate/side transform | UNVERIFIED | Address space unresolved |
| HT-007 | 0x2C9420, 0x2C94E0, 0x2C9560, 0x2A5484, 0x2A0348 are relevant data regions | UNVERIFIED | Names/roles and memory map not proven |

## Sensor command and UART

| ID | Claim | Level | Limitation |
|---|---|---|---|
| IO-001 | Component-05 load base 0x10090000 | UNVERIFIED | Verify image mapping |
| IO-002 | SENSOR_CMD at payload offset 0x605D0; AT^TSENSOR at 0x605DB | UNVERIFIED | Historical offsets |
| IO-003 | Handler Thumb pointer 0x10188C4D, payload offset 0xF8C4C | UNVERIFIED | Revalidate mapping |
| IO-004 | Handler parses sensor_type, oper_type, then third integer | UNVERIFIED | Historical disassembly summary |
| IO-005 | (1,3,-1) dispatches to 0x10188B68 / offset 0xF8B68 and reads object 2 | UNVERIFIED | Historical summary |
| IO-006 | (2,3,-1) dispatches to 0x10188A64 / offset 0xF8A64 and reads objects 2 and 4; output from object 4 | UNVERIFIED | Historical summary |
| IO-007 | Parser uses CR terminator and comma separator | UNVERIFIED | Historical handler analysis |
| IO-008 | Component-09 FSB Debug UART: device index 0, 115200 baud | UNVERIFIED | Does not establish MTS UART binding |
| IO-009 | MTS UART task/service strings exist | UNVERIFIED | Strings do not prove active route/baud/pads |
| IO-010 | Physical UART pads, voltage, live response | UNKNOWN | No measurements or hardware logs |

## Promotion criteria
To upgrade a finding, record exact input and component hashes, reproducible tool/version/command, address space, supporting bytes/disassembly/xrefs, and runtime logs when the claim is about runtime behavior.

A string is not proof of execution. A handler is not proof of physical transport. A passing host test is not hardware validation.
