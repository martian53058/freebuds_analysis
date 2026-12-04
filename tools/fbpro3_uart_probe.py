#!/usr/bin/env python3
"""Read FreeBuds Pro 3 sensor vectors using historically identified AT^TSENSOR commands.

WARNING: 115200 is reported for component-09 FSB Debug UART only. MTS routing,
physical pads, voltage and live hardware behavior are unverified. Identify ground,
pads and I/O voltage before wiring. Only the two recorded read-only commands are sent.
"""
from __future__ import annotations
import argparse
import re
import sys
import time
from dataclasses import dataclass

try:
    import serial
except ImportError:
    serial = None

RESPONSE = re.compile(rb'^\\^TSENSOR:([12]),"(-?\\d+),(-?\\d+),(-?\\d+)"$')
COMMANDS = {
    "sensor_type_1": b"AT^TSENSOR=1,3,-1\\r",
    "sensor_type_2": b"AT^TSENSOR=2,3,-1\\r",
}

@dataclass(frozen=True)
class Sample:
    sensor_type: int
    x: int
    y: int
    z: int

def parse_line(raw: bytes) -> Sample | None:
    match = RESPONSE.fullmatch(raw.strip())
    if not match:
        return None
    return Sample(*(int(part) for part in match.groups()))

def read_response(port, expected_type: int, timeout: float) -> Sample | None:
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        raw = port.readline()
        if not raw:
            continue
        line = raw.strip()
        if not line:
            continue
        print("RX:", line.decode("ascii", "replace"))
        sample = parse_line(line)
        if sample is not None:
            if sample.sensor_type == expected_type:
                return sample
            continue
        if line == b"ERROR":
            raise RuntimeError("Device returned ERROR; interface/mode/route may be wrong")
    return None

def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Read two historically identified FreeBuds sensor vectors")
    parser.add_argument("--port", required=True, help="serial port, e.g. COM5 or /dev/ttyUSB0")
    parser.add_argument("--baud", type=int, default=115200,
                        help="115200 is reported for FSB Debug UART; MTS baud is unverified")
    parser.add_argument("--timeout", type=float, default=2.0)
    parser.add_argument("--dry-run", action="store_true")
    return parser

def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    for name, command in COMMANDS.items():
        print(f"TX {name}:", command.decode("ascii").rstrip())
    if args.dry_run:
        return 0
    if serial is None:
        print("Missing dependency: python -m pip install pyserial", file=sys.stderr)
        return 2
    with serial.Serial(args.port, args.baud, bytesize=serial.EIGHTBITS,
                       parity=serial.PARITY_NONE, stopbits=serial.STOPBITS_ONE,
                       timeout=0.15, write_timeout=1.0) as port:
        port.reset_input_buffer()
        for name, command in COMMANDS.items():
            expected = 1 if name == "sensor_type_1" else 2
            print(f"\\n--- {name} ---")
            port.write(command)
            port.flush()
            sample = read_response(port, expected, args.timeout)
            if sample is None:
                print("No matching response; this does not prove the command is unsupported.")
            else:
                print(f"sensor_type={sample.sensor_type}: x={sample.x}, y={sample.y}, z={sample.z} (integer units; scale and mapping unverified)")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
