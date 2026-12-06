#!/usr/bin/env python3
"""Validate the previously recovered component-05 indexed task-create callsite map.

The r0/r1 mapping below is a curated result from the earlier function-boundary
analysis, not inferred by a blind linear sweep. This tool independently checks
the BL targets, 48-slot task metadata/stack records, copy-map arithmetic, and
that each inverse-mapped entry address decodes as Thumb code.
"""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB, CS_MODE_LITTLE_ENDIAN

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
from scan_component05_thumb_xrefs import scan_direct_calls, BASE, RAW_SIZE, RAW_SHA256
from inspect_task_registry import parse_tasks

COPY_SOURCE_BASE=0x10094650
COPY_DEST_BASE=0x00080188
COPY_LENGTH=0x52AB8
CALLSITE_MAP=[
 {"index":0,"name":"app_task","entry_thumb_pointer":0x000803BD,"source_address":0x10094884,"callsite":0x10094984},
 {"index":1,"name":"forward_task","entry_thumb_pointer":0x00083331,"source_address":0x100977F8,"callsite":0x10097A8E},
 {"index":2,"name":"commu_task","entry_thumb_pointer":0x00080F5D,"source_address":0x10095424,"callsite":0x100956FA},
 {"index":3,"name":"device_misc_task","entry_thumb_pointer":0x00082D65,"source_address":0x1009722C,"callsite":0x1009774E},
 {"index":5,"name":"power_task","entry_thumb_pointer":0x000BFD79,"source_address":0x100D4240,"callsite":0x100D3F36},
 {"index":9,"name":"manufacture_task","entry_thumb_pointer":0x0008B105,"source_address":0x1009F5CC,"callsite":0x1009F75A},
 {"index":10,"name":"mass_data","entry_thumb_pointer":0x000C8505,"source_address":0x100DC9CC,"callsite":0x100DCA5A},
 {"index":13,"name":"wear_task","entry_thumb_pointer":0x000B2189,"source_address":0x100C6650,"callsite":0x100C627E},
 {"index":16,"name":"press_task","entry_thumb_pointer":0x000B7D81,"source_address":0x100CC248,"callsite":0x100CCD82},
 {"index":19,"name":"hall_task","entry_thumb_pointer":0x000BF2A5,"source_address":0x100D376C,"callsite":0x100D3902},
 {"index":28,"name":"sys_task","entry_thumb_pointer":0x0008B939,"source_address":0x1009FE00,"callsite":0x1009FD0C},
 {"index":34,"name":"daemon_thread_task","entry_thumb_pointer":0x0008142D,"source_address":0x100958F4,"callsite":0x10095B08},
]
UNRESOLVED=[15,37,44,47]

def sha(data:bytes)->str:
 return hashlib.sha256(data).hexdigest()

def main():
 ap=argparse.ArgumentParser(description=__doc__)
 ap.add_argument("component",type=Path)
 ap.add_argument("--out",type=Path,required=True)
 args=ap.parse_args()
 data=args.component.read_bytes()
 if len(data)!=RAW_SIZE or sha(data)!=RAW_SHA256:
  raise SystemExit("raw component-05 size/SHA-256 mismatch")
 xrefs=scan_direct_calls(data)
 calls={int(x["source_address"],16):x for x in xrefs if x["target_name"]=="task_create_wrapper"}
 if len(calls)!=12:
  raise SystemExit(f"expected 12 direct wrapper BLs, found {len(calls)}")
 tasks={x["index"]:x for x in parse_tasks(data)["tasks"]}
 md=Cs(CS_ARCH_ARM,CS_MODE_THUMB|CS_MODE_LITTLE_ENDIAN)
 results=[]
 for row in CALLSITE_MAP:
  call=row["callsite"]
  if call not in calls:
   raise SystemExit(f"missing direct BL at {call:#x}")
  xref=calls[call]
  entry=row["entry_thumb_pointer"]
  if not (entry&1):
   raise SystemExit(f"entry pointer is not a Thumb pointer: {entry:#x}")
  code=entry&~1
  source=COPY_SOURCE_BASE+(code-COPY_DEST_BASE)
  if source!=row["source_address"]:
   raise SystemExit(f"copy-map mismatch at task {row['index']}: {source:#x}")
  if not (COPY_DEST_BASE<=code<COPY_DEST_BASE+COPY_LENGTH):
   raise SystemExit(f"entry pointer outside component05 copy range: {entry:#x}")
  off=source-BASE
  if off<0 or off>=len(data):
   raise SystemExit(f"mapped source outside payload: {source:#x}")
  decoded=list(md.disasm(data[off:off+0x20],source,count=5))
  if len(decoded)<3:
   raise SystemExit(f"could not decode Thumb entry prologue at {source:#x}")
  task=tasks[row["index"]]
  if task["name"]!=row["name"]:
   raise SystemExit(f"task metadata mismatch at index {row['index']}: {task['name']}")
  if not task["stack_size_bytes"]:
   raise SystemExit(f"unexpected zero stack for task index {row['index']}")
  results.append({
   "index":row["index"],"name":row["name"],
   "entry_thumb_pointer":hex(entry),"entry_code_address":hex(code),
   "component05_source_address":hex(source),"payload_offset":hex(off),
   "callsite":hex(call),"call_target":xref["target_address"],
   "stack_size_bytes":task["stack_size_bytes"],
   "entry_prologue":[{"address":hex(i.address),"bytes":i.bytes.hex(),"mnemonic":i.mnemonic,"op_str":i.op_str} for i in decoded],
   "entry_mapping_provenance":"curated prior function-boundary analysis; this validator checks the call BL, task table, inverse copy map and target code"
  })
 expected_calls={row["callsite"] for row in CALLSITE_MAP}
 if set(calls)!=expected_calls:
  extras=sorted(set(calls)-expected_calls)
  missing=sorted(expected_calls-set(calls))
  raise SystemExit(f"callsite set mismatch; extras={list(map(hex,extras))}, missing={list(map(hex,missing))}")
 result={
  "schema_version":2,
  "source":{"path":str(args.component),"size_bytes":len(data),"sha256":sha(data),"mapping_base":hex(BASE)},
  "wrapper":"0x100A0248",
  "argument_contract":{"r0":"task index","r1":"entry Thumb pointer","r2":"additional argument/attributes"},
  "direct_callsite_count":len(results),
  "validated_task_indices":[x["index"] for x in results],
  "unresolved_target_indices":UNRESOLVED,
  "callsites":results,
  "limitations":[
   "The 12 caller-to-entry mappings are retained from the previous function-boundary/data-flow analysis; a blind linear sweep cannot safely reconstruct r0/r1 because code and data/NEON regions are interleaved.",
   "The four head-tracking/MTS task entrypoints remain unresolved.",
   "Indirect creation paths and other OS thread APIs are separate from this 12-callsite set."
  ]
 }
 args.out.parent.mkdir(parents=True,exist_ok=True)
 args.out.write_text(json.dumps(result,indent=2)+"\n",encoding="utf-8")
 lines=["# Component-05 task-create callsite map","","Source SHA-256: "+sha(data),"Direct indexed wrapper: 0x100A0248",""]
 for row in results:
  lines += [f"## {row['index']} — {row['name']}",f"- Callsite: {row['callsite']}",
            f"- Entry Thumb pointer: {row['entry_thumb_pointer']}",
            f"- Component-05 source: {row['component05_source_address']}",
            f"- Stack: {row['stack_size_bytes']} bytes","","~~~text"]
  lines += [f"{i['address']} {i['bytes']:<10} {i['mnemonic']:<8} {i['op_str']}" for i in row["entry_prologue"]]
  lines += ["~~~",""]
 lines += ["## Unresolved task indices","",", ".join(map(str,UNRESOLVED))]
 args.out.with_suffix(".md").write_text("\n".join(lines)+"\n",encoding="utf-8")
 print(json.dumps({"direct_callsite_count":len(results),"validated_indices":[x["index"] for x in results],
                   "unresolved_indices":UNRESOLVED,"out":str(args.out)},indent=2))
 return 0

if __name__=="__main__":
 raise SystemExit(main())
