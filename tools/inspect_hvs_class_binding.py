"""Recover candidate static class nodes from component05 initialized-data layout."""
import argparse
import hashlib
import json
import struct
from pathlib import Path

SHA="7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9"
# Inferred by matching node+0x1c with adjacent function table and six registrants.
DELTA=0x248ef8
BASE=0x10090000
REGISTRANTS={
 0x2a1c40:0x100cd8ae,0x2a2370:0x100d6b12,0x2a23f0:0x100d916e,
 0x2a22f8:0x1018e576,0x2a3e70:0x1019ef16,0x2a4f98:0x101c2066,
}

def inspect(data):
    if hashlib.sha256(data).hexdigest()!=SHA:raise ValueError("component05 SHA mismatch")
    rows=[]
    for addr,registration in REGISTRANTS.items():
        off=addr-DELTA
        table=struct.unpack_from("<I",data,off+0x1c)[0]
        table_off=table-DELTA
        if not 0<=table_off<=len(data)-0x18:raise ValueError("invalid table mapping")
        cb=struct.unpack_from("<I",data,table_off+0x14)[0]
        if not cb&1:raise ValueError("invalid Thumb pointer")
        rows.append(dict(node_ram=hex(addr),registration_source=hex(registration),
                         candidate_initializer_offset=hex(off),class_byte=data[off+0x52],
                         flags_byte=data[off+0x53],callback_table_ram=hex(table),
                         callback_table_offset=hex(table_off),send_thumb_pointer=hex(cb)))
    return dict(source_sha256=SHA,ram_minus_payload_offset=hex(DELTA),registrants=rows,
                scope="common layout inferred from six coherent nodes; loader relocation and runtime list membership unobserved",
                class3_transport_source="0x101c29a0",frame_builder_source="0x101c274c",
                crc_source="0x101411e0",crc_table_payload_offset="0x6703c",
                commu_send_sources=["0x10095224","0x100952c0","0x10094b68","0x1009ab98","0x100a18ee","0x100a252c","0x100a1ee0"],
                next_indirect_table="0x200078a8",physical_endpoint="UNKNOWN")
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("image",type=Path)
    print(json.dumps(inspect(p.parse_args().image.read_bytes()),indent=2))
if __name__=="__main__":main()
