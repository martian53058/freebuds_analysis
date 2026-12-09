"""Locate component04 ANCHT and IPC literals, plus candidate Xtensa L32R references.
Uses only current repository input. Generic Xtensa decoder cannot establish full
H_3Z_ides proprietary instruction boundaries; isolated L32R hits are candidates.
"""
import argparse
import json
import re
import struct
from pathlib import Path
import capstone as cs

NAMES = ("module_ancht", "module_histen_tws", "ipc_base_send_message_fifo",
         "ipc_base_send_message_sync", "ipc_base_register_handler",
         "ipc_base_send_message_async", "audio_fx_ipc_send_fifo",
         "audio_fx_ipc_send_fifo_without_free")
def scan(data):
    if len(data)<0x500: raise ValueError("truncated HIF directory")
    segments=[]
    for i in range(72):
        typ,off,addr,size=struct.unpack_from("<IIII",data,0x80+16*i)
        if typ>>16 in (0,1,0x100,0x101):
            segments.append((i,off,addr,size))
    def mapped(offset):
        for i,o,a,n in segments:
            if o<=offset<o+n:return i,a+offset-o
        return None
    hits={}
    for name in NAMES:
        needle=name.encode()+b"\0"
        for match in re.finditer(re.escape(needle),data):
            p=match.start(); m=mapped(p)
            if not m:continue
            seg,addr=m
            refs=[]
            for x in re.finditer(re.escape(struct.pack("<I",addr)),data):
                l=x.start(); lm=mapped(l)
                if lm:refs.append({"offset":hex(l),"runtime_candidate":hex(lm[1]),"segment":lm[0],"l32r":[]})
            hits[name]={"string_offset":hex(p),"runtime_candidate":hex(addr),"segment":seg,"literals":refs}
    wanted={int(r["runtime_candidate"],16):r for row in hits.values() for r in row["literals"]}
    d=cs.Cs(cs.CS_ARCH_XTENSA,cs.CS_MODE_LITTLE_ENDIAN)
    # Type 0 segment 67 has coherent mapping and executable candidates. Limit scan
    # to that existing stored segment; no scanning zero-fill or trailing metadata.
    _,off,addr,size=next(x for x in segments if x[0]==67)
    for p in range(off,min(len(data)-2,off+size)):
        if data[p]&15!=1:continue
        # Xtensa L32R has a negative, word-scaled PC-relative displacement.
        # Capstone provides the decoded effective literal address; all offsets
        # are candidates because the proprietary DSP instruction boundaries are incomplete.
        ins=next(d.disasm(data[p:p+3],addr+p-off,count=1),None)
        if ins is None or ins.mnemonic!="l32r":continue
        match=re.search(r"0x[0-9a-f]+",ins.op_str)
        if not match:continue
        target=int(match.group(),16)
        row=wanted.get(target)
        if row is not None:row["l32r"].append({"offset":hex(p),"runtime_candidate":hex(ins.address),"bytes":ins.bytes.hex(),"instruction":ins.mnemonic+" "+ins.op_str})
    windows=[]
    for p,n in ((0x34194,0x10),(0x341c6,0x1a)):
        m=mapped(p)
        if not m:continue
        windows.append({"offset":hex(p),"runtime_candidate":hex(m[1]),"bytes":data[p:p+n].hex(),
                        "decoded":[{"address":hex(i.address),"bytes":i.bytes.hex(),"text":i.mnemonic+" "+i.op_str} for i in d.disasm(data[p:p+n],m[1])]})
    return {"scope":"static literal references, candidate HIF memory mappings and incomplete generic Xtensa decode; no execution or ARM-DSP message association",
            "capstone":cs.__version__,"names":hits,"windows":windows}
if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("image",type=Path)
    p.add_argument("--out",type=Path)
    a=p.parse_args()
    result=json.dumps(scan(a.image.read_bytes()),indent=2)
    if a.out:a.out.write_text(result+"\n",encoding="utf-8")
    else:print(result)
