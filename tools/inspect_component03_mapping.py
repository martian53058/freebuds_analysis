"""Verify and map the component-03 copy-directory candidate; never write firmware."""
import argparse
import hashlib
import json
import struct
from pathlib import Path

SHA256 = "3d3fc4277f50de92d7c9945e583cd06d7d1fe3efb502cde02c72b52bc5b1a3b7"
SOURCE_BASE = 0x101F0000
TABLE_OFFSET = 0x92BC8
TABLE_COUNT = 0x56
RECORD_OFFSET = 0x92D18

def parse_directory(data):
    if len(data) < 8:
        raise ValueError("truncated directory")
    count, reserved = struct.unpack_from("<II", data)
    if not 1 <= count <= 64 or reserved != 0 or len(data) < 8 + 20 * count:
        raise ValueError("invalid directory header")
    rows = []
    for i in range(count):
        kind, start, end, source, flags = struct.unpack_from("<5I", data, 8 + 20*i)
        if kind not in (1, 2, 3) or end <= start or flags != 0xffffffff:
            raise ValueError("invalid directory record")
        off = source - SOURCE_BASE if kind == 3 else None
        if kind == 3 and (off < 8+20*count or off + end-start > len(data)):
            raise ValueError("copy source outside payload")
        if any(start < r["runtime_end"] and end > r["runtime_start"] for r in rows):
            raise ValueError("overlapping destination intervals")
        rows.append(dict(kind=kind, runtime_start=start, runtime_end=end,
                         source_address=source, source_offset=off, flags=flags))
    copies = sorted((r["source_offset"], r["source_offset"] + r["runtime_end"]-r["runtime_start"])
                     for r in rows if r["kind"] == 3)
    if any(e > s2 for (_, e), (s2, _) in zip(copies, copies[1:])):
        raise ValueError("overlapping copy sources")
    return rows

def runtime_to_offset(rows, address):
    for r in rows:
        if r["kind"] == 3 and r["runtime_start"] <= address < r["runtime_end"]:
            return r["source_offset"] + address-r["runtime_start"]
    return None

def offset_to_runtime(rows, offset):
    for r in rows:
        if r["kind"] == 3 and r["source_offset"] <= offset < r["source_offset"]+r["runtime_end"]-r["runtime_start"]:
            return r["runtime_start"] + offset-r["source_offset"]
    return None

def inspect(data):
    import capstone
    digest = hashlib.sha256(data).hexdigest()
    if digest != SHA256:
        raise ValueError("not the pinned component-03 image")
    rows = parse_directory(data)
    msg, cb1, cb2, reserved = struct.unpack_from("<4I", data, RECORD_OFFSET)
    if (msg, reserved) != (0x2032, 0):
        raise ValueError("unexpected callback table row")
    cs = capstone.Cs(capstone.CS_ARCH_ARM, capstone.CS_MODE_THUMB)
    callbacks = []
    for ptr in (cb1, cb2):
        if not ptr & 1:
            raise ValueError("callback is not Thumb pointer")
        va = ptr & ~1
        off = runtime_to_offset(rows, va)
        if off is None:
            raise ValueError("callback outside directory copy mapping")
        ins = list(cs.disasm(data[off:off+32], va))
        callbacks.append(dict(pointer=ptr, runtime_address=va, component03_offset=off,
                              component05_alternative_offset=0x4650+va-0x80188,
                              first_mnemonic=ins[0].mnemonic,
                              direct_calls=[i.op_str for i in ins if i.mnemonic == "bl"]))
    dispatch = []
    for va, literal_off in ((0xd0e5c,0x92ac0),(0xd0e88,0x92aec)):
        off = runtime_to_offset(rows, va)
        if struct.unpack_from("<I",data,literal_off)[0] != offset_to_runtime(rows,TABLE_OFFSET):
            raise ValueError("dispatch literal does not reference table")
        ins = list(cs.disasm(data[off:off+34],va))
        dispatch.append(dict(runtime_address=va, payload_offset=off, literal_offset=literal_off,
                             indirect_branches=[hex(i.address) for i in ins if i.mnemonic=="bx" and i.op_str=="ip"]))
    table = []
    for i in range(TABLE_COUNT):
        msg_id, p1,p2,reserved = struct.unpack_from("<4I",data,TABLE_OFFSET+16*i)
        if msg_id>0xffff or reserved!=0 or not (p1&1 or p2&1):
            raise ValueError("invalid message record")
        table.append(dict(index=i,message_id=msg_id,callback1=p1,callback2=p2,
                          callback1_component03_offset=runtime_to_offset(rows,p1&~1) if p1 else None,
                          callback2_component03_offset=runtime_to_offset(rows,p2&~1) if p2 else None))
    return dict(sha256=digest, size=len(data), capstone_version=capstone.__version__,
                directory=rows, table_offset=TABLE_OFFSET, table_runtime=offset_to_runtime(rows,TABLE_OFFSET),
                record_offset=RECORD_OFFSET, message_id=msg, callbacks=callbacks,
                dispatch=dispatch, table_count=TABLE_COUNT, table=table,
                scope="directory interpretation inferred; direct code observations confirmed static; cross-image target not established")

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("input",type=Path)
    args=p.parse_args()
    print(json.dumps(inspect(args.input.read_bytes()),indent=2))
if __name__ == "__main__":
    main()
