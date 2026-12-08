"""Decode a component05 internal record, not an external Bluetooth frame."""
import argparse
import json
from decode_hvs_pose_body import decode

def decode_envelope(record):
    if len(record)<12:
        raise ValueError("truncated internal header")
    n=int.from_bytes(record[10:12],"little")
    if len(record)!=12+n:
        raise ValueError("internal length mismatch")
    return dict(header_hex=record[:12].hex(), subtype=record[7], body_length=n,
                pose=decode(record[12:]),
                scope="internal framing confirmed static; template and physical endpoint unverified")

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("hex_record")
    print(json.dumps(decode_envelope(bytes.fromhex(p.parse_args().hex_record)),allow_nan=False))
if __name__=="__main__":main()
