# Project status and handoff

Last updated: 2026-12-09

## 2026-12-09 capture tooling checkpoint
- Added `tools/analyze_hvs_btsnoop.py` to read an authorized Android H4 btsnoop capture, strictly validate record sizes, reconstruct HCI ACL fragments by handle/direction, track L2CAP CIDs and detect CRC-valid candidate HVS control/pose envelopes. It uses the established candidate decoder only; no Bluetooth I/O or external packet transmission.
- Six dynamic synthetic capture tests include fragmentation, interleaving, corrupt CRC, drop/truncation, handle reuse, malformed records, record/output bounds and CLI replay. Full host suite with pinned 03/04/05: 81 tests, 26 modules, zero skips/failures/timeouts. [Log](../research/logs/2026-12-09-btsnoop-full-regression.txt).
- No real headset or real HCI capture available. Candidate evidence does not establish native external wire format. Read [capture and acceptance guide](../research/2026-12-09-hvs-btsnoop-capture-audit.md); use this tool after collecting a real authorized capture. Keep capture bytes and private input bundle out of public GitHub.

## 2026-12-09 source custody checkpoint (newest)
- Audited public main at `dcaa1ac684fa463b13be2f80724638e68fc8a8ab`: 201 Git blobs, 100 analysis/disassembly files, only component05 raw and XZ among the 31 expected private source-layer members. Do not equate a local copy with an uploaded copy.
- Recovered the existing 03/04/05 copies and required missing sibling layers privately; verified the archive and package digests, all eight component table hashes, 17 reconstructed LittleFS resources (FFmpeg decode 17/17), and all 31 private bundle members. The private archive `freebuds_pro3_private_source_layers_2026-12-09.zip` (11,075,959 bytes, sha256 `dc25fc862171355379cb6a0b249a4ccdcce6ab9ed9d4cebf17dfdf5f4fa08254`) is retained for the authorized owner. It is not uploaded to public main, nor are access links published.
- Exact paths, lengths, SHA-256 and public presence are in [source custody audit](artifacts/source-custody-audit-2026-12-09.json). `tools/verify_handoff_artifacts.py` refuses missing/mismatched stage artifacts. Verify the private checkout before use. Public raw publication was rejected; do not attempt alternate public upload routes.
- Full local regression with hash-verified 03/04/05: 25 modules, 75 tests, 0 failures/skips/timeouts. [Log](../research/logs/2026-12-09-handoff-full-regression.txt). Hardware status unchanged: actual paired device and capture absent.

## 2026-12-09 control and backend (newest)

- Internal command 0x58 handler, tag1 value and queue event8 to task37 resolved; event8 branches explicitly on 1/0; response group 0x2B/0x58 tag2. Strong internal control candidate; external group dispatch, runtime session and exact semantics require hardware.
- Backend callbacks populated from 11-pointer stack initializer. Conditional commu sender reaches MMIO notification 0x52000034, consistent with mailbox rather than direct radio. Recipient core remains unknown.
- Offline control fixtures and gated predictor integration complete within model scope. No real device is connected. [Current control report](../research/2026-12-09-hvs-control-and-mailbox.md).

## 2026-12-09 latest authoritative transport and cross-image checkpoint

- Component03/04 recovered and SHA-256 matched private package records. Public raw publication blocked; derived metadata and scripts preserved.
- Component03 86-record HCI dispatch; 0x2032 is strongly inferred LE Set PHY, not component05 sensor ingestion. Earlier cross-image attribution is withdrawn.
- Six component05 class nodes fit one initialized-data mapping; class3 candidate RAM 0x002A4F98 sends via 0x101C29A0. Layout strongly inferred, runtime membership unknown.
- Component05 HVS body has a 12-byte internal header, and matching ID sender constructs a 0x5A nested commu frame with verified CRC16/XMODEM table. Physical endpoint unproven.
- Receive-only PC harness accepts raw application capture or independently discovered paired RFCOMM channel; no write commands. Full goal **not hardware-validated**.
- [Current evidence, validation and handoff](../research/2026-12-09-class3-commu-and-component03-correction.md).

## 2026-12-09 authoritative checkpoint (supersedes conflicting historical entries below)

- Four priority task entries resolved (15/37/44/47); 35 indexed task creation callsites, including 23 via veneer.
- Task 37 initializes the LiteAIRotationPredict descriptor and calls its actual input callback, linking events to sensor ingest, AHRS/filter and history. Conditional prediction and 16-byte internal-copy branch identified; actual output publication and external transport are not proven.
- Task 15 owns the earlier MTS-labelled descriptor dispatch; task 47 owns the separate BE/BF queue dispatch. Corrected descriptor inverse-copy mapping, AT registration veneer and both dispatch callsites.
- Source Component 05 raw and xz SHA-256 independently checked. Nine existing disassembly windows matched 1,164 instruction rows.
- Report: [rotation task checkpoint](../research/2026-12-09-rotation-task-liteai-and-uart-dispatch.md); artifact: [machine-readable path](../analysis/component05/rotation-task-path.json). Test report will be determined by the new CI run. No hardware claim.

## Internal AT ingress checkpoint — 2026-12-09

- Confirmed shared registry parser 0x1009F274, handler BLX 0x1009F50E and AUDIO_AT_CMDS registration. Group layout [table,count,name].
- manufacture_task index 9 handles AA/AB/AC and calls parser; source 0x1009F67C is queue producer. commu type 0 callback 0x10094B2C forwards data+6/len-6 as AA; AB/AC producer tails located. Physical protocol unknown.
- Previous checkpoint CI run 48117457735 succeeded. New offline fixture reader does not send any command.
- [Latest AT-ingress evidence](../research/2026-12-09-component05-at-ingress-registry.md). Static ingress is not verification of external operation.

## Conditional HVS output checkpoint (2026-12-09)

- Task37 conditional record pointer is sent to task38 ux_task_hvs. Source 0x10163E64 assembles internal group 0x2B command 0x59, field 1 length 4 and field 2 length 16 from the record.
- Offline canonical internal body decoder/encoder implemented; no on-air framing, hardware or live publication proof. The event4 gate has since been resolved (see newer checkpoint).
- Earlier AT ingress CI run 48118276481 passed. [Latest HVS checkpoint](../research/2026-12-09-hvs-pose-output-serialization.md).

## Event4 gate + PC model (latest 2026-12-09)

- Event4 loop completion sets r4=1 at 0x1018AD70 and jumps to gate; default callback accepts 1. The observed type2 gate rejection is expected, not a static contradiction.
- Integrated sliding-window quaternion predictor -> HVS internal encode/decode tool with fixture and tests. No raw-IMU, bit-exact firmware or Bluetooth claim.
- All three prior CI runs succeeded (48117457735, 48118276481, 48118910998). [Latest checkpoint](../research/2026-12-09-event4-gate-and-pc-hvs-model.md).

## Lower transport boundary (latest)

- HVS lower class3 lookup traverses dynamic lists 0x2000585C/0x2000583C; final indirect callback at 0x1009659C. Actual class3 node and physical connection unproven.
- Integrated PC predictor-to-HVS model CI 48119376926 passed. [Current handoff](../research/2026-12-09-hvs-runtime-transport-boundary.md). Remaining work requires class3 binding, 03/04 sources and hardware capture.

## Executive summary (historical context)

The exact FreeBuds Pro 3 BTFT0018 firmware archive has been recovered and re-hashed. All eight standard component records (01, 03, 04, 05, 06, 07, 09, 0A) are extracted locally and each payload SHA-256 matches its package-table digest.

Component 07's LittleFS v2.0 root directory has been reconstructed read-only. Seventeen named SBC prompt resources were extracted, re-extracted with matching SHA-256 values, and dynamically decoded with FFmpeg (17/17).

The highest-value new lead is an `AT^HT` command registered under `AUDIO_AT_CMDS`. Its table entry references handler Thumb pointer `0x101AAB6D` (code at `0x101AAB6C`). The handler accepts a non-null parameter, calls a parser/helper, branches on a value of 0/1, and interacts with a state/property helper. Its exact semantic meaning and whether it is the public head-tracking enable switch remain **unconfirmed**.

**Final goal:** establish the external command/API, runtime preconditions, simulation feasibility, and the complete data path from IMU through AHRS/quaternion prediction and transport to the phone-side consumer.

## Target identity and verified hashes

| Field | Value | Status |
|---|---|---|
| Device | HUAWEI FreeBuds Pro 3 | package target |
| Firmware SKU | BTFT0018 | package metadata |
| Version | HarmonyOS 5.0.0.232 (F003H003C00) | version.txt |
| ZIP SHA-256 | `d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520` | re-hashed |
| updatepkg.bin SHA-256 | `4dadd55cec23bb4f02608daeee83d7c20040d741bca7725b65e378d58a2a9a77` | re-hashed |

All eight component hashes match the package table:

| ID | Size | SHA-256 |
|---:|---:|---|
| 01 | 65,624 | `946a199607cf670b3aa872931cbc55c81e6b3f50520dae0b8d919e51d1144d51` |
| 03 | 916,288 | `3d3fc4277f50de92d7c9945e583cd06d7d1fe3efb502cde02c72b52bc5b1a3b7` |
| 04 | 1,266,272 | `e61b97ac9da242ad060c7aad3e1f08c5202e0e68b46d44f81069b048bdc116c6` |
| 05 | 1,307,384 | `7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9` |
| 06 | 353,175 | `076ac121e22c5911bc213c9d80e81371d40cffd45705165eae6c67e470eb27af` |
| 07 | 778,240 | `fded9550641fbdc427458d145be31d850c9e62e013ff995ab3fdea77c26cab77` |
| 09 | 56,552 | `60e924447ce68a21fc3fbc74927fe1bdd4e03eb98bd788682427d8bdb8091fe3` |
| 0A | 252,800 | `f27e321dd3f8348d50f15ba78e350bb4e17434dd9da02457dbfa7fe11f4f6bbc` |

## Critical correction: component-05 native format and runtime map

Component 05 is a **raw ARM Thumb image**, not a native ELF. `components/component_05.elf` was a synthetic ELF wrapper created only to make LLVM's ARM disassembler accept the raw bytes. Do not describe the vendor payload itself as ELF32.

The startup routine pointer is stored at payload offset `0x4` as Thumb pointer `0x101CE131`; its instruction address is `0x101CE130`. The first word at offset 0 is zero, so this should not be casually described as a conventional Cortex-M vector table/reset vector.

The startup copy/fill code at source address `0x101CE130` uses these literal values:

| Operation | Source / start | Destination | Length / end |
|---|---:|---:|---:|
| Copy code region | `0x10094650` | `0x00080188` | `0x52AB8` bytes |
| Copy initialized data | `0x100901E0` | `0x20001000` | `0x4470` bytes |
| Fill guard/region | constant `0xDEADBEEF` | `0x20000000` | through `0x20001000` |
| Clear BSS | zero | `0x20005500` | through `0x2000F818` |

The first code-copy source interval ends at `0x100E7108`. The predictor and sensor/AHRS functions lie inside this copied interval. Assuming the copy is a byte-for-byte relocation, their copy-derived execution addresses are:

| Function | Payload offset | Source address | Copy-derived execution address |
|---|---:|---:|---:|
| sensor ingestion | `0x53950` | `0x100E3950` | `0x000CF488` |
| quaternion predictor | `0x53B4C` | `0x100E3B4C` | `0x000CF684` |
| sensor filter | `0x53F14` | `0x100E3F14` | `0x000CFA4C` |
| predictor wrapper | `0x4EAA8` | `0x100DEAA8` | `0x000CA5E0` |
| predictor postprocess | `0x53D7C` | `0x100E3D7C` | `0x000CF8B4` |
| correction/relocalization candidate | `0x549F8` | `0x100E49F8` | `0x000D0530` |

These are copy-table-derived addresses, not live PC observations. The prior provisional `0x20054xxx` execution mapping was incorrect and is superseded.

The initialized-data mapping is `0x20001000 + (payload_offset - 0x1E0)`. It maps task-name strings to RAM, e.g.:
- `sensors_data_task`: `0x20002B23`
- `rotation_perdict_task`: `0x20002C13`
- `mts_upload_data_task`: `0x20002C7D`
- `mts_uart_service_task`: `0x20002CAC`
- `mts_uart_service`: `0x20002CC2`

Pointer references to these names exist in the copied data region. Their containing tables and task-creation consumers are not yet proven.

## Head-tracking and external-command findings

1. Component-05 task strings include `sensors_data_task`, `rotation_perdict_task`, `mts_upload_data_task`, `mts_uart_service_task`, and `mts_uart_service`. Strings and pointer tables are leads, not proof of task creation.
2. The routine at payload offset `0x53B4C` performs four-sample, four-component linear least-squares extrapolation and normalization. Quaternion semantics are strongly supported by adjacent quaternion math.
3. Predictor wrapper source address `0x100DEAA8` calls the predictor at `0x100E3B4C` and then branches to `0x100E3D7C`.
4. Component 05 registers `AT^TSENSOR` under `SENSOR_CMD`. Its two recorded read-only branches return three signed 32-bit integers; physical units and hardware UART route remain unknown.
5. **New candidate:** `AT^HT` is listed in the `AUDIO_AT_CMDS` command table. The entry at payload offset `0x95130` contains:
   - command-name pointer `0x100F3A0D` → string `AT^HT` at payload offset `0x63A0D`;
   - type field `2`;
   - handler Thumb pointer `0x101AAB6D`, code at `0x101AAB6C`.
6. First-pass handler analysis shows a non-null parameter check, a parser/helper call, a branch on the result value 0/1, a three-byte state record construction on the value-1 path, and calls to state/property helpers. It emits generic ERROR/OK response strings. **The accepted parameter syntax, actual feature meaning, persistence, and downstream side effects are not yet proven.**
7. Component 04 has an `HIF:` header, `CA FE D0 0D` magic, `B270` marker, `iMedia Audio 8.0 HiFi3z Histen Mini Version 2.1.3`, `iMedia Audio AHA CS HIFI4 3.0`, IPC API strings, and repeated `Xtensa Compiler Version 12.0.5` build records. This supports a separate HiFi/Xtensa audio-DSP image; whether it participates in head tracking remains unresolved.



## New ANCHT / HT downlink candidate (2026-12-04)

Component 05 contains an ANCHT-related registration cluster: `audio_fx_ancht_cs` (string 0x6554F, table reference 0x5B360), `audio_fx_ancht_scene_rec` (0x65536, table reference 0x5B384), and `audio_fx_ancht_hal` (0x65C8F, table reference 0x5BF70). A separate function table contains `ancht_set_param` at string offset 0x6277C with handler-like pointer 0x101A0BFD, and `set_ht_dl` at string offset 0x661E2 with handler-like pointer 0x101BBE85. These are confirmed names/table words; the callbacks' semantics and direct relationship to AT^HT are not yet proven. The leading hypothesis is that AT^HT configures an ANCHT audio subsystem and set_ht_dl participates in an HT downlink path. It is not yet known whether that path is DSP IPC, Bluetooth transport, or phone-facing output.





## Task registry correction and task-create wrapper (2026-12-05)

The previous statement that 0x31B0 held four task name/stack/entry records was incorrect and is withdrawn. The actual component-05 arrays are: metadata at 0x2FF4 (48 × 12 bytes: name pointer + two unknown fields), stack sizes at 0x3234 (48 × 8 bytes: name pointer + stack size), and handle/state records at 0x318 (48 × 16 bytes). The task entrypoint is passed separately by callers to the wrapper at source address 0x100A0248 (payload offset 0x10248), with r0=task index, r1=entry Thumb pointer, r2=additional argument/attributes. The wrapper uses the three arrays and calls 0x100B5184, which builds a CMSIS-task-like descriptor and calls 0x100B8664.

Task indices and stack sizes are confirmed, but entrypoints for sensors_data_task (15), rotation_perdict_task (37), mts_upload_data_task (44), and mts_uart_service_task (47) remain unresolved. The previous entrypoint assignments 0x100E3951, 0x100E3B4D, 0x10188289, and 0x101885C9 are withdrawn. Function offsets 0x53950, 0x53B4C, 0xF8288, and 0xF85C8 are code-analysis leads, not confirmed task entrypoints. Index 47 also has a metadata/stack name mismatch: mts_uart_service_task vs mts_uart_service.

Direct create-wrapper callsites have been mapped for 12 task indices: 0,1,2,3,5,9,10,13,16,19,28,34. All 12 entry pointers inverse-map into component05's startup copy region at 0x00080188..0x000D2C40; do not classify them by address prefix as component03/component09. The four target task indices 15,37,44,47 remain unresolved. See research/2026-12-05-task-create-wrapper-correction.md.

## Confirmed cc0401 module registration for set_ht_dl (2026-12-04)

A full scan of 19 module descriptors found module `cc0401` at payload offset 0x5BFA8, command table 0x10125904, count 14. Its table includes `set_ht_dl` at payload offset 0x959A0 with handler Thumb pointer 0x101BBE85 (code at 0x101BBE84). The handler accepts 0/1, stores the value at global 0x002A4EB8, and updates mask 0x8000 at register address 0x5837B380. This supports candidate invocations `AT^AUDIO=cc0401,set_ht_dl,1\\r` and `AT^AUDIO=cc0401,set_ht_dl,0\\r`. This is statically confirmed registration/handler behavior; transport and whether the bit gates pose data are not yet confirmed.

A separate `cc0401_aha` module exposes only `filter_dump`; it must not be confused with `cc0401`.

## AT^AUDIO command dispatcher and HT downlink (2026-12-04)

The `AT^AUDIO` command-table entry at payload offset 0x95124 points to handler 0x101AB454, which tail-branches to generic dispatcher 0x101AB168. The dispatcher splits the input line on CR and fields on comma, matches a module name, looks up a subcommand, and calls its handler pointer. This supports an inferred external command shape `AT^AUDIO=<module>,<subcommand>,<parameters>\\r`.

The recovered `cc0401_aha` module descriptor at 0x5BFC4 points to table 0x10128FF0 with count 1; that table exposes only `filter_dump`. Therefore `set_ht_dl` is **not** proven reachable as `AT^AUDIO=cc0401_aha,set_ht_dl,...`.

A separate low-level function table at payload offset 0x95930 contains `set_ht_dl` → handler 0x101BBE84. The handler parses 0/1, stores the value at global 0x002A4EB8, and updates mask 0x8000 at register address 0x5837B380 (base 0x2380 plus literal offset 0x58379000). This is strong evidence of an HT downlink gate, but the table's consumer and its relation to the phone-facing pose output remain unknown.



## audio_manager / ancht_set_param external command candidate (2026-12-04)

A runtime module descriptor at payload offset 0x5B118 registers module `audio_manager`, points to command table 0x10123FD8, and declares 0x34 (52) commands. Its table entry at payload offset 0x93FF0 registers `ancht_set_param` with handler Thumb pointer 0x101A0BFD (code at 0x101A0BFC). The handler splits and parses three comma-separated numeric parameters, validates the first <=5 and second <=10, narrows the third to a byte, and calls shared state setter 0x1019F764.

Combined with the AT^AUDIO dispatcher, the candidate external syntax is `AT^AUDIO=audio_manager,ancht_set_param,<p1>,<p2>,<p3>\\r`. This is a static-analysis-derived command candidate, not hardware-verified. AT^HT also reaches 0x1019F764 through a different wrapper, supporting a relationship between the two control paths.

## Component 07 LittleFS resources

Component 07 is LittleFS v2.0, block size 4096, block count 190. A read-only root-directory/CTZ reconstruction recovered 17 root-level SBC prompt files. Re-running the extractor reproduced all 17 file names, sizes and SHA-256 values exactly. FFmpeg 7.1.5 decoded all 17 files successfully (17/17). This confirms the recovered resources are valid SBC streams; it does not imply they are related to head tracking.

## Component 09 UART boundary

Component 09 FSB Debug UART startup uses device/channel ID 4, opens `/sss`, and passes baud `0x1C200` (115200). This is **not** proof that the MTS service uses the same UART, baud, or physical pins. No USB-TTL wiring is authorized from this evidence alone.



## External invocation and simulation plan (2026-12-04)

The strongest statically resolved command candidate is `AT^AUDIO=cc0401,set_ht_dl,1\\r` (and 0 to reverse), because module cc0401's registered 14-entry table contains set_ht_dl and its handler updates a global flag plus a masked hardware register bit. The `audio_manager` module also exposes `ancht_set_param`; `AT^HT` is a separate 0/1 high-level state command. None has been sent to hardware. The MTS UART ingress, physical pads, voltage, device index and baud remain unresolved.

Simulation is feasible in layers: command/table resolution and host-side parser tests now; Python algorithm simulation after predictor helper revalidation; isolated ARM Thumb emulation with Unicorn/QEMU and mocked ROM/MMIO calls; full earbud+HiFi DSP+Bluetooth emulation is not yet established.

## Immediate next steps

### P0 — resolve AT^HT semantics
- Trace handler `0x101AAB6C` and helpers `0x101CE718`, `0x101C03C8`, `0x101C042C`, `0x101CECB8`.
- Recover exact parser contract and accepted values.
- Identify property keys/state buffers and whether command enables, disables, or queries head tracking.
- Trace the handler's state changes into predictor-task start/stop or feature flags.

### P1 — prove task creation
- Follow references to the task-name pointer tables in the initialized-data region.
- Find the task-create/registration consumer and recover entry function, stack, priority, scheduling, and parameters.
- Trace sensor producer → filter/AHRS → quaternion history → predictor → transport consumer.

### P2 — output and phone protocol
- Identify the actual BLE/GATT or custom transport message containing head orientation.
- Recover packet framing, coordinate frame, units, update frequency, sequence/timestamp semantics.
- Identify phone-side command/feature negotiation and output consumer.

### P3 — simulation
- Build a deterministic PC harness for the recovered predictor and then the full AHRS once input units and coordinate transforms are known.
- Simulate transport only after the packet format is recovered.
- Mark all host simulation as model-based; it is not a substitute for real-earbud validation.

### P4 — hardware
- Prove MTS UART binding and physical electrical interface before any connection.
- Validate only documented read-only commands; do not flash firmware or issue undocumented writes.

## Handoff

Read `docs/EVIDENCE_LEDGER.md`, `docs/OPEN_QUESTIONS.md`, and `research/2026-12-04-headtracking-command-candidate.md` first.


## AT^HT state path and command candidates (2026-12-05)

The top-level command table at payload offset 0x95124 registers `AT^AUDIO` (handler 0x101AB454) and `AT^HT` (handler 0x101AAB6C). `AT^AUDIO` enters `AudioCmdProcess` at 0x101AB168, which splits on CR and comma, matches a module and subcommand, then calls the registered handler. Candidate syntax: `AT^AUDIO=<module>,<subcommand>,<parameters>\\r`.

The `AT^HT` handler parses 0/1. Value 1 packs command code [1,0,0] and calls wrapper 0x101C03C8, which passes packed value 1 to state function 0x1019F764. Value 0 calls a separate reset/disable wrapper 0x101C042C. Candidate commands are `AT^HT=1\\r` and `AT^HT=0\\r`; semantics/persistence are not yet hardware verified.

The `audio_manager,ancht_set_param` handler packs three parsed bytes into a 24-bit scalar and calls the same state function 0x1019F764. The `cc0401,set_ht_dl` handler independently toggles global 0x002A4EB8 and mask 0x8000 at register 0x5837B380. These are separate control paths; the relationship between the high-level ANCHT state and the low-level HT downlink bit is not yet proven.

AT^HT responses are sent through external veneer 0x101CECB8 (target 0x8ACD5). The physical ingress/egress transport is still unresolved. No evidence yet proves that the MTS UART service task is the AT command ingress; its loop appears to process MTS event/upload work and has no direct call to AudioCmdProcess in the current static call graph.


## PC-side predictor simulation (2026-12-05)

A model-based host simulator is now available at `tools/simulate_rotation_predictor.py`, backed by `tools/predictor_reference.py`. It accepts four timestamped four-component samples and returns a normalized four-component prediction. Dynamic tests cover identity orientation, small constant-axis rotation, output labeling as model-only, and degenerate timestamps. This validates the mathematical reference only; exact VFP behavior, component order, timebase, horizon, sensor calibration/AHRS, DSP and Bluetooth output remain unresolved.


## MTS service vs AT command ingress (2026-12-05)

The service-loop candidate at source address 0x101885C8 (payload offset 0xF85C8) initializes through 0x1018A7E8, waits via veneer 0x101CE638, processes MTS records and invokes helper 0x10188288. The helper is called by the service loop and is not a proven separate task entry. Earlier packet analysis identified a 0xF1 ring/slot stride and 32-byte header with record-type branches 0x2B and 0x5A; exact packet fields remain unresolved.

No direct call from the disassembled MTS service loop to AudioCmdProcess at 0x101AB168 has been found. The MTS UART service is therefore not yet proven to be the ingress for AT^AUDIO/AT^HT/AT^TSENSOR. AT^HT responses use veneer 0x101CECB8 → component09 address 0x8ACD5, but its backing device/transport is not identified. Do not assume MTS UART, FSB Debug UART and AT command transport are the same interface.


## CI failure analysis and correction (2026-12-05)

The latest GitHub Actions failure was reproduced from the job log. The full test suite ran 27 tests; 26 passed and one synthetic task-table fixture failed. The failing fixture placed the stack-name string at `meta_offset + 0x10`, which overlapped the tail of the longer metadata name for `sensors_data_task`. The parser consequently read the corrupted string `sensors_data_tassensors_data_task`. This was a test-fixture construction bug, not a firmware parser failure.

The fixture now uses non-overlapping string slots (`meta_offset = 0x1000 + index * 0x40`, stack-name slot `meta_offset + 0x20`). The corrected parser and test were also run locally against the verified component-05 binary extracted from the uploaded update package; both tests passed (synthetic fixture and real component image).

A second process issue amplified the failures: files were committed individually, causing a separate GitHub Actions run for each commit. The workflow now uses a per-ref concurrency group with `cancel-in-progress: true`, and future multi-file research updates should be committed atomically as one Git tree/commit.

The firmware package hash was rechecked locally: `d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520`. Component 05 was extracted from `updatepkg.bin` and its SHA-256 matched the package table: `7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9`.

**Validation boundary:** local task-table tests pass 2/2 on the real extracted image and synthetic fixture. The GitHub Actions full-suite rerun is still required after this commit. Firmware integration tests that require the proprietary component are intentionally not run in CI because the binary is not committed to the public repository.


## Task-entry mapping and MTS transport revalidation (2026-12-05)

The 12 direct callers of task-create wrapper 0x100A0248 are now mapped, including index34 daemon_thread_task. Every entry Thumb pointer lies in component05's startup copy destination range 0x00080188..0x000D2C40 and inverse-maps to valid Thumb code in component05 using source = 0x10094650 + (entry_code - 0x00080188). The earlier attribution of 0x8xxxx entries to component09 and 0xB/Cxxxx entries to component03 is withdrawn.

Separate direct calls to CMSIS-like wrapper 0x100B5184 create app, rpc and log_task threads. The daemon_thread_task at 0x100958F4 runs up to three callbacks from BSS table 0x20005760; one callback registration at 0x100D6780 points to 0x100D5EEC. These mechanisms do not yet explain target task indices 15,37,44,47.

The MTS service-loop candidate at 0x101885C8 calls upload helper 0x10188288, but also dispatches through external tables at 0x002B4210 and 0x002B3EAC. No direct call to AudioCmdProcess 0x101AB168 is present; the indirect table contents remain unknown, so MTS ingress is not ruled out.

The AT^HT response veneer 0x101CECB8 points to Thumb address 0x0008ACD5. Under component05's copy map, this resolves to source routine 0x1009F19C, which wraps stream writer 0x1009F0D0 and OS queue/callback helpers. This is an internal response queue path, not proof of a physical UART/Bluetooth transport. Do not attribute the numeric 0x8ACD4 target to component09; the same address exists in a separate image but component05 overwrites that runtime region through its copy table.


## AT response output and cross-component sensor path (2026-12-05)

The `AT^HT` response veneer 0x101CECB8 contains Thumb pointer 0x0008ACD5, which targets copied component-05 code at 0x0008ACD4; via startup copy map this is source 0x1009F19C (payload 0xF19C), not component 09. The response writer calls 0x1009F0D0 and sink 0x1009EFF4. The sink selects a callback using RAM selector 0x2000112C and callback table 0x20006138 (slots 0xAA..0xAC).

The `commu_task` initialization registers selector 0xAA callback 0x00080EE5 (source code 0x100953AC) and creates task index 2 with entry pointer 0x00080F5D. The callback copies a six-byte header template from 0x20005520, sets byte 1 to 1, writes payload length at bytes 4–5, appends the payload at offset 6, then calls packet router 0x100952C0. The runtime selector and header template contents are unknown, so the physical output transport is not yet identified.

Component 03 has a static message callback table at payload 0x92CE8. Message ID 0x2032 maps to callback pointers 0x000CFEDD and 0x000CF489. The latter maps through the component-05 copy table to source 0x100E3950, a sensor-ingestion/processing routine that updates history and calls filter/quaternion helpers. This is a static cross-component sensor path, not proof that 0x100E3950 is a task entrypoint.

The function at 0x1009F5CC maps to copied address 0x0008B104 and is the confirmed task index 9 `manufacture_task`; its 0xAA/AB/AC message selector handling must not be confused with `mts_uart_service_task`. Component 03 also contains SPP-related APIs and strings, but no direct link from SPP receive to AT^HT parsing has been established.


## Component 04 HIF segment directory (2026-12-05)

Component04 is a HIF container with signature CA FE D0 0D, marker B270, a 72-entry segment table at offset 0x80, and 16-byte records. The table ends at 0x500. Segment types are 0x0100 (59), 0x0101 (2), 0x0102 (5), 0x0000 (2), 0x0001 (1), and 0x0002 (3). Several offset fields repeat, so they are not treated as independent file offsets. No segment extraction or execution has been attempted.

Strings identify iMedia Audio 8.0 HiFi3z Histen Mini 2.1.3, iMedia Audio AHA CS HIFI4 3.0, and Xtensa Compiler 12.0.5. The exact core configuration per segment remains unresolved. The analysis environment has no Xtensa disassembler/Ghidra installation and no network access for toolchain installation. A pinned NXP RT600 HiFi4 binutils overlay is a candidate for the HIFI4 portion only, not a proven HiFi3z decoder. See docs/reverse-engineering/component-04-hif-container.md.


## Component04 Xtensa core identity refined (2026-12-05)

The component04 `.xtensa.info` metadata identifies `CORE_NAME=H_3Z_ides`, `HW_VERSION=LX7.0.5`, `HW_CONFIGID0=0xc3b3dbfe`, `HW_CONFIGID1=0x214698fe`, and Xtensa Compiler Version 12.0.5. A public HiSilicon Hwatch project uses the same core name but a different toolchain release (RG-2017.5-linux); it is a useful architecture reference, not proof of exact binary compatibility. The NXP RT600 HiFi4 overlay is not the default choice for this HiFi3z core. A matching vendor XtensaTools/config package is still needed.


## CI timeout and HIF metadata parser correction (2026-12-05)

The latest HIF-parser CI failure was traced to a malformed synthetic fixture and an overly narrow metadata terminator parser. The real component04 .xtensa.info assignments are newline-delimited, while compiler build strings are NUL-delimited. The parser now accepts NUL, LF and CR terminators and extracts the compiler version token. The fixture now contains actual newline and NUL bytes and properly quoted metadata.

The exact original update archive was re-extracted locally. Component04 payload size is 1,266,272 bytes and SHA-256 e61b97ac9da242ad060c7aad3e1f08c5202e0e68b46d44f81069b048bdc116c6, matching the package component table. The corrected parser passed all three HIF tests against both the synthetic fixture and the actual component04 payload.

The CI runner now executes each test_*.py module in its own subprocess. Each module has a 60-second timeout; a timed-out module is recorded and the runner continues with the remaining modules. The overall test budget is 720 seconds and the GitHub Actions job has a 15-minute hard timeout. Any failure, timeout or unrun module still makes the final job fail; no failed test is hidden or treated as passed.


## Research checkpoint — 2026-12-06: layer-first handoff

The original archive update_accessory_fw.zip was recovered from the user's Library and revalidated locally:
- size: 3,243,813 bytes;
- SHA-256: d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520;
- ZIP integrity test: passed.

The embedded updatepkg.bin was extracted and re-hashed:
- size: 3,639,735 bytes;
- SHA-256: 4dadd55cec23bb4f02608daeee83d7c20040d741bca7725b65e378d58a2a9a77.

All eight component payloads were re-extracted once in the current working session and independently matched their package-table SHA-256 values (8/8). This was source-layer recovery only; no new reverse-engineering conclusions were derived from these payloads.

**Binary publication status:** the current GitHub connector exposes text-file and Git-object writes but no direct local-binary upload action. Therefore the source archive, updatepkg and component payloads are currently pending_binary_upload, not committed. The next reverse-engineering stage must not begin until the relevant component layer is present in GitHub and its repository copy is hash-verified. The component-05 transport archive is ready at local path /mnt/data/freebuds_work/components/component_05.bin.xz (660,232 bytes; SHA-256 d8ab9a0f33517a67f7b1745fe55c9cd6f976cc0f4dbff7758c6f474a5ef17157). Its decompressed payload has been verified against the package-table SHA-256 for component 05. Repository upload remains pending.

The mandatory layer-first workflow is documented in docs/RESEARCH_HANDOFF_PROTOCOL.md. The machine-readable source/extraction inventory is docs/artifacts/source-layer-2026-12-06.json.


## 2026-12-06 — uploaded component-05 layer verified in repository

The exact user-provided path `firmware/components/component_05.bin.xz` exists on `main`, GitHub blob SHA `11112ffbc947bafae9e7cd4a312c37ef0f0515e5`, size 660,232 bytes. Upload commit: `dcc9144df12b5f68c3142323aa41092cd8d71707`. The compressed bytes were independently read from GitHub and SHA-256 matched `d8ab9a0f33517a67f7b1745fe55c9cd6f976cc0f4dbff7758c6f474a5ef17157`.

A new CI stage now decompresses this exact repository artifact, checks the raw component SHA-256, exports selected ARM Thumb disassembly windows, and sets `FBPRO3_COMPONENT05` so existing component-05 integration tests execute against the real firmware instead of being skipped. This remains static/host validation; physical transport and real-time pose output are not yet proven.


## 2026-12-06 — component-05 AT/HT call graph extended

The first real-firmware CI pass decoded 921 Thumb instructions across 16 windows. A follow-up checkpoint extends the AT^AUDIO dispatcher window through the indirect handler call at 0x101AB356 and adds the actual set_ht_dl state helper at 0x101BEB28. The previously selected 0x1015EB28 region was a wrong address and must not be treated as the set_ht_dl helper. Veneer literal targets are now recorded separately from the veneers themselves and mapped back through the startup copy table.


## 2026-12-06 — AT/HT control chain revalidated from uploaded component 05

The user-provided component path is confirmed and the repository copy is SHA-256 verified. The report is research/2026-12-06-component05-at-ht-static-callchain.md; selected Thumb disassembly and machine-readable metadata are committed under disassembly/component_05/at_ht_control/.

- AT^HT parser chain: 0x101CE718 -> 0x0008F7DD -> 0x100A3CA4 -> 0x100BBFC4 -> 0x100BBECC.
- AT^AUDIO dispatcher 0x101AB168 tokenizes via 0x101CE408 -> 0x000A79FD -> 0x100BBEC4 -> 0x100BBE74, then invokes command handlers through BLX r3 at 0x101AB356.
- ancht_set_param at 0x101A0BFC packs [p1,p2,p3], checks p1<=5 and p2<=10, then calls 0x1019F764.
- set_ht_dl at 0x101BBE84 stores the parsed value at 0x002A4EB8 via 0x101BEB28 and toggles bit 15 at register 0x5837B380 (1 clears, 0 sets).
- AT response path resolves to internal queue writer 0x1009F19C -> 0x1009F0D0. Physical transport and pose telemetry remain unknown.

The former set_ht_dl global address 0x5837B8B8 is withdrawn. The helper is 0x101BEB28, not 0x1015EB28.


## 2026-12-06 — MTS event dispatch and task creation

A new report, research/2026-12-06-component05-mts-event-dispatch-and-task-creation.md, documents the component-05 MTS event system. The service loop at 0x101885C8 uses two dispatch tables at 0x002B4210 and 0x002B3EAC. Registration at 0x10187B00 populates them from descriptor arrays at 0x002A1B68 and 0x002A1B04 (3 and 4 records respectively), using 0x18-byte records with event ID at +0 and handler pointer at +8. The service loop invokes callbacks indirectly at 0x101886A4 and 0x101886D8.

The MTS API veneers resolve back into component 05, not component 09. Physical transport remains unknown. Task indices 15, 37, 44 and 47 still lack proven creation edges and entrypoints.

Latest local full regression: 24 modules / 69 tests, all passed, zero skips/failures/timeouts using hash-verified component03/04/05 (2026-12-09). GitHub CI cannot run private 03/04 tests unless those exact input layers are provided to its environment.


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

A new review separates the internal diagnostic AT^HT path from the stronger phone-side HVS command candidate. AT^HT has a numeric 0/1 parser and internal task-9/AA-AB-AC ingress, but no SPP binding is proven. The 69-entry HVS dispatcher has command 0x2B/0x58: tag 1 len 1, state/session guards, event-8 signalling to task 37, and a 0x2B/0x58 tag-2 acknowledgement. This is the best current Android enable/disable candidate, but its on-air frame is not established. The 0x2B/0x59 serializer emits tag 1 length 4 and tag 2 length 16 through task 38; four float32 orientation components are a strong interpretation, not yet a confirmed quaternion convention. 0x2B/0x5A returns three one-byte fields set to 1, with meanings unknown.

The static SPP service (UUID 0x1101, RFCOMM channel 1) and owner's successful Android battery read prove basic SPP operation. They do not yet connect HVS class-3 IDs 0x8300/0x8307 to the SPP server. The class-3 callback candidate is 0x101C29A0; its physical endpoint remains unknown. See research/2026-12-10-android-hvs-control-static-review.md. No undocumented write or firmware modification was performed. Next: trace SPP RX/TX callbacks to HVS dispatch and class-3 output.


## 2026-12-10 — Pro 3 SPP/HID/pose format follow-up

The HVS control path is now strongly bound to the Pro 3 SPP/RFCOMM route: HuaweiPods uses UUID 0x1101 and a Pro 3 2B2A readback query; firmware 2B2A and 2B58 share the same 69-entry dispatcher, serializer and generic reply, while 2B59 uses the same class3 lower-message helper. Candidate enable/disable frames are 5A0006002B580101014209 and 5A0006002B580101005228; neither has been transmitted. The 2B58 handler checks a six-byte session identity from RAM 0x002ABEF4 against current context 0x002AC6C4; the identity producer is the next P0.

The 2B59 record is now decoded statically as tag1 uint32 LE sequence counter and tag2 four float32 LE quaternion in scalar-first w,x,y,z order. The predictor at 0x100E3B4C initializes identity as [1,0,0,0]. Coordinate frame, axes, rate and prediction horizon still need live movement capture.

Component 03 also contains a dynamic SHID EAR HID service (UUID 0x1124, PSM 0x11/0x13), but its 80-byte descriptor is mouse/pointer plus Consumer controls, not an Android head-tracker sensor. AOSP system Spatializer integration therefore remains a separate privileged/OEM or firmware-HID task. See research/2026-12-10-pro3-hvs-spp-hid-pose-format.md and analysis/component03/shid-ear-hid-report-descriptor.json. Offline Pro 3 SPP decoder and tests were added; no Bluetooth writes or firmware changes were performed.

## 2026-12-10 — native HVS session, restore and cross-core control

Goal: native head tracking and actual spatial audio on a non-Huawei Android, not unrelated headset functions. Current static checkpoint: research/2026-12-10-hvs-session-crosscore-and-restore.md. Corrected 2B58 guard: with saved S, active A, incoming C, rejection is S==A && S!=C && (runtime_on || request_on); ACK 0 is handler acceptance only. Component03 producer of internal 0x8400 and Component05 consumer now located. Separate 2BA7 desired/restore flag at 0x002AC715, strict active/current-peer match, distinct from 2B58 runtime flag. Additional runtime gates at 0x002ABE51/53, blocker 0x002AC5E9 and role byte 0x002ABF32 are proven; physical semantics remain unresolved. Component03 0x811D receiver queues 0x82, candidate consumer 0xA8370 builds controller opcode FC0B/type D/subtype 70 or 71. Neither actual SPP HVS delivery nor native audio rendering is proven. No live HVS write performed. Host model and disassembly saved, six targeted tests passed; hardware end-to-end remains unverified.
Follow-up: Component03 0x8128/type0xF dispatches to 0xBEFD0 -> event0xAA; candidate consumer 0x9833C modifies per-peer record byte +0x3E bits4..6 using 0xA44B0/A451C. Peer record update/sync found; nonvolatile persistence remains unknown. 0x841A source event linked across components to gate+3 writer. Native DSP rendering remains open.

## 2026-12-10 — HVS-only Android v0.3 trial
Dedicated paired-device app prepares fixed 2B58 start/stop candidates; every
start requires explicit local user approval. No other commands are exposed,
no synthetic samples, no automatic activation. HVS direct-frame ACK and pose
events, motion/sequence metrics, 30-second stop attempt and read-only Android
Spatializer status. Actual headset transmission is performed only by the owner,
not by this research session. Build/host verification is separate from hardware.

HVS v0.3 Android CI run 48473367592: both Android build and independent
JVM tests passed; APK artifact 16367710321. The user needs to explicitly
initiate the paired-device trial on their phone. Component03 gate+3
upstream resolved to internal 0x10E/subtype0xF/record0 -> 0x841A.
Offline Android standard head-tracker conversion now implemented with
explicit direction/axis calibration and source timing; not a sensor driver.
See research/2026-12-10-hvs-gate-and-android-headtracker-bridge.md.
Full Python regression: 31 modules, 99 cases passed.

## 2026-12-10 — first native HVS real-device success (superseding pending HVS status)
The owner's v0.3 paired-device log confirms native start ACK 0, 887 real quaternion frames (886 active, 1 post-stop request), 29.6 Hz observed, no active sequence gaps, duplicates or reordering, max relative rotation 102.5°, followed by stop ACK candidate 0. Android Spatializer was disabled at query. Real control and pose are supported; audible earbud rendering and system-level integration are not yet verified. See research/2026-12-10-hvs-v03-real-device-result.md.

## 2026-12-10 — Route A listening result and renderer boundary (superseding audio status)
Owner confirms music played but heard no difference with HVS off/on in v0.3.
The physical pose stream remains validated; audible spatial tracking was not
demonstrated. The official Huawei product distinction (Pro 3: HD spatial audio
on compatible Huawei devices, not listed for independent Unlimited mode) and
static ANC-context/Histen/L2HC evidence narrow the problem to an unproven
render/coordination path. ANCHT naming is not proof of that path. The actual
codec and audio-effect location remain unknown. See
research/2026-12-10-route-a-audio-render-boundary.md and
analysis/component04/hvs-render-boundary.json. Host regression 32 modules /
102 cases passed. No new headset writes.

## 2026-12-10 — LDAC observation and owner scope correction
Owner reports LDAC and no spatial-audio modes in AI Life on target Android.
AI Life analysis/implementation is excluded by owner. Component05 and
Component04 contain distinct LDAC and L2HC codec markers. The prior negative
listening test remains; exact codec at the earlier log timestamps and native
render partition not independently established. See
research/2026-12-10-route-a-ldac-owner-observation.md.


## 2026-12-10 — Android-native app-local audio prototype v0.4

Decision: ordinary unprivileged Android apps cannot inject a proprietary SPP
quaternion into the system Sensor HAL / Spatializer. AOSP system head tracking
uses OEM-configured dynamic TYPE_HEAD_TRACKER sensors and a standard HID
transport. Do not attempt root-only sensor injection or AI Life internals.

Added an app-local native Java path: CRC-valid live 2B59 poses are published
to an in-process HeadPoseBus; a separate native Activity accepts a user-picked
PCM16 stereo WAV and streams a yaw-calibrated virtual stereo-stage render via
AudioTrack. User must choose axis and sign; no firmware coordinate defaults
are assumed. The simple renderer uses two virtual speakers at +/-30 degrees,
equal-power panning, 0.65 ms maximum interaural delay and 35 ms smoothing.
It is a diagnostic proof of coupling, not full HRTF, not system-wide audio and
not processing for third-party apps. Stale pose (>500 ms) stops playback.

HVS remains explicitly user-started and bounded to 30 seconds. No new headset
commands, firmware writes, Root requirement, pairing bypass or AI Life
analysis. Added JVM tests for renderer math and PCM16 WAV parsing. Android
CI must pass before the prototype is considered build-verified; real-phone
axis calibration, audio latency and listening tests remain outstanding.
See research/2026-12-10-android-native-rendering-route.md.


### v0.4 CI verification — 2026-12-10

- Android research client workflow 48505852237: SUCCESS. The standalone JVM suite, Android unit tests, and debug APK assembly all passed.
- Debug APK artifact 16383611269 (30-day retention): https://github.com/martian53058/freebuds_analysis/actions/runs/48505852237
- Reverse-engineering functional workflow 48505852042: SUCCESS.
- The first v0.4 Android workflow exposed that the independent JVM test source set did not include the new renderer/WAV core. Added both pure-Java classes to android/protocol-test/build.gradle; the subsequent full workflow passed.
- This verifies compilation and host-side tests only. No phone audio playback, coordinate calibration, latency or listening result has been measured.
