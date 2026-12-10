# Evidence ledger

Updated 2026-12-04. Evidence labels distinguish package/static facts, host-side runtime validation, inference, and real-device validation.

## Source and component extraction

| ID | Claim | Level | Evidence / limitation |
|---|---|---|---|
| FW-001 | Target is FreeBuds Pro 3, SKU BTFT0018 | CONFIRMED_STATIC | archive/version metadata |
| FW-002 | Version is HarmonyOS 5.0.0.232 (F003H003C00) | CONFIRMED_STATIC | version metadata |
| FW-003 | ZIP SHA-256 is d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520 | CONFIRMED_STATIC | recomputed from exact archive |
| FW-004 | updatepkg.bin SHA-256 is 4dadd55cec23bb4f02608daeee83d7c20040d741bca7725b65e378d58a2a9a77 | CONFIRMED_STATIC | recomputed from ZIP member |
| FW-005 | Components 01,03,04,05,06,07,09,0A extracted and match package-table SHA-256 | CONFIRMED_STATIC | eight independent payload hashes |
| FW-006 | Component 05 is raw ARM Thumb image, not native ELF | CONFIRMED_STATIC | raw payload begins with 0x00000000 and 0x101CE131; ELF is synthetic analysis wrapper only |
| FW-007 | Component 07 is LittleFS v2.0, 4096-byte blocks, 190 blocks | CONFIRMED_STATIC | system file identification |
| FW-008 | Component 04 contains HIF header, CA FE D0 0D magic, B270 marker, HiFi3z/HIFI4 and Xtensa 12.0.5 strings | CONFIRMED_STATIC | raw header and embedded build strings |
| FW-009 | Component 04 is a HiFi/Xtensa audio-DSP image | INFERRED_STRONG | compiler/build strings and audio IPC symbols; exact image format/ISA and head-tracking role still need decoder validation |

## Component-05 startup and address mapping

| ID | Claim | Level | Limitation |
|---|---|---|---|
| MAP-001 | Startup routine Thumb pointer at payload offset 0x4 is 0x101CE131; code begins 0x101CE130 | CONFIRMED_STATIC | raw image bytes and disassembly; do not call it a standard vector table without more evidence |
| MAP-002 | Code region copied 0x10094650 → 0x00080188, length 0x52AB8 | CONFIRMED_STATIC | startup instructions and literal pool |
| MAP-003 | Initialized data copied 0x100901E0 → 0x20001000, length 0x4470 | CONFIRMED_STATIC | startup instructions and literal pool |
| MAP-004 | 0x20000000..0x20001000 filled with 0xDEADBEEF; 0x20005500..0x2000F818 cleared | CONFIRMED_STATIC | startup instructions and literal pool |
| MAP-005 | Predictor copy-derived address is 0x000CF684 | INFERRED_FROM_COPY_TABLE | computed from MAP-002; no live PC observation |
| MAP-006 | Sensor ingest/filter copy-derived addresses are 0x000CF488 / 0x000CFA4C | INFERRED_FROM_COPY_TABLE | computed from MAP-002; no live PC observation |
| MAP-007 | Task-name strings map to RAM addresses 0x20002B23, 0x20002C13, 0x20002C7D, 0x20002CAC, 0x20002CC2 | CONFIRMED_STATIC | data-copy mapping plus string offsets |
| MAP-008 | Pointer references to those names exist in init-data tables | CONFIRMED_STATIC | exact pointer words at payload offsets 0x30A8,0x32AC,0x31B0,0x335C,0x3204,0x3394,0x3228,0x33AC; consumer semantics unknown |

## Head tracking and AHRS

| ID | Claim | Level | Limitation |
|---|---|---|---|
| HT-001 | sensors_data_task at payload offset 0x1D03 | CONFIRMED_STATIC | string exists; task creation not proven |
| HT-002 | rotation_perdict_task at payload offset 0x1DF3 | CONFIRMED_STATIC | spelling preserved; task creation not proven |
| HT-003 | LiteAIRotationPredict at payload offset 0x621B1 | CONFIRMED_STATIC | descriptor/name does not prove neural-network implementation |
| HT-004 | 0x53B4C performs four-sample, four-component least-squares extrapolation and normalization | CONFIRMED_STATIC | disassembly arithmetic |
| HT-005 | predictor wrapper at 0x4EAA8 calls 0x53B4C and then 0x53D7C | CONFIRMED_STATIC | direct BL/B.W call sequence |
| HT-006 | 0x53F14 is sensor filtering logic | CONFIRMED_STATIC | history and threshold operations; physical units unresolved |
| HT-007 | quaternion multiply/normalize/interpolation helper cluster near 0x5435C–0x5472C | CONFIRMED_STATIC | disassembly |
| HT-008 | 0x549F8 is a reference/relocalization correction candidate | INFERRED | exact semantics/callers unresolved |
| HT-009 | end-to-end IMU → predictor → phone output path | UNKNOWN | producer and consumer edges not traced |

## External command interface

| ID | Claim | Level | Limitation |
|---|---|---|---|
| CMD-001 | AUDIO_AT_CMDS group descriptor points to command table at payload offset 0x9519C | CONFIRMED_STATIC | descriptor data at 0x66B20 |
| CMD-002 | AT^HT command entry at payload offset 0x95130 has name pointer 0x100F3A0D, type field 2, handler Thumb pointer 0x101AAB6D | CONFIRMED_STATIC | table words and matching string |
| CMD-003 | AT^HT handler code begins at 0x101AAB6C | CONFIRMED_STATIC | Thumb pointer with bit 0 cleared |
| CMD-004 | Handler checks non-null input, calls parser/helper 0x101CE718, branches on return 0/1, and constructs a 3-byte [1,0,0] state record on the value-1 path | CONFIRMED_STATIC | disassembly; exact parser semantics and meaning of state are unknown |
| CMD-005 | Handler has generic ERROR/OK response strings in its control paths | CONFIRMED_STATIC | literals point to "
ERROR
" and "
OK
" |
| CMD-006 | AT^HT enables/disables head tracking | UNKNOWN | name is suggestive but semantics not yet established |
| CMD-007 | AT^TSENSOR command group and read-only branches exist | CONFIRMED_STATIC | handlers at payload offsets 0xF8C4C,0xF8B68,0xF8A64 |
| CMD-008 | AT^TSENSOR can be reached over the physical MTS UART | UNKNOWN | MTS route/pads/voltage and live response unverified |

## LittleFS and SBC resources

| ID | Claim | Level | Evidence |
|---|---|---|---|
| LFS-001 | Component 07 root directory reconstructs 17 SBC resources | CONFIRMED_STATIC | read-only metadata CRC/CTZ extraction |
| LFS-002 | Re-extraction reproduces all 17 resource SHA-256 values | CONFIRMED_STATIC | compared against prior local manifest |
| LFS-003 | All 17 reconstructed SBC files decode with FFmpeg 7.1.5 | CONFIRMED_RUNTIME_HOST | 17/17 exit code 0; not earbud runtime evidence |

## UART and hardware

| ID | Claim | Level | Limitation |
|---|---|---|---|
| IO-001 | Component-09 FSB Debug UART uses device/channel 4, path /sss, baud 115200 | CONFIRMED_STATIC | startup disassembly; does not prove MTS binding |
| IO-002 | MTS UART shares FSB Debug UART | UNKNOWN | no proven binding |
| IO-003 | Physical UART pads, voltage, live response and sensor units | UNKNOWN | no hardware measurements |

## Promotion criteria

A string is not proof of execution. A command table entry is not proof of its semantics. A handler is not proof of a physical transport. A copy-table-derived address is not a live PC observation. Host decoding is not hardware validation.


## ANCHT / HT downlink candidate

| ID | Claim | Level | Limitation |
|---|---|---|---|
| HT-010 | Component 05 contains strings audio_fx_ancht_cs, audio_fx_ancht_scene_rec and audio_fx_ancht_hal | CONFIRMED_STATIC | string offsets 0x6554F, 0x65536, 0x65C8F |
| HT-011 | Tables reference these strings at 0x5B360, 0x5B384, 0x5BF70 with callback-like words | CONFIRMED_STATIC | callback semantics not yet decoded |
| HT-012 | Function table contains ancht_set_param at 0x93FF0 with handler-like pointer 0x101A0BFD | CONFIRMED_STATIC | direct relation to AT^HT unproven |
| HT-013 | Function table contains set_ht_dl at 0x959A0 with handler-like pointer 0x101BBE85 | CONFIRMED_STATIC | name suggests HT downlink/configuration; not proven Bluetooth output |
| HT-014 | AT^HT directly invokes ANCHT or set_ht_dl | UNKNOWN | no direct call edge yet |
| HT-015 | set_ht_dl emits phone-facing orientation packets | UNKNOWN | DSP/BT/phone transport not traced |


## AT^AUDIO dispatcher and HT downlink

| ID | Claim | Level | Limitation |
|---|---|---|---|
| CMD-009 | AT^AUDIO command entry at payload offset 0x95124 points to handler 0x101AB455 | CONFIRMED_STATIC | handler tail-branches to 0x101AB168 |
| CMD-010 | Generic dispatcher splits line on CR and fields on comma, matches module and subcommand, then calls handler pointer | CONFIRMED_STATIC | escaping and exact command grammar still need validation |
| CMD-011 | Candidate syntax is AT^AUDIO=<module>,<subcommand>,<parameters>\r | INFERRED | parser passes a module token and subcommand token; no hardware test |
| CMD-012 | cc0401_aha module descriptor points to table 0x10128FF0 with count 1; table exposes filter_dump | CONFIRMED_STATIC | does not expose set_ht_dl in this table |
| HT-016 | Separate table at 0x95930 contains set_ht_dl with handler Thumb pointer 0x101BBE85 | CONFIRMED_STATIC | table consumer/registration unresolved |
| HT-017 | set_ht_dl accepts 0/1, stores value at 0x002A4EB8 and updates mask 0x8000 at 0x5837B380 | CONFIRMED_STATIC | logical polarity and relationship to pose output unresolved |
| HT-018 | set_ht_dl is reachable through AT^AUDIO=cc0401_aha,set_ht_dl,... | UNKNOWN / NOT SUPPORTED BY CURRENT MODULE TABLE | cc0401_aha descriptor currently exposes only filter_dump |


## audio_manager / ancht_set_param

| ID | Claim | Level | Limitation |
|---|---|---|---|
| CMD-013 | Module descriptor at 0x5B118 registers audio_manager, table 0x10123FD8, count 0x34 | CONFIRMED_STATIC | exact external ingress not yet established |
| CMD-014 | Table entry at 0x93FF0 registers ancht_set_param with handler 0x101A0BFD | CONFIRMED_STATIC | semantic names of parameters unknown |
| CMD-015 | Handler parses three comma-separated numeric parameters, checks p1<=5 and p2<=10, narrows p3 to byte, then calls 0x1019F764 | CONFIRMED_STATIC | parser helper semantics and p3 bounds unresolved |
| CMD-016 | Candidate syntax AT^AUDIO=audio_manager,ancht_set_param,p1,p2,p3\r | INFERRED_STRONG | derived from dispatcher and registry; no hardware invocation |
| HT-019 | AT^HT and ancht_set_param both reach shared state setter 0x1019F764 | CONFIRMED_STATIC | exact feature semantics of the state record remain unknown |


## Full module registry and cc0401 HT downlink

| ID | Claim | Level | Limitation |
|---|---|---|---|
| CMD-017 | Module descriptor at 0x5BFA8 registers cc0401, table 0x10125904, count 14 | CONFIRMED_STATIC | physical AT ingress unknown |
| CMD-018 | cc0401 command table includes set_ht_dl at payload offset 0x959A0, handler 0x101BBE85 | CONFIRMED_STATIC | command execution not hardware-tested |
| CMD-019 | cc0401_aha is separate and exposes only filter_dump | CONFIRMED_STATIC | not the owner of set_ht_dl |
| CMD-020 | set_ht_dl accepts 0/1, stores global 0x002A4EB8, updates mask 0x8000 at 0x5837B380 | CONFIRMED_STATIC | active-low bit's business meaning unknown |
| CMD-021 | Candidate command AT^AUDIO=cc0401,set_ht_dl,1 or 0 | INFERRED_STRONG | derived from dispatcher + module table; no physical command sent |
| CMD-022 | A 19-module registry parser and integration test pass on the local verified component-05 binary | CONFIRMED_RUNTIME_HOST | does not validate physical earbud ingress |




## Task registry and task-create correction (2026-12-05)

| ID | Claim | Level | Limitation |
|---|---|---|---|
| TASK-001 | 48-entry metadata table at 0x2FF4 uses 12-byte [name pointer, field_a, field_b] records | CONFIRMED_STATIC | field semantics unresolved |
| TASK-002 | 48-entry stack table at 0x3234 uses 8-byte [name pointer, stack size] records | CONFIRMED_STATIC | index 47 name mismatch is preserved |
| TASK-003 | 48-entry handle/state table at 0x318 uses 16-byte records | CONFIRMED_STATIC | word semantics unresolved |
| TASK-004 | task-create wrapper at 0x100A0248 takes index in r0, entry pointer in r1, extra argument/attributes in r2 | CONFIRMED_STATIC | runtime invocation not hardware observed |
| TASK-005 | wrapper 0x100A0248 indexes metadata, stack and handle tables, then calls 0x100B5184 | CONFIRMED_STATIC | exact OS boundary behind 0x100B8664 still being traced |
| TASK-006 | 0x100B5184 builds a CMSIS-task-like descriptor and calls 0x100B8664 | CONFIRMED_STATIC | exact kernel API name not proven |
| TASK-007 | direct task-create callsites map indices 0,1,2,3,5,9,10,13,16,19,28,34 to entry pointers | CONFIRMED_STATIC | all 12 pointers inverse-map into component05 startup copy range 0x80188..0xD2C40 |
| TASK-008 | sensors_data_task index15, rotation_perdict_task index37, mts_upload_data_task index44, mts_uart_service_task index47 entrypoints | UNKNOWN | not found in direct create callsites; prior assignments withdrawn |
| TASK-009 | function offsets 0x53950, 0x53B4C, 0xF8288, 0xF85C8 are those four task entrypoints | WITHDRAWN | no create-caller proof; 0xF8288 is called from 0xF85C8 service code |

## External invocation and simulation

| ID | Claim | Level | Limitation |
|---|---|---|---|
| SIM-001 | AT^AUDIO=cc0401,set_ht_dl,1/0 resolves to the cc0401 registered set_ht_dl handler | CONFIRMED_STATIC | command not sent to hardware |
| SIM-002 | audio_manager exposes ancht_set_param via AT^AUDIO module registry | CONFIRMED_STATIC | parameter meanings unknown |
| SIM-003 | AT^HT parses 0/1 and selects distinct internal state paths | CONFIRMED_STATIC | user-visible enable/disable semantics not hardware-verified |
| SIM-004 | MTS UART task entry exists at 0x101885C8 | CONFIRMED_STATIC | physical ingress and command parser call path unknown |
| SIM-005 | Full sensor-to-phone pose output path | UNKNOWN | DSP/BT/phone consumer not identified |
| SIM-006 | Host-side command resolver and algorithm simulation | CONFIRMED_RUNTIME_HOST when tests pass | does not validate physical earbud behavior |


## AT^HT command state and transport

| ID | Claim | Level | Limitation |
|---|---|---|---|
| CMD-023 | Top-level command table at 0x95124 registers AT^AUDIO and AT^HT | CONFIRMED_STATIC | physical ingress unknown |
| CMD-024 | AT^AUDIO handler 0x101AB454 enters AudioCmdProcess 0x101AB168 | CONFIRMED_STATIC | no hardware invocation |
| CMD-025 | AudioCmdProcess splits input on CR and comma, resolves module/subcommand and calls handler | CONFIRMED_STATIC | transport not identified |
| CMD-026 | AT^HT handler 0x101AAB6C parses 0/1; value1 packs [1,0,0] and calls 0x101C03C8; value0 calls 0x101C042C | CONFIRMED_STATIC | feature semantics/persistence unverified |
| CMD-027 | 0x101C03C8 passes packed value 1 to 0x1019F764 | CONFIRMED_STATIC | state operation semantics unresolved |
| CMD-028 | audio_manager ancht_set_param packs three bytes and calls 0x1019F764 | CONFIRMED_STATIC | p1/p2/p3 meanings unresolved |
| CMD-029 | AT^HT response uses external veneer 0x101CECB8 → 0x8ACD5 | CONFIRMED_STATIC | physical response device/transport unresolved |
| CMD-030 | MTS UART service task is the AT command ingress | UNKNOWN | no direct call to AudioCmdProcess found in its current static call path |


## Predictor simulation

| ID | Claim | Level | Limitation |
|---|---|---|---|
| SIM-001 | Host reference implements four-component least-squares extrapolation and normalization | CONFIRMED_RUNTIME_HOST | mathematical model, not bit-exact firmware emulation |
| SIM-002 | JSON simulator accepts four timestamped four-component samples and returns normalized output | CONFIRMED_RUNTIME_HOST | synthetic input only; no hardware data |
| SIM-003 | Dynamic tests cover identity, small constant-axis rotation, model-only label and degenerate timestamps | CONFIRMED_RUNTIME_HOST | does not validate AHRS or transport |
| SIM-004 | Full end-to-end head tracking can be simulated on PC | UNKNOWN | sensor scaling, coordinate frames, state transitions and output packet not recovered |


## MTS and AT transport boundary

| ID | Claim | Level | Limitation |
|---|---|---|---|
| IO-009 | MTS service-loop candidate at 0x101885C8 initializes via 0x1018A7E8 and waits via 0x101CE638 | CONFIRMED_STATIC | task entrypoint/creation not proven |
| IO-010 | MTS helper 0x10188288 is called from the 0x101885C8 service loop | CONFIRMED_STATIC | not proven as separate task entry |
| IO-011 | MTS upload path uses 0xF1 slot stride and 32-byte header; branches include 0x2B and 0x5A | CONFIRMED_STATIC | field semantics and complete framing unresolved |
| IO-012 | MTS service loop directly calls AudioCmdProcess 0x101AB168 | NOT FOUND | indirect/shared parser path still possible |
| IO-013 | AT^HT response veneer 0x101CECB8 targets component09 address 0x8ACD5 | CONFIRMED_STATIC | physical device/transport unknown |
| IO-014 | MTS UART, FSB Debug UART and AT command channel are the same interface | UNKNOWN | no binding evidence |


## Task entry, MTS service and response queue revalidation (2026-12-05)

| ID | Claim | Level | Limitation |
|---|---|---|---|
| TASK-010 | The 12 indexed task-create callsites map all entry pointers into component05's startup copy region using the inverse copy formula | CONFIRMED_STATIC | not a runtime PC observation |
| TASK-011 | Separate direct calls to 0x100B5184 create app, rpc and log_task threads | CONFIRMED_STATIC | these are not the four unresolved indexed tasks |
| TASK-012 | daemon_thread_task at source 0x100958F4 dispatches up to three callbacks from BSS table 0x20005760 | CONFIRMED_STATIC | callback semantics and task relevance unresolved |
| TASK-013 | One daemon callback registration at 0x100D6780 registers Thumb pointer 0x000C1A25 → source 0x100D5EEC | CONFIRMED_STATIC | callback purpose unresolved |
| MTS-001 | MTS service loop candidate at 0x101885C8 calls upload helper 0x10188288 at four callsites | CONFIRMED_STATIC | helper is not proven as task entrypoint |
| MTS-002 | MTS service loop dispatches through external handler tables at 0x002B4210 and 0x002B3EAC | CONFIRMED_STATIC | runtime table contents outside component05 image |
| MTS-003 | No direct call from MTS service loop to AudioCmdProcess 0x101AB168 is present | CONFIRMED_STATIC | indirect route through unresolved tables cannot be ruled out |
| CMD-031 | AT^HT response veneer 0x101CECB8 targets 0x0008ACD5, which maps through component05 copy table to source 0x1009F19C | CONFIRMED_STATIC | physical output transport unresolved |
| CMD-032 | Source routine 0x1009F19C wraps stream writer 0x1009F0D0 and OS queue/callback helpers | CONFIRMED_STATIC | no physical UART/Bluetooth mapping yet |
| CMD-033 | Numeric address 0x0008ACD4 must not be attributed to component09 for this call path | CONFIRMED_STATIC | component09 has a separate image with overlapping numeric address range |


## AT response output and cross-component sensor path

| ID | Claim | Level | Limitation |
|---|---|---|---|
| OUT-001 | AT^HT response veneer 0x101CECB8 targets copied code 0x0008ACD4 / source 0x1009F19C | CONFIRMED_STATIC | target is component05 copy region, not component09 |
| OUT-002 | response writer 0x1009F19C calls chunker 0x1009F0D0 and sink 0x1009EFF4 | CONFIRMED_STATIC | physical output transport unknown |
| OUT-003 | sink uses selector RAM 0x2000112C and callback table RAM 0x20006138 for slots 0xAA..0xAC | CONFIRMED_STATIC | runtime selector/slot not observed |
| OUT-004 | commu_task init registers selector 0xAA callback 0x00080EE5 and creates task index 2 with entry 0x00080F5D | CONFIRMED_STATIC | channel-0xAA callback's physical endpoint unknown |
| OUT-005 | callback at source 0x100953AC frames output with a six-byte header template at 0x20005520 and calls 0x100952C0 | CONFIRMED_STATIC | header template's first byte and runtime content unknown |
| OUT-006 | previous component03-to-component05 attribution | WITHDRAWN | numeric address collision; see C03-001 |
| OUT-007 | component03 contains SPP server/client APIs and recvBthDataTask string | CONFIRMED_STATIC | no direct edge from SPP receive to AT^HT parser |
| TASK-010 | source function 0x1009F5CC is task index9 manufacture_task via copy destination 0x0008B104 | CONFIRMED_STATIC | not the MTS UART service task |


## Component 04 HIF container

| ID | Claim | Level | Limitation |
|---|---|---|---|
| DSP-001 | Component04 begins with HIF:, signature CA FE D0 0D and marker B270 | CONFIRMED_STATIC | custom container semantics not fully recovered |
| DSP-002 | Header fields at 0x78/0x7C indicate 0x89E60 and 72 segment records | CONFIRMED_STATIC | meaning of 0x89E60 not yet proven |
| DSP-003 | Segment directory begins at 0x80, has 72 16-byte records, ends at 0x500 | CONFIRMED_STATIC | fields parsed raw only |
| DSP-004 | Segment type counts are 0x0100:59, 0x0101:2, 0x0102:5, 0x0000:2, 0x0001:1, 0x0002:3 | CONFIRMED_STATIC | type semantics unresolved |
| DSP-005 | Component04 contains HiFi3z, HIFI4 3.0 and Xtensa Compiler 12.0.5 strings | CONFIRMED_STATIC | exact core identity/segment ownership unresolved |
| DSP-006 | Segment offset field repeats across records; naive independent slicing is invalid | CONFIRMED_STATIC | source-offset/group semantics unknown |
| DSP-007 | Read-only HIF parser passes synthetic and real component04 tests | CONFIRMED_RUNTIME_HOST | does not disassemble or execute DSP code |


## Component04 Xtensa core identity

| ID | Claim | Level | Limitation |
|---|---|---|---|
| DSP-008 | Component04 .xtensa.info records CORE_NAME=H_3Z_ides and HW_VERSION=LX7.0.5 | CONFIRMED_STATIC | exact core config files not recovered |
| DSP-009 | Component04 records HW_CONFIGID0=0xc3b3dbfe and HW_CONFIGID1=0x214698fe | CONFIRMED_STATIC | mapping from IDs to complete ISA options not recovered |
| DSP-010 | Component04 records Xtensa Compiler Version 12.0.5 | CONFIRMED_STATIC | compiler release alone does not identify all instruction extensions |
| DSP-011 | Public HiSilicon Hwatch build config uses core name H_3Z_ides with XtensaTools RG-2017.5-linux | CONFIRMED_EXTERNAL_REFERENCE | reference only; not proof of exact Huawei firmware config compatibility |


## Component-05 AT/HT control-chain revalidation (2026-12-06)

| ID | Claim | Level | Evidence / limitation |
|---|---|---|---|
| CMD-034 | Canonical component-05 source mapping base is 0x10090000 | CONFIRMED_STATIC | offsets checked against uploaded payload and Thumb decoding |
| CMD-035 | AT^HT parser chain is 0x101CE718 -> 0x0008F7DD -> 0x100A3CA4 -> 0x100BBFC4 -> 0x100BBECC | CONFIRMED_STATIC | veneer literal and inverse copy-map |
| CMD-036 | AT^HT result 1 uses [1,0,0] through 0x101C03C8; result 0 routes through 0x101C042C and [6,0,0] at 0x1019F7B6 | CONFIRMED_STATIC | direct call edges; feature start/stop meaning inferred only |
| CMD-037 | Value-1 path calls 0x1017FAF8 with 0x401; value-0 path calls it with 0x404 | CONFIRMED_STATIC | immediate arguments; resource semantics unknown |
| CMD-038 | Shared state routine 0x1019F764 references 0x002A3ED0 field +0xC8 | CONFIRMED_STATIC | literal at payload 0x10F7AC and LDRB [base,#0xC8] |
| CMD-039 | AT^AUDIO tokenizer chain is 0x101CE408 -> 0x000A79FD -> 0x100BBEC4 -> 0x100BBE74 | CONFIRMED_STATIC | veneer literal and inverse copy-map |
| CMD-040 | AT^AUDIO command handler is invoked by BLX r3 at 0x101AB356 | CONFIRMED_STATIC | preceding LDR r3,[sb,#8] and argument setup; secondary BLX at 0x101AB3C6 role unknown |
| HT-020 | ancht_set_param packs [p1,p2,p3], p1<=5, p2<=10, p3 byte, then calls 0x1019F764 | CONFIRMED_STATIC | handler instruction sequence; parameter meanings unknown |
| HT-021 | set_ht_dl calls 0x101BEB28, which stores to global 0x002A4EB8 | CONFIRMED_STATIC | three-instruction store helper and literal at 0x101BEB30 |
| HT-022 | set_ht_dl updates bit 15 at 0x5837B380 using base 0x58379000 + 0x2380; 1 clears, 0 sets | CONFIRMED_STATIC | literal base and handler argument setup |
| CMD-041 | AT response veneer 0x101CECB8 -> 0x0008ACD5 -> source 0x1009F19C -> queue writer 0x1009F0D0 | CONFIRMED_STATIC | copied-code inverse mapping; physical transport unknown |

The earlier set_ht_dl global address 0x5837B8B8 is withdrawn. The verified address is 0x002A4EB8. The actual store helper is 0x101BEB28, not 0x1015EB28.


## MTS event dispatch and task-creation paths (2026-12-06)

| ID | Claim | Level | Evidence / limitation |
|---|---|---|---|
| MTS-001 | MTS service loop candidate is 0x101885C8 and reads event ID at record offset 0x52 | CONFIRMED_STATIC | Thumb disassembly |
| MTS-002 | Dispatch table A is 0x002B4210 and table B is 0x002B3EAC | CONFIRMED_STATIC | PC-relative literal loads in service loop |
| MTS-003 | Descriptor array A is 0x002A1B68, count 3; descriptor array B is 0x002A1B04, count 4 | CONFIRMED_STATIC | literal loads in registration routine |
| MTS-004 | Registration routine 0x10187B00 copies handler pointers from descriptor +0x08 into dispatch table indexed by event ID at descriptor +0x00 | CONFIRMED_STATIC | STRLS.W stores at 0x10187B30 and 0x10187B4E; descriptor stride 0x18 |
| MTS-005 | Service loop dispatches through BLX r2 at 0x101886A4 and 0x101886D8 | CONFIRMED_STATIC | direct disassembly |
| MTS-006 | Descriptor helper 0x10187AB8 validates entries through 0x101CE820 and builds accepted event ID list | CONFIRMED_STATIC | Thumb disassembly; event semantics unknown |
| MTS-007 | MTS veneers 0x101CE678 and 0x101CE6A8 resolve to component05 source 0x100994F4 and 0x100BEA56 | CONFIRMED_STATIC | literal words and inverse copy map |
| MTS-008 | MTS init veneers 0x101CEB20, 0x101CE4A0, 0x101CE4C0 resolve to component05 source 0x100A7F00, 0x1009FEE8, 0x1009FEE4 | CONFIRMED_STATIC | literal words and inverse copy map |
| TASK-001 | Direct callsite counts are 12 for 0x100A0248, 4 for 0x100B5184 and 2 for 0x100B8664 | CONFIRMED_STATIC | component05 Thumb direct-call scan; indirect paths remain open |
| TASK-002 | CMSIS candidate at 0x100B78E4 creates entry 0x100B777C with stack field 0x500 | CONFIRMED_STATIC | literal 0x000A32B5 inverse-maps to source 0x100B777C |
| TASK-003 | CMSIS candidate likely corresponds to uxbox_commu_task (1280-byte stack) | INFERRED | stack size matches task registry; name/entry association not proven |
| TASK-004 | Descriptor factory at 0x10094A9C passes 0x00080581 and 0x0008D3DD to 0x100B5184 with common argument 0x10094A44 | CONFIRMED_STATIC | callsite arguments and copy-map |
| TASK-005 | Task entrypoints for indices 15, 37, 44 and 47 remain unresolved | UNKNOWN | no proven creation edge yet |

The MTS descriptor arrays are RAM objects; their initial population path is still unknown. Do not assign event names or task names based only on table shape or stack-size coincidence.

## 2026-12-09 — Component 05 raw revalidation

| ID | Status | Finding and evidence |
|---|---|---|
| ROT-001 | CONFIRMED_STATIC | All four priority task creation sites and Thumb entries, exact bytes and 35-callsite scan in analysis/component05/rotation-task-path.json |
| ROT-002 | CONFIRMED_STATIC | Creator 0x1018AA14..0x1018AA22 binds 0x10123D48 to global 0x002B42B4; inverse startup mapping for seven callbacks |
| ROT-003 | CONFIRMED_STATIC | Type 2/4 dispatch through descriptor +0x20 calls 0x100E3950; coordinate transform and filter/history chain |
| ROT-004 | CONFIRMED_STATIC | Conditional gate +0x24 and predictor wrapper +0x28; 16-byte internal copy at 0x1018ACB8; actual execution unknown |
| ROT-005 | INFERRED | Interval microseconds suggested by integer average divided by float 1000000.0, not proof of clock domain or horizon |
| MTS-009 | CONFIRMED_STATIC | Actual task 47 wait and BE/BF internal envelope dispatch, distinct from task 15; physical ingress unknown |
| MTS-010 | CONFIRMED_STATIC | SENSOR_CMD registration veneer 0x101CEB20 -> 0x1009EE78; previous address withdrawn |

All rows pinned to SHA-256 7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9; independent JS raw byte/hash check, prior disassembly byte checks and repeatable Python verifier. Supporting instructions and interpretation limits in research/2026-12-09-rotation-task-liteai-and-uart-dispatch.md.

## Internal AT ingress (2026-12-09)

- AT-ING-001 CONFIRMED_STATIC: 0x1009F426/428 loads registry count/table; 0x1009F50E dispatches handler. 0x101AB470 registers AUDIO_AT_CMDS (15 rows), including AT^HT. Source SHA 7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9.
- AT-ING-002 CONFIRMED_STATIC: task9 accepts AA/AB/AC, stores selector 0x2000112C and calls parser 0x1009F274 at 0x1009F61E. Queue producer 0x1009F67C.
- AT-ING-003 CONFIRMED_STATIC: commu type-zero registration, six-byte header split via callback 0x10094B2C; AB/AC producer tails identified. Physical endpoint UNKNOWN.
- AT-ING-004 INFERRED: AT^HT=0/1 CR syntax candidate; actual gates, semantics, hardware outcome UNKNOWN.
See research/2026-12-09-component05-at-ingress-registry.md, analysis/component05/at-ingress-registry.json for byte anchors and limitations.

## HVS output checkpoint

- HVS-001 CONFIRMED_STATIC: conditional task37 queue send to task38 at 0x1018AF70, record base 0x002B427C; task38 ux_task_hvs receives subtype 0 and record pointer.
- HVS-002 CONFIRMED_STATIC: 0x10163E64 uses 0x10160FA4 with group 0x2B / command 0x59, record fields (1,4,+0), (2,16,+4); 0x10141556 serializes type/length/raw bytes. Lower path via 0x10163CC4 -> 0x1014D12C.
- HVS-003 INFERRED: four float orientation components carried in second field; order/meaning, live runtime publication and on-air routing UNKNOWN.
- HVS-004 CONFLICT/OPEN: default +0x24 gate requires argument 1, observed event2 argument 0. Do not claim live publication.
Evidence and SHA pinned in analysis/component05/hvs-pose-output.json, research/2026-12-09-hvs-pose-output-serialization.md.

## HVS-004 correction and integrated PC model

HVS-005 CONFIRMED_STATIC: 0x1018AD70 MOVS r4,#1 and 0x1018AD72 B 0x1018AC8C form the event4 output gate back-edge. This supersedes the unresolved static gate conflict above. Hardware execution remains unverified. HVS-006 CONFIRMED_STATIC copy mapping: 0x101CE768 -> 0x100A0368, 0x101CE638 -> 0x100A033C, lower helpers 0x101CE2C8 -> 0x10096640, 0x101CE310 -> 0x100965F8. See analysis/component05/event4-output-gate.json. PC model test is host-only.

HVS-007 CONFIRMED_STATIC: lower helpers call lookup 0x10096BC0 (two circular lists, class byte +0x52); source 0x10096548 calls callback-table +0x14 via pointer at node+0x1C. Class3 runtime binding/physical device UNKNOWN. Exact anchors analysis/component05/event4-output-gate.json; report research/2026-12-09-hvs-runtime-transport-boundary.md.


## 2026-12-09 superseding cross-image and commu evidence
- C03-001 CONFIRMED_STATIC: 86 records, two dispatchers, valid 03 callback code; INFERRED_STRONG: directory copy mapping and HCI LE Set PHY semantics. OUT-006 withdrawn. See analysis/component03/callback-map.json.
- HVS-008 CONFIRMED_STATIC: six coherent node structures, class byte 3 at payload 0x5C0F2, callback 0x101C29A1 at 0x5C09C; INFERRED_STRONG: common RAM mapping and class3 candidate binding. Runtime list unverified.
- HVS-009 CONFIRMED_STATIC: 12-byte HVS internal header, length field +10/+11, 0x8300/0x8307 candidate sender builds nested 0x5A framing; exact 256 CRC table entries match CRC16/XMODEM. Physical route unknown.
- HVS-010 CONFIRMED_RUNTIME (host only): two framing candidates parsed through actual socketpair/file pathways and negative tests. No device session or true pose captured.
Report: research/2026-12-09-class3-commu-and-component03-correction.md.


- HVS-011 CONFIRMED_STATIC: 0x58 -> handler 0x101643D0 -> tag1 lookup -> state 0x002AC708 -> event8 to task37 -> 1/0 branches. Response 0x2B/0x58 tag2; INFERRED_STRONG candidate control body, wire format/session unverified.
- HVS-012 CONFIRMED_STATIC: 0x100A1934/0x100A1E08 populate backend callback table; commu descriptor sender 0x100AEBB8 calls notifier 0x100ABA30; index0 sets bit0 at MMIO 0x52000034. INFERRED mailbox, recipient unknown.
See research/2026-12-09-hvs-control-and-mailbox.md, analysis/component05/hvs-control-mailbox.json.

## CUSTODY-011 — Source custody audit and verified private recovery
CONFIRMED_STATIC: Git tree metadata, pinned expected hashes, exact archive/package and eight component hashes, 17 LittleFS resources, private ZIP integrity and all 31 members verified. Public repository has only component05 raw and XZ among inventory; public raw transfer remains blocked. CONFIRMED_RUNTIME (host only): 75 tests across 25 modules and FFmpeg 17/17. See docs/artifacts/source-custody-audit-2026-12-09.json and research/logs/2026-12-09-handoff-full-regression.txt. No hardware verification or new protocol inference.

## CAPTURE-012 — Offline H4 btsnoop candidate audit
CONFIRMED_RUNTIME (host only): strict btsnoop parsing, ACL/L2CAP fragment reconstruction, CRC-valid candidate detection and CLI replay demonstrated on synthetic traffic (6 new tests); host regression 81/81, 26 modules. No real Pro3 HCI capture, confirmed radio service, session or coordinate interpretation. See research/2026-12-09-hvs-btsnoop-capture-audit.md; negative audit does not exclude other transport/framing.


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


## HVS-ANDROID-014 — Android HVS control and pose candidates
CONFIRMED_STATIC: component05 command 0x2B/0x58 handler 0x101643D0 reads tag1 len1, applies session/state guards, updates RAM 0x002AC708, and can signal event8 to task37; its response is 0x2B/0x58 tag2 len1. CONFIRMED_STATIC: command 0x2B/0x59 serializes tag1 len4 and tag2 len16 through task38. INFERRED_STRONG: 0x2B/0x58 is the best phone-side enable/disable candidate; the 16-byte 0x2B/0x59 field is four float32 orientation components. CONFIRMED_STATIC: 0x2B/0x5A returns three one-byte fields set to 1; semantics UNKNOWN. Separate diagnostic AT^HT parser/ingress has candidate AT^HT=0/1 syntax but no SPP binding. Static SPP UUID 0x1101/channel1 and owner Android battery response prove basic SPP only; class3 HVS route to SPP remains UNKNOWN. No undocumented write sent. See research/2026-12-10-android-hvs-control-static-review.md and analysis/component05/hvs-control-mailbox.json, hvs-pose-output.json, pro3-spp-binding.json.


## HVS-ANDROID-015 — Pro 3 HVS route to SPP/RFCOMM (INFERRED_STRONG)
Component 03 has SPP UUID 0x1101/channel 1. HuaweiPods Pro 3 uses SPP_UUID 0x1101 with createRfcommSocketToServiceRecord and the known 2B2A query frame 5A0005002B2A0100427E. Component 05 2B2A and 2B58 handlers share the 69-entry command dispatcher, serializer 0x10160FA4 and generic reply 0x1015DBAC; 2B59 uses the same class3 lower-message helper 0x1014D12C. HVS SPP routing is strong static inference, not live-confirmed. Candidate 2B58 frames: enable 5A0006002B580101014209; disable 5A0006002B580101005228. No write sent.

## HVS-ANDROID-016 — 2B58 session identity guard
Handler 0x101643D0 obtains a six-byte identity from registry RAM 0x002ABEF4 via 0x1014EA9C and compares it with current session context RAM 0x002AC6C4 (getter 0x1015C454). No explicit session-token TLV is present in the 2B58 request. Registry manager 0x1014EC30 has only one direct caller found, 0x101556B6; source event/connection lifecycle remains unresolved.

## HVS-ANDROID-017 — 2B59 sequence and quaternion semantics
Task37 counter RAM 0x002B42A4 increments at 0x1018ACAA and is copied to record 0x002B427C at 0x1018AEC0. Serializer sends record offset0 as tag1 length4. Offset4 at 0x002B4280 is a four-float quaternion generated by wrapper 0x100DEAA8/function 0x100E3B4C. Identity initialization [1,0,0,0] and VFP math support scalar-first w,x,y,z order. High-confidence static inference; coordinate frame/axes/rate/horizon require live capture.

## HVS-ANDROID-018 — SHID EAR HID is not Android HeadTracker
Component03 SHID EAR profile dynamically registers UUID 0x1124 with PSM 0x11/0x13 and copies an 80-byte descriptor at runtime 0x8FFC6. Descriptor is Mouse/Pointer (buttons and relative X/Y/Wheel) plus Consumer controls (Report IDs 2 and 3). It lacks Sensor Usage Page 0x20, Custom Value 1 usage 0xE1 and AOSP #AndroidHeadTracker#1.0 string. Thus it is a real HID profile but not the AOSP head-tracker interface. See analysis/component03/shid-ear-hid-report-descriptor.json.

## HVS-ANDROID-019–023 — session, restore, controller
See research/2026-12-10-hvs-session-crosscore-and-restore.md for the exact branch predicates, raw address spaces, function offsets, competing interpretations and reproduction. CONFIRMED_STATIC: corrected ownership conditions; incoming 12-byte context source; 03 0x8400 producer and 05 0x8400 dispatch consumer; 2BA7 desired/restore state and distinct synchronization path; gate/role bytes; 03 0x811D receiver and controller-side FC0B request. INFERRED_STRONG: cross-core queue 0x82 consumer chain and connection lifecycle semantics. UNKNOWN: exact ordinary Android SPP session conditions, live HVS packets, controller vendor request semantics and native DSP rendering.

## HVS-ANDROID-024 — restore state counterpart
CONFIRMED_STATIC: 0x8128/type0xF jump table target 0xBEFD0, len8, queue0xAA; 0xAA table candidate 0x9833D; getter/setter three-bit per-peer field, record copy and sync. 0x841A producer 0xBE914 -> consumer 0x1015627C, gate-state values. See updated cross-core report, extractor JSON and disassembly.

### HVS-ANDROID-024 — bounded client acceptance instrumentation
INFERRED: direct 5A 2B58 and 2B59 are the candidate external route, informed
by HVS-ANDROID-019..023. Implementation `android/app/src/main/java/org/freebuds/research/`
uses exact fixed frames, strict CRC, ACK and sequence/relative-angle metrics.
Only user-initiated start; no device was accessed or command transmitted during
development. Host tests use fixtures, not hardware. Android public Spatializer
API exposes current route availability/enabled/head-tracker state, not an
arbitrary custom sensor integration or earbud rendering proof.

### HVS-ANDROID-025 — deeper 0x841A source route
CONFIRMED_STATIC: Component03 0xB4510/0xB4300 event 0x10E jump row
0xB432C -> 0xB43CD -> 0xB19A8 subtype 0x0F table row payload 0x74930
-> 0xB1745 -> 0xBB8C0 inner record0 -> 0xBB96A -> 0xBE914.
Physical meaning UNKNOWN. Extractor and assembly saved under
tools/trace_hvs_gate_event.py and disassembly/hvs_gate/component_03/.

### HVS-ANDROID-026 — Android framework head-tracker adapter boundary
CONFIRMED_STATIC (public AOSP implementation and published HID spec):
the framework selects a compatible dynamic head sensor and associates it
with the audio route. Raw WXYZ is not a public system sensor input.
Offline converter tools/hvs_android_headtracker.py and four functional
tests implement explicit calibration and example HID data payload.
Actual OEM sensor HAL and audio-renderer support UNKNOWN.

### HVS-ANDROID-027 — v0.3 software build
CONFIRMED_RUNTIME (CI, not headset): run 48473367592 passed Android Gradle
debug APK assembly and Android/independent JVM protocol tests. Artifact
16367710321. True hardware activation/pose/audio remains UNKNOWN.

### HVS-ANDROID-028 — real-device native HVS start/pose/observed stop
CONFIRMED_RUNTIME (owner-reported paired-device v0.3 log): ACK 0 at +40 ms, first pose at +57 ms, 887 frames including one after stop request, 29.6 Hz during active interval, no active sequence gap/duplicate/reorder; max relative angle 102.5°. Stop ACK candidate 0 at +41 ms and no later frames in the supplied log. Earbud spatial audio rendering and calibrated axes UNKNOWN. research/2026-12-10-hvs-v03-real-device-result.md (aggregate only; no private raw data).

### HVS-RENDER-001..005 — rendering boundary
CONFIRMED_RUNTIME (owner listening report): music playback continued; HVS off/on
produced no perceived difference in the trial. No subjective/acoustic positive
rendering evidence. CONFIRMED_STATIC: Component05 separate ANCHT/ANC and Histen
descriptors; Component04 Histen/L2HC markers and candidate named literal
references; Component05 spatial status marker. INFERRED: ANCHT is strongly
ANC-related and should not be treated as a proven spatial render control.
Official product documentation places Pro 3 in HD spatial audio, not in the
listed independent stereo-rendering Unlimited mode. Actual render location,
codec and additional state unknown. Evidence, offsets, limitations, reproducible
extractor and tests: research/2026-12-10-route-a-audio-render-boundary.md.

### HVS-RENDER-006 — actual codec report and scope
CONFIRMED_RUNTIME (owner report): current playback codec LDAC; target AI Life
does not expose spatial audio modes. No timestamped codec record from the
earlier trial. CONFIRMED_STATIC: distinct LDAC and L2HC name/compiler markers
in Component04/05. Neither implies a particular codec enables native spatial
rendering. See research/2026-12-10-route-a-ldac-owner-observation.md.


### HVS-ANDROID-029 — Android system sensor injection boundary
CONFIRMED_PUBLIC_API (Android/AOSP documentation): Spatializer exposes
capability/state and head-tracker-availability queries; AOSP system head
tracking requires OEM-configured dynamic TYPE_HEAD_TRACKER sensors and a
standard HID head-tracker transport. Ordinary apps have no public API to
register an arbitrary SPP-backed sensor with the system Sensor HAL. This is
an API/platform boundary, not a claim that every OEM firmware behaves
identically. References: https://source.android.com/docs/core/audio/spatial,
https://source.android.com/docs/core/interaction/sensors/head-tracker-hid-protocol,
https://developer.android.com/reference/android/media/Spatializer.

### HVS-ANDROID-030 — app-local AudioTrack proof-of-concept
IMPLEMENTED_HOST_TESTED (source + JVM tests; hardware audio not yet tested):
native Java client publishes validated live 2B59 WXYZ samples to
android/app/src/main/java/org/freebuds/research/HeadPoseBus.java. A separate
Activity plays user-selected PCM16 stereo WAV through AudioTrack and applies
an explicitly calibrated yaw axis/sign to a simple two-speaker virtual stage.
Renderer uses equal-power panning, up to 0.65 ms interaural delay and 35 ms
smoothing. This is not a full HRTF, not a system sensor, and not system-wide
audio. The WAV parser rejects unsupported format/channels. Hardware axis,
audio latency and listening acceptance remain UNKNOWN. See
research/2026-12-10-android-native-rendering-route.md.
