# Open questions and investigation plan

## Android 模块维护（2026-12-11，v0.5.7 Melody RC1）

- [ ] **P0｜定位间歇姿态停顿。** 有真机样本在同一空间音频音轨仍活跃时，短时间未收到新姿态，重试后恢复。分别记录同一次会话的耳机输入、Melody 收包／转发和 KernelSU 接收／UHID 写入的计数及单调时间，不记录原始姿态或蓝牙地址；区分数据未到、转发停顿和输出受阻。
- [ ] **P1｜补齐省电状态的真机矩阵。** 同路由用一条明确未空间化、但正在播放的音轨验证姿态停流，并验证返回合格音轨能自动恢复。同条件对比手机与耳机在待机／播放时的能耗；未测量前不承诺节电比例。
- [ ] **P2｜跨 ROM 验收。** 按[移植教程](FREEBUDS_HEAD_TRACKING_PORTING.md)对每个构建单独验证，不把当前 ZIP 标成通刷包。

以下为历史固件研究条目，不代表当前手机端功能状态。

## Current priority (2026-12-09; supersedes earlier task-entry checkboxes)
- [x] Identify lower HVS device-class lookup and indirect send callback.
- [x] Recover strongly supported class3 initializer/callback candidate (0x002A4F98 / 0x101C29A0).
- [x] Resolve 0x200078A8 backend initializer and mailbox notification.
- [x] Identify internal tag1 control handler and task37 event8 0/1 branches.
- [ ] Verify runtime list membership, relocation, mailbox peer and external endpoint.
- [x] Trace conditional task37 -> HVS task38 -> 0x2B/0x59 internal fields and lower message helper.
- [x] Resolve static event4 publication gate (r4=1); dynamic replacement not needed for this path.
- [ ] Determine actual event delivery, task38 conditions and physical transport; test real orientation capture.
- [x] Locate internal AT registry lookup/dispatch, task9 consumer and commu AA queue producer.
- [ ] Resolve physical protocol/session preconditions for AA/AB/AC and parser state gates.
- [x] Resolve priority task entries 15, 37, 44, 47.
- [x] Resolve task37 → LiteAIRotationPredict → sensor ingest, AHRS/filter and predictor callback addresses.
- [x] Separate task 15 event dispatch and task 47 UART-labelled queue service.
- [ ] Resolve task37 envelope tags 8/0xB and actual publication gate; trace 0x002B4280 consumers.
- [ ] Identify sensor IDs/units and actual clock domain and prediction horizon.
- [x] Trace command registry consumer; external AT ingress/egress remains open.
- [x] Verify private 03/04 source; derive map/HIF metadata (public raw publication blocked).
- [x] Implement bounded receive-only candidate client and internal record decoder.
- [ ] Capture actual paired Pro3 feature off/on/off and head movements; confirm endpoint, command, session, pose units/order and repeatable live streaming.
See research/2026-12-09-rotation-task-liteai-and-uart-dispatch.md.

## P0 — AT^HT command semantics and invocation
- [ ] Trace handler at 0x101AAB6C end-to-end.
- [x] Resolve 0x101CE718 as a veneer to copied source stub 0x100A3CA4, wrapper 0x100BBFC4 and parser core 0x100BBECC; deeper grammar validation remains open.
- [x] Resolve the static value-1 and value-0 helper paths at 0x101C03C8 and 0x101C042C, including [1,0,0] and [6,0,0]; runtime feature semantics remain open.
- [ ] Determine whether parameter 0/1 means query, disable, enable, or a different mode.
- [ ] Identify state/property key and whether it is persistent or session-only.
- [ ] Trace side effects into task creation, predictor state, audio/DSP module state, or BLE output.
- [ ] Establish the exact external command bytes and required connection/session state only after handler semantics are proven.
- [ ] Determine whether the command is exposed through MTS UART, a Bluetooth AT tunnel, or an internal diagnostic channel.



## P0 — ANCHT and HT downlink
- [ ] Trace handler-like pointer 0x101A0BFD for ancht_set_param.
- [ ] Trace handler-like pointer 0x101BBE85 for set_ht_dl.
- [ ] Decode the callback-like functions in the ANCHT registration tables (0x10125510, 0x1012554C, 0x10125798).
- [ ] Find direct callers of these table entries and of AT^HT handler 0x101AAB6C.
- [ ] Determine whether set_ht_dl targets DSP IPC, Bluetooth transport, or an internal audio path.
- [ ] Recover payload structure, state semantics and directionality before describing this as the head-pose output channel.



## P0 — AT^AUDIO and set_ht_dl dispatch
- [x] Resolve set_ht_dl registration: module cc0401, descriptor 0x5BFA8, table 0x10125904, count 14.
- [ ] Determine which runtime service invokes the registered cc0401 command and how AT^AUDIO reaches it.
- [ ] Do not assume set_ht_dl is callable through the cc0401_aha AT^AUDIO module: its currently recovered module table exposes only filter_dump.
- [ ] Confirm exact AT^AUDIO parameter grammar from dispatcher and command parser.
- [ ] Trace the MTS UART ingress to the AT command dispatcher.
- [ ] Establish whether the HT downlink gate is part of head-pose output or only an audio routing control.







## P0 — finish task creation call graph (corrected 2026-12-05)
- [x] Correct the task metadata, stack-size and handle/state table layouts.
- [x] Identify generic task-create wrapper 0x100A0248 and its r0/r1/r2 arguments.
- [x] Map direct create-wrapper callsites for task indices 0,1,2,3,5,9,10,13,16,19,28,34 and inverse-map all entry pointers through the component05 copy table.
- [ ] Find how task indices 15 sensors_data_task, 37 rotation_perdict_task, 44 mts_upload_data_task, and 47 mts_uart_service_task receive their entrypoint pointers.
- [ ] Trace the exact OS/kernel boundary behind 0x100B8664.
- [ ] Determine whether MTS UART service is actually started and whether it feeds AT^AUDIO parser.
- [ ] Do not treat 0x53950, 0x53B4C, 0xF8288, or 0xF85C8 as confirmed task entrypoints until their create callers are found.

## P0 — cc0401 set_ht_dl invocation and effect
- [x] Confirm set_ht_dl stores to 0x002A4EB8 and toggles bit 15 at 0x5837B380 (1 clears, 0 sets); bit purpose remains unknown.
- [ ] Trace who registers/consumes the cc0401 module and how AT^AUDIO reaches it.
- [ ] Determine whether register 0x5837B380 bit 15 gates head-pose downlink, audio routing, or another codec function.
- [ ] Prove whether set_ht_dl is necessary/sufficient for head-tracking output.

## P0 — audio_manager / ANCHT command
- [ ] Resolve the three ancht_set_param parameter meanings and exact accepted ranges.
- [ ] Determine whether AT^AUDIO=audio_manager,ancht_set_param,p1,p2,p3 is reachable over MTS UART or another AT transport.
- [ ] Trace the shared state setter 0x1019F764 to the ANCHT module callbacks and any task start/stop behavior.
- [ ] Determine whether AT^HT is a simple enable/disable wrapper around the same ANCHT state.



## P0 — End-to-end output and simulation
- [ ] Trace sensors_data_task into the orientation history and rotation_perdict_task/helper boundary.
- [ ] Trace predicted quaternion output to ANCHT/audio_fx modules and identify the buffer/IPC boundary.
- [ ] Determine whether cc0401:set_ht_dl gates pose data or only an audio route.
- [ ] Trace the MTS UART task to the AT^AUDIO command dispatcher and determine physical UART configuration.
- [ ] Identify Bluetooth/GATT/custom packet output and the phone-side consumer.
- [ ] Build a host command-dispatch harness and a synthetic sensor→quaternion simulation; distinguish model results from hardware facts.
- [ ] Evaluate isolated ARM Thumb emulation with mocked RTOS/ROM/MMIO; do not claim full DSP/BT emulation without a working model.

## P1 — task creation and data flow
- [ ] Decode the initialized-data tables containing pointers to sensors_data_task, rotation_perdict_task, mts_upload_data_task, and mts_uart_service_task.
- [ ] Find the code consumer of those tables.
- [ ] Trace task registration/creation: entry function pointer, stack size, priority, scheduling, parameters.
- [ ] Determine whether task names map to the predictor and sensor producer functions.
- [ ] Trace sensor producer → filter/AHRS → four-sample quaternion history → predictor → transport consumer.

## P2 — predictor correctness
- [x] Build a model-based PC reference and JSON harness for the four-sample predictor.
- [x] Add dynamic tests for identity, small constant-axis rotation, model-only output and degenerate timestamps.
- [ ] Validate reference against exact VFP instructions/precision and determine component order.
- [ ] Recover timestamp units, sample spacing, horizon and quaternion sign handling.
- [ ] Add sensor/AHRS simulation only after calibration and coordinate transforms are known.
- [ ] Add transport simulation only after output packet framing is recovered.

## P2 — predictor correctness
- [ ] Determine timestamp units, sample spacing and prediction horizon.
- [ ] Check quaternion sign continuity (q and -q).
- [ ] Recover clamps, invalid-history fallback and near-zero norm behavior.
- [ ] Trace predicted quaternion to Bluetooth/DSP/phone reporting.
- [ ] Build dynamic predictor tests from the exact recovered math.

## P3 — transport and phone-side control
- [ ] Identify the Bluetooth service/characteristic or custom message path carrying head-tracking control.
- [ ] Identify the output packet carrying orientation.
- [ ] Recover framing, units, coordinate frame, timestamp/sequence fields and update frequency.
- [ ] Identify phone-side enablement/capability negotiation and data consumer.
- [ ] Determine whether phone-side control differs from AT^HT.

## P4 — simulation
- [ ] Simulate the recovered predictor independently with synthetic quaternion histories.
- [ ] Recover sensor scaling and coordinate transforms before simulating AHRS.
- [ ] Simulate transport only after packet framing is known.
- [ ] Explicitly separate host model validation from firmware/hardware validation.

## P5 — UART and hardware
- [ ] Determine whether MTS service uses component-09 FSB Debug UART (device 4, 115200, /sss).
- [ ] Recover MTS driver open/configuration and framing.
- [ ] Identify physical pads, ground, I/O voltage and tolerance from reliable board evidence and measurement.
- [ ] Only then test read-only AT^TSENSOR commands and log raw TX/RX.
- [ ] Do not flash firmware or issue undocumented write commands.

## P6 — DSP component 04
- [ ] Obtain a compatible Xtensa/HiFi disassembler or vendor ISA configuration.
- [ ] Parse HIF header and image segments.
- [ ] Identify IPC message IDs, registered handlers, and whether any carry orientation/head-tracking state.
- [ ] Keep audio DSP findings separate until a direct call/data link to head tracking is demonstrated.

## P7 — package completeness
- [x] Extract component 01 and verify its hash against the package table.
- [x] Extract components 03/04/05/06/07/09/0A and verify hashes.
- [ ] Verify any special component-8 descriptor and package dependency semantics.

## Risks
- Firmware revisions can move offsets.
- Thumb pointers may have bit 0 set.
- Strings can be unused.
- Copy-table-derived addresses are not live PC observations.
- Command names do not prove command semantics.
- Debug UART settings do not prove MTS route.
- Electrical misidentification can damage the earbud or adapter.
- LittleFS physical block order is not logical file order.


## P0 — external AT command transport and HT state
- [x] Confirm AT^AUDIO and AT^HT top-level command registrations and handlers.
- [x] Confirm AT^AUDIO CR/comma dispatcher behavior and module/subcommand resolution.
- [x] Confirm AT^HT 0/1 branch and packed state operation path.
- [ ] Identify which external task/interface receives AT command bytes.
- [ ] Identify the physical transport/device behind response veneer 0x101CECB8 → 0x8ACD5.
- [ ] Prove whether the MTS UART service task is connected to the AT command parser.
- [ ] Trace state operation 1 through callbacks into ANCHT modules and predictor activation.
- [ ] Establish whether set_ht_dl is necessary/sufficient for pose-data output.


## P0 — prove AT and MTS physical transport
- [ ] Identify component09 target 0x8502C behind veneer 0x101CE678 and determine its API contract.
- [ ] Identify component09 target 0x8ACD4 behind veneer 0x101CECB8 and trace its output handle.
- [ ] Trace MTS service initialization and establish actual UART index, baud, framing and direction.
- [ ] Locate the top-level AT command byte receiver and map it to UART, Bluetooth SPP, BLE or another transport.
- [ ] Do not treat MTS service as the AT command ingress without a direct or indirect call/data-flow proof.
- [ ] Reconstruct MTS packet fields and map record types 0x2B/0x5A to raw sensor or predicted orientation data.


## P0 — resolve MTS indirect dispatch and AT response output (2026-12-05)
- [x] Map all 12 direct callers of indexed task-create wrapper and correct their component05 copy address mapping.
- [x] Identify separate direct CMSIS-like thread creation paths for app, rpc and log_task.
- [x] Confirm MTS service-loop calls to upload helper 0x10188288.
- [x] Resolve AT^HT response veneer 0x101CECB8 to component05 source routine 0x1009F19C and queue writer 0x1009F0D0.
- [ ] Recover runtime contents and registration of MTS event-handler tables at 0x002B4210 and 0x002B3EAC.
- [ ] Determine whether any indirect MTS event handler reaches AT^AUDIO/AT^HT command processing.
- [ ] Find entrypoint pointers for task indices 15, 37, 44 and 47; do not infer them from matching names or helper routines.
- [ ] Trace queue/callback behind 0x1009F0D0 to a physical transport/device without assuming it is UART or Bluetooth.


## P0 — finish AT output and ingress transport trace
- [x] Resolve AT^HT response veneer to component-05 copied-code helper 0x1009F19C.
- [x] Trace response writer to callback selector/table at 0x2000112C / 0x20006138.
- [x] Identify commu_task's selector-0xAA callback and six-byte message framing.
- [x] Correct 0x2032 attribution: local component03 HCI LE Set PHY candidate; no 03-to-05 sensor edge proven.
- [ ] Recover runtime selector value and header template at 0x20005520.
- [ ] Trace packet router 0x100952C0 through the final transport consumer.
- [ ] Trace component03 SPP receive callback and prove/disprove whether it forwards AT command strings.
- [ ] Keep MTS UART service separate from manufacture_task and prove its task-create caller.
- [ ] Identify phone-facing quaternion packet and consumer.


## P0 — component04 DSP image and Xtensa toolchain
- [x] Parse the HIF header and enumerate all 72 segment records.
- [x] Record segment type counts and repeated offset fields without assuming file slicing.
- [ ] Recover the exact HIF segment offset/compression/overlay semantics.
- [ ] Identify which segments contain HiFi3z code, HIFI4 code, data and BSS.
- [ ] Obtain the matching Cadence Xtensa ISA configuration; do not assume NXP RT600 HiFi4 is compatible with HiFi3z.
- [ ] Disassemble the correct DSP segments and trace IPC messages related to ANCHT/head orientation.


## P0 — exact H_3Z_ides Xtensa decoder
- [x] Recover component04 .xtensa.info core name, hardware version, config IDs and compiler version.
- [x] Find a public HiSilicon project using the same H_3Z_ides core name as a toolchain reference.
- [ ] Obtain the matching XtensaTools/config package for HW_CONFIGID0=0xc3b3dbfe and HW_CONFIGID1=0x214698fe.
- [ ] Validate whether the public RG-2017.5 H_3Z_ides config is compatible with this firmware's LX7.0.5 / compiler 12.0.5 build.
- [ ] Disassemble the correct HIF segments and identify ANCHT/pose-related DSP IPC handlers.


## 2026-12-06 next static ingress stage

- [ ] Scan component05 for direct xrefs to 0x100A0248, 0x100B5184, 0x100B8664, 0x101AB168 and 0x100952C0.
- [ ] Identify the generic AT command input buffer producer and top-level command-table indirect dispatch.
- [ ] Resolve MTS event tables 0x002B4210 and 0x002B3EAC, then map task indices 15, 37, 44 and 47 without inferring from names.
- [ ] Only after a concrete cross-component edge is found, upload component03 as the next input layer and trace SPP/Bluetooth receive callbacks.
- [ ] Distinguish AT OK/ERROR output from pose telemetry; final pose packet remains unknown.


## 2026-12-06 — MTS descriptor population and task creation

- [ ] Identify all writers/initializers of descriptor arrays 0x002A1B68 and 0x002A1B04.
- [ ] Resolve the event IDs and callback meanings for the three A and four B descriptor records.
- [ ] Trace the MTS service loop 0x101885C8 back to the actual UART/Bluetooth receive driver.
- [ ] Resolve indirect task-create calls through function-pointer tables.
- [ ] Prove creation callsites and entrypoints for task indices 15, 37, 44 and 47.
- [ ] Do not label 0x101CEB20 as a task-creation API until its source implementation proves it.

## Current handoff dependencies (2026-12-09)
- Private source bundle now verified; public custody is incomplete. Owner must identify an authorized private repository or grant an existing private storage location for cross-AI exact binary access; do not represent the public repo as complete.
- Actual paired FreeBuds Pro 3 capture remains missing. Runtime session, service, coordinate axes and external control/pose protocol are not proven. Prior static HVS findings stand.

## Capture-tool gate
Offline H4 btsnoop analyzer is ready. Required remaining inputs: authorized capture from real device during OFF/ON/known rotations/OFF/reconnect with corresponding times. Need independently map HCI handle to Pro3 and each direction-specific CID to its service. No actual capture exists in current environment, and no guessed-frame transmission is authorized by static findings.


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


## 2026-12-10 — Android-only HVS route (new P0)
- [ ] Trace component03 SPP receive callbacks into component05 ingress and prove/disprove delivery to the 0x2B/0x58 HVS dispatcher.
- [ ] Trace class3 callback 0x101C29A0 and table 0x200078A8 to the physical SPP send callback, or prove a different endpoint.
- [ ] Resolve 0x2B/0x58 six-byte session identity, state/template gates and acknowledgement meanings (0/1/2).
- [ ] Determine whether 0x2B/0x5A is a required query/handshake; keep its three fields semantically unknown until mapped.
- [ ] Establish the external frame wrapper for 0x2B/0x58 and 0x2B/0x59; do not equate internal nested commu framing with the direct SPP 0x5A frame.
- [ ] Establish 0x2B/0x59 float ordering, axes, units, timestamps/rate and teardown behavior.
- [ ] Keep AT^HT=0/1 classified as an internal diagnostic candidate, not an Android SPP command.

The supplied 101-byte RX-only capture has six CRC-valid frames but no 2B58/2B59/2B5A evidence and no TX direction. No undocumented writes have been sent.


## 2026-12-10 — Android HVS session and system integration (P0)
- [ ] Trace the source/registration of the six-byte session identity at 0x002ABEF4; determine whether an SPP connect event automatically registers the current peer and satisfies the 2B58 guard.
- [ ] Trace internal event handler 0x1015568E and the only direct caller of session manager 0x1014EC30 (0x101556B6) to its task/message source.
- [ ] Prove the class3/mailbox receiver core and whether 0x8300/0x8307 is forwarded to Pro 3 SPP/RFCOMM.
- [ ] Obtain a live TX/RX capture for 2B58 enable/ACK and 2B59 pose; current pro3-rfcomm_1.bin is RX-only and contains no HVS frames.
- [ ] Resolve 2B59 quaternion coordinate frame, axes, handedness, sign continuity, sample rate and prediction horizon from controlled movement.
- [ ] Establish whether 2B5A is a required read-only query/handshake; its three returned fields remain semantically unknown.
- [ ] Keep SHID EAR classified as mouse/Consumer HID, not Android HeadTracker; system-wide Spatializer requires a compatible HID/sensor or privileged/OEM bridge.

## Native HVS remaining after cross-core checkpoint
- [x] Identify Component03 source of 0x8400 and Component05 consumer. Exact profile/event semantics further upstream remain open.
- [x] Recover exact 2B58 rejection predicate and additional event/stream gates.
- [x] Identify separate 2BA7 desired/restore control and its synchronization endpoint.
- [x] Identify Component03 0x811D callback and downstream controller request candidate FC0B.
- [ ] Resolve physical meaning of wear/link/role hypotheses for 0x002ABE51/53, 0x002AC5E9 and 0x002ABF32. Follow 0x1F5 event path and state writer call sites.
- [ ] Determine native audio path vs phone rendering via 0x8128/type0xF and Component04 ANCHT IPC. Do not conflate controller command with DSP.
- [ ] Native HVS-only Android hardware test: explicit start, ACK, real movement correlated pose/sequence, stop, reconnect and actual audio behavior. Then coordinate mapping and platform spatializer integration if required. User approval for candidate control experiment requested, pending at checkpoint.
- [x] Resolve 0x8128/type 0xF receiver and per-peer state field. Next establish whether the peer record is saved across reboot, what 0x2D transport does, and whether it affects audio rendering.
- [x] Locate cross-core gate+3 event 0x841A; physical event meaning upstream of Component03 event case0 remains open.

- [ ] Run HVS v0.3 owner-approved activation trial on paired device; distinguish
  ACK acceptance, advancing motion, stop behavior and actual sound-field
  tracking. If ACK0 without pose, capture device state with both buds worn
  and audio active; no blind repeated command attempts. If pose works but
  system does not recognize a tracker, resolve OEM audio/sensor integration.

- [x] Trace 0x841A upstream through internal event 0x10E, subtype0xF and
  record0; still need origin/physical meaning of 0x10E.
- [x] Build v0.3 APK and dynamic JVM/Android tests in CI.
- [x] Implement offline AOSP-coordinate calibrated rotation/velocity
  conversion and example HID payload; no device registration.
- [ ] Confirm actual ColorOS 17 OEM dynamic head-tracker HAL support,
  real calibrated axes, source timing, and audio render location before a
  system integration implementation. The AOSP fallback is a candidate only.

## Superseding runtime result — 2026-12-10
- [x] Verify real-device paired native HVS start and continuous quaternion stream on non-Huawei Android.
- [x] Observe a stop response and stream cessation in the supplied trial (post-ACK duration unknown).
- [ ] Establish actual earbud spatial audio rendering (route A), using owner-reported sound and controlled comparison with normal product audio settings.
- [ ] Verify calibrated axes, timing domain, recenter, repeatability and disconnect/reconnect behavior.

## Route A listening result — updated 2026-12-10
- [x] Record owner report of music playback and no audible HVS off/on change.
- [x] Distinguish public HD spatial audio and later independent earbud stereo
  rendering; locate separate static Histen, ANCHT/ANC and L2HC evidence.
- [x] Record owner-reported current LDAC and no spatial modes in target official app.
  App analysis is excluded; earlier trial codec timestamp is not independently logged.
- [ ] Establish phone/earbud rendering partition and whether Pro 3 can apply
  tracking to arbitrary stereo sources through supported product modes.
- [ ] If possible compare compatible Huawei source with normal documented
  off/fixed/head-tracked modes, same audio and both buds worn.
- [ ] Demonstrate audible native spatial tracking on target non-Huawei device.
  Do not substitute successful pose reception or a simulated renderer for this criterion.

## Owner scope correction
- [x] Record owner-reported current LDAC codec and absence of official app modes.
- [x] Remove AI Life from future analysis, implementation and experimental prerequisites.
- [ ] Determine independently whether the existing earbud audio pipeline supports
  codec-independent head-tracked rendering; ordinary supported interfaces only.


## P0 — ordinary Android app-local audio path (2026-12-10)
- [x] Confirm native Pro 3 HVS start/pose stream on a non-Huawei Android phone.
- [x] Establish that public Spatializer API does not expose app-level external pose injection.
- [x] Select native AudioTrack app-local rendering instead of root/HAL spoofing.
- [x] Add a bounded PCM16 stereo WAV input and diagnostic virtual stereo-stage renderer.
- [ ] Run v0.4 on the owner's ordinary Android phone and verify the app routes audio to Pro 3.
- [ ] Calibrate which WXYZ rotation component corresponds to physical yaw and determine sign.
- [ ] Measure pose-to-AudioTrack-to-Bluetooth end-to-end latency and tune buffering.
- [ ] Compare anchored-stage motion against a fixed-head reference using known test tones.
- [ ] Replace the simple panner/ITD prototype with a licensed SOFA/HRTF implementation after calibration.
- [ ] If system-wide third-party app support is still required, pursue OEM/ROM Sensor HAL + standard HID integration; do not claim an ordinary APK can provide this.
- [ ] Preserve the 30-second HVS trial boundary until a longer bounded session is explicitly designed and validated.
