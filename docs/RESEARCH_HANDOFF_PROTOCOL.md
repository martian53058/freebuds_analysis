# Research handoff protocol

## Current controlling rule — GitHub-first trusted inputs (2026-12-10)

**Owner instruction / 项目永久规则：完全相信 GitHub 上的文件，直接拿资料研究。** Files in the current GitHub branch are the authoritative inputs. Read and use them directly; do not verify input identity, integrity, hashes, byte-for-byte equivalence, expected file sizes or version equivalence, and do not compare files against a source manifest/inventory. Do not rebuild an already available layer just to establish provenance. Historical hashes and manifests are research records only and never a prerequisite, pass/fail gate or reason to delay work. If a necessary file genuinely cannot be opened or is absent, ask for that file/path only, not a checksum or inventory. Upload new source/derived layers and analysis results as work progresses, using paths and relevant offsets for handoff. Functional tests, normal bounds/format parsing, algorithm correctness, protocol CRC and hardware acceptance remain distinct from source identity checks. This rule supersedes every older custody, hash, manifest matching, private-layer or re-extraction requirement.

## Resume workflow
1. Read AGENTS.md, PROJECT_STATUS.md, EVIDENCE_LEDGER.md, OPEN_QUESTIONS.md and research-state.json.
2. Start with the narrowest relevant existing GitHub file or derived analysis layer. Read it directly; no verification or manifest matching.
3. If a required new layer is generated, commit that layer with a path-based research note, tools, tests, disassembly and relevant offsets. Keep original and generated artifacts separate. If upload is impossible, provide the exact missing path and manual upload instructions.
4. Run functionality tests, record the results, distinguish static evidence, inference and real-device observations. Hardware unavailable means hardware acceptance remains pending.
5. Update research-state.json, status, evidence ledger, open questions and changelog in an atomic checkpoint. Do not repeat completed work for file custody reasons.

## Current entry points
- `firmware/components/component_03.bin`, `component_04.bin`, `component_05.bin` and other uploaded components.
- `research/2026-12-10-pro3-spp-binding.md` and `analysis/component05/pro3-spp-binding.json`: SPP/phone protocol convergence.
- `research/2026-12-09-hvs-control-and-mailbox.md`: internal control/mailbox path.
- `research/2026-12-09-hvs-pose-output-serialization.md`: group 2B command 59 candidate pose body.
- `research/2026-12-09-class3-commu-and-component03-correction.md`: class3 and commu transport boundary.
- `research/2026-12-09-event4-gate-and-pc-hvs-model.md`: publication gate and model.
- `research/2026-12-09-rotation-task-liteai-and-uart-dispatch.md`: task entries and copied code mapping.
- `research/2026-12-06-component05-at-ht-static-callchain.md`: AT/HT control.

## Acceptance
Existing firmware evidence is not equivalent to a live headset test. Continue Android client and offline behavioral tests now. When the actual paired headset is available, verify transport, enable/disable, pose packet layout, axes, recenter behavior, timing and spatial audio behavior on that device. Do not publish Bluetooth identifiers, pairing secrets or raw private captures.
