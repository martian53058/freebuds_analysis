# AT^TSENSOR and UART interface notes

**Status:** inherited static-analysis findings; physical interface and live hardware behavior are unverified.

## Component-05 command handler
Historical findings:
- Component-05 load base reported as 0x10090000.
- SENSOR_CMD string at payload offset 0x605D0.
- AT^TSENSOR string at payload offset 0x605DB.
- Handler Thumb pointer 0x10188C4D; reported payload offset 0xF8C4C.
- Handler parses sensor_type, oper_type, then a third integer.
- Input terminator reported as CR; comma separates arguments.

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

Both are reported as three signed 32-bit integers. The helper path has no identified unit conversion; physical scale and units are unknown.

## Historical dispatch summary

| Parameters | Reported helper | Payload offset | Historical behavior |
|---|---|---:|---|
| sensor_type=1, oper_type=3, arg=-1 | 0x10188B68 | 0xF8B68 | Reads sensor object ID 2 and formats three integers |
| sensor_type=2, oper_type=3, arg=-1 | 0x10188A64 | 0xF8A64 | Obtains objects 2 and 4; formats vector from object 4 |

Do not assume sensor type 1/2 means accelerometer/gyroscope until object constructors and registration table prove the mapping.

## UART distinction — critical
A separate component-09 startup/FSB path reportedly initializes a Debug UART with device index 0 and baud 115200.

The firmware reportedly also contains task/service strings mts_uart_service_task, mts_uart_service, and MTS upload-task names. This does **not** prove MTS uses the same UART device or baud. No physical pads, pinout, I/O voltage, or live MTS UART response has been established.

Do not connect a 3.3 V or 5 V USB-TTL adapter based only on software notes. Establish ground, pads, signal voltage and tolerance using reliable board evidence and measurement first.

## Probe script
See tools/fbpro3_uart_probe.py. It formats the two recorded read-only commands and parses the expected three-integer response. Default 115200 is a first test setting based on the FSB Debug UART observation, not a proven MTS setting.

Host-side tests do not establish that the command is reachable over a physical UART.
