"""Verify the recorded component-05 rotation checkpoint against exact firmware bytes."""
import argparse
import hashlib
import json
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "analysis/component05/rotation-task-path.json"

def verify(raw, checkpoint):
    src = checkpoint["input"]
    if len(raw) != src["size"] or hashlib.sha256(raw).hexdigest() != src["sha256"]:
        raise ValueError("component 05 size/hash mismatch")
    base = int(src["source_base"], 16)
    def read(address, count):
        start = int(address, 16) - base
        if start < 0 or start + count > len(raw):
            raise ValueError("address outside image: " + address)
        return raw[start:start + count]
    for item in checkpoint["anchors"]:
        expected = bytes.fromhex(item["hex"])
        if read(item["address"], len(expected)) != expected:
            raise ValueError("instruction anchor mismatch: " + item["address"])
    for item in checkpoint["words"]:
        if struct.unpack("<I", read(item["source_address"], 4))[0] != int(item["value"], 16):
            raise ValueError("word mismatch: " + item["source_address"])
    desc = checkpoint["descriptor"]
    d = int(desc["source_address"], 16)
    name = desc["name"].encode() + b"\0"
    if struct.unpack("<I", read(hex(d), 4))[0] != int(desc["name_address"], 16):
        raise ValueError("descriptor name pointer mismatch")
    if read(desc["name_address"], len(name)) != name:
        raise ValueError("descriptor name mismatch")
    mapping = checkpoint["copy_map"]
    start, dest, length = (int(mapping[k], 16) for k in ("source", "destination", "length"))
    for item in desc["callbacks"]:
        pointer = struct.unpack("<I", read(hex(d + int(item["field"], 16)), 4))[0]
        code = pointer & ~1
        if not pointer & 1 or not dest <= code < dest + length:
            raise ValueError("invalid copied Thumb pointer")
        if pointer != int(item["thumb_pointer"], 16) or start + code - dest != int(item["source_address"], 16):
            raise ValueError("callback mapping mismatch")
    return len(checkpoint["anchors"]), len(desc["callbacks"])

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--image", type=Path, default=ROOT / "firmware/components/component_05.bin")
    args = p.parse_args()
    anchors, callbacks = verify(args.image.read_bytes(), json.loads(MANIFEST.read_text()))
    print(f"Verified {anchors} raw anchors and {callbacks} copied-code descriptor callbacks")

if __name__ == "__main__":
    main()
