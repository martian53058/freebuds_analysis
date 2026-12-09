#!/usr/bin/env python3
"""Offline Android H4 btsnoop ACL/L2CAP candidate audit; never transmits packets.

Only btsnoop version 1, datalink 1002 is supported. No device addresses or
unrelated application payloads are emitted. CRC-valid candidate frames are
not proof of a Pro 3 service, pose semantics, or control behavior.
"""
from __future__ import annotations

import argparse
import binascii
from collections import defaultdict
import json
import struct
from pathlib import Path

from receive_hvs_candidate import MAX_PAYLOAD, Parser
from hvs_control_fixture import decode_control

BTSNOOP_MAGIC = b"btsnoop\0"
RECORD_HEADER = struct.Struct(">IIIIQ")
MAX_RECORD_BYTES = 1 << 20
MAX_PENDING = 128
MAX_CHANNELS = 4096


def records(source, max_records: int):
    header = source.read(16)
    if len(header) != 16 or header[:8] != BTSNOOP_MAGIC or struct.unpack(">II", header[8:]) != (1, 1002):
        raise ValueError("unsupported btsnoop header (requires version 1 H4 datalink 1002)")
    for i in range(max_records):
        raw = source.read(RECORD_HEADER.size)
        if not raw:
            return
        if len(raw) != RECORD_HEADER.size:
            raise ValueError(f"truncated record header at {i + 1}")
        original, captured, flags, drops, timestamp = RECORD_HEADER.unpack(raw)
        if not 1 <= captured <= MAX_RECORD_BYTES or captured > original:
            raise ValueError(f"invalid captured length at record {i + 1}")
        packet = source.read(captured)
        if len(packet) != captured:
            raise ValueError(f"truncated packet at record {i + 1}")
        yield i + 1, timestamp, flags, drops, original != captured, packet
    if source.read(1):
        raise ValueError("record count limit exceeded; raise --max-records explicitly")


class ACLReassembler:
    """Join fragments only within one HCI handle and direction."""

    def __init__(self):
        self.pending = {}
        self.stats = defaultdict(int)
        self.generation = defaultdict(int)

    def reset(self):
        self.stats["abandoned_fragments"] += len(self.pending)
        self.pending.clear()

    def disconnect(self, handle):
        for key in list(self.pending):
            if key[0] == handle:
                self.stats["abandoned_fragments"] += 1
                del self.pending[key]
        self.generation[handle] += 1

    def feed(self, packet, direction):
        if len(packet) < 5 or packet[0] != 2:
            self.stats["bad_acl"] += 1
            self.reset()
            return None
        word, length = struct.unpack_from("<HH", packet, 1)
        handle, pb, broadcast = word & 0xfff, (word >> 12) & 3, word >> 14
        key = (handle, direction)
        if length != len(packet) - 5 or broadcast or handle > 0xeff:
            self.stats["bad_acl"] += 1
            self.pending.pop(key, None)
            return None
        data = packet[5:]
        if pb in (0, 2):
            if self.pending.pop(key, None) is not None:
                self.stats["abandoned_fragments"] += 1
            if len(data) < 4:
                self.stats["bad_l2cap_start"] += 1
                return None
            size, cid = struct.unpack_from("<HH", data)
            expected, payload = size, bytearray(data[4:])
        elif pb == 1:
            saved = self.pending.pop(key, None)
            if saved is None:
                self.stats["orphan_continuations"] += 1
                return None
            expected, cid, payload = saved
            payload.extend(data)
        else:
            self.stats["unsupported_pb"] += 1
            self.pending.pop(key, None)
            return None
        if len(payload) > expected:
            self.stats["bad_l2cap_length"] += 1
            return None
        if len(payload) < expected:
            if len(self.pending) >= MAX_PENDING:
                raise ValueError("pending ACL stream bound exceeded")
            self.pending[key] = (expected, cid, payload)
            return None
        self.stats["complete_l2cap"] += 1
        return handle, self.generation[handle], cid, bytes(payload)


def candidates(payload):
    """Search complete frames in one L2CAP payload, not arbitrary cross-PDU concatenation."""
    at = 0
    while (at := payload.find(b"\x5a", at)) >= 0:
        pos = at
        at += 1
        if len(payload) - pos < 8:
            continue
        n = int.from_bytes(payload[pos+1:pos+3], "big")
        end = pos + n + 5
        if not 3 <= n <= MAX_PAYLOAD or end > len(payload):
            continue
        frame = payload[pos:end]
        if binascii.crc_hqx(frame[:-2], 0) != int.from_bytes(frame[-2:], "big"):
            continue
        if frame[3] == 0 and frame[4:6] == b"\x2b\x58":
            try:
                result = decode_control(frame[4:-2])
            except ValueError:
                pass
            else:
                yield {"kind": "control", "offset_in_l2cap": pos, "candidate": result}
                at = end
                continue
        for pose in Parser().feed(frame):
            yield {"kind": "pose", "offset_in_l2cap": pos, "candidate": pose}
            at = end


def analyze(source, *, handle_filter=None, cid_filter=None, max_records=500000, max_events=10000):
    reassembler = ACLReassembler()
    channels = {}
    stats = defaultdict(int)
    events = []
    first = last = previous_drops = None
    for index, ts, flags, drops, truncated, packet in records(source, max_records):
        stats["records"] += 1
        if first is None:
            first = ts
        if last is not None and ts < last:
            stats["timestamp_regressions"] += 1
        last = ts
        if previous_drops is not None and previous_drops != drops:
            stats["drop_counter_changes"] += 1
            reassembler.reset()
        previous_drops = drops
        if truncated:
            stats["truncated_records"] += 1
            reassembler.reset()
            continue
        if packet[0] == 4:
            # Disconnection Complete, four parameter bytes, success only.
            if len(packet) == 7 and packet[1:4] == b"\x05\x04\x00":
                reassembler.disconnect(int.from_bytes(packet[4:6], "little") & 0xfff)
            continue
        if packet[0] != 2:
            continue
        stats["acl_records"] += 1
        direction = "controller_to_host" if flags & 1 else "host_to_controller"
        pdu = reassembler.feed(packet, direction)
        if pdu is None:
            continue
        handle, generation, cid, payload = pdu
        if (handle_filter is not None and handle != handle_filter) or (cid_filter is not None and cid != cid_filter):
            continue
        key = (handle, generation, direction, cid)
        elapsed = (ts - first) / 1_000_000
        if key not in channels and len(channels) >= MAX_CHANNELS:
            raise ValueError("distinct channel bound exceeded")
        row = channels.setdefault(key, {"handle": handle, "generation": generation,
            "direction": direction, "cid": cid, "pdus": 0, "payload_bytes": 0,
            "pose_candidates": 0, "control_candidates": 0, "first_seconds": elapsed})
        row["pdus"] += 1
        row["payload_bytes"] += len(payload)
        row["last_seconds"] = elapsed
        for result in candidates(payload):
            row[result["kind"] + "_candidates"] += 1
            if len(events) < max_events:
                events.append({"record": index, "seconds": elapsed, "handle": handle,
                    "generation": generation, "direction": direction, "cid": cid, **result})
            else:
                stats["omitted_candidate_events"] += 1
    stats["incomplete_l2cap_at_eof"] = len(reassembler.pending)
    return {"scope": "offline candidate audit only; hardware semantics, service and axes unverified",
            "limitations": ["H4 btsnoop only", "L2CAP PDUs reconstructed from ACL fragments",
                "no SDP/RFCOMM/ATT/ERTM or cross-L2CAP application reassembly",
                "candidate timestamps are final ACL fragment times relative to first capture record",
                "handle reuse separated only when successful disconnection is captured",
                "no MAC address or unrelated payloads emitted; original log remains sensitive"],
            "stats": dict(stats), "acl_stats": dict(reassembler.stats),
            "channels": [channels[k] for k in sorted(channels)], "candidate_events": events}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("capture", type=Path)
    parser.add_argument("--handle", type=lambda v: int(v, 0), help="HCI handle identified independently, e.g. 0x0040")
    parser.add_argument("--cid", type=lambda v: int(v, 0), help="direction-specific L2CAP CID")
    parser.add_argument("--max-records", type=int, default=500000)
    parser.add_argument("--max-events", type=int, default=10000)
    args = parser.parse_args()
    if not 1 <= args.max_records <= 5000000 or not 0 <= args.max_events <= 100000:
        parser.error("invalid record/event bound")
    if args.handle is not None and not 0 <= args.handle <= 0xeff:
        parser.error("invalid HCI handle")
    if args.cid is not None and not 0 <= args.cid <= 0xffff:
        parser.error("invalid L2CAP CID")
    try:
        with args.capture.open("rb") as source:
            report = analyze(source, handle_filter=args.handle, cid_filter=args.cid,
                             max_records=args.max_records, max_events=args.max_events)
    except (ValueError, OSError) as exc:
        parser.exit(2, f"capture error: {exc}\n")
    print(json.dumps(report, indent=2, allow_nan=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
