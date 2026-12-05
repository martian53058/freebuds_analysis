# Research checkpoint — 2026-12-05: MTS service and AT response path

# Research checkpoint — 2026-12-05: task-entry mapping, MTS service and response queue

## 1. Corrected task-entry mapping

The generic indexed task-create wrapper is at component-05 source address 0x100A0248 (payload offset 0x10248). Its arguments are:
- r0: task index;
- r1: entry Thumb pointer;
- r2: additional argument/attributes pointer.

The startup copy table maps component-05 source 0x10094650 to destination 0x00080188 for 0x52AB8 bytes. All 12 direct create-wrapper entry pointers recovered so far fall inside that copied region. Their source-image function address is:

~~~text
source = 0x10094650 + ((entry_thumb_pointer & ~1) - 0x00080188)
~~~

This is the correct address-space mapping for these callers. Do not classify the pointers by their 0x8xxxx / 0xBxxxx / 0xCxxxx prefixes as component09 or component03: component09 has a separate image that also uses a numerically overlapping address range.

| Index | Task name | Entry Thumb pointer | Copied code address | Component-05 source address | Create callsite |
|---:|---|---:|---:|---:|---:|
| 0 | app_task | 0x000803BD | 0x000803BC | 0x10094884 | 0x10094984 |
| 1 | forward_task | 0x00083331 | 0x00083330 | 0x100977F8 | 0x10097A8E |
| 2 | commu_task | 0x00080F5D | 0x00080F5C | 0x10095424 | 0x100956FA |
| 3 | device_misc_task | 0x00082D65 | 0x00082D64 | 0x1009722C | 0x1009774E |
| 5 | power_task | 0x000BFD79 | 0x000BFD78 | 0x100D4240 | 0x100D3F36 |
| 9 | manufacture_task | 0x0008B105 | 0x0008B104 | 0x1009F5CC | 0x1009F75A |
| 10 | mass_data | 0x000C8505 | 0x000C8504 | 0x100DC9CC | 0x100DCA5A |
| 13 | wear_task | 0x000B2189 | 0x000B2188 | 0x100C6650 | 0x100C627E |
| 16 | press_task | 0x000B7D81 | 0x000B7D80 | 0x100CC248 | 0x100CCD82 |
| 19 | hall_task | 0x000BF2A5 | 0x000BF2A4 | 0x100D376C | 0x100D3902 |
| 28 | sys_task | 0x0008B939 | 0x0008B938 | 0x1009FE00 | 0x1009FD0C |
| 34 | daemon_thread_task | 0x0008142D | 0x0008142C | 0x100958F4 | 0x10095B08 |

The source-address bytes at all 12 inverse-mapped locations begin with valid Thumb function prologues. This is static image evidence, not a runtime PC trace.

The four target task indices remain unresolved:
- 15 sensors_data_task;
- 37 rotation_perdict_task;
- 44 mts_upload_data_task;
- 47 mts_uart_service_task.

No direct create-wrapper callsite was found for these indices in the component-05 disassembly.

## 2. Additional direct thread-creation paths

The CMSIS-like wrapper at 0x100B5184 is also called directly, without the 48-slot indexed wrapper:
- callsites 0x10094AB2 and 0x10094AC8 create the `app` and `rpc` threads from descriptors in initialized data at RAM 0x20001000 and 0x20001030; both have 0x300-byte stacks and entry pointers 0x00080581 and 0x0008D3DD respectively;
- callsite 0x100DBA68 creates `log_task` with entry pointer 0x000C7249 (inverse-maps to source 0x100DB710), a 0x600-byte stack and an argument/priority value 9.

These prove that not every thread uses the indexed 48-slot wrapper. They do not establish the entrypoints of the four target tasks.

## 3. daemon_thread_task callback table

The task-index-34 entry at source 0x100958F4 is a daemon loop. It reads up to three callback pointers from BSS table 0x20005760 and invokes non-null callbacks. The loop includes a 5000 ms wait. A registration function at source 0x10095B48 inserts a callback into the first empty table slot; its direct caller at 0x100D6780 registers Thumb pointer 0x000C1A25, which inverse-maps to source 0x100D5EEC.

This is a background callback mechanism, not evidence that the four head-tracking/MTS tasks are created through this table. The callback's exact purpose remains unresolved.

## 4. MTS service loop and upload helper

The code at source 0x101885C8 (payload offset 0xF85C8) is an MTS service-loop candidate. It waits on event/queue helpers, examines event records, and dispatches through indirect handler tables whose literal base pointers are 0x002B4210 and 0x002B3EAC. These tables are outside the component-05 payload and their runtime contents are not recovered.

The routine at source 0x10188288 (payload offset 0xF8288) is an upload helper called by the service code at 0x1018850A, 0x10188566, 0x1018875C and 0x101887CA. This confirms it is used by the service loop; it is not proof that it is the entrypoint for a separate `mts_upload_data_task`.

No direct call from the disassembled MTS service loop to AudioCmdProcess at 0x101AB168 was found. However, because the loop dispatches through external indirect tables at 0x002B4210 and 0x002B3EAC, an indirect route cannot yet be ruled out. The MTS UART service task's actual task-create entrypoint is still unknown.

## 5. AT^HT response veneer and address-space collision

The AT^HT handler calls veneer 0x101CECB8. Its literal target is Thumb pointer 0x0008ACD5. The component-05 startup copy map places 0x0008ACD4 inside the copied component-05 code region; inverse mapping resolves it to source address 0x1009F19C (payload offset 0xF19C).

The source routine at 0x1009F19C wraps the stream writer at 0x1009F0D0. That writer uses a 0x400-byte buffer and OS queue/callback helpers. This is evidence of a component-05 internal response queue/output path. It is **not** proof of a physical UART, a Bluetooth channel, or the MTS transport.

Component09 also has its own code at numeric address 0x0008ACD4. That is a separate image/address-space collision; the AT^HT veneer must not be attributed to component09 merely because the numeric address overlaps.

## 6. Next steps

1. Trace the runtime initialization of indirect MTS handler tables at 0x002B4210 and 0x002B3EAC; determine whether any entry routes AT command input.
2. Find how task indices 15, 37, 44 and 47 obtain their entry pointers, including any non-indexed or cross-image task-create API.
3. Resolve the callback table used by the MTS service loop and map its event IDs to producers.
4. Trace the callback/queue behind 0x1009F0D0 to a concrete transport/device.
5. Keep AT^HT, AT^AUDIO, MTS UART, component09 FSB Debug UART, DSP IPC and Bluetooth output as separate paths until a direct edge is proven.
