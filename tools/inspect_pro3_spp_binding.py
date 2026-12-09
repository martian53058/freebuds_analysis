#!/usr/bin/env python3
"""Verify Pro3 SDP and the shared ANC/HVS firmware routing using pinned inputs."""
import argparse
import hashlib
import json
import struct
from pathlib import Path
import capstone
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB

HASH03 = "3d3fc4277f50de92d7c9945e583cd06d7d1fe3efb502cde02c72b52bc5b1a3b7"
HASH05 = "7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9"
BASE = 0x10090000
WINDOWS = {
    "dispatch": (0x10160C88, 0x80),
    "anc_state": (0x1015E860, 0x82),
    "hvs_ack": (0x101642C0, 0x7C),
    "hvs_capability_candidate": (0x10164904, 0x90),
    "field_builder": (0x10160F4C, 0x58),
    "body_builder": (0x10160FA4, 0x92),
    "generic_reply": (0x1015DBAC, 0xB6),
    "queue_41_send": (0x10150344, 0x9E),
    "queue_41_recv": (0x101502E0, 0x58),
    "queue_41_route": (0x10150120, 0x190),
    "hvs_pose": (0x10163E64, 0x8A),
    "hvs_route": (0x10163CC4, 0x16C),
}
# Specific instruction boundaries obtained by disassembling the verified image.
ANCHORS = {
    0x1015E88E: ("movs", "r1, #0x2a"),
    0x1015E892: ("movs", "r0, #0x2b"),
    0x1015E89A: ("bl", "#0x10160fa4"),
    0x1015E8D2: ("bl", "#0x1015dbac"),
    0x101642F8: ("movs", "r1, #0x58"),
    0x101642FC: ("movs", "r0, #0x2b"),
    0x10164304: ("bl", "#0x10160fa4"),
    0x1016432C: ("bl", "#0x1015dbac"),
    0x10164938: ("movs", "r1, #0x5a"),
    0x1016493A: ("movs", "r0, #0x2b"),
    0x1016495E: ("bl", "#0x10160fa4"),
    0x10164986: ("bl", "#0x1015dbac"),
    0x1015DC52: ("bl", "#0x10150344"),
    0x101503BC: ("movs", "r0, #0x29"),
    0x101503C4: ("bl", "#0x101ce768"),
    0x101502F8: ("movs", "r0, #0x29"),
    0x1015031E: ("bl", "#0x10150120"),
    0x1015028E: ("bl", "#0x1014d12c"),
    0x101502A4: ("bl", "#0x1014d12c"),
    0x10163EB2: ("movs", "r1, #0x59"),
    0x10163EB4: ("movs", "r0, #0x2b"),
    0x10163EC4: ("bl", "#0x10160fa4"),
    0x10163EDC: ("bl", "#0x10163cc4"),
    0x10163E04: ("bl", "#0x1014d12c"),
}

def digest(b):
    return hashlib.sha256(b).hexdigest()

def parse_spp_record(b):
    """Read the explicitly stored big-endian attribute ID/size records."""
    p = 0x31441
    attrs = {}
    for expected in (0, 1, 4, 5, 6, 9):
        if p + 4 > len(b):
            raise ValueError("truncated SDP record")
        attr, size = struct.unpack_from(">HH", b, p)
        p += 4
        if attr != expected or size > len(b) - p:
            raise ValueError("unexpected SDP attribute")
        attrs[attr] = b[p:p+size]
        p += size
    if attrs[1] != bytes.fromhex("3503191101"):
        raise ValueError("not SerialPort service class")
    protocol = attrs[4]
    if len(protocol) != 14 or protocol[:-1] != bytes.fromhex("350c3503190100350519000308"):
        raise ValueError("unexpected protocol sequence")
    if not 1 <= protocol[-1] <= 30:
        raise ValueError("invalid RFCOMM channel")
    return {
        "record_payload_offset": "0x31441",
        "end_exclusive": hex(p),
        "service_uuid": "00001101-0000-1000-8000-00805f9b34fb",
        "rfcomm_channel": protocol[-1],
        "attributes_hex": {hex(k): v.hex() for k, v in attrs.items()},
        "scope": "static record; live registration and forwarding not demonstrated",
    }

def inspect(c03, c05, asm_dir=None):
    if digest(c03) != HASH03 or digest(c05) != HASH05:
        raise ValueError("source hash mismatch")
    sdp = parse_spp_record(c03)
    md = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
    table = {}
    for i in range(69):
        p = 0x67D48 + i * 8
        cmd, ptr = struct.unpack_from("<II", c05, p)
        if cmd in (0x2A, 0x58, 0x5A):
            table[hex(cmd)] = {"offset": hex(p), "thumb_pointer": hex(ptr)}
    expected = {"0x2a": "0x1015e861", "0x58": "0x101643d1", "0x5a": "0x10164905"}
    if {k:v["thumb_pointer"] for k,v in table.items()} != expected:
        raise ValueError("command table mismatch")
    checks = {}
    for address, (mnemonic, operands) in ANCHORS.items():
        offset = address - BASE
        i = next(md.disasm(c05[offset:offset+4], address, count=1))
        if (i.mnemonic, i.op_str) != (mnemonic, operands):
            raise ValueError(f"anchor mismatch at {address:#x}: {i.mnemonic} {i.op_str}")
        checks[hex(address)] = {"bytes": i.bytes.hex(), "mnemonic": i.mnemonic, "operands": i.op_str}
    if asm_dir:
        asm_dir.mkdir(parents=True, exist_ok=True)
        for name,(addr,size) in WINDOWS.items():
            insns = md.disasm(c05[addr-BASE:addr-BASE+size], addr)
            (asm_dir / (name + ".asm")).write_text(
                "".join(f"{i.address:08x} {i.bytes.hex():8} {i.mnemonic:8} {i.op_str}\n" for i in insns),
                encoding="utf-8")
    return {"source": {"component03_sha256": HASH03, "component05_sha256": HASH05},
            "capstone": capstone.__version__, "sdp": sdp, "command_table": table,
            "anchors": checks, "hvs_5a_body_candidate_hex": "2b5a010101020101030101",
            "scope": "static; no real headset or HVS on-air observation"}

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--component03", type=Path, default=Path("firmware/components/component_03.bin"))
    parser.add_argument("--component05", type=Path, default=Path("firmware/components/component_05.bin"))
    parser.add_argument("--asm-dir", type=Path)
    args = parser.parse_args()
    print(json.dumps(inspect(args.component03.read_bytes(), args.component05.read_bytes(), args.asm_dir), indent=2))
if __name__ == "__main__":
    main()
