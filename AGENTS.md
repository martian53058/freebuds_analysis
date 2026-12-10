# Instructions for AI agents and human contributors

## Mission
Reverse-engineer HUAWEI FreeBuds Pro 3 firmware to understand earbud-side head tracking, IMU/AHRS processing, quaternion prediction, sensor interfaces, and phone-side control.

## Current controlling rule — GitHub-first trusted inputs (2026-12-10)

**Owner instruction / 项目永久规则：完全相信 GitHub 上的文件，直接拿资料研究。** Files in the current GitHub branch are the authoritative inputs. Read and use them directly; do not verify input identity, integrity, hashes, byte-for-byte equivalence, expected file sizes or version equivalence, and do not compare files against a source manifest/inventory. Do not rebuild an already available layer just to establish provenance. Historical hashes and manifests are research records only and never a prerequisite, pass/fail gate or reason to delay work. If a necessary file genuinely cannot be opened or is absent, ask for that file/path only, not a checksum or inventory. Upload new source/derived layers and analysis results as work progresses, using paths and relevant offsets for handoff. Functional tests, normal bounds/format parsing, algorithm correctness, protocol CRC and hardware acceptance remain distinct from source identity checks. This rule supersedes every older custody, hash, manifest matching, private-layer or re-extraction requirement.

## Route A scope (owner clarification, 2026-12-10)
Do not investigate Huawei AI Life internals or use AI Life as an implementation or experimental prerequisite. Owner reports LDAC playback on target Android and no spatial-audio modes in AI Life. Continue only from existing firmware/audio evidence and supported interfaces; successful HVS telemetry is not audible rendering.

## Startup sequence
1. Read README.md.
2. Read docs/PROJECT_STATUS.md.
3. Read docs/EVIDENCE_LEDGER.md and docs/OPEN_QUESTIONS.md.
4. Read the relevant component and interface notes.
5. Inspect existing scripts and tests before changing them.
6. Inspect commit history before duplicating work.
7. Read docs/RESEARCH_HANDOFF_PROTOCOL.md and docs/artifacts/ before any new reverse-engineering stage.
8. Resume directly from the latest uploaded relevant layer.
9. Upload newly generated or newly available layers and record their repository paths; no source verification gate.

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
Record a unique ID, claim, evidence category, source artifact path, component/file and address space, tool/version/command, supporting bytes/disassembly/xrefs/logs/tests, alternatives, and next validation step.

## Safety and scope
- Do not claim access to unavailable files, hidden keys, private Huawei systems, or the user's physical device.
- Do not publish signing keys, credentials, pairing secrets, or personal data.
- Do not publish proprietary firmware blobs without repository-owner authorization. For this project, the owner explicitly authorized public-repository publication of the original firmware, extracted component payloads, filesystem images, and audio resources; preserve original bytes and provenance, and do not expose credentials or unrelated personal data.
- Treat UART pads, voltage, and route as UNKNOWN until established. Never connect an adapter based only on guessed pinout.
- Only the two documented AT^TSENSOR parameter combinations are treated as read-only; do not generalize to other commands.
- Do not flash firmware or issue undocumented write commands.
- Do not add daemons, background services, or telemetry collectors unless explicitly requested.

## Validation and handoff
Add runtime tests for scripts. State what tests prove and do not prove. Host tests are not hardware validation. For each milestone update PROJECT_STATUS, EVIDENCE_LEDGER, OPEN_QUESTIONS, research-state.json, and CHANGELOG.


## Layer-first research and artifact custody

- The repository is the durable cross-AI handoff point. A chat transcript is not the source of truth when a newer repository checkpoint exists.
- Never re-extract, re-scan, or re-disassemble the original archive merely to regain context. First read the latest checkpoint and use the existing artifact path.
- Each new analysis stage must start from the narrowest already-uploaded artifact layer that contains the required evidence (for example component 05 for ARM call-graph work, component 03 for cross-component message routing, component 04 for DSP work).
- Upload new input artifacts so that the next researcher can use them directly.
- After a stage, save derived outputs (disassembly slices, xref/call-site tables, parsed metadata, scripts, tests, and a checkpoint note). The next stage consumes these derived outputs rather than repeating earlier work.
- Re-run a previous stage only if a parser defect, contradictory evidence, or explicit scope change requires it. Record the reason and affected artifacts.
- Keep immutable originals and extracted payloads separate from generated/annotated analysis outputs. Never overwrite an original binary with a patched or normalized version.
- Use one atomic Git tree/commit for a logical checkpoint. Avoid one-commit-per-file CI storms. Update PROJECT_STATUS.md, EVIDENCE_LEDGER.md, OPEN_QUESTIONS.md, research-state.json, and CHANGELOG.md as part of each completed milestone.
- Use the current repository paths, not outdated inventory status.


## Component-05 control-chain checkpoint

- The canonical source-image mapping base is 0x10090000; payload offset = source address - base.
- For copied-code Thumb pointers, invert the verified copy map 0x10094650 -> 0x00080188, length 0x52AB8.
- Read research/2026-12-06-component05-at-ht-static-callchain.md and disassembly/component_05/at_ht_control/manifest.json before repeating AT/HT analysis.
- The set_ht_dl store helper is 0x101BEB28, global literal 0x002A4EB8; do not reuse withdrawn address 0x5837B8B8.


## MTS event dispatch checkpoint

- Service loop: 0x101885C8; event ID at record offset 0x52.
- Dispatch tables: 0x002B4210 and 0x002B3EAC.
- Descriptor arrays: 0x002A1B68 (3 records) and 0x002A1B04 (4 records).
- Registration: 0x10187B00; descriptor validator/list helper: 0x10187AB8.
- Descriptor stride: 0x18; event ID offset +0; handler pointer offset +8.
- Read research/2026-12-06-component05-mts-event-dispatch-and-task-creation.md before repeating this work.
- Do not infer the four target task entrypoints from MTS loop names or stack-size coincidences.

## Superseding rotation checkpoint (2026-12-09)
Read research/2026-12-09-rotation-task-liteai-and-uart-dispatch.md and docs/artifacts/component05-rotation-task-path-2026-12-09.json before further work. Four priority task entries are confirmed (15=0x101885C4, 37=0x1018ABA8, 44=0x1017CF44, 47=0x1017D1BC). Both task15 dispatch table paths converge at 0x101886A4. Correct LiteAI copied-code mappings are in analysis/component05/rotation-task-path.json; do not use the older 0x1015Axxx addresses. The internal conditional 16-byte copy does not establish hardware publication or Bluetooth transport.

## Internal AT ingress (2026-12-09)
Read research/2026-12-09-component05-at-ingress-registry.md. Task9 receives AA/AB/AC and calls registry parser 0x1009F274. Actual handler BLX 0x1009F50E. commu type-zero callback 0x10094B2C strips six internal header bytes. Do not infer BLE/SPP/UART framing. Group layout [table,count,name].

## HVS output checkpoint (2026-12-09)
Read research/2026-12-09-hvs-pose-output-serialization.md before restarting output search. Conditional task37 -> task38 ux_task_hvs -> internal group 0x2B command 0x59, fields 4/16 bytes, lower helper 0x1014D12C. Default gate and on-air framing unresolved. Do not label internal body as verified Bluetooth protocol.

## Event4 publication gate correction
Read research/2026-12-09-event4-gate-and-pc-hvs-model.md. Event4 sets r4=1 and branches to gate at 0x1018AC8C; default callback allows 1. Static output path is no longer blocked by the previously reported event2 gate. Continue lower transport and hardware conditions, not entrypoint reanalysis.

## Lower transport checkpoint
Read research/2026-12-09-hvs-runtime-transport-boundary.md; class3 lookup 0x10096BC0 → 0x10096548 indirect callback. No static physical endpoint assignment; next trace node population.


## Latest class3/commu checkpoint (2026-12-09)
Read research/2026-12-09-class3-commu-and-component03-correction.md first. Component03/04 raw inputs are now publicly uploaded by the owner; use them directly. 0x2032 cross-image sensor link withdrawn: table is consistent with HCI LE Set PHY. Class3 candidate node 0x002A4F98, sender 0x101C29A0, 0x5A nested commu framing CRC16/XMODEM; actual list membership/physical endpoint unverified. Do not repeat prior mapping or send undocumented commands. PC receiver is receive-only.


## Latest control/mailbox checkpoint
Read research/2026-12-09-hvs-control-and-mailbox.md before new work. Internal 0x58 handler 0x101643D0 uses tag1 and sends event8 to task37; 0x2B/0x58 tag2 response. Do not treat as verified air command. Backend initialized by 0x100A1934 -> 0x100A1E08; mailbox-like notify MMIO 0x52000034, peer unknown. Next acceptance requires real paired Pro3 capture; offline fixtures must not be transmitted.

## Historical custody checkpoint (retired)
Prior audits remain history only; do not run a source identity verifier or compare inventory hashes.

## Capture verification checkpoint
Use tools/analyze_hvs_btsnoop.py only on authorized capture files; do not send frames. The parser supports H4 btsnoop v1/1002, reconstructs ACL fragments but not cross-L2CAP application streams; CRC-valid candidate results need independent real-device service/timing confirmation. Read research/2026-12-09-hvs-btsnoop-capture-audit.md. Never commit raw HCI logs, device identifiers or session data to the public repository.


## 2026-12-10 — SPP/phone protocol convergence (supersedes stale custody status)
- User completed public archive transfer. Use the existing raw component files directly.
- Component03 SDP record 0x31441 confirms static SerialPort UUID 0x1101 / RFCOMM channel 1; external Pro3 ANC/battery report corroborates channel 1. HVS 2B58 / 2B5A ack share ANC 2B2A serializer and generic reply 0x1015DBAC -> task41 -> class3/8300. HVS 2B59 uses separate unsolicited context sender, conditional class3/8300 or 8307. Actual HVS air framing and live state are still unverified.
- Read `research/2026-12-10-pro3-spp-binding.md` and `analysis/component05/pro3-spp-binding.json`. Do not repeat the whole archive extraction or classify 2B5A as proven feature capability meanings. No actual hardware, no blind undocumented writes. Next: offline Android client and session/pose verification.


## 2026-12-10 — Android client prototype 0.1
Native Android source under android/. Native SDP SPP connection, bounded read-only reception, local raw capture export, direct and nested candidate 0x5A parser and separate offline control/pose simulation. No real device writes or system Spatializer integration. Hardware acceptance remains 0%; no real device/capture available. Android Actions workflow builds a debug APK and runs JVM protocol tests; build outcome must be checked separately. The app deliberately does not advertise headset control as functional until the HVS wire/session is established.


### Android read-only handshake follow-up
Publicly documented Pro3 battery (01 08) and ANC status (2B 2A) reads were added as explicit user-triggered queries. Their CRC-valid, structured responses are parsed and displayed separately from HVS. The first Android workflow failed at SDK setup before compiling; revised setup uses existing SDK installations and standard Android setup action. HVS writes are still absent; actual paired hardware unavailable.


## 2026-12-10 — DSP ANCHT + Android build follow-up
Component04 ANCHT name and literal reference plus generic Xtensa L32R/store sequence located at payload 0x341C6; audio IPC names/literal references recorded. See research/2026-12-10-component04-ancht-ipc-literals.md and analysis/component04/ancht-ipc-literals.json; 2/2 local functional tests passed. No cross-core HVS link established. Android's second build failed at SDK setup before compiling. Separate genuine JVM protocol tests added, and Android build now uses the runner's preinstalled SDK (no download action). Actual hardware remains unavailable.


## 2026-12-10 — Android 0.1 build successful
- Android CI run 48350148305: successful JVM protocol tests, Android Gradle debug assembly and Android unit tests; artifact `FreeBuds-HT-research-debug` (ID 16308627013): https://github.com/martian53058/freebuds_analysis/actions/runs/48350148305 . Artifact retention 30 days; all source/Gradle files committed permanently, so rebuild is reproducible. Requires login to download Actions artifact.
- Python functional CI run 48350148332: success. DSP local tests: 2/2 passed.
- APK is a research client, NOT a completed headset head-tracking solution: documented battery/ANC read probes, SPP connect/receive, candidate HVS parser, offline enable/disable simulation, local capture export. Actual HVS Bluetooth service, activation, coordinates, timing, audio/spatializer and end-to-end testing remain unverified (no headset/capture). No undocumented write issued; no claim of hardware success.
- Stop treating source custody as a gate; use current repository sources directly. Current next research task is external HVS transport/activation/axis semantics and DSP cross-core route, followed by paired-device experiments.


## 2026-12-10 — first owner-reported real Pro3 SPP test
**CONFIRMED_RUNTIME (owner screenshot, not raw packet inspection):** the v0.1 research Android app has successfully received a valid public-protocol battery response from an actual HUAWEI FreeBuds Pro 3: overall 63%, left 63%, right 65%, case 43%. Therefore the Android standard SPP UUID connection and direct 5A battery request/response implementation have real-device support. Screenshot also shows offline simulation; v0.1 intentionally disconnects SPP when simulation starts, so its four quaternion-like values are synthetic, not headset telemetry. ANC response, link timing and true HVS commands are not established by this screenshot. Raw RX file was provided but not readable in this session; no fabricated contents, no public raw log upload. Await owner-provided readable bytes or pasted hex.

v0.2 diagnostics separate live connection, battery, ANC and pose from simulation, preserve both independent read responses, and offer bounded text TX/RX capture with relative local timestamps for explicit user copying. No new headset commands or undocumented writes. Raw export retains a snapshot before Android leaves the foreground. New local analyzer tools/analyze_rfcomm_capture.py decodes CRC-valid frames and retains opcode/field evidence for owner-provided captures. Host tests are separate from physical verification. Next: inspect raw capture or v0.2 text log and obtain an official HVS off/on motion capture before sending unproven HVS controls.
