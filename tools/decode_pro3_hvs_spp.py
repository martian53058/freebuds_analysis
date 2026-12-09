#!/usr/bin/env python3
"""Read-only decoder for FreeBuds Pro 3 RFCOMM/SPP application frames.

No Bluetooth connection or write operation is implemented. The parser expects
the Pro 3 framing: 5A, uint16 big-endian length, flags=00, group, command,
TLVs, CRC16/XMODEM (big-endian).
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

try:
    from .decode_hvs_pose_body import decode as decode_pose_body
except ImportError:  # direct script execution from tools/
    from decode_hvs_pose_body import decode as decode_pose_body

MAX_FRAME_LENGTH = 8192


def crc16_xmodem(data: bytes) -> int:
    crc = 0
    for byte in data:
        crc ^= byte << 8
        for _ in range(8):
            crc = ((crc << 1) ^ 0x1021) & 0xFFFF if crc & 0x8000 else (crc << 1) & 0xFFFF
    return crc


def parse_tlvs(data: bytes) -> dict[int, bytes]:
    fields = {}
    offset = 0
    while offset < len(data):
        if offset + 2 > len(data):
            raise ValueError("truncated TLV header")
        tag, length = data[offset], data[offset + 1]
        start, end = offset + 2, offset + 2 + length
        if end > len(data):
            raise ValueError("TLV length exceeds command body")
        if tag in fields:
            raise ValueError(f"duplicate TLV tag 0x{tag:02x}")
        fields[tag] = data[start:end]
        offset = end
    return fields


def decode_frame(frame: bytes) -> dict:
    if len(frame) < 8 or frame[0] != 0x5a or frame[3] != 0:
        raise ValueError("not a Pro 3 SPP frame")
    payload_length = int.from_bytes(frame[1:3], "big")
    if len(frame) != 5 + payload_length:
        raise ValueError("frame length mismatch")
    expected_crc = int.from_bytes(frame[-2:], "big")
    actual_crc = crc16_xmodem(frame[:-2])
    if expected_crc != actual_crc:
        raise ValueError("CRC16/XMODEM mismatch")
    group, command = frame[4], frame[5]
    fields = parse_tlvs(frame[6:-2])
    result = {
        "group": group,
        "command": command,
        "flags": frame[3],
        "payload_length": payload_length,
        "raw_hex": frame.hex(),
        "tlvs": {f"0x{k:02x}": v.hex() for k, v in fields.items()},
        "crc16_xmodem": f"0x{actual_crc:04x}",
    }
    if group == 0x2b and command == 0x59:
        result.update(decode_pose_body(frame[4:-2]))
        result["transport_semantics"] = "static candidate; live SPP pose capture not yet verified"
    elif group == 0x2b and command == 0x58:
        if 1 in fields and len(fields[1]) == 1 and fields[1][0] in (0, 1):
            result["hvs_control_value"] = fields[1][0]
            result["hvs_control_interpretation"] = "0=disable, 1=enable (static handler inference)"
        if 2 in fields and len(fields[2]) == 1:
            result["hvs_ack_status_raw"] = fields[2][0]
            result["hvs_ack_status_meaning"] = {0: "handler accepted; task/stream gates still apply", 1: "global state rejected", 2: "active saved-session ownership conflict"}.get(fields[2][0], "unknown raw status")
    elif group == 0x2b and command == 0xa7:
        if 1 in fields and len(fields[1]) == 1:
            result["hvs_restore_value_raw"] = fields[1][0]
            result["interpretation"] = "desired/restore flag candidate; not immediate runtime enable"
    elif group == 0x2b and command == 0x5a:
        result["fixed_status_fields"] = {
            f"tag_{tag}": value[0] if len(value) == 1 else None
            for tag, value in fields.items()
        }
        result["field_semantics"] = "unknown"
    return result


class Pro3SppParser:
    def __init__(self):
        self.buffer = bytearray()
        self.stats = {
            "valid_frames": 0,
            "bad_length": 0,
            "bad_crc": 0,
            "invalid_tlv_or_body": 0,
            "discarded_bytes": 0,
        }

    def feed(self, chunk: bytes):
        self.buffer.extend(chunk)
        while self.buffer:
            start = self.buffer.find(b"\x5a")
            if start < 0:
                keep = 1 if self.buffer[-1] == 0x5a else 0
                discard = len(self.buffer) - keep
                self.stats["discarded_bytes"] += discard
                if discard:
                    del self.buffer[:discard]
                break
            if start:
                self.stats["discarded_bytes"] += start
                del self.buffer[:start]
            if len(self.buffer) < 4:
                break
            payload_length = int.from_bytes(self.buffer[1:3], "big")
            if self.buffer[3] != 0 or not 3 <= payload_length <= MAX_FRAME_LENGTH:
                self.stats["bad_length"] += 1
                del self.buffer[0]
                continue
            total = 5 + payload_length
            if len(self.buffer) < total:
                break
            frame = bytes(self.buffer[:total])
            if int.from_bytes(frame[-2:], "big") != crc16_xmodem(frame[:-2]):
                self.stats["bad_crc"] += 1
                del self.buffer[0]
                continue
            del self.buffer[:total]
            try:
                result = decode_frame(frame)
            except ValueError:
                self.stats["invalid_tlv_or_body"] += 1
                continue
            self.stats["valid_frames"] += 1
            yield result

    def finish(self):
        stats = dict(self.stats)
        stats["trailing_bytes"] = len(self.buffer)
        return stats


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("capture", type=Path, help="raw RFCOMM application bytes, not HCI btsnoop")
    args = parser.parse_args()
    decoder = Pro3SppParser()
    with args.capture.open("rb") as stream:
        for chunk in iter(lambda: stream.read(4096), b""):
            for row in decoder.feed(chunk):
                print(json.dumps(row, allow_nan=False), flush=True)
    print(json.dumps(decoder.finish()), flush=True)


if __name__ == "__main__":
    main()
