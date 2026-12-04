# AT^TSENSOR and UART interface notes

## Component-05 command handler

The exact firmware archive was recovered and the component-05 payload SHA-256 matches the package table. The following command path is supported by the current component-05 disassembly:

- Component-05 load base: 0x10090000.
- SENSOR_CMD string: payload offset 0x605D0.
- AT^TSENSOR string: payload offset 0x605DB.
- Handler: payload offset 0xF8C4C; runtime Thumb pointer 0x10188C4D.
- Handler parses sensor_type, oper_type, then a third integer.
- Parser input terminator is CR; comma separates arguments.

Recorded read-only invocations:

~~~text
AT^TSENSOR=1,3,-1\r
AT^TSENSOR=2,3,-1\r
~~~

Expected data lines:

~~~text
^TSENSOR:1,"x,y,z"
^TSENSOR:2,"x,y,z"
~~~

Both branches format three signed 32-bit integers. The helper path has no identified unit conversion; physical scale and units remain unknown.

## Dispatch and object lookup

| Parameters | Helper payload offset | Runtime Thumb pointer | Object behavior |
|---|---:|---:|---|
| sensor_type=1, oper_type=3, arg=-1 | 0xF8B68 | 0x10188B69 | reads sensor object ID 2 |
| sensor_type=2, oper_type=3, arg=-1 | 0xF8A64 | 0x10188A65 | obtains objects 2 and 4; formats vector from object 4 |

The command handler and object lookup are static firmware facts. Do not label sensor_type 1/2 as accelerometer/gyroscope without validating the sensor-object registration/constructor mapping. The command itself is read-only; do not generalize this to other AT^TSENSOR parameter combinations.

## UART distinction — critical

Component 09 FSB Debug UART startup is now rechecked in the local disassembly:

- device/channel identifier: 4
- device path: /sss
- baud constant: 0x1C200 = 115200
- success log string: FSB|Debug uart init succ

This corrects an earlier provisional device-index-0 note.

The presence of component-05 task/service strings (mts_uart_service_task, mts_uart_service, mts_upload_data_task) does **not** prove MTS uses the component-09 FSB Debug UART. MTS device index, baud, framing, physical pads, I/O voltage and live response remain UNKNOWN.

Do not connect a USB-TTL adapter until actual pads, ground, I/O voltage and tolerance are independently established.

## Probe script

See tools/fbpro3_uart_probe.py. It sends only the two recorded read-only commands and parses the expected three-integer response. Its 115200 default is based on the FSB Debug UART observation only; it is not a proven MTS setting.
