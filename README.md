# FreeBuds Pro 3 Head-Tracking Firmware Research

Reverse-engineering notes for the HUAWEI FreeBuds Pro 3 accessory firmware, focused on the IMU/AHRS pipeline, quaternion rotation prediction, sensor readout paths, and the unresolved phone-side head-tracking control path.

> This is an independent research archive, not an official Huawei document. Firmware-derived statements below are historical static-analysis findings unless explicitly marked as hardware-verified.

## Project identity

- Device: HUAWEI FreeBuds Pro 3
- Firmware SKU: BTFT0018
- Reported HarmonyOS version: 5.0.0.232
- Source archive: update_accessory_fw.zip
- Reported source ZIP SHA-256: d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520
- Main head-tracking candidate: component 05
- Current status: substantial static-analysis findings recovered; task entrypoints, phone control path, physical MTS UART route, and hardware behavior remain open.

## Start here (especially for another AI agent)

Read these files in this order before continuing the investigation:

1. [AGENTS.md](AGENTS.md) — collaboration rules, address conventions, and evidence discipline.
2. [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md) — current state and hand-off summary.
3. [docs/EVIDENCE_LEDGER.md](docs/EVIDENCE_LEDGER.md) — what is known, inferred, or unverified.
4. [docs/OPEN_QUESTIONS.md](docs/OPEN_QUESTIONS.md) — exact unresolved work.
5. [docs/firmware/manifest.md](docs/firmware/manifest.md) — package identity and component inventory.
6. [docs/reverse-engineering/head-tracking-component-05.md](docs/reverse-engineering/head-tracking-component-05.md) — core firmware findings.
7. [docs/interfaces/at-tsensor-uart.md](docs/interfaces/at-tsensor-uart.md) — sensor command path and UART limitations.

The machine-readable snapshot is [docs/research-state.json](docs/research-state.json).

## Main findings recovered so far

- Component 05 is the strongest head-tracking candidate: its decompressed payload was reported as 1,307,384 bytes and identified as ARM Thumb-2 code.
- Strings include **sensors_data_task**, **rotation_perdict_task** (firmware spelling preserved), and **LiteAIRotationPredict**.
- A quaternion prediction routine was identified at payload offset **0x53B4C**. The recovered analysis describes four-point linear least-squares extrapolation of the four quaternion components, followed by normalization.
- The AHRS/IMU path includes sensor-coordinate/side transformation, attitude update, gyro-bias handling, accelerometer normalization, gravity feedback, quaternion integration, and normalization.
- A component-05 AT^TSENSOR handler and two vector-read branches were recorded. Their physical UART route, live-data semantics, and units are not established.
- MTS UART service and upload-task strings exist, but no physical pinout or proven transport binding has been recovered.

These findings are not a substitute for re-running the analysis against the original binary. See the evidence ledger.

## Repository layout

~~~text
.
├── AGENTS.md
├── README.md
├── CHANGELOG.md
├── docs/
│   ├── EVIDENCE_LEDGER.md
│   ├── OPEN_QUESTIONS.md
│   ├── PROJECT_STATUS.md
│   ├── research-state.json
│   ├── firmware/
│   │   └── manifest.md
│   ├── interfaces/
│   │   └── at-tsensor-uart.md
│   └── reverse-engineering/
│       ├── head-tracking-component-05.md
│       └── imu-ahrs-and-prediction.md
├── tests/
│   └── test_uart_probe.py
└── tools/
    └── fbpro3_uart_probe.py
~~~

## Reproducibility boundary

The original vendor firmware archive is not included in this repository. Its SHA-256 and the component sizes are transcribed from the prior analysis record. The raw ZIP and extracted component-05 payload were not available for independent re-hashing or re-disassembly during this repository bootstrap.

Do not upload proprietary firmware blobs, signing material, device secrets, or personal data to this public repository. Prefer derived metadata, analysis notes, scripts, and reproducible test cases.

Unless stated otherwise, offsets such as **0x53B4C** and **0x621B1** refer to the decompressed component-05 payload. Runtime addresses, Thumb function pointers, and RAM/global addresses are separate address spaces and must not be silently mixed.

## Validation

The UART probe is a host-side read-only command formatter/parser. Its parser and CLI dry-run tests do not prove that the physical earbud UART is accessible or that the commands work on hardware. Hardware validation is explicitly pending.