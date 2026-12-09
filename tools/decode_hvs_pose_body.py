"""Offline canonical 0x2B/0x59 internal body decoder; no physical transport."""
import argparse
import json
import math
import struct


def encode(field1, field2):
    if len(field1) != 4 or len(field2) != 16:
        raise ValueError("expected 4 and 16 raw field bytes")
    return b"\x2b\x59\x01\x04" + field1 + b"\x02\x10" + field2


def quaternion_to_rotation_vector_wxyz(q):
    """Convert scalar-first quaternion to shortest axis-angle vector (radians)."""
    if len(q) != 4 or not all(math.isfinite(v) for v in q):
        return None
    norm = math.sqrt(sum(v * v for v in q))
    if norm < 1e-8:
        return None
    w, x, y, z = (v / norm for v in q)
    if w < 0:
        w, x, y, z = -w, -x, -y, -z
    sin_half = math.sqrt(x * x + y * y + z * z)
    if sin_half < 1e-8:
        return [0.0, 0.0, 0.0]
    angle = 2.0 * math.atan2(sin_half, max(-1.0, min(1.0, w)))
    scale = angle / sin_half
    return [x * scale, y * scale, z * scale]


def decode(body):
    if len(body) != 26 or body[:4] != b"\x2b\x59\x01\x04" or body[8:10] != b"\x02\x10":
        raise ValueError("not a canonical internal 0x2B/0x59 body")
    field1, field2 = body[4:8], body[10:26]
    raw_q = struct.unpack("<4f", field2)
    finite_q = all(math.isfinite(v) for v in raw_q)
    norm = math.sqrt(sum(v * v for v in raw_q)) if finite_q else None
    normalized = ([v / norm for v in raw_q] if norm is not None and norm >= 1e-8 else None)
    return {
        "group": 0x2b,
        "command": 0x59,
        "sequence": int.from_bytes(field1, "little"),
        "sequence_hex": field1.hex(),
        "quaternion_wxyz": [v if math.isfinite(v) else None for v in raw_q],
        "quaternion_norm": norm,
        "normalized_quaternion_wxyz": normalized,
        "rotation_vector_radians": quaternion_to_rotation_vector_wxyz(raw_q),
        "field1_hex": field1.hex(),
        "field2_hex": field2.hex(),
        "pose_semantics_confidence": "high-confidence static inference",
        "coordinate_frame_axes_sign_rate_and_prediction_horizon": "unknown; requires live movement capture",
        "scope": "internal body decoder; not evidence of a live over-air pose frame",
    }


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("body_hex", help="internal body fixture (not an on-air frame)")
    print(json.dumps(decode(bytes.fromhex(p.parse_args().body_hex)), indent=2, allow_nan=False))


if __name__ == "__main__":
    main()
