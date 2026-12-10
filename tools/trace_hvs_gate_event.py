"""Trace Component03's outer event -> HVS state notification (offline only)."""
import argparse
import json
import struct
from pathlib import Path
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB
from capstone.arm import ARM_OP_MEM, ARM_REG_PC
from tools.inspect_component03_mapping import parse_directory, runtime_to_offset

WINDOWS = {
    "outer_event_dispatch": (0xB4510,0xB453E),
    "outer_jump_dispatch": (0xB4300,0xB432C),
    "outer_10e": (0xB43CC,0xB43E2),
    "subtype_dispatch": (0xB19A8,0xB19E0),
    "subtype_0f": (0xB1744,0xB1752),
    "inner_tlv_header": (0xBB8C0,0xBB8E6),
    "inner_case0": (0xBB96A,0xBB9E8),
    "state_get_set": (0x9EB54,0x9EB90),
    "state_other_writer_init": (0x95F04,0x95F3C),
    "state_other_writer_reset": (0x95304,0x95344),
}
def extract(data,outdir=None):
    mapping=parse_directory(data)
    def offset(a):
        p=runtime_to_offset(mapping,a)
        if p is None:raise ValueError(f"unmapped runtime address {a:x}")
        return p
    d=Cs(CS_ARCH_ARM,CS_MODE_THUMB);d.detail=True
    result={}
    for name,(start,end) in WINDOWS.items():
        p=offset(start)
        lines=[]
        for i in d.disasm(data[p:p+end-start],start):
            extra=""
            for op in i.operands:
                if op.type==ARM_OP_MEM and op.mem.base==ARM_REG_PC:
                    a=((i.address+4)&~3)+op.mem.disp
                    v=runtime_to_offset(mapping,a)
                    if v is not None and v+4<=len(data):extra=f" ; [{a:08x}]={struct.unpack_from('<I',data,v)[0]:08x}"
            lines.append(f"{i.address:08x} {i.bytes.hex():8} {i.mnemonic:9} {i.op_str}{extra}")
        if outdir:
            outdir.mkdir(parents=True,exist_ok=True)
            (outdir/(name+".asm")).write_text("\n".join(lines)+"\n")
    rows=[struct.unpack_from("<II",data,offset(0xB2CA0)+8*i) for i in range(14)]
    result["outer_10e_jump_target"]=hex(struct.unpack_from("<I",data,offset(0xB432C))[0])
    result["subtype_table"]=[{"id":i,"thumb_pointer":hex(ptr),"payload_offset":hex(offset(0xB2CA0)+8*j)} for j,(i,ptr) in enumerate(rows)]
    result["inner_type0_jump_target"]=hex(0xBB91A+2*struct.unpack_from("<H",data,offset(0xBB91A))[0])
    result["state_ram"]={"current":"0x1dd91","secondary":"0x1dd90"}
    result["scope"]="Runtime addresses from Component03 copy map; static control/event dispatch, not physical meaning."
    result["disassembly"]= [f"disassembly/hvs_gate/component_03/{n}.asm" for n in WINDOWS]
    return result
if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--input",type=Path,default=Path("firmware/components/component_03.bin"))
    p.add_argument("--asm-dir",type=Path)
    a=p.parse_args()
    print(json.dumps(extract(a.input.read_bytes(),a.asm_dir),indent=2))
