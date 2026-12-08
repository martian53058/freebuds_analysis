# Research checkpoint — 2026-12-05: AT response output path and cross-component sensor callback

**Superseded cross-image attribution (2026-12-09):** 0x2032 is strongly inferred HCI LE Set PHY in component03. The earlier component03-to-component05 sensor edge is withdrawn. See the latest class3/commu report in research/2026-12-09-class3-commu-and-component03-correction.md. Historical text follows.


## Address-space correction for the response veneers

Component 05 startup copies source 0x10094650 to destination 0x00080188, length 0x52AB8. Therefore the literal targets in the component-05 veneer table must be resolved against this copy mapping, not against component 09.

| Veneer source | Thumb target pointer | Target code address | Copy-derived source address | Payload offset |
|---|---:|---:|---:|---:|
| 0x101CE678 | 0x0008502D | 0x0008502C | 0x100994F4 | 0x94F4 |
| 0x101CECB8 | 0x0008ACD5 | 0x0008ACD4 | 0x1009F19C | 0xF19C |

The earlier interpretation of these targets as component-09 functions is withdrawn. The little-endian literals are 0x0008502D and 0x0008ACD5; they point into component-05's copied code region.

## AT^HT response output path

The `AT^HT` handler at source 0x101AAB6C sends its generic OK/ERROR response through veneer 0x101CECB8. That veneer enters copied code at 0x0008ACD4, corresponding to source function 0x1009F19C.

Static call chain:

~~~text
AT^HT handler 0x101AAB6C
    |
    v
veneer 0x101CECB8
    |
    v
copied helper 0x0008ACD4 / source 0x1009F19C
    |  obtains string length
    v
chunked writer 0x1009F0D0
    |
    v
output sink 0x1009EFF4
    |
    +--> reads selector at RAM 0x2000112C
    |
    +--> reads callback table at RAM 0x20006138
          selector 0xAA..0xAC indexes callback slots
~~~

A registration helper at source 0x1009EEDC stores callback pointers into the table at 0x20006138 for selector values 0xAA..0xAC.

## Channel 0xAA callback and commu_task

A task initialization path at source 0x100956E6 registers:
- selector: 0xAA;
- callback Thumb pointer: 0x00080EE5;
- callback code address: 0x00080EE4;
- source-image mapping of callback code: 0x100953AC.

Immediately afterward, at 0x100956FA, it creates task index 2 with entry Thumb pointer 0x00080F5D (code at 0x00080F5C), which matches the `commu_task` metadata/stack-table row.

The callback at source 0x100953AC:
1. copies a six-byte header template from RAM 0x20005520;
2. sets header byte 1 to 1;
3. writes the payload length to header bytes 4–5;
4. appends the payload at offset 6;
5. calls packet router 0x100952C0 with total length payload_length + 6.

The first header byte is inherited from the runtime template at 0x20005520. Its value and the active selector in 0x2000112C have not been recovered. Therefore the exact runtime route for the AT^HT response remains unknown.

The packet router 0x100952C0 branches on the first header byte. One path for type 6 calls veneer 0x100E6F40, which targets source 0x1013FCD8 and constructs a 16-byte internal message before calling 0x10140146. The meaning of this message ID and its final consumer are unresolved. Do not claim this is a Bluetooth/Spp packet without tracing the receiving endpoint.

## Manufacture task distinction

The function at source 0x1009F5CC maps through the copy table to destination 0x0008B104, Thumb pointer 0x0008B105. This is the already-confirmed task index 9 `manufacture_task`, created at callsite 0x1009F75A. It waits on queue 9 and processes message selector values 0xAA, 0xAB and 0xAC.

This function must not be labelled `mts_uart_service_task`. The earlier temptation to equate its 0xAA/AB/AC selector handling with MTS UART is not supported.

## Cross-component sensor callback table

Component 03 contains a static message/callback table at payload offset 0x92CE8. The record for message ID 0x2032 contains two callback pointers:
- 0x000CFEDD (code address 0x000CFEDC);
- 0x000CF489 (code address 0x000CF488).

Using component 05's startup copy map, 0x000CF488 corresponds to source function 0x100E3950 (payload offset 0x53950). This function accepts a data pointer and scalar parameters, updates sensor history, uses VFP operations, and calls the filter at 0x100E3F14 plus quaternion helpers.

This is a strong static cross-component link between component 03 message ID 0x2032 and component-05 sensor ingestion/processing. The precise semantic name of message 0x2032 and the role of the second callback remain unconfirmed. The callback table is not evidence that 0x100E3950 is an RTOS task entrypoint.

## Component 03 SPP leads

Component 03 contains strings and code associated with:
- `SppSvrStart`;
- `Tws_Open_Spp_Server`;
- `Tws_Open_Spp_Client`;
- `recvBthDataTask`;
- `Serial Port`.

The `Tws_Open_Spp_Server` wrapper calls a common helper with two callback-like pointers and a 0x500 size/attribute value. `Tws_Open_Spp_Client` has a direct caller. These findings establish that an SPP-related subsystem exists in component 03, but no direct data-flow edge has been found from its receive callback to the component-05 top-level AT parser or `AT^HT` handler. SPP is a transport lead only, not the proven external AT ingress.

## Conclusions

Confirmed statically:
- AT^HT responses use a generic output writer in component 05, not a direct component-09 UART function.
- The writer selects an output callback using a runtime selector and a callback table.
- commu_task registers a channel-0xAA callback that wraps payloads in a six-byte message header.
- component 03 message ID 0x2032 has a callback into the component-05 sensor-ingestion function at 0x100E3950.
- manufacture_task at 0x1009F5CC is task index 9, not the MTS UART service task.

Still unknown:
- runtime selector value in 0x2000112C;
- runtime contents of the header template at 0x20005520;
- final transport/consumer for the channel-0xAA output;
- whether component03 SPP receives AT command strings;
- whether the MTS UART service is active and how it is created;
- final phone-facing orientation packet and its consumer.
