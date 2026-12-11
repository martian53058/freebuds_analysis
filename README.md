# FreeBuds Pro 3 Head-Tracking Firmware Research

Reverse-engineering notes for the HUAWEI FreeBuds Pro 3 accessory firmware, focused on the IMU/AHRS pipeline, quaternion rotation prediction, the external head-tracking command path, and the phone-side output path.

> Independent research archive; not an official Huawei document. Hardware behavior is not claimed unless explicitly marked.

## 研究总结与模块下载

> **安装前必读：**Melody 版需要同时安装 KernelSU ZIP 和启用配套的 LSPosed 模块 **HuaweiMelodyCompat 2.7.23**（`com.oai.huaweimelodycompat`，版本代码 61）。只刷 ZIP 不会有头追。[下载必装 LSPosed APK（未签名）](https://github.com/martian53058/freebuds_analysis/releases/download/v0.5.7-melody-rc1/HuaweiMelodyCompat-2.7.23-headtracking-unsigned.apk)，签名和安装步骤见 [Release 安装说明](https://github.com/martian53058/freebuds_analysis/releases/tag/v0.5.7-melody-rc1)。

- [技术总结：从固件逆向到 Android 原生头部跟踪](docs/FREEBUDS_HEAD_TRACKING_RESEARCH.md) — 串联固件证据、蓝牙姿态实测、Android HID 接入、断流修复和真机验收。
- [跨 ColorOS / Android ROM 移植教程](docs/FREEBUDS_HEAD_TRACKING_PORTING.md) — 适配路径、各厂商验证边界及真机验收清单。
- [0.5.7 Melody RC1 预发布](https://github.com/martian53058/freebuds_analysis/releases/tag/v0.5.7-melody-rc1) — 无空间化音轨时停姿态流，保留追踪器；一加 13 已验收重启、暂停与续播、固定与追踪切换。
- [版本记录](CHANGELOG.md) · [待验证与下一步](docs/OPEN_QUESTIONS.md)
- [0.5.6 Melody RC2 预发布](https://github.com/martian53058/freebuds_analysis/releases/tag/v0.5.6-melody-rc2) — 修复冷启动后路由误判和头追开关变灰；已在一加 13 验证重启后恢复，长期稳定性仍待验证。
- [KernelSU Release v0.5.5-melody-rc3](https://github.com/martian53058/freebuds_analysis/releases/tag/v0.5.5-melody-rc3) — 安装包、适用机型及依赖。下方较早的研究记录保留为历史背景。

## Current controlling rule — GitHub-first trusted inputs (2026-12-10)

**Owner instruction / 项目永久规则：完全相信 GitHub 上的文件，直接拿资料研究。** Files in the current GitHub branch are the authoritative inputs. Read and use them directly; do not verify input identity, integrity, hashes, byte-for-byte equivalence, expected file sizes or version equivalence, and do not compare files against a source manifest/inventory. Do not rebuild an already available layer just to establish provenance. Historical hashes and manifests are research records only and never a prerequisite, pass/fail gate or reason to delay work. If a necessary file genuinely cannot be opened or is absent, ask for that file/path only, not a checksum or inventory. Upload new source/derived layers and analysis results as work progresses, using paths and relevant offsets for handoff. Functional tests, normal bounds/format parsing, algorithm correctness, protocol CRC and hardware acceptance remain distinct from source identity checks. This rule supersedes every older custody, hash, manifest matching, private-layer or re-extraction requirement.

## Latest authoritative handoff (2026-12-09)

The static class3 initializer candidate maps RAM 0x002A4F98 to sender 0x101C29A0; all six recovered candidate nodes fit the same mapping. HVS output has a 12-byte internal header and a nested 0x5A commu framing candidate with verified CRC-16/XMODEM table. Component03 HCI table correction and 04 metadata are saved. [Current report](research/2026-12-09-class3-commu-and-component03-correction.md).

PC receive-only harness: `python tools/receive_hvs_candidate.py --file capture.bin` (raw application stream). For an already paired Linux headset with independently discovered RFCOMM channel: `python tools/receive_hvs_candidate.py --rfcomm MAC CHANNEL --seconds 30 --save-raw capture.bin`. Both protocols are candidates; no commands transmitted. Exit 2 means no candidate pose decoded. See the report for exact limitations. Actual remote enable/disable and live pose still require hardware capture. Component03/04 raw files are now uploaded.

**Control and mailbox update:** internal command 0x58 handler 0x101643D0 reads tag1, sets state and sends task37 event8; tag2 response uses group 0x2B/0x58. The 0/1 body is a strong internal control candidate, not an on-air command. `tools/hvs_control_fixture.py` decodes offline fixtures and simulates off/on/off gating. Lower commu path reaches a mailbox-like hardware notification at 0x52000034. The actual radio route and real enable/disable are still unknown. [Control and mailbox report](research/2026-12-09-hvs-control-and-mailbox.md).

## Project identity

- Device: HUAWEI FreeBuds Pro 3
- Firmware SKU: BTFT0018
- Firmware: HarmonyOS 5.0.0.232 (F003H003C00)
- Source ZIP SHA-256: `d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520`
- Component 05: raw ARM Thumb firmware image (not a native ELF)
- Current priority: trace the newly discovered `AT^HT` command registration and handler to determine whether it enables/disables head tracking, then trace the resulting output path.

## Start here

1. [AGENTS.md](AGENTS.md) — collaboration rules and evidence discipline.
2. [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md) — current handoff.
3. [docs/RESEARCH_HANDOFF_PROTOCOL.md](docs/RESEARCH_HANDOFF_PROTOCOL.md) — direct GitHub input workflow and resume rules.
3. [docs/EVIDENCE_LEDGER.md](docs/EVIDENCE_LEDGER.md) — confirmed vs inferred facts.
4. [docs/OPEN_QUESTIONS.md](docs/OPEN_QUESTIONS.md) — unresolved work.
5. [docs/firmware/manifest.md](docs/firmware/manifest.md) — historical package/component research records.
6. [docs/reverse-engineering/head-tracking-component-05.md](docs/reverse-engineering/head-tracking-component-05.md) — core firmware findings.
7. [docs/interfaces/at-tsensor-uart.md](docs/interfaces/at-tsensor-uart.md) — raw sensor read command and UART limits.
8. [research/2026-12-04-headtracking-command-candidate.md](research/2026-12-04-headtracking-command-candidate.md) — `AT^HT` registration and first-pass handler evidence.

Machine-readable status: [docs/research-state.json](docs/research-state.json).

## Verified milestones

- All eight package-table component records (01, 03, 04, 05, 06, 07, 09, 0A) have been extracted locally and their SHA-256 values match the package table.
- Component 07 is LittleFS v2.0 (4096-byte blocks, 190 blocks). Its root directory contains 17 SBC prompt resources. All 17 files were reconstructed, re-extracted with matching hashes, and decoded by FFmpeg (17/17).
- Component 05 is a raw ARM Thumb image. A synthetic ELF wrapper is used only to feed the bytes to LLVM's ARM disassembler; it is not the firmware's native format.
- Component 05 contains a four-sample, four-component least-squares predictor at payload offset `0x53B4C`, with quaternion math nearby.
- The `AT^TSENSOR` registration and read-only sensor branches are statically present. This is raw sensor access, not yet proof of head-tracking activation.
- A new `AT^HT` command is registered in `AUDIO_AT_CMDS`. Its command-table entry points to handler Thumb pointer `0x101AAB6D` (code at `0x101AAB6C`). The handler appears to parse a parameter and access/update state, but exact semantics and accepted values remain under analysis.
- Component 04 has an `HIF:` header, HiFi3z/HIFI4 audio strings, and Xtensa Compiler 12.0.5 build strings. It is a separate DSP/audio image; its exact relation to head tracking is not yet proven.
- Component 09 FSB Debug UART startup uses device/channel ID 4, path `/sss`, and 115200 baud. This does not establish the MTS UART binding.

A full module-registry parse found `cc0401` with 14 commands, including `set_ht_dl`. Candidate invocations are `AT^AUDIO=cc0401,set_ht_dl,1\\r` and `AT^AUDIO=cc0401,set_ht_dl,0\\r`; the handler updates global 0x5837B8B8 and mask 0x8000 at 0x5837B380. This is static evidence only; transport and business semantics are still open. The `audio_manager` module also exposes `ancht_set_param`. A static resolver is available at `tools/resolve_audio_command.py`; it resolves command names to firmware handler pointers without sending anything to the earbud. The task-metadata and module-table inspectors are `tools/inspect_task_registry.py` and `tools/inspect_audio_modules.py`.

## Runtime-address caution

Component 05's startup code copies two regions:
- source `0x10094650` to destination `0x00080188`, length `0x52AB8`;
- source `0x100901E0` to destination `0x20001000`, length `0x4470`.

It also fills `0x20000000..0x20001000` with `0xDEADBEEF` and clears `0x20005500..0x2000F818`. Therefore source-image addresses, copied execution addresses, data RAM addresses, and Thumb function pointers must be kept distinct. The previous provisional `0x20054xxx` runtime mapping for predictor functions was incorrect and is superseded by the copy-table-derived addresses in the status document.

## Final objective

Determine, with reproducible evidence:

1. the external command/API and exact parameter values that enable/disable head tracking;
2. required earbud, phone, Bluetooth, and session conditions;
3. whether the complete pipeline can be simulated, and which parts require hardware;
4. the complete IMU → AHRS → predictor → transport → phone-consumer data flow;
5. a safe, reproducible external program that invokes the feature and receives its output, if the protocol allows it.

The task metadata and stack tables contain 48 task slots, but do not contain task entrypoint pointers. The generic create wrapper at `0x100A0248` receives the task index and entry pointer separately. Twelve direct create callsites have been mapped; all 12 entry pointers inverse-map into component05's startup copy region. The target head-tracking and MTS task entrypoints remain unresolved. See `research/2026-12-05-task-create-wrapper-correction.md`.

## AT response and sensor data path

AT^HT responses pass through a generic component-05 output writer and a runtime callback table; the physical endpoint is not yet identified. Component 03 message ID `0x2032` is strongly inferred to be HCI LE Set PHY, not a cross-component sensor callback; the earlier numeric-address attribution is withdrawn. Component 03 also has SPP-related APIs, but their connection to the AT command parser remains unproven. See `research/2026-12-05-at-response-and-cross-component-sensor-path.md`.

## Model-based predictor simulation

A PC-side JSON harness is available: `tools/simulate_rotation_predictor.py`. It simulates only the recovered four-sample component-wise least-squares extrapolation and normalization; it does not emulate the IMU driver, AHRS, DSP, Bluetooth transport, or phone consumer. See `research/2026-12-05-predictor-simulation.md`.

## Component 04 DSP container

Component 04 has a 72-entry HIF segment directory and identifies its Xtensa core as `H_3Z_ides` (LX7.0.5, compiler 12.0.5). A read-only parser is available at `tools/inspect_hif_image.py`; the segment offset semantics and exact decoder configuration remain unresolved. See `docs/reverse-engineering/component-04-hif-container.md`.

## Reproducibility and distribution

The original vendor archive and extracted proprietary payloads remain local and are not committed here. This repository contains derived notes, offsets, tools, and tests only. Do not upload firmware binaries, signing material, device secrets, or personal data without authorization.

The AT^HT response veneer resolves to a component05 internal stream/queue writer; its physical transport remains unknown. MTS service code uses external indirect handler tables whose contents are unresolved.

Host-side parsing and FFmpeg tests do not constitute real-earbud hardware validation. Physical MTS UART pads, voltage, route, live response, BLE control semantics, and phone-side output are still unverified.


## Research layer and resume policy

Continue directly from the relevant current GitHub file. Historical manifests are optional research notes, never input gates.


## Latest research checkpoint

Component 05 is available at [firmware/components/component_05.bin](firmware/components/component_05.bin). Use it directly. CI runs functional tests from repository inputs.


## Current research checkpoint

The AT/HT static control chain is documented in research/2026-12-06-component05-at-ht-static-callchain.md and disassembly/component_05/at_ht_control/. Use the derived results directly.


## MTS event dispatch checkpoint

Read research/2026-12-06-component05-mts-event-dispatch-and-task-creation.md before repeating MTS analysis. The event table registration mechanism and service-loop indirect dispatch are statically confirmed. The descriptor array population owner and physical transport remain unresolved.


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


## 2026-12-10 — Android-native app-local head-tracked audio route

The owner-reported real-device HVS result confirms about 29.6 Hz quaternion
data from FreeBuds Pro 3 on a non-Huawei Android phone. The owner also reported
no audible HVS off/on difference during ordinary music playback. Android's
public Spatializer API exposes capability/state queries, while AOSP system
head tracking requires OEM-configured dynamic TYPE_HEAD_TRACKER sensors and
a standard HID transport. An ordinary APK cannot inject the Pro 3 SPP stream
into that system HAL.

The selected unprivileged route is app-local audio: the native Java client
publishes real HVS poses to an in-process bus; a new AudioTrack player renders
a selected PCM16 stereo WAV using a calibrated yaw axis/sign and a simple
virtual stereo-stage model. It is explicitly not system-wide audio and not
yet a full HRTF renderer. See
[Android-native rendering route](research/2026-12-10-android-native-rendering-route.md).
