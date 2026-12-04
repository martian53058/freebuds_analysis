# Instructions for AI agents and human contributors

## Mission
Reverse-engineer HUAWEI FreeBuds Pro 3 firmware to understand earbud-side head tracking, IMU/AHRS processing, quaternion prediction, sensor interfaces, and phone-side control.

## Startup sequence
1. Read README.md.
2. Read docs/PROJECT_STATUS.md.
3. Read docs/EVIDENCE_LEDGER.md and docs/OPEN_QUESTIONS.md.
4. Read the relevant component and interface notes.
5. Inspect existing scripts and tests before changing them.
6. Inspect commit history before duplicating work.

## Evidence labels
- CONFIRMED_STATIC: directly established from firmware bytes/disassembly with reproducible offset and method.
- CONFIRMED_RUNTIME: observed on real hardware or controlled runtime with logs and setup.
- INFERRED: supported interpretation, not directly proven.
- UNVERIFIED: historical note not independently checked against the source artifact in this session.
- UNKNOWN: no reliable evidence.
- CONFLICT: sources disagree; preserve both observations.

A string occurrence does not prove a task runs. A function label does not prove semantics. Never silently promote UNVERIFIED to CONFIRMED_STATIC.

## Address spaces
Every address must be labeled as one of:
- component payload offset
- component load/runtime address
- Thumb function pointer (bit 0 may encode Thumb state)
- RAM/global address
- ZIP/file offset

Never mix address spaces or add a load base unless image mapping is proven.

## Finding format
Record a unique ID, claim, evidence category, source artifact and SHA-256, component/file and address space, tool/version/command, supporting bytes/disassembly/xrefs/logs/tests, alternatives, and next validation step.

## Safety and scope
- Do not claim access to unavailable files, hidden keys, private Huawei systems, or the user's physical device.
- Do not publish signing keys, credentials, pairing secrets, or personal data.
- Do not publish proprietary firmware blobs without redistribution rights; prefer derived metadata and reproducible scripts.
- Treat UART pads, voltage, and route as UNKNOWN until established. Never connect an adapter based only on guessed pinout.
- Only the two documented AT^TSENSOR parameter combinations are treated as read-only; do not generalize to other commands.
- Do not flash firmware or issue undocumented write commands.
- Do not add daemons, background services, or telemetry collectors unless explicitly requested.

## Validation and handoff
Add runtime tests for scripts. State what tests prove and do not prove. Host tests are not hardware validation. For each milestone update PROJECT_STATUS, EVIDENCE_LEDGER, OPEN_QUESTIONS, research-state.json, and CHANGELOG.
