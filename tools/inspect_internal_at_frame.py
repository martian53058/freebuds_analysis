"""Offline fixture reader for the internal type-zero AA envelope. Never transmits."""
import argparse
import json

def split_aa_frame(frame):
    if len(frame) <= 6 or len(frame) > 65535:
        raise ValueError("unsupported frame length")
    if frame[0] != 0:
        raise ValueError("only commu type-zero fixture frames supported")
    return frame[:6], frame[6:]

def parse_command_fixture(payload):
    """Conservative prefix split, not full firmware grammar or state semantics."""
    if not payload or len(payload) > 65529:
        raise ValueError("unsupported payload length")
    candidates = [i for i, v in enumerate(payload[:32]) if v in (0x3d, 0x0d)]
    if not candidates:
        raise ValueError("missing prefix delimiter in first 32 bytes")
    i = candidates[0]
    prefix, rest = payload[:i], payload[i+1:]
    if not prefix.startswith(b"AT") or not all(0x21 <= v <= 0x7e for v in prefix):
        raise ValueError("unsupported command prefix")
    if payload[i] == 0x0d and rest:
        raise ValueError("trailing bytes after CR delimiter")
    if payload[i] == 0x3d and not rest.endswith(b"\r"):
        raise ValueError("fixture requires terminal CR")
    argument = rest[:-1] if payload[i] == 0x3d else b""
    if any(v < 0x20 or v > 0x7e for v in argument):
        raise ValueError("fixture argument is not printable ASCII")
    return {"prefix": prefix.decode("ascii"), "argument": argument.decode("ascii"),
            "delimiter": chr(payload[i])}

def inspect(frame):
    header, payload = split_aa_frame(frame)
    return {"selector": 0xaa, "header_hex": header.hex(), "payload_hex": payload.hex(),
            "payload_bytes": len(payload), "command_fixture": parse_command_fixture(payload),
            "scope": "offline internal AA envelope; no physical protocol established"}

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("frame_hex", help="synthetic internal frame bytes in hexadecimal")
    print(json.dumps(inspect(bytes.fromhex(p.parse_args().frame_hex)), indent=2))

if __name__ == "__main__":
    main()
