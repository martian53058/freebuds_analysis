# AT commands and UART interface notes

## AT^TSENSOR — raw sensor read candidate

Component 05 contains the `SENSOR_CMD` group and `AT^TSENSOR` command registration.

- command group string: payload offset 0x605D0;
- command string: payload offset 0x605DB;
- handler: payload offset 0xF8C4C; Thumb pointer 0x10188C4D;
- helper 1: payload offset 0xF8B68; helper 2: payload offset 0xF8A64.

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

Both branches format three signed 32-bit integers. Their physical units, scaling and sensor-object mapping still require validation. This command reads sensor vectors; it does not by itself enable head tracking or return the predicted orientation.

## AT^HT — new head-tracking control candidate

Component 05 also registers an `AUDIO_AT_CMDS` group. Its `AT^HT` entry is at payload offset 0x95130 and points to handler Thumb pointer 0x101AAB6D (instruction address 0x101AAB6C).

The handler's first-pass disassembly shows:
- non-null input validation;
- parser/helper call at 0x101CE718;
- branch on a 0/1 result;
- a three-byte `[1,0,0]` state record on the value-1 path, passed to helper 0x101C03C8;
- helper 0x101C042C on the value-0 path;
- generic ERROR/OK response strings.

**No command syntax is published as a working invocation yet.** The accepted parameter format, meaning of 0/1, state/property key, persistence, and whether it truly controls head tracking are still unresolved. Do not try guessed parameters on hardware.

## UART distinction — critical

Component 09 FSB Debug UART startup uses:
- device/channel ID 4;
- device path `/sss`;
- baud constant 0x1C200 = 115200.

This does not prove that the MTS UART service in component 05 uses the same device or baud. MTS device index, baud, framing, physical pads, I/O voltage and live response remain UNKNOWN.

Do not connect a USB-TTL adapter until actual pads, ground, I/O voltage and tolerance are independently established.

## Probe script

See `tools/fbpro3_uart_probe.py`. It sends only the two recorded read-only AT^TSENSOR commands. It is not a probe for AT^HT and must not be used to infer that AT^HT is reachable over the same UART.
