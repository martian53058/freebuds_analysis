# Research handoff protocol

## Purpose

Make this repository the durable, cross-AI source of truth for FreeBuds Pro 3 reverse engineering. Every new session must continue from the latest verified research layer, not restart from the original firmware archive.

## Non-negotiable resume rule

1. Read AGENTS.md, this document, docs/PROJECT_STATUS.md, docs/research-state.json, docs/EVIDENCE_LEDGER.md, and docs/OPEN_QUESTIONS.md.
2. Find the latest manifest under docs/artifacts/.
3. Confirm that the manifest's input artifact exists in the repository and that its SHA-256 matches.
4. Read the latest stage checkpoint and inspect its exact output files, tool versions, test results, and unresolved questions.
5. Resume from the last incomplete step. Do not re-extract or re-analyze the source archive when a verified lower-level artifact already exists.

## Layer model

| Layer | Canonical location | Typical use |
|---|---|---|
| Original archive | firmware/original/ | Provenance and recovery only |
| Package container | firmware/package/ | Package table and component offsets |
| Extracted components | firmware/components/ | Component-specific reverse engineering |
| Filesystem extraction | extracted/littlefs/ | Resource inventory and audio files |
| Disassembly | disassembly/component_XX/ | Instruction-level analysis |
| Derived metadata | extracted/metadata/ | Parsed tables, xrefs, task maps |
| Stage checkpoints | research/ and docs/artifacts/ | Handoff and reproducibility |

Directory names are canonical targets. Do not duplicate the same large binary in several directories.

## Before starting a new analysis stage

The stage owner must first:
- identify the exact component(s) required;
- ensure those exact files are uploaded to GitHub;
- record repository path, byte size, SHA-256, source archive hash, extraction tool/version and extraction command;
- verify the repository copy by downloading it and recomputing SHA-256;
- create a stage manifest that identifies the input artifact and its hash;
- only then begin disassembly, xref tracing, parsing or interpretation.

A local-only file or a manifest entry marked pending_binary_upload is not an available handoff artifact. Stop at the upload gate instead of proceeding with new firmware interpretation.

## After completing a stage

Commit one logical checkpoint atomically. Include:
- raw/derived input artifact references and hashes;
- exact tool versions and commands;
- disassembly or parsed outputs required by the next stage;
- evidence labels (CONFIRMED_STATIC, CONFIRMED_RUNTIME, INFERRED, UNVERIFIED, UNKNOWN, CONFLICT);
- conclusions and alternatives;
- tests run, results, and what those tests do not prove;
- unresolved questions and the single next action.

Update docs/PROJECT_STATUS.md, docs/EVIDENCE_LEDGER.md, docs/OPEN_QUESTIONS.md, docs/research-state.json, and CHANGELOG.md for each completed milestone. Preserve historical corrections and withdrawn claims.

## Avoiding stalls and duplicated work

- Use bounded, resumable tasks. A single tool call should handle one bounded operation, not an entire multi-stage workflow.
- Save a checkpoint after every completed layer or meaningful call-graph discovery.
- Use per-module timeouts and an overall time budget; continue after a module timeout while retaining its failed status.
- Do not wait indefinitely for tools. On timeout, inspect the latest committed checkpoint and resume only the unfinished operation.
- Batch related repository changes into one tree/commit to avoid repeated CI runs.
- Keep dynamic tests separate from firmware/hardware validation. A host test cannot prove real-earbud behavior.

## Current checkpoint

See docs/artifacts/source-layer-2026-12-06.json. The uploaded component_05.bin.xz is present on main and hash-verified. Continue from this layer and its committed disassembly under disassembly/component_05/at_ht_control/. Do not re-extract the original ZIP. The next stage is HT-AT-INGRESS-02, focused on direct xrefs, generic AT input, MTS indirect tables and unresolved task entrypoints.


## Component-05 AT/HT checkpoint (2026-12-06)

The static control-chain report is research/2026-12-06-component05-at-ht-static-callchain.md. The input layer is firmware/components/component_05.bin.xz and is verified. The generated disassembly is committed at disassembly/component_05/at_ht_control/manifest.json. Do not redo the AT command table, parser veneer, ANCHT parameter handler or set_ht_dl register analysis unless contradictory evidence appears.

## Latest checkpoint: 2026-12-09
Resume at docs/artifacts/component05-rotation-task-path-2026-12-09.json and research/2026-12-09-rotation-task-liteai-and-uart-dispatch.md. Component05 raw and XZ are present and hash-verified. All four priority task entries have been resolved; do not repeat entrypoint searching. Corrected copied-code LiteAI mapping supersedes older documents. First trace task37 publication branches and AT registry consumers; component03/04 remain behind their upload gate.

## AT ingress checkpoint (2026-12-09)
Resume docs/artifacts/component05-at-ingress-2026-12-09.json, research/2026-12-09-component05-at-ingress-registry.md. Do not repeat registry lookup or task9 entry search. Prior CI passed. Physical route and task37 publication remain unresolved.

## HVS output checkpoint
Resume docs/artifacts/component05-hvs-output-2026-12-09.json and research/2026-12-09-hvs-pose-output-serialization.md. Internal conditional publication and body shape discovered; hardware acceptance still open.

## Event4 and PC model checkpoint
Resume docs/artifacts/component05-event4-output-2026-12-09.json, research/2026-12-09-event4-gate-and-pc-hvs-model.md. The static gate discrepancy is resolved. Three preceding CIs succeeded. Continue lower message/physical transport, stage component03/04, hardware capture. Do not call the static or offline model a real earbud client.

## Lower transport checkpoint
Resume docs/artifacts/component05-transport-boundary-2026-12-09.json and research/2026-12-09-hvs-runtime-transport-boundary.md, then class3 node resolution. All four prior 2026-12-09 checkpoints passed CI. Physical endpoints and hardware acceptance open.

## Source custody checkpoint — 2026-12-09 (supersedes older inventory)
Read docs/artifacts/source-custody-audit-2026-12-09.json first. The public tree has only component05 raw/XZ; private restore package contains all 31 hashed source and intermediate members. Its private access must be authorized independently. No raw-publication bypass. A future private repository may serve as the source layer when the owner grants access; keep public derived findings separate. Verify the whole private restore with `python tools/verify_handoff_artifacts.py --root /path/to/private-source` or a subset with repeated `--require firmware/components/component_03.bin` and `--require firmware/components/component_04.bin`. This is byte verification, not evidence of public upload. Do not restart from the source ZIP when the private source layer is available. Actual external protocol still needs paired-hardware capture.

## Capture tooling checkpoint
`tools/analyze_hvs_btsnoop.py` is now available for real Android H4 btsnoop capture analysis. The synthetic cases are not hardware findings. Read research/2026-12-09-hvs-btsnoop-capture-audit.md for the exact capture/scope/acceptance gate. Private captures may contain identifiers and other sensitive data; do not publish originals or identifiers. Do not replay candidate control bytes to hardware before matching the actual authorized protocol.


## 2026-12-10 — SPP/phone protocol convergence (supersedes stale custody status)
- User completed public archive transfer; all 31 listed paths individually fetched and SHA-256 verified against the original historical audit, pinned cb97540ec793217da744c3e041a9e859f4ead61c. See `docs/artifacts/source-custody-verified-2026-12-10.json`.
- Component03 SDP record 0x31441 confirms static SerialPort UUID 0x1101 / RFCOMM channel 1; external Pro3 ANC/battery report corroborates channel 1. HVS 2B58 / 2B5A ack share ANC 2B2A serializer and generic reply 0x1015DBAC -> task41 -> class3/8300. HVS 2B59 uses separate unsolicited context sender, conditional class3/8300 or 8307. Actual HVS air framing and live state are still unverified.
- Read `research/2026-12-10-pro3-spp-binding.md` and `analysis/component05/pro3-spp-binding.json`. Do not repeat the whole archive extraction or classify 2B5A as proven feature capability meanings. No actual hardware, no blind undocumented writes. Next: offline Android client and session/pose verification.
