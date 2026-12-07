#!/usr/bin/env python3
"""Scan the verified component-05 image for direct Thumb calls and raw pointer references."""
from __future__ import annotations
import argparse
import hashlib
import json
from pathlib import Path
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB, CS_MODE_LITTLE_ENDIAN, CS_OP_IMM

BASE = 0x10090000
RAW_SIZE = 1_307_384
RAW_SHA256 = "7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9"

TARGETS = {
    "task_create_wrapper": 0x100A0248,
    "task_descriptor_wrapper": 0x100B5184,
    "cmsis_task_create_candidate": 0x100B8664,
    "at_audio_dispatcher": 0x101AB168,
    "at_ht_handler": 0x101AAB6C,
    "at_response_output": 0x1009F19C,
    "at_response_chunk_writer": 0x1009F0D0,
    "packet_router": 0x100952C0,
    "sensor_ingest_callback": 0x100E3950,
    "mts_upload_helper": 0x10188288,
    "sensors_data_task_entry_mts_event_loop": 0x101885C4,
    "task_create_wrapper_veneer": 0x101CECD8,
    "mts_service_descriptor_register_impl": 0x1009EE78,
    "mts_registration_status_helper_candidate": 0x100BF6B2,
    "mts_event_record_validation_helper_candidate": 0x1009676C,
    "mts_event_table_registration": 0x10187B00,
    "mts_table_register_helper": 0x10187AB8,
    "mts_descriptor_registration_a": 0x101876B0,
    "mts_descriptor_registration_b": 0x101877D0,
    "mts_descriptor_registration_c": 0x101882B0,
    "mts_service_init_helper": 0x1018A7E8,
    "mts_registration_status_veneer": 0x101CE4A0,
    "mts_event_record_validation_veneer": 0x101CE4C0,
    "task_create_wrapper_veneer": 0x101CECD8,
    "component05_session_state_handler_candidate": 0x100990BC,
    "component05_frame_processing_candidate_a": 0x100A5320,
    "component05_frame_processing_candidate_b": 0x100A5090,
    "component05_session_setup_candidate": 0x10097B5C,
    "quaternion_vector_transform_candidate": 0x100E43A4,
    "ancht_state_setter": 0x1019F764,
    "set_ht_dl_store_helper": 0x101BEB28,
    "ht_value_one_helper": 0x101C03C8,
    "ht_value_zero_helper": 0x101C042C,
}

POINTERS = {
    "at_audio_handler_thumb": 0x101AB455,
    "at_ht_handler_thumb": 0x101AAB6D,
    "at_audio_dispatcher": 0x101AB168,
    "task_create_wrapper": 0x100A0248,
    "task_descriptor_wrapper": 0x100B5184,
    "cmsis_task_create_candidate": 0x100B8664,
    "mts_service_loop_candidate": 0x101885C8,
    "mts_upload_helper": 0x10188288,
    "at_response_output": 0x1009F19C,
    "packet_router": 0x100952C0,
    "mts_event_table_a": 0x002B4210,
    "mts_event_table_b": 0x002B3EAC,
    "component03_sensor_message_id": 0x00002032,
    "mts_descriptor_table_a": 0x002A1B68,
    "mts_descriptor_table_b": 0x002A1B04,
    "sensors_data_task_entry_thumb": 0x101885C5,
    "task_create_wrapper_veneer_target_thumb": 0x0008BD81,
    "mts_service_descriptor_register_target_thumb": 0x0008A9B1,
    "mts_registration_status_target_thumb": 0x000AB1EB,
    "mts_event_record_validation_target_thumb": 0x000822A5,
    "cmsis_thread_entry_thumb": 0x100B777D,
    "task_create_wrapper_thumb": 0x100A0249,
    "task_descriptor_wrapper_thumb": 0x100B5185,
    "cmsis_task_create_thumb": 0x100B8665,
    "cmsis_thread_create_caller_thumb": 0x100B78E5,
    "task_entry_trampoline_thumb": 0x10094A45,
}

def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()

def context_around(data: bytes, off: int):
    end = min(len(data), off + 4)
    md = Cs(CS_ARCH_ARM, CS_MODE_THUMB | CS_MODE_LITTLE_ENDIAN)
    candidates = []
    # Try each halfword-aligned start in the preceding window. Keep only streams
    # that decode continuously through the known BL/BLX instruction at this site.
    for start in range(max(0, off - 0x80), off + 1, 2):
        rows = list(md.disasm(data[start:end], BASE + start))
        if rows and rows[-1].address == BASE + off and rows[-1].mnemonic in ("bl", "blx"):
            candidates.append(rows)
    if candidates:
        rows = max(candidates, key=len)
    else:
        rows = list(md.disasm(data[off:off+4], BASE + off))
    return [
        {"address": hex(insn.address), "bytes": insn.bytes.hex(),
         "mnemonic": insn.mnemonic, "op_str": insn.op_str}
        for insn in rows
    ]

def scan_direct_calls(data: bytes):
    md = Cs(CS_ARCH_ARM, CS_MODE_THUMB | CS_MODE_LITTLE_ENDIAN)
    md.detail = True
    target_by_addr = {v:k for k,v in TARGETS.items()}
    found = []
    # Thumb-2 BL/BLX immediate instructions begin with a 11110 prefix and
    # have a 10/11 prefix in the second halfword. Capstone validates each hit.
    for off in range(0, len(data) - 3, 2):
        h1 = int.from_bytes(data[off:off+2], "little")
        h2 = int.from_bytes(data[off+2:off+4], "little")
        if (h1 & 0xF800) != 0xF000 or (h2 & 0x8000) == 0:
            continue
        insn = next(md.disasm(data[off:off+4], BASE + off, count=1), None)
        if insn is None or insn.mnemonic not in ("bl", "blx"):
            continue
        imm = next((op.imm for op in insn.operands if op.type == CS_OP_IMM), None)
        if imm is None:
            continue
        target = imm & 0xFFFFFFFF
        if target not in target_by_addr:
            continue
        found.append({
            "source_address": hex(insn.address),
            "payload_offset": hex(off),
            "bytes": insn.bytes.hex(),
            "mnemonic": insn.mnemonic,
            "target_address": hex(target),
            "target_name": target_by_addr[target],
            "context": context_around(data, off),
        })
    return found

def scan_literal_load_xrefs(data: bytes):
    # Find all literal-pool loads of the four MTS descriptor/dispatch table bases.
    values = {
        0x002A1B68: 'mts_descriptor_table_a',
        0x002A1B04: 'mts_descriptor_table_b',
        0x002B4210: 'mts_event_table_a',
        0x002B3EAC: 'mts_event_table_b',
        0x101885C5: 'sensors_data_task_entry',
        0x0008BD81: 'task_create_wrapper_target',
        0x0008A9B1: 'mts_service_descriptor_register_target',
        0x000AB1EB: 'mts_registration_status_target',
        0x000822A5: 'mts_event_record_validation_target',
    }
    literal_offsets = {}
    for value, name in values.items():
        needle = value.to_bytes(4, 'little')
        pos = 0
        while True:
            pos = data.find(needle, pos)
            if pos < 0:
                break
            literal_offsets[pos] = (value, name)
            pos += 1
    found = []
    for off in range(0, len(data) - 1, 2):
        half = int.from_bytes(data[off:off+2], 'little')
        if (half & 0xF800) != 0x4800:
            continue
        address = BASE + off
        literal_address = ((address + 4) & ~3) + ((half & 0xFF) * 4)
        literal_offset = literal_address - BASE
        if literal_offset not in literal_offsets:
            continue
        value, name = literal_offsets[literal_offset]
        found.append({
            'instruction_address': hex(address),
            'payload_offset': hex(off),
            'instruction_bytes': data[off:off+2].hex(),
            'destination_register': 'r' + str((half >> 8) & 7),
            'literal_address': hex(literal_address),
            'literal_payload_offset': hex(literal_offset),
            'literal_value': hex(value),
            'literal_name': name,
        })
    return found
def scan_pointer_refs(data: bytes):
    found = []
    for name, value in POINTERS.items():
        needle = value.to_bytes(4, "little")
        offsets = []
        start = 0
        while True:
            pos = data.find(needle, start)
            if pos < 0:
                break
            offsets.append(hex(pos))
            start = pos + 1
        found.append({"name": name, "value": hex(value), "payload_offsets": offsets})
    return found

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("component", type=Path)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    data = args.component.read_bytes()
    digest = sha(data)
    if len(data) != RAW_SIZE or digest != RAW_SHA256:
        raise SystemExit("raw component-05 size/SHA-256 mismatch")
    direct = scan_direct_calls(data)
    pointers = scan_pointer_refs(data)
    result = {
        "schema_version": 1,
        "source": {"path": str(args.component), "size_bytes": len(data), "sha256": digest,
                   "mapping_base": hex(BASE)},
        "method": "2-byte-aligned Thumb-2 candidate scan; Capstone validates each decoded BL/BLX immediate",
        "direct_call_xrefs": direct,
        "literal_load_xrefs": scan_literal_load_xrefs(data),
        "task_creation_callsite_contexts": [x for x in direct if x["target_name"] in (
            "task_create_wrapper", "task_create_wrapper_veneer", "task_descriptor_wrapper", "cmsis_task_create_candidate"
        )],
        "raw_pointer_references": pointers,
        "limitations": [
            "A linear byte scan can produce false candidates in literal/data areas; inspect instruction context before promoting a hit.",
            "Indirect BLX rN calls are not resolved by this scan.",
            "Absence of a direct BL does not rule out callback-table or event-table dispatch.",
        ],
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    summary = {}
    for name in TARGETS:
        summary[name] = sum(x["target_name"] == name for x in direct)
    print(json.dumps({"direct_call_count": len(direct), "counts_by_target": summary,
                      "pointer_ref_count": sum(len(x["payload_offsets"]) for x in pointers),
                      "output": str(args.out)}, indent=2))
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
