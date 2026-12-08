"""Bounded receive-only PC harness for a related-model 0x5A envelope hypothesis.

No command transmission, pairing, firmware changes, or forced session setup.
The Pro 3 endpoint/framing and semantic field order still require capture.
"""
import argparse
import binascii
import json
import re
import socket
import sys
import time
from pathlib import Path
from decode_hvs_pose_body import decode
from decode_hvs_internal_envelope import decode_envelope

MAX_PAYLOAD = 4096

def frame_fixture(body):
    """Build a synthetic related-model envelope for offline tests only."""
    if not 2 <= len(body) <= MAX_PAYLOAD-1:
        raise ValueError("body length outside fixture bounds")
    payload = b"\0" + body
    raw = b"\x5a" + len(payload).to_bytes(2, "big") + payload
    return raw + binascii.crc_hqx(raw, 0).to_bytes(2, "big")

class Parser:
    def __init__(self):
        self.buf = bytearray()
        self.bad_crc = self.bad_length = self.discarded = self.other = self.invalid_pose = 0
        self.valid_frames = self.pose_frames = 0

    def feed(self, chunk):
        # Split caller input so the buffer is bounded even for large file chunks.
        for i in range(0, len(chunk), 4096):
            self.buf.extend(chunk[i:i+4096])
            while self.buf:
                start = self.buf.find(b"\x5a")
                if start < 0:
                    self.discarded += len(self.buf)
                    self.buf.clear()
                    break
                if start:
                    self.discarded += start
                    del self.buf[:start]
                if len(self.buf) < 3:
                    break
                n = int.from_bytes(self.buf[1:3], "big")
                if not 3 <= n <= MAX_PAYLOAD:
                    self.bad_length += 1
                    del self.buf[0]
                    continue
                total = n + 5
                if len(self.buf) < total:
                    break
                f = bytes(self.buf[:total])
                if binascii.crc_hqx(f[:-2], 0) != int.from_bytes(f[-2:], "big"):
                    self.bad_crc += 1
                    del self.buf[0]
                    continue
                del self.buf[:total]
                self.valid_frames += 1
                try:
                    if f[3] == 0 and f[4:6] == b"\x2b\x59":
                        result = decode(f[4:-2])
                        result["framing"] = "related-model direct TLV candidate"
                    elif not f[3] & 2 and f[5:7] in (b"\x83\x00",b"\x83\x07"):
                        envelope = decode_envelope(f[7:-2])
                        result = envelope["pose"]
                        result["framing"] = "component05 nested commu candidate"
                        result["sequence"] = f[4]
                        result["message_id"] = int.from_bytes(f[5:7],"big")
                        result["internal_header_hex"] = envelope["header_hex"]
                    else:
                        self.other += 1
                        continue
                except ValueError:
                    self.invalid_pose += 1
                    continue
                self.pose_frames += 1
                result["scope"] = "CRC-validated candidate; physical route and pose semantics require Pro 3 capture verification"
                yield result

    def stats(self):
        return dict(valid_frames=self.valid_frames, pose_frames=self.pose_frames,
                    other=self.other, invalid_pose=self.invalid_pose, bad_crc=self.bad_crc,
                    bad_length=self.bad_length, discarded=self.discarded,
                    trailing_bytes=len(self.buf))

def receive(sock, parser, seconds, emit, raw_sink=None):
    """Read only; absolute deadline remains bounded even under continuous traffic."""
    if seconds <= 0:
        raise ValueError("seconds must be positive")
    deadline = time.monotonic() + seconds
    while True:
        remaining = deadline - time.monotonic()
        if remaining <= 0:
            break
        sock.settimeout(min(1.0, remaining))
        try:
            chunk = sock.recv(4096)
        except socket.timeout:
            continue
        if not chunk:
            break
        if raw_sink is not None:
            raw_sink.write(chunk)
        for row in parser.feed(chunk):
            emit(row)
    return parser.stats()

def main():
    p = argparse.ArgumentParser(description=__doc__)
    modes = p.add_mutually_exclusive_group(required=True)
    modes.add_argument("--file", type=Path, help="raw RFCOMM application bytes, not PCAP/HCI")
    modes.add_argument("--rfcomm", nargs=2, metavar=("MAC","CHANNEL"), help="already-paired device and independently discovered channel")
    p.add_argument("--seconds", type=float, default=30)
    p.add_argument("--save-raw", type=Path, help="explicitly save received RFCOMM bytes locally; file must not exist")
    args = p.parse_args()
    if not 0 < args.seconds <= 300:
        p.error("--seconds must be in (0, 300]")
    if args.save_raw and not args.rfcomm:
        p.error("--save-raw requires --rfcomm")
    parser = Parser()
    def emit(row):
        print(json.dumps(row, allow_nan=False), flush=True)
    if args.file:
        with args.file.open("rb") as stream:
            for chunk in iter(lambda: stream.read(4096), b""):
                for row in parser.feed(chunk):
                    emit(row)
    else:
        mac, channel = args.rfcomm
        if not re.fullmatch(r"(?:[0-9a-fA-F]{2}:){5}[0-9a-fA-F]{2}", mac):
            p.error("invalid MAC")
        try:
            channel = int(channel)
        except ValueError:
            p.error("integer RFCOMM channel required")
        if not 1 <= channel <= 30:
            p.error("RFCOMM channel must be 1..30, from independent SDP discovery")
        if not hasattr(socket,"AF_BLUETOOTH") or not hasattr(socket,"BTPROTO_RFCOMM"):
            p.error("platform lacks Python Bluetooth RFCOMM sockets (use Linux/BlueZ or file replay)")
        with socket.socket(socket.AF_BLUETOOTH,socket.SOCK_STREAM,socket.BTPROTO_RFCOMM) as sock:
            sock.settimeout(min(10,args.seconds))
            sock.connect((mac,channel))
            if args.save_raw:
                with args.save_raw.open("xb") as sink:
                    receive(sock, parser, args.seconds, emit, sink)
            else:
                receive(sock, parser, args.seconds, emit)
    print(json.dumps(parser.stats()), file=sys.stderr)
    return 0 if parser.pose_frames else 2
if __name__ == "__main__":
    sys.exit(main())
