# Research checkpoint — 2026-12-04: RTOS task descriptor table

## Discovery

Component 05 contains a task descriptor array at payload offset 0x31B0. Each 12-byte record is:

~~~text
name pointer (RAM address)
stack size (bytes)
entry function pointer (Thumb; bit 0 set)
~~~

The names point into the initialized-data region copied from source 0x100901E0 to destination 0x20001000. The entry pointers are stored as source-image addresses; do not replace them with copy-derived aliases unless runtime relocation is proven.

## Four recovered task entries

| Task | Descriptor offset | Stack size | Entry Thumb pointer | Entry code address | Component-05 payload offset |
|---|---:|---:|---:|---:|---:|
| sensors_data_task | 0x31B0 | 0x600 (1536 B) | 0x100E3951 | 0x100E3950 | 0x53950 |
| rotation_perdict_task | 0x31BC | 0x640 (1600 B) | 0x100E3B4D | 0x100E3B4C | 0x53B4C |
| mts_upload_data_task | 0x31C8 | 0x800 (2048 B) | 0x10188289 | 0x10188288 | 0xF8288 |
| mts_uart_service_task | 0x31D4 | 0x800 (2048 B) | 0x101885C9 | 0x101885C8 | 0xF85C8 |

This confirms the static task-name-to-entrypoint mapping and stack sizes. It does not yet prove that the runtime scheduler actually creates or starts every entry under every firmware mode.

## Auxiliary task configuration table

A second table begins at payload offset 0x2F88. Four 16-byte records associate the same task-name RAM pointers with three numeric fields:

- sensors_data_task: 0x1E, 0x2C, 0x0A;
- rotation_perdict_task: 0x3C, 0x2C, 0x14;
- mts_upload_data_task: 0x0A, 0x03, 0x14;
- mts_uart_service_task: 0x14, 0x2C, 0x08.

The meanings of these fields are unresolved. Do not label them priority, affinity, queue length, period, or flags without locating the consumer.

## Important address-space correction

The task table stores source-image Thumb pointers such as 0x100E3B4D, not the previously computed copy-derived addresses such as 0x000CF685. The startup copy table is real, but the relationship between that copied region and task entry execution has not been proven. Keep:
- source-image entry pointer;
- copy-derived alias;
- live runtime PC;
as three separate facts.

## Immediate next steps

1. Inspect task entry code at 0x100E3950, 0x100E3B4C, 0x10188288 and 0x101885C8.
2. Trace the task-table consumer and determine which API creates the tasks.
3. Resolve the auxiliary table's three numeric fields.
4. Trace the MTS UART service task to the command parser and physical transport.
5. Revalidate whether 0x53B4C is a task orchestrator and which subroutine contains the precise least-squares math.
