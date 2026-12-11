# 版本记录 / Changelog

## 2026-12-11 · [v0.5.7-melody-rc1](https://github.com/martian53058/freebuds_analysis/releases/tag/v0.5.7-melody-rc1)（预发布）

- 以绑定路由上的实际空间化音轨为准启停真实姿态流。保留动态 Head Tracker 注册和系统头追选择；不要求重新配对。
- 空闲时优先等待音频设备变化通知；姿态处理改为新帧到达时唤醒。不降低姿态更新频率，不产生模拟姿态。
- 一加 13 PJZ110 / Android 17 真机通过：重启后自动关联、暂停停止姿态流、续播恢复、固定与头追切换复用同一追踪器；同时保留既有音频兼容配置。仍需专项实测活跃但未空间化的播放、长播和电量。
- 发布包与装机验收包一致，源码标签对应此候选。默认稳定下载仍为 [v0.5.5-melody-rc3](https://github.com/martian53058/freebuds_analysis/releases/tag/v0.5.5-melody-rc3)。

## 2026-12-11 · 0.5.6 Melody 系列

- [RC2](https://github.com/martian53058/freebuds_analysis/releases/tag/v0.5.6-melody-rc2)：流式解析大体积音频策略报告，修复重启后误判路由、未注册追踪器的问题；在一加 13 真机验证已保存头追模式恢复。
- [RC1](https://github.com/martian53058/freebuds_analysis/releases/tag/v0.5.6-melody-rc1)：区分路由查询失败与明确切换，分离姿态会话续约与输出，修复部分短时跳帧与 WebUI 姿态重连。

## 早期固件研究记录

## 2026-12-09 — control and mailbox path

- Recovered internal 0x58 command handler and HVS control event8 (task37), status response tag2.
- Backend initializer and internal MMIO notification traced, external route still unknown.
- Added offline control parser and gated model with actual binary and model tests.

## 2026-12-09 — class3 binding candidate, nested commu framing and HCI correction

- Restored private verified 03/04 layers; published only derived tables/metadata, not raw binaries.
- Corrected 03 HCI table and withdrawn 0x2032 cross-image sensor attribution.
- Matched six class nodes with one initializer mapping; class3 sender candidate and 0x5A/CRC envelope; added bounded receiver and 12-byte internal parser with dynamic tests.
- Runtime endpoint, actual feature command and live pose still unverified.

## 2026-12-09 — lower HVS dynamic dispatch checkpoint

- Resolved class3 lookup through two RAM linked lists and final indirect sender. Actual node and physical transport remain open.
- Previous integrated offline HVS model CI passed (48119376926); evidence anchors expanded.

## 2026-12-09 — event4 publication gate and integrated PC model

- Resolved missing back-edge from event 4 to predictor gate: r4=1 at 0x1018AD70, branch 0x1018AD72 -> 0x1018AC8C. Corrected prior static gate concern.
- Added integrated predictor-to-HVS offline sliding-window model and realistic numerical fixtures/negative tests; no hardware claim.
- Prior HVS checkpoint CI 48118910998 passed. Physical transport and live validation remain pending.

## 2026-12-09 — conditional HVS pose output and short internal body

- Identified task38 consumer and internal group 0x2B/command 0x59 serialization with 4-byte and 16-byte fields. Recorded conditional-only nature and default gate discrepancy.
- Added offline 26-byte message fixture decoder/encoder with raw firmware anchor and negative tests.
- Prior AT ingress CI passed (48118276481). Physical transport and actual runtime publication remain unverified.

## 2026-12-09 — internal AT ingress and registry dispatch

- Recovered registry lookup, handler dispatch, task9 queue consumer and AA/AB/AC producers from raw image.
- Corrected SENSOR_CMD record order and exact registration BL site.
- Added offline AA fixture reader and raw anchor/malformed-input tests. No command sent.
- Prior rotation checkpoint CI run 48117457735 passed. Physical transport, HT semantics and hardware pose stream remain open.

## 2026-12-09 — rotation task callback chain and UART queue separation

- Revalidated raw/XZ SHA-256 and 1,164 instruction rows against the repository image.
- Synchronized four priority task entries and exact LiteAI descriptor copy mapping with the project state.
- Resolved the sensor tuple dispatch and coordinate transform, filter/history calls, conditional predictor/output branch and task47 queue envelope. Recorded semantic limits and corrected registration veneer.
- Added byte-evidence JSON, source checkpoint, executable verifier and dynamic test cases. CI and real hardware status are separate.

## 2026-12-06 — AT/HT control chain revalidated from uploaded component 05

- Reconfirmed the user-provided component_05.bin.xz path on main and verified compressed/raw SHA-256 values in GitHub Actions.
- Reconstructed AT^HT parser veneer -> copied stub -> numeric parser wrapper/core and the two distinct state/lifecycle branches.
- Reconstructed AT^AUDIO tokenization and the indirect command-handler BLX r3 call at 0x101AB356.
- Confirmed ancht_set_param record order/ranges and set_ht_dl's global store at 0x002A4EB8 plus bit 15 operation at 0x5837B380.
- Corrected the previous global address 0x5837B8B8 and helper address 0x1015EB28; the actual store helper is 0x101BEB28.
- CI: 11 test modules passed, 0 failed, 0 timed out, 0 unrun. Component04 real-image test remains skipped pending component04 upload.
- Physical AT ingress, real feature semantics, and phone-facing pose telemetry remain unproven.

## 2026-12-06 — deepen component-05 AT/HT call graph

- Extended Thumb disassembly through the AT^AUDIO indirect handler call site at 0x101AB356.
- Added the actual set_ht_dl state helper at 0x101BEB28 (correcting the earlier mistaken 0x1015EB28 region selection).
- Added ANCHT state/lifecycle helper windows and copied-code parser targets.
- Recorded veneer literal words and inverse copy-map source addresses for AT^AUDIO tokenization, AT^HT numeric parsing, set_ht_dl numeric parsing, and AT response output.
- Added dynamic assertions for the observed direct-call edges and veneer mappings; no physical transport or pose output is claimed.

## 2026-12-06 — verify uploaded component-05 layer in CI

- Confirmed the exact user-provided GitHub path and upload commit for component_05.bin.xz.
- Added SHA-256-pinned XZ/raw verification and selected ARM Thumb disassembly windows using Capstone.
- Updated CI to materialize the verified component into .ci/component_05.bin, set FBPRO3_COMPONENT05, run real-firmware integration tests, and upload disassembly output as a workflow artifact.
- Updated task-registry integration tests to consume the verified CI path rather than skipping due to a missing local ./components directory.
- This checkpoint proves artifact integrity and static instruction decoding only; it does not prove physical AT ingress or pose telemetry.

## 2026-12-06 — component-05 upload package prepared

- Prepared component_05.bin.xz (660,232 bytes) as a compact transport artifact for the next ARM reverse-engineering stage.
- Verified the XZ stream and independently hashed its decompressed bytes against the component-05 package-table SHA-256.
- GitHub binary upload is still pending; no new component-05 analysis was started before the layer was available in the repository.

## 2026-12-06 — layer-first research handoff

- Added a mandatory layer-first research protocol so future AI sessions resume from uploaded, hash-verified component artifacts rather than re-extracting the original archive.
- Recorded the user's explicit authorization to store the original firmware, extracted components, filesystem images and audio resources in this public repository.
- Recovered and revalidated the original archive and re-extracted all eight package components locally; all eight component hashes match the package table.
- Added a machine-readable source-layer manifest. Binary upload remains pending because the currently available GitHub connector has no direct local-binary upload operation; no new reverse-engineering analysis is to begin until the relevant layer is committed and verified.

## 2026-12-05 — HIF metadata parser and timeout-resilient CI
- Fixed HIF metadata parsing for newline-delimited .xtensa.info assignments and NUL-delimited compiler build strings.
- Rebuilt the synthetic HIF fixture with real newline/NUL bytes and proper quoting.
- Re-extracted component04 from the original ZIP and verified its SHA-256 against the package table; corrected parser passed 3/3 tests including the real image.
- Added per-test-module subprocess timeouts; timed-out modules are recorded and the runner continues, while final CI remains failed if any module fails or times out.
- Set a 720-second overall test budget and 15-minute GitHub Actions job timeout.
- Batched the changes into one atomic Git commit to avoid repeated Actions runs.

## 2026-12-05 — identify component04 Xtensa core
- Parsed .xtensa.info metadata: H_3Z_ides, LX7.0.5, config IDs 0xc3b3dbfe / 0x214698fe, compiler 12.0.5.
- Found a public HiSilicon Hwatch project using the same H_3Z_ides core name with RG-2017.5; recorded as a reference, not a proven compatible toolchain.
- Corrected tooling direction: do not assume the NXP RT600 HiFi4 overlay matches H_3Z_ides.
- Extended HIF parser and tests to extract core metadata.

## 2026-12-05 — component04 HIF segment directory
- Parsed the HIF header and all 72 segment records in component04 without assuming offset-field semantics.
- Added a read-only parser and synthetic/real-component tests.
- Recorded the segment-type distribution and repeated offset fields; no DSP extraction or execution was attempted.
- Surveyed Xtensa tooling; no compatible Xtensa disassembler is installed in the analysis environment, and the candidate HiFi4 toolchain is not proven compatible with HiFi3z.

## 2026-12-05 — AT response output and cross-component sensor callback
- Resolved the AT^HT response veneer into component-05 copied code and traced the generic output writer, selector and callback table.
- Confirmed commu_task registers the selector-0xAA callback and frames output in a six-byte header before packet routing.
- Found component03 message ID 0x2032 callback into component05 sensor ingestion function 0x100E3950.
- Corrected manufacture_task mapping: 0x1009F5CC is task index9 manufacture_task, not MTS UART service.
- Recorded component03 SPP APIs as a transport lead only; no AT command ingress link proven.

## 2026-12-05 — task-entry address map and MTS response-path correction
- Expanded indexed task-create callsite mapping from 11 to 12 entries, adding task index 34 daemon_thread_task.
- Inverse-mapped all 12 Thumb entry pointers through component05's copy table; withdrew the earlier component03/component09 attribution based on address prefixes.
- Identified separate direct CMSIS-like thread creation paths for app, rpc and log_task.
- Recovered daemon_thread_task's three-slot callback table and one known callback registration.
- Confirmed MTS service loop calls upload helper 0x10188288 and dispatches through external tables 0x002B4210/0x002B3EAC; indirect AT-command route remains unknown.
- Corrected AT^HT response veneer mapping: 0x0008ACD5 maps to component05 source 0x1009F19C and queue writer 0x1009F0D0, not component09.
- Updated evidence ledger, open questions, status and machine-readable state.

## 2026-12-05 — CI failure root cause and test fixture correction
- Inspected the failed GitHub Actions job log: 27 tests ran, 1 failed because two synthetic fixture strings overlapped in memory.
- Corrected the fixture to use separate 0x40-byte slots and reran both task-table tests locally against the real extracted component 05; 2/2 passed.
- Added workflow concurrency cancellation to prevent redundant Actions runs for the same branch.
- Committed the correction and investigation as one atomic commit.

## 2026-12-05 — MTS/AT transport boundary
- Recorded the MTS service-loop and upload-helper call relationship.
- Preserved the 0xF1 slot stride, 32-byte header and record-type leads 0x2B/0x5A as static findings with field semantics unresolved.
- Confirmed no direct AudioCmdProcess call in the current MTS service-loop disassembly; physical AT ingress and response transport remain unknown.
- Added an explicit warning not to equate MTS UART, FSB Debug UART and AT command transport.

## 2026-12-05 — PC predictor simulation harness
- Added a JSON-driven host simulator for the recovered four-sample, four-component predictor model.
- Added dynamic tests for identity, small constant-axis rotation, model-only labeling and degenerate timestamps.
- Explicitly documented that AHRS, sensor calibration, DSP, Bluetooth transport and phone output are not simulated.



## 2026-12-05 — Task registry correction and task-create wrapper
- Re-examined raw component-05 bytes and corrected the previous false task-entry table interpretation.
- Identified 48-entry metadata, stack-size and handle/state arrays at payload offsets 0x2FF4, 0x3234 and 0x318.
- Recovered generic task-create wrapper 0x100A0248 and its arguments (index, entry pointer, extra argument/attributes), plus internal wrappers 0x100B5184 and 0x100B8664.
- Mapped 11 direct task-create callsites to task indices and entry pointers; target task indices 15, 37, 44 and 47 remain unresolved.
- Withdrawn earlier unsupported assignments of 0x53950, 0x53B4C, 0xF8288 and 0xF85C8 as task entrypoints.
- Added corrected parser and synthetic/real-image tests; local dynamic tests passed 2/2.
# Changelog

## 2026-12-04 — RTOS task descriptor table
- Recovered four task descriptors with stack sizes and Thumb entry pointers for sensors_data_task, rotation_perdict_task, mts_upload_data_task and mts_uart_service_task.
- Identified the separate auxiliary task-configuration values but left their meanings unresolved.
- Added inspect_task_registry.py and an integration test against the local verified component-05 payload.
- Corrected address-space guidance: task table stores source-image pointers; copy-derived aliases are not proven runtime PCs.

## 2026-12-04 — cc0401 set_ht_dl module registration
- Parsed all 19 component-05 AT^AUDIO module descriptors.
- Identified cc0401 (not cc0401_aha) as the module with 14 commands including set_ht_dl.
- Confirmed set_ht_dl handler 0x101BBE84 accepts 0/1, stores a global flag and updates the masked register bit.
- Added inspect_audio_modules.py and a real-firmware integration test; the test passed against the verified component-05 payload.
- Recorded candidate AT^AUDIO=cc0401,set_ht_dl,0/1 syntax; hardware ingress and downstream effect remain unverified.

## 2026-12-04 — audio_manager / ancht_set_param command candidate
- Found the audio_manager module descriptor and its 52-entry command table.
- Confirmed ancht_set_param is registered with handler 0x101A0BFC; it parses three numeric fields and calls shared ANCHT state setter 0x1019F764.
- Recorded candidate AT^AUDIO=audio_manager,ancht_set_param,p1,p2,p3 syntax, with hardware/transport validation still pending.
- Updated status, evidence ledger, open questions and research state.

## 2026-12-04 — AT^AUDIO dispatcher and HT downlink table
- Recovered the generic AT^AUDIO dispatcher: CR line split, comma field split, module/subcommand lookup and function-pointer dispatch.
- Confirmed the cc0401_aha AT^AUDIO module currently exposes only filter_dump; did not claim set_ht_dl is externally callable through that module.
- Recovered the separate set_ht_dl handler: 0/1 input, global flag at 0x5837B8B8, and active-low bit update at 0x5837B380.
- Updated status, evidence ledger, open questions and research state.

## 2026-12-04 — ANCHT module and HT downlink candidates
- Recorded ANCHT audio-feature strings and registration-table entries.
- Found ancht_set_param and set_ht_dl function-table names with handler-like pointers; exact semantics and transport remain unresolved.
- Updated status, evidence ledger, open questions and machine-readable research state.

## 2026-12-04 — AT^HT command candidate and startup-map correction
- Revalidated all eight standard package components (01, 03, 04, 05, 06, 07, 09, 0A) against the package-table SHA-256 digests.
- Reconstructed 17 root-level component-07 LittleFS SBC resources; repeated extraction reproduced all file hashes and FFmpeg 7.1.5 decoded all 17/17.
- Corrected component-05 native format: it is a raw ARM Thumb image; the ELF is a synthetic disassembly wrapper only.
- Corrected startup copy mapping: 0x10094650 → 0x00080188 (0x52AB8 bytes) and 0x100901E0 → 0x20001000 (0x4470 bytes). The previous 0x20054xxx predictor execution mapping is superseded.
- Mapped task-name strings into initialized-data RAM and recorded their pointer-table references; task-table consumer remains unknown.
- Found AUDIO_AT_CMDS entry AT^HT at payload offset 0x95130, pointing to handler Thumb pointer 0x101AAB6D. First-pass handler behavior is documented; exact semantics remain unresolved.
- Recorded component-04 HIF/HiFi3z/HIFI4/Xtensa 12.0.5 evidence without assuming its head-tracking role.
- Updated README, project status, evidence ledger, open questions, manifest, component-05 notes, AT command notes and machine-readable research state.

## 2026-12-04 — Source recovery and revalidation
- Recovered exact update_accessory_fw.zip locally and revalidated its SHA-256.
- Re-extracted components 03/04/05 and 06/07/09/0A; all seven payload hashes match the package component table.
- Reclassified the repeated 9C F1 11 CB pattern as SBC audio frames; CRC scan and FFmpeg sample decoding passed.
- Identified component 07 as LittleFS v2.0.
- Revalidated component-05 ARM Thumb mapping, task/module strings, predictor arithmetic, quaternion helper cluster and LiteAIRotationPredict descriptor.
- Corrected component-09 FSB Debug UART device ID to 4; 115200 baud and /sss path are confirmed. MTS UART binding remains unknown.
- Added host-side scripts and tests; host tests do not validate physical UART hardware.

## 2026-12-09 — source custody and fail-closed artifact verification
- Audited public tree; recovered 31 verified source/intermediate members in private archive; added exhaustive machine-readable path, size and SHA-256 inventory; no additional public binaries.
- Added source layer verifier and six dynamic tests, retained full host regression (75/75, 25 modules, no skips). Hardware acceptance unchanged.

## 2026-12-09 — HCI capture boundary tooling
- Added read-only btsnoop H4/ACL/L2CAP audit for CRC-validated HVS candidate messages and six dynamic tests. Full local host suite 81/81, 26 modules; no hardware claim.
- Added capture/acceptance guide; understand direction, handle and CID before assuming service; preserve private capture data.


## 2026-12-10 — SPP/phone protocol convergence (supersedes stale custody status)
- User completed public archive transfer; all 31 listed paths individually fetched and SHA-256 verified against the original historical audit, pinned cb97540ec793217da744c3e041a9e859f4ead61c. See `docs/artifacts/source-custody-verified-2026-12-10.json`.
- Component03 SDP record 0x31441 confirms static SerialPort UUID 0x1101 / RFCOMM channel 1; external Pro3 ANC/battery report corroborates channel 1. HVS 2B58 / 2B5A ack share ANC 2B2A serializer and generic reply 0x1015DBAC -> task41 -> class3/8300. HVS 2B59 uses separate unsolicited context sender, conditional class3/8300 or 8307. Actual HVS air framing and live state are still unverified.
- Read `research/2026-12-10-pro3-spp-binding.md` and `analysis/component05/pro3-spp-binding.json`. Do not repeat the whole archive extraction or classify 2B5A as proven feature capability meanings. No actual hardware, no blind undocumented writes. Next: offline Android client and session/pose verification.


## 2026-12-10 — Owner rule: direct GitHub inputs
All files currently in GitHub are trusted research inputs. No source verification, identity matching, manifest matching, or custody gate. Earlier custody requirements are retired; their records remain historical. Functional parser, algorithm, protocol and real-device tests remain. Use the raw component files directly; do not repeat existing extraction.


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


## 2026-12-10 — Android-only HVS control-path static review
- Separated the AT^HT diagnostic command path from the HVS phone-side command dispatcher.
- Recorded 2B58 tag-1 enable/disable candidate, session/state guards, event-8/task-37 activation path and tag-2 acknowledgement.
- Recorded 2B59 task-38 pose serialization (tag1=4 bytes, tag2=16 bytes) and 2B5A fixed three-field response with unknown semantics.
- Confirmed static SPP channel 1 and the owner's basic Android SPP battery read, while leaving the HVS class-3-to-SPP physical bridge explicitly unresolved.
- Added the next static task: trace component03 SPP RX/TX to HVS dispatch/class3. No undocumented write or firmware modification.


## 2026-12-10 — Pro 3 SPP/HID/pose format follow-up
- Bound the 2B58/2B59 HVS route strongly to the known Pro 3 SPP/RFCOMM command/reply path; calculated enable/disable frame candidates without transmitting them.
- Recovered the 2B58 six-byte session identity guard and left its producer as the next P0.
- Resolved 2B59 tag1 as a uint32 LE sequence counter and tag2 as a scalar-first w,x,y,z float32 quaternion (high-confidence static inference).
- Found the SHID EAR HID service UUID 0x1124 and decoded its 80-byte mouse/Consumer descriptor; it is not an AOSP head-tracker HID.
- Added offline read-only Pro 3 SPP decoder and regression tests. No undocumented writes or firmware modifications.

## 2026-12-10 — HVS ownership/restore and Component03 controller checkpoint
- Corrected 2B58 ownership and ACK semantics; located 0x8400 producer/consumer, 2BA7 desired-state setter, state gates and role predicate.
- Located cross-core 0x811D receiver and FC0B controller request candidate; preserved exact disassembly and reproducible host branch-execution tests.
- Native HVS live activation and system spatial audio still unverified; no undocumented writes sent.
- Corrected SPP length/flag layout and aligned offline pose simulation with scalar-first quaternion/sequence decoding. Full functional regression: 29 modules passed.
- Follow-up: traced 0x8128/type0xF restore state to Component03 0xAA/per-peer bitfield and 0x841A cross-core gate event. Added extraction windows/tests.

## 2026-12-10 — Native HVS trial v0.3
- Dedicated native Android foreground paired-device client with explicit per-trial
  consent, 2B58-only start/stop, 30-second stop attempt, bounded HVS-only logs.
- Decode direct CRC-valid 2B58 acknowledgement and 2B59 WXYZ/sequence events;
  track sequence wrap, duplicates, missing, reordered and sign-invariant motion.
- Read public Android Spatializer status; no claim of integration or playback
  rendering. User hardware still required. No headset command sent here.

## 2026-12-10 — deeper gate dispatch and Android adapter boundary
- Actual Android v0.3 build and JVM tests passed, artifact 16367710321.
- Trace 0x841A upstream to Component03 event 0x10E, subtype 0xF, inner ID0.
- Implement offline Android head-tracker rotation/velocity report conversion
  with explicit axis/direction and source timestamps; no privileged sensor
  injection or hardware I/O.
- Full Python regression: 31 modules / 99 cases passed.

## 2026-12-10 — first successful real native HVS trial
- Owner log confirms native HVS activation and continuous ~30 Hz real quaternion output from a paired FreeBuds Pro 3 on non-Huawei Android, plus observed stop response. 887 pose frames, no active sequence gaps. Audio rendering still unknown. Aggregate-only research record; no raw owner log committed.

## 2026-12-10 — Route A negative listening result and audio boundary
- Owner reported active music and no perceived HVS off/on difference.
- Compared Huawei's documented HD and independent Unlimited spatial-audio
  categories; corrected ANCHT spatial inference and recorded separate Histen
  and L2HC markers with candidate DSP name references.
- Added a read-only evidence extractor and 3 functional tests; full regression
  32 modules / 102 cases passed. No new device commands.
- Next discriminator: actual negotiated codec, official mode availability and
  compatible-source reference comparison if available.

## 2026-12-10 — LDAC and scope clarification
- Recorded owner-reported LDAC and absence of spatial modes in AI Life.
- Excluded AI Life from further research by owner request.
- Recorded independent LDAC/L2HC static codec markers; no renderer inference or new device writes.


## 2026-12-10 — Android-native app-local head-tracked audio v0.4
- Added a process-local bridge from validated live 2B59 quaternion samples to the audio prototype.
- Added a native PCM16 stereo WAV reader and AudioTrack player; stale pose data stops playback.
- Added a calibrated yaw-axis/sign two-speaker stereo-stage renderer and JVM tests.
- Explicitly documented that ordinary APKs cannot inject SPP poses into Android's system Spatializer/Sensor HAL and that this prototype only renders audio selected within the app.
- Preserved explicit HVS consent and the 30-second trial limit; no new headset commands or firmware changes.

- CI: Android workflow 48505852237 passed standalone JVM tests, Android unit tests and debug APK assembly; artifact 16383611269. Reverse-engineering workflow 48505852042 passed. The standalone test source set was updated to compile the new pure-Java renderer and WAV parser.
