# FreeBuds Pro 3 Head-Tracking Firmware Research

Reverse-engineering notes for the HUAWEI FreeBuds Pro 3 accessory firmware, focused on the IMU/AHRS pipeline, quaternion rotation prediction, sensor readout paths, and the unresolved phone-side head-tracking control path.

> Independent research archive; not an official Huawei document.

## Project identity

- Device: HUAWEI FreeBuds Pro 3
- Firmware SKU: BTFT0018
- Firmware: HarmonyOS 5.0.0.232 (F003H003C00)
- Source ZIP SHA-256: `d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520`
- Main head-tracking candidate: component 05
- Current status: source archive and seven component payloads revalidated; static analysis recovered; task entrypoints, phone control path, physical MTS UART route and hardware behavior remain open.

## Start here

1. [AGENTS.md](AGENTS.md) — collaboration rules and evidence discipline.
2. [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md) — current handoff.
3. [docs/EVIDENCE_LEDGER.md](docs/EVIDENCE_LEDGER.md) — confirmed vs inferred facts.
4. [docs/OPEN_QUESTIONS.md](docs/OPEN_QUESTIONS.md) — unresolved work.
5. [docs/firmware/manifest.md](docs/firmware/manifest.md) — verified package and component hashes.
6. [docs/reverse-engineering/head-tracking-component-05.md](docs/reverse-engineering/head-tracking-component-05.md) — core findings.
7. [docs/liteai-module.md](docs/liteai-module.md) — module descriptor and callback cluster.
8. [docs/interfaces/at-tsensor-uart.md](docs/interfaces/at-tsensor-uart.md) — sensor query and UART boundary.

Machine-readable status: [docs/research-state.json](docs/research-state.json).

## Main findings

- Component 05 is ARM ELF32 little-endian Thumb code mapped at `0x10090000`.
- Task/debug strings include `sensors_data_task`, `rotation_perdict_task`, `mts_upload_data_task`, `mts_uart_service_task`, and `LiteAIRotationPredict`.
- The routine at payload offset `0x53B4C` performs four-sample, four-component least-squares extrapolation and normalization. Quaternion interpretation is strongly supported by adjacent quaternion helpers.
- Component 05 contains the `AT^TSENSOR` registration/handler and two recorded read-only vector-read branches.
- Component 07 is LittleFS v2.0 (4096-byte blocks, 190 blocks).
- The apparent anomalous `9C F1 11 CB` pattern is a valid SBC audio-frame header, not encryption or model weights. CRC-valid sample runs decode with FFmpeg.
- Component 09 FSB Debug UART startup sets device/channel ID **4**, opens `/sss`, and uses 115200 baud. This does not prove MTS uses the same port.

## Verified component inventory

Components 03, 04, 05, 06, 07, 09 and 0A have been extracted and their SHA-256 values match the package table. Component 01 has not yet been extracted.

## Reproducibility and distribution

The original vendor archive and extracted proprietary payloads remain local and are not committed here. This repository contains derived notes, offsets, tools and tests only. Do not upload firmware binaries, signing material, device secrets or personal data without authorization.

All offsets such as `0x53B4C` are component-05 payload offsets unless explicitly stated otherwise. Runtime addresses, Thumb pointers and RAM/global addresses are separate spaces.

Host-side tests and FFmpeg decoding do not constitute real-earbud hardware validation. The physical MTS UART pads, voltage, route and live response remain unverified.
