#!/usr/bin/env python3
"""Inspect component-05 task metadata, stack sizes and runtime handle tables.

The image does NOT store task entrypoint pointers in these arrays. The entry
function is passed separately by callers to the task-create wrapper at
payload offset 0x10248 (source address 0x100A0248).
"""
from __future__ import annotations
import argparse, hashlib, json, struct
from pathlib import Path

BASE=0x10090000
DATA_RAM_BASE=0x20001000
DATA_RAM_SIZE=0x4470
DATA_SOURCE_OFFSET=0x1E0
TASK_COUNT=48
META_OFFSET=0x2FF4
META_STRIDE=12
STACK_OFFSET=0x3234
STACK_STRIDE=8
HANDLE_OFFSET=0x318
HANDLE_STRIDE=16

def ram_name_to_payload_offset(ptr:int)->int:
    if not DATA_RAM_BASE <= ptr < DATA_RAM_BASE+DATA_RAM_SIZE:
        raise ValueError(f"name pointer outside copied init-data RAM: {ptr:#x}")
    return DATA_SOURCE_OFFSET+(ptr-DATA_RAM_BASE)

def read_name(data:bytes,ptr:int):
    if ptr==0:return None
    off=ram_name_to_payload_offset(ptr)
    end=data.find(b"\0",off,min(len(data),off+128))
    if end<0:raise ValueError(f"unterminated name at {off:#x}")
    raw=data[off:end]
    if not raw or any(x<0x20 or x>0x7e for x in raw):raise ValueError(f"non-ASCII name at {off:#x}")
    return raw.decode("ascii")

def parse_tasks(data:bytes)->dict:
    required=max(META_OFFSET+TASK_COUNT*META_STRIDE,STACK_OFFSET+TASK_COUNT*STACK_STRIDE,HANDLE_OFFSET+TASK_COUNT*HANDLE_STRIDE)
    if len(data)<required:raise ValueError(f"component too short: {len(data):#x} < {required:#x}")
    rows=[]
    for index in range(TASK_COUNT):
        mo=META_OFFSET+index*META_STRIDE
        name_ptr,field_a,field_b=struct.unpack_from("<III",data,mo)
        so=STACK_OFFSET+index*STACK_STRIDE
        stack_ptr,stack_size=struct.unpack_from("<II",data,so)
        ho=HANDLE_OFFSET+index*HANDLE_STRIDE
        handle_words=struct.unpack_from("<IIII",data,ho)
        name=read_name(data,name_ptr)
        stack_name=read_name(data,stack_ptr)
        rows.append({
            "index":index,
            "metadata_payload_offset":hex(mo),
            "name":name,
            "name_ram_pointer":hex(name_ptr) if name_ptr else None,
            "field_a":field_a,
            "field_b":field_b,
            "stack_record_payload_offset":hex(so),
            "stack_name":stack_name,
            "stack_name_ram_pointer":hex(stack_ptr) if stack_ptr else None,
            "stack_size_bytes":stack_size,
            "name_matches_stack_record":(name==stack_name) if name is not None and stack_name is not None else None,
            "handle_record_payload_offset":hex(ho),
            "handle_state_words":[hex(x) for x in handle_words],
            "entrypoint_pointer":None,
            "entrypoint_status":"not present in these tables; supplied by task-create caller",
        })
    return {
        "task_count":TASK_COUNT,
        "tables":{
            "metadata":{"payload_offset":hex(META_OFFSET),"stride":META_STRIDE,"layout":["name_ram_pointer","field_a","field_b"],"field_semantics":"unresolved"},
            "stack_sizes":{"payload_offset":hex(STACK_OFFSET),"stride":STACK_STRIDE,"layout":["name_ram_pointer","stack_size_bytes"]},
            "handle_state":{"payload_offset":hex(HANDLE_OFFSET),"stride":HANDLE_STRIDE,"layout":["word0","word1","word2","word3"],"semantics":"runtime handle/state; fields not fully resolved"},
        },
        "task_create_path":{
            "wrapper_payload_offset":"0x10248",
            "wrapper_source_address":"0x100A0248",
            "arguments":["r0=task_index","r1=entry_thumb_pointer","r2=additional_argument_or_attributes"],
            "metadata_ram_base":"0x20003E14",
            "stack_ram_base":"0x20004054",
            "handle_ram_base":"0x20001138",
            "internal_create_wrapper":"0x100B5184",
            "cmsis_task_object_create_candidate":"0x100B8664",
            "note":"The entrypoint is supplied by callers; it is not stored in the metadata, stack-size, or handle-state arrays."
        },
        "tasks":rows,
    }

def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument("component05",type=Path);ap.add_argument("--json",type=Path);a=ap.parse_args()
    data=a.component05.read_bytes();r=parse_tasks(data);r["component_size"]=len(data);r["component_sha256"]=hashlib.sha256(data).hexdigest()
    rendered=json.dumps(r,indent=2,ensure_ascii=False);print(rendered)
    if a.json:a.json.write_text(rendered+"\n",encoding="utf-8")
    return 0
if __name__=="__main__":raise SystemExit(main())
