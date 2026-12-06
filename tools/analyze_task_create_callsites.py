#!/usr/bin/env python3
"""Resolve r0 task indices and r1 entrypoint literals at direct calls to 0x100A0248."""
from __future__ import annotations
import argparse, hashlib, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from scan_component05_thumb_xrefs import scan_direct_calls, BASE, RAW_SIZE, RAW_SHA256

COPY_SOURCE_BASE = 0x10094650
COPY_DEST_BASE = 0x00080188
COPY_LENGTH = 0x52AB8
EXPECTED_INDICES = [0, 1, 2, 3, 5, 9, 10, 13, 16, 19, 28, 34]
UNRESOLVED_INDICES = [15, 37, 44, 47]

def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()

def parse_imm(text: str):
    try:
        return int(text, 0)
    except ValueError:
        return None

def resolve_callsite(data: bytes, xref: dict):
    context = xref["context"]
    task_index = None
    entry_pointer = None
    entry_literal_address = None
    r2_assignment = None
    for insn in context[:-1]:
        address = int(insn["address"], 16)
        mnemonic = insn["mnemonic"]
        op = insn["op_str"]
        m0 = re.fullmatch(r"movs?\.w?\s+r0,\s*#(0x[0-9a-fA-F]+|[0-9]+)", op)
        if m0:
            task_index = parse_imm(m0.group(1))
        m2 = re.fullmatch(r"movs?\.w?\s+r2,\s*#(0x[0-9a-fA-F]+|[0-9]+)", op)
        if m2:
            r2_assignment = parse_imm(m2.group(1))
        m1 = re.fullmatch(r"r1,\s*\[pc,\s*#(0x[0-9a-fA-F]+|[0-9]+)\]", op)
        if mnemonic.startswith("ldr") and m1:
            disp = parse_imm(m1.group(1))
            literal_address = ((address + 4) & ~3) + disp
            literal_offset = literal_address - BASE
            if 0 <= literal_offset <= len(data) - 4:
                entry_pointer = int.from_bytes(data[literal_offset:literal_offset+4], "little")
                entry_literal_address = hex(literal_address)
    entry_source = None
    if entry_pointer is not None:
        code_pointer = entry_pointer & ~1
        if COPY_DEST_BASE <= code_pointer < COPY_DEST_BASE + COPY_LENGTH:
            entry_source = hex(COPY_SOURCE_BASE + (code_pointer - COPY_DEST_BASE))
    return {
        "callsite": xref["source_address"],
        "payload_offset": xref["payload_offset"],
        "task_index_r0": task_index,
        "entry_pointer_r1": hex(entry_pointer) if entry_pointer is not None else None,
        "entry_literal_source_address": entry_literal_address,
        "entry_source_address_after_copy_inverse": entry_source,
        "r2_last_immediate_assignment": r2_assignment,
        "context": context,
    }

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("component",type=Path)
    ap.add_argument("--out",type=Path,required=True)
    args=ap.parse_args()
    data=args.component.read_bytes()
    if len(data)!=RAW_SIZE or sha(data)!=RAW_SHA256:
        raise SystemExit("raw component-05 size/SHA-256 mismatch")
    xrefs=scan_direct_calls(data)
    calls=[resolve_callsite(data,x) for x in xrefs if x["target_name"]=="task_create_wrapper"]
    calls.sort(key=lambda x:int(x["callsite"],16))
    indices=[x["task_index_r0"] for x in calls]
    result={
      "schema_version":1,
      "source":{"path":str(args.component),"size_bytes":len(data),"sha256":sha(data),"mapping_base":hex(BASE)},
      "wrapper":"0x100A0248",
      "argument_contract":{"r0":"task index","r1":"entry Thumb pointer","r2":"additional argument/attributes"},
      "direct_callsite_count":len(calls),
      "resolved_task_indices":indices,
      "expected_direct_task_indices":EXPECTED_INDICES,
      "unresolved_target_indices":UNRESOLVED_INDICES,
      "callsites":calls,
      "limitations":[
        "Only direct BL/BLX references to 0x100A0248 are included.",
        "Indirect function-pointer calls and other thread APIs are separate unresolved paths.",
        "An r1 literal is not proof that the pointed function is the task named by the metadata table until the caller's surrounding logic is checked."
      ]
    }
    args.out.parent.mkdir(parents=True,exist_ok=True)
    args.out.write_text(json.dumps(result,indent=2)+"\n",encoding="utf-8")
    md=["# Component-05 task-create direct callsites","","Source SHA-256: "+sha(data),"Wrapper: 0x100A0248",""]
    for row in calls:
        md += [f"## {row['callsite']} — task index {row['task_index_r0']}",
               f"- Entry Thumb pointer: {row['entry_pointer_r1']}",
               f"- Inverse copy-map source: {row['entry_source_address_after_copy_inverse']}",
               f"- r2 immediate: {row['r2_last_immediate_assignment']}","",
               "~~~text"]
        md += [f"{i['address']} {i['bytes']:<10} {i['mnemonic']:<8} {i['op_str']}" for i in row["context"]]
        md += ["~~~",""]
    md += ["## Unresolved task indices","",", ".join(map(str,UNRESOLVED_INDICES))]
    args.out.with_suffix(".md").write_text("\n".join(md)+"\n",encoding="utf-8")
    print(json.dumps({"direct_callsite_count":len(calls),"indices":indices,
                      "all_expected":indices==EXPECTED_INDICES,"out":str(args.out)},indent=2))
    return 0 if indices==EXPECTED_INDICES else 1

if __name__=="__main__":
    raise SystemExit(main())
