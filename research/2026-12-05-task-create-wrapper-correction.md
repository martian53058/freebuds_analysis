# Research checkpoint — 2026-12-05: task metadata and task-create wrapper revalidation

## Critical correction

The earlier claim that the 12-byte records at payload offset 0x31B0 contained four task entry pointers was incorrect. Re-reading the raw component-05 image and tracing the actual consumer shows that:
- 0x31B0 is one record inside a 48-entry task metadata array;
- the metadata records contain a name pointer and two numeric fields, not a function pointer;
- a separate 48-entry stack-size array contains name pointers and stack sizes;
- the task entrypoint is supplied separately by callers to the task-create wrapper.

The previous task-entry mappings for sensors_data_task, rotation_perdict_task, mts_upload_data_task and mts_uart_service_task are **withdrawn**. Their function entrypoints are not yet proven.

## Recovered tables

All addresses below are component-05 payload offsets unless stated otherwise.

| Table | Payload offset | Runtime RAM base | Entries | Stride | Layout |
|---|---:|---:|---:|---:|---|
| Task metadata | 0x2FF4 | 0x20003E14 | 48 | 12 | name RAM pointer, field_a, field_b |
| Task stack sizes | 0x3234 | 0x20004054 | 48 | 8 | name RAM pointer, stack bytes |
| Task handle/state | 0x0318 | 0x20001138 | 48 | 16 | four 32-bit runtime words |

The name pointers reference strings in the initialized-data copy at source 0x100901E0 → destination 0x20001000. The two numeric metadata fields and the four handle/state words have not been assigned business semantics.

## Key task rows

| Index | Metadata name | field_a | field_b | Stack-table name | Stack bytes |
|---:|---|---:|---:|---|---:|
| 0 | app_task | 15 | 16 | app_task | 768 |
| 1 | forward_task | 125 | 8 | forward_task | 1024 |
| 2 | commu_task | 50 | 8 | commu_task | 1536 |
| 3 | device_misc_task | 5 | 12 | device_misc_task | 2048 |
| 5 | power_task | 40 | 44 | power_task | 2048 |
| 9 | manufacture_task | 30 | 44 | manufacture_task | 4096 |
| 10 | mass_data | 20 | 8 | mass_data | 1280 |
| 13 | wear_task | 60 | 44 | wear_task | 1600 |
| 15 | sensors_data_task | 30 | 44 | sensors_data_task | 1536 |
| 16 | press_task | 30 | 44 | press_task | 2048 |
| 19 | hall_task | 0 | 44 | hall_task | 0 |
| 28 | sys_task | 10 | 12 | sys_task | 4096 |
| 37 | rotation_perdict_task | 60 | 44 | rotation_perdict_task | 1600 |
| 44 | mts_upload_data_task | 10 | 3 | mts_upload_data_task | 2048 |
| 47 | mts_uart_service_task | 20 | 44 | mts_uart_service | 2048 |

Index 47 is a real mismatch between the metadata name mts_uart_service_task and stack-table name mts_uart_service; preserve it rather than silently normalizing the names.

## Actual task-create wrapper

The code at source address 0x100A0248 (payload offset 0x10248) is a generic task-create wrapper. Static data flow shows:
- r0 = task index;
- r1 = entry Thumb pointer;
- r2 = additional argument/attributes.

The wrapper indexes:
- metadata RAM table 0x20003E14 using 12-byte records;
- stack-size RAM table 0x20004054 using 8-byte records;
- handle/state RAM table 0x20001138 using 16-byte records.

It builds a task-create attribute structure and calls internal wrapper 0x100B5184. That wrapper constructs a CMSIS-task-like structure and calls 0x100B8664. The exact OS kernel boundary behind 0x100B8664 is still being traced.

This proves that the entrypoint is not stored in the metadata/stack tables; it is passed in r1 by the caller. The actual caller-to-task mapping must be recovered from callsites.

## Task creation callsites recovered so far

Direct callers of 0x100A0248 have been identified for these task indices and entry pointers:

| Task index | Task name | Entry Thumb pointer | Entry target address | Callsite |
|---:|---|---:|---:|---:|
| 0 | app_task | 0x000803BD | 0x000803BC | 0x10094984 |
| 1 | forward_task | 0x00083331 | 0x00083330 | 0x10097A8E |
| 2 | commu_task | 0x00080F5D | 0x00080F5C | 0x100956FA |
| 3 | device_misc_task | 0x00082D65 | 0x00082D64 | 0x1009774E |
| 5 | power_task | 0x000BFD79 | 0x000BFD78 | 0x100D3F36 |
| 9 | manufacture_task | 0x0008B105 | 0x0008B104 | 0x1009F75A |
| 10 | mass_data | 0x000C8505 | 0x000C8504 | 0x100DCA5A |
| 13 | wear_task | 0x000B2189 | 0x000B2188 | 0x100C627E |
| 16 | press_task | 0x000B7D81 | 0x000B7D80 | 0x100CCD82 |
| 19 | hall_task | 0x000BF2A5 | 0x000BF2A4 | 0x100D3902 |
| 28 | sys_task | 0x0008B939 | 0x0008B938 | 0x1009FD0C |

The 0x80xxx pointers fall within component09 when loaded at 0x80000. The 0xBxxxx/0xCxxxx pointers disassemble as valid Thumb code in component03 when using candidate load base 0xB0000; keep that component-base mapping labelled as a candidate until the package loader mapping is independently proven.

## Still unresolved

No task-create callsite has yet been mapped for:
- index 15 sensors_data_task;
- index 37 rotation_perdict_task;
- index 44 mts_upload_data_task;
- index 47 mts_uart_service_task.

The functions at component-05 offsets 0x53950, 0x53B4C, 0xF8288 and 0xF85C8 are relevant sensor/predictor/MTS routines, but they are **not confirmed task entrypoints** from the task-create caller evidence so far. In particular, 0xF8288 is called from the service loop at 0xF85C8, so treating it as a separate task entry was not justified.

## Reproducible parser and tests

tools/inspect_task_registry.py now parses the three arrays without claiming entrypoints. Synthetic and real-image tests verify:
- task metadata and stack-size arrays have 48 records;
- sensors_data_task index 15 stack size is 0x600;
- rotation_perdict_task index 37 stack size is 0x640;
- mts_upload_data_task index 44 stack size is 0x800;
- index 47 metadata/stack-name mismatch is preserved;
- no entrypoint pointer is fabricated from these arrays.

## Next steps

1. Trace all callsites to 0x100A0248 and identify task indices/entry pointers.
2. Search other task-creation wrappers and cross-component init paths for indices 15, 37, 44 and 47.
3. Trace the exact OS/kernel boundary behind 0x100B8664.
4. Determine whether the MTS service task is actually started and whether it dispatches AT^AUDIO commands.
5. Continue tracing AT^HT and set_ht_dl state changes into the predictor and phone-facing output.
