"""Offline canonical 0x2B/0x59 internal body decoder; no physical transport."""
import argparse
import json
import math
import struct

def encode(field1, field2):
    if len(field1) != 4 or len(field2) != 16:
        raise ValueError("expected 4 and 16 raw field bytes")
    return b"\x2b\x59\x01\x04" + field1 + b"\x02\x10" + field2

def decode(body):
    if len(body) != 26 or body[:4] != b"\x2b\x59\x01\x04" or body[8:10] != b"\x02\x10":
        raise ValueError("not a canonical internal 0x2B/0x59 body")
    field1, field2 = body[4:8], body[10:26]
    floats = struct.unpack("<4f", field2)
    return {"group": 0x2b, "command": 0x59, "field1_hex": field1.hex(),
            "field2_hex": field2.hex(),
            "candidate_float_components": [v if math.isfinite(v) else None for v in floats],
            "scope": "internal body fixture; float order and physical transport unverified"}

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("body_hex", help="internal body fixture (not an on-air frame)")
    print(json.dumps(decode(bytes.fromhex(p.parse_args().body_hex)), indent=2, allow_nan=False))

if __name__ == "__main__":
    main()
