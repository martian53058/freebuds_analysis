# Local firmware analysis tools

All tools operate on hash-verified firmware layers. The repository owner has explicitly authorized storing the original firmware, extracted component payloads, filesystem images, and audio resources in this public repository. Preserve provenance and original SHA-256 values; never silently substitute transformed bytes.

## Verify and disassemble the uploaded component-05 layer

~~~bash
python -m pip install capstone==5.0.6
python tools/verify_component05_layer.py firmware/components/component_05.bin.xz \
  --raw-output .ci/component_05.bin \
  --out artifacts/component05-ht-layer
~~~

The command verifies compressed and decompressed SHA-256 values, writes a local raw component for downstream scripts, and exports selected ARM Thumb instruction windows, veneer literal targets, copied-code inverse mappings, direct-call edges, and a machine-readable manifest. Linear disassembly windows do not prove function boundaries or hardware behavior. GitHub Actions runs this command against the repository copy and publishes the output as a workflow artifact.

## Inspect the AT^AUDIO module registry

~~~bash
python tools/inspect_audio_modules.py .ci/component_05.bin --json artifacts/audio-modules.json
~~~

The recovered BTFT0018 registry includes \`audio_manager\` (52 commands), \`cc0401\` (14 commands) and \`cc0401_aha\` (1 command, exposing \`filter_dump\` only).

## Resolve a candidate command without sending it

~~~bash
python tools/resolve_audio_command.py .ci/component_05.bin 'AT^AUDIO=cc0401,set_ht_dl,1'
python tools/resolve_audio_command.py .ci/component_05.bin 'AT^AUDIO=audio_manager,ancht_set_param,1,0,0'
~~~

Static table lookup only; it does not open a serial port or validate the physical transport.

## Inspect task metadata and stack sizes

~~~bash
python tools/inspect_task_registry.py .ci/component_05.bin --json artifacts/task-registry.json
~~~

The 48-entry metadata, stack-size and handle/state arrays do not store entrypoint pointers. The generic create wrapper at 0x100A0248 receives the entrypoint from its caller.

## Read-only AT^TSENSOR probe

~~~bash
python tools/fbpro3_uart_probe.py --port COM5 --baud 115200 --dry-run
~~~

The physical MTS UART route and electrical levels are not established. Do not connect a USB-TTL adapter based on this script alone. No AT^HT or AT^AUDIO hardware command has been tested.

## Run tests

~~~bash
python tools/run_tests_with_timeout.py --per-module-timeout 60 --overall-timeout 720
~~~

GitHub Actions sets \`FBPRO3_COMPONENT05\` to the hash-verified decompressed component. Component-05 integration tests therefore run against the uploaded firmware layer instead of skipping due to a missing local file. Tests for other components remain skipped until those layers are uploaded.


## Latest component-05 control-chain outputs

The uploaded component-05 layer is decompressed and verified by CI. The selected Thumb disassembly, veneer literals, inverse copy-map resolutions and call edges are committed under disassembly/component_05/at_ht_control/. Read research/2026-12-06-component05-at-ht-static-callchain.md for evidence classification and unresolved questions.


## Scan component-05 call sites and pointer references

~~~bash
python tools/scan_component05_thumb_xrefs.py .ci/component_05.bin --out artifacts/component05-ht-layer/xrefs.json
~~~

The scanner checks 2-byte-aligned Thumb-2 BL/BLX candidates with Capstone, then reports direct references to the AT handlers, task-create wrappers, response writer, packet router and MTS candidates. It also lists raw 32-bit pointer occurrences. Candidate hits in data/literal areas must be reviewed in context; this is not a substitute for control-flow analysis.


## Resolve direct task-create callsites

~~~bash
python tools/analyze_task_create_callsites.py .ci/component_05.bin --out artifacts/component05-ht-layer/task-create-callers.json
~~~

This resolves r0 task indices and r1 entrypoint literals for direct calls to 0x100A0248. It deliberately does not claim to cover indirect calls or other OS task-creation APIs. Current direct-call indices are dynamically checked against the uploaded component-05 payload; indices 15, 37, 44 and 47 remain unresolved.


## Task-create callsite validation

~~~bash
python tools/analyze_task_create_callsites.py .ci/component_05.bin --out artifacts/component05-ht-layer/task-create-callers.json
~~~

This validator does not infer caller arguments from a blind linear Thumb sweep. It checks the 12 previously recovered function-boundary/data-flow mappings against actual BL callsites, 48-entry task metadata/stack tables, inverse startup copy map and target Thumb prologues. It explicitly retains task indices 15, 37, 44 and 47 as unresolved. CI also commits the raw, hash-verified component05.bin alongside its compressed source layer.


## Component-05 MTS, task, sensor and response windows

The verifier also emits selected Thumb windows for indexed and CMSIS-style task creation wrappers, commu_task, packet router, sensor-ingest callback, AT response sink, daemon callback registration, the MTS service/upload region around 0x10188400, and upload helper 0x10188288.

The xref scanner also records raw references to MTS event-table bases 0x002B4210 and 0x002B3EAC. These addresses are table pointers, not proof of table contents or callback semantics.


The CI artifact also contains task-registry.json, a full 48-slot dump of task names, metadata fields, stack records and handle/state words from the uploaded component-05 image. Use it before repeating task-table analysis.


The MTS initialization veneers are resolved through the component-05 copy map. Current source targets include 0x100A7F00, 0x1009FEE8, and 0x1009FEE4; their callers are tracked separately from the top-level task-create wrapper.


The latest verified CI also commits reusable derived outputs under analysis/component05/: full task registry, validated direct task-create caller map, direct-call and literal-load xrefs, command table and disassembly manifest. These files are the preferred resume point for follow-on analysis.


## MTS and SPP cross-component paths

The component-05 verifier now exports the MTS service/event API veneers and the SPP callback/packet-processing windows. The task-create analyzer invalidates caller-saved registers across BL/BLX and distinguishes nested wrapper calls from independent task creators. Read the 2026-12-07 component-03 SPP/callback report before repeating cross-component analysis.


## 2026-12-07 task-index 15 and MTS veneer correction

The component-05 call graph now includes the task-create veneer at 0x101CECD8, which resolves through Thumb literal 0x0008BD81 to 0x100A0248. Its caller at 0x10187C68 supplies task index 15 and entry pointer 0x101885C5 (source-image code 0x101885C4). The 48-slot registry labels index 15 sensors_data_task with a 1536-byte stack. Indices 37, 44 and 47 remain unresolved.

MTS veneer literals are now mapped from raw bytes: 0x101CEB20 -> 0x1009EE78; 0x101CE4A0 -> 0x100BF6B2; 0x101CE4C0 -> 0x1009676C. The earlier targets 0x100A7F00 / 0x1009FEE8 / 0x1009FEE4 for these veneers are withdrawn. The generic component-05 transport/frame windows are unclassified candidates; they must not be called SPP handlers until component-03 evidence proves that connection.


The task-create veneer scan now finds 23 callsites to 0x101CECD8. All 23 end with an explicit task-index immediate in r0, a PC-relative entry-pointer load into r1, and BL to the veneer. The target tasks are statically mapped: index 15 -> 0x101885C4; index 37 -> 0x1018ABA8; index 44 -> 0x1017CF44; index 47 -> 0x1017D1BC. The 23-candidate scan is regression-tested for this argument pattern; other task indices in the 48-slot registry remain outside the four-target completion claim.
