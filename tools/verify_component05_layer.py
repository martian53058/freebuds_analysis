#!/usr/bin/env python3
"""Verify the uploaded component-05 layer and emit reproducible Thumb disassembly windows."""
from __future__ import annotations
import argparse, hashlib, json, lzma
from pathlib import Path
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB, CS_MODE_LITTLE_ENDIAN, CS_OP_IMM

RAW_SIZE = 1_307_384
RAW_SHA256 = "7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9"
XZ_SIZE = 660_232
XZ_SHA256 = "d8ab9a0f33517a67f7b1745fe55c9cd6f976cc0f4dbff7758c6f474a5ef17157"
SOURCE_BASE = 0x10090000

REGIONS = [
    ("at_ht_handler", 0x101AAB6C, 0x90),
    ("at_audio_dispatcher", 0x101AB168, 0x260),
    ("ancht_set_param_handler", 0x101A0BFC, 0xA8),
    ("set_ht_dl_handler", 0x101BBE84, 0x40),
    ("shared_state_setter", 0x1019F764, 0x50),
    ("ht_value_one_helper", 0x101C03C8, 0x54),
    ("ht_value_zero_helper", 0x101C042C, 0x22),
    ("numeric_parser_wrapper", 0x100BBFC4, 0x0E),
    ("numeric_parser_core", 0x100BBECC, 0xF4),
    ("set_ht_dl_state_helper", 0x101BEB28, 0x08),
    ("ancht_state_probe", 0x101C0560, 0x18),
    ("ancht_state_dispatch_thunks", 0x101C057C, 0x2E),
    ("ancht_state_helper_5", 0x1019F7B0, 0x06),
    ("ancht_state_helper_6", 0x1019F7B6, 0x30),
    ("ancht_resource_helper", 0x1017FAF8, 0x80),
    ("ancht_state_release_helper", 0x101C0D2C, 0x80),
    ("ancht_param_helper_10", 0x1019F390, 0x60),
    ("ancht_param_helper_5", 0x1019F4AC, 0x60),
    ("at_ht_parser_copy_stub", 0x100A3CA4, 0x08),
    ("at_audio_token_copy_target", 0x100BBEC4, 0x06),
    ("set_ht_dl_parser_copy_target", 0x100BC0BC, 0x0E),
    ("set_ht_dl_numeric_parser_core", 0x100BBFD8, 0xE8),
    ("at_audio_tokenizer_core", 0x100BBE74, 0x60),
    ("at_audio_handler_thunk", 0x101AB454, 0x08),
    ("register_bitfield_helper", 0x101BA164, 0x70),
    ("at_audio_token_veneer", 0x101CE408, 0x20),
    ("at_ht_parser_veneer", 0x101CE718, 0x20),
    ("set_ht_dl_parser_veneer", 0x101CE988, 0x20),
    ("at_response_veneer", 0x101CECB8, 0x20),
    ("task_create_wrapper_veneer", 0x101CECD8, 0x08),
    ("at_response_output", 0x1009F19C, 0x100),
    ("task_create_wrapper", 0x100A0248, 0x90),
    ("task_descriptor_wrapper", 0x100B5184, 0xB0),
    ("cmsis_task_create_candidate", 0x100B8664, 0x120),
    ("commu_task_entry", 0x10095424, 0x220),
    ("packet_router", 0x100952C0, 0x140),
    ("sensor_ingest_callback", 0x100E3950, 0x180),
    ("sensor_packet_dispatch", 0x100DEB30, 0x80),
    ("at_response_sink", 0x1009EFF4, 0x180),
    ("daemon_task_entry", 0x100958F4, 0x120),
    ("daemon_callback_register", 0x10095B48, 0x80),
    ("daemon_callback_register_caller", 0x100D6780, 0x100),
    ("sensors_data_task_entry_mts_event_loop", 0x101885C4, 0x204),
    ("mts_upload_branch_a", 0x101884DA, 0x90),
    ("mts_upload_branch_b", 0x1018872C, 0xB0),
    ("mts_api_veneer_a", 0x101CE678, 0x20),
    ("mts_api_veneer_b", 0x101CE6A8, 0x20),
    ("mts_upload_helper", 0x10188288, 0x120),
    ("mts_api_copy_target_a", 0x100994F4, 0x180),
    ("mts_api_copy_target_b", 0x100BEA56, 0x120),
    ("mts_service_init_helper", 0x1018A7E8, 0x180),
    ("mts_table_registration_region", 0x10107C80, 0x180),
    ("task_descriptor_factory", 0x10094A9C, 0x90),
    ("dynamic_task_descriptor_caller", 0x100DB9F0, 0x120),
    ("cmsis_thread_create_caller", 0x100B78E4, 0x100),
    ("mts_event_table_registration", 0x10187B00, 0x300),
    ("mts_table_register_helper", 0x10187AB8, 0x80),
    ("mts_descriptor_processing_window_a", 0x101876B0, 0x180),
    ("mts_descriptor_processing_window_b", 0x101877D0, 0x180),
    ("mts_descriptor_processing_window_c", 0x101882B0, 0x180),
    ("mts_service_startup_veneer", 0x101CEB20, 0x20),
    ("mts_registration_status_veneer", 0x101CE4A0, 0x20),
    ("mts_event_record_validation_veneer", 0x101CE4C0, 0x20),
    ("mts_service_descriptor_register_impl", 0x1009EE78, 0xB0),
    ("mts_registration_status_helper_candidate", 0x100BF6B2, 0x90),
    ("mts_event_record_validation_helper_candidate", 0x1009676C, 0xA0),
    ("component05_session_state_handler_candidate", 0x100990BC, 0x200),
    ("component05_frame_processing_candidate_a", 0x100A5320, 0x360),
    ("component05_frame_processing_candidate_b", 0x100A5090, 0x100),
    ("component05_session_setup_candidate", 0x10097B5C, 0x140),
    ("quaternion_vector_transform_candidate", 0x100E43A4, 0x100),
    ("cmsis_thread_entry_candidate", 0x100B777C, 0x180),
    ("task_entry_trampoline_candidate", 0x10094A44, 0x100),
    ("task_descriptor_target_b_candidate", 0x100A18A4, 0x100),
    ("task_index_37_entry", 0x1018ABA8, 0x180),
    ("task_index_44_entry", 0x1017CF44, 0x180),
    ("task_index_47_entry", 0x1017D1BC, 0x180),
]

VENEERS = [
    ("at_audio_token", 0x101CE408),
    ("at_ht_numeric_parser", 0x101CE718),
    ("set_ht_dl_numeric_parser", 0x101CE988),
    ("at_response_output", 0x101CECB8),
    ("mts_api_a", 0x101CE678),
    ("mts_api_b", 0x101CE6A8),
    ("mts_setup_veneer", 0x101CE588),
    ("mts_event_wait_veneer", 0x101CE638),
    ("mts_event_dispatch_veneer", 0x101CE978),
    ("mts_clock_veneer", 0x101CEA28),
    ("mts_event_get_veneer", 0x101CE820),
    ("mts_event_record_veneer", 0x101CEC38),
    ("mts_status_veneer", 0x101CE4E8),
    ("mts_callback_veneer_a", 0x101CE8B0),
    ("mts_callback_veneer_b", 0x101CE898),
    ("mts_service_startup", 0x101CEB20),
    ("mts_registration_status", 0x101CE4A0),
    ("mts_event_record_validation", 0x101CE4C0),
    ("task_create_wrapper", 0x101CECD8),
]

COPY_SOURCE_BASE = 0x10094650
COPY_DEST_BASE = 0x00080188
COPY_LENGTH = 0x52AB8

def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()

def load_component(path: Path):
    stored = path.read_bytes()
    if path.suffix.lower() == ".xz":
        if len(stored) != XZ_SIZE or sha256(stored) != XZ_SHA256:
            raise ValueError("uploaded component_05.bin.xz size/SHA-256 mismatch")
        raw = lzma.decompress(stored)
        storage = {"path": str(path), "format": "xz", "size_bytes": len(stored), "sha256": sha256(stored)}
    else:
        raw = stored
        storage = {"path": str(path), "format": "raw", "size_bytes": len(stored), "sha256": sha256(stored)}
    if len(raw) != RAW_SIZE or sha256(raw) != RAW_SHA256:
        raise ValueError("decompressed component-05 size/SHA-256 mismatch")
    return raw, {"stored": storage, "raw_size_bytes": len(raw), "raw_sha256": sha256(raw),
                 "source_mapping_base": hex(SOURCE_BASE)}

def disassemble_region(raw: bytes, name: str, address: int, size: int):
    offset = address - SOURCE_BASE
    if offset < 0 or offset + size > len(raw):
        raise ValueError(f"{name}: address window outside component: {address:#x}")
    md = Cs(CS_ARCH_ARM, CS_MODE_THUMB | CS_MODE_LITTLE_ENDIAN)
    md.detail = True
    rows, calls = [], []
    for insn in md.disasm(raw[offset:offset + size], address):
        row = {"address": hex(insn.address), "payload_offset": hex(insn.address - SOURCE_BASE),
               "bytes": insn.bytes.hex(), "mnemonic": insn.mnemonic, "op_str": insn.op_str}
        if insn.mnemonic in ("bl", "blx"):
            immediate = next((op.imm for op in insn.operands if op.type == CS_OP_IMM), None)
            if immediate is not None:
                row["direct_target"] = hex(immediate & 0xFFFFFFFF)
                calls.append({"instruction": hex(insn.address), "mnemonic": insn.mnemonic,
                              "target": hex(immediate & 0xFFFFFFFF)})
            else:
                calls.append({"instruction": hex(insn.address), "mnemonic": insn.mnemonic,
                              "target": "indirect", "operands": insn.op_str})
        rows.append(row)
    rendered = "\n".join(
        f"{r['address']}  {r['bytes']:<10}  {r['mnemonic']:<8} {r['op_str']}" for r in rows
    ) + "\n"
    return {"name": name, "source_address": hex(address), "payload_offset": hex(offset),
            "requested_size": size, "decoded_instruction_count": len(rows),
            "instructions": rows, "calls": calls, "text": rendered}

def u32(raw: bytes, offset: int) -> int:
    return int.from_bytes(raw[offset:offset + 4], "little")

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("component", type=Path)
    ap.add_argument("--raw-output", type=Path)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    raw, source = load_component(args.component)
    if args.raw_output:
        args.raw_output.parent.mkdir(parents=True, exist_ok=True)
        args.raw_output.write_bytes(raw)
    (args.out / "disassembly").mkdir(parents=True, exist_ok=True)
    regions = []
    for name, address, size in REGIONS:
        result = disassemble_region(raw, name, address, size)
        if not result["decoded_instruction_count"]:
            raise RuntimeError(f"Capstone decoded no instructions for {name}")
        (args.out / "disassembly" / f"{name}.asm").write_text(result["text"], encoding="utf-8")
        result.pop("text")
        regions.append(result)
    command_entries = {
        "AT^AUDIO": {"entry_payload_offset": "0x95124", "name_pointer": hex(u32(raw, 0x95124)),
                     "type": u32(raw, 0x95128), "handler_thumb_pointer": hex(u32(raw, 0x9512C))},
        "AT^HT": {"entry_payload_offset": "0x95130", "name_pointer": hex(u32(raw, 0x95130)),
                  "type": u32(raw, 0x95134), "handler_thumb_pointer": hex(u32(raw, 0x95138))},
    }
    veneer_targets = []
    for name, address in VENEERS:
        offset = address - SOURCE_BASE
        literal_offset = (((address + 4) & ~3) - SOURCE_BASE)
        target = u32(raw, literal_offset)
        target_code = target & ~1
        mapped_source = None
        if COPY_DEST_BASE <= target_code < COPY_DEST_BASE + COPY_LENGTH:
            mapped_source = hex(COPY_SOURCE_BASE + (target_code - COPY_DEST_BASE))
        veneer_targets.append({
            "name": name,
            "veneer_source_address": hex(address),
            "veneer_payload_offset": hex(offset),
            "literal_payload_offset": hex(literal_offset),
            "literal_target_thumb_pointer": hex(target),
            "copied_code_source_target": mapped_source,
        })
    manifest = {
        "schema_version": 2, "artifact": "component-05-verified-thumb-disassembly",
        "source": source,
        "address_rule": "payload_offset = source_address - 0x10090000; copied-code RAM pointers require a separate inverse copy-map",
        "command_entries": command_entries,
        "veneer_targets": veneer_targets,
        "global_pointer_literals": {
            "set_ht_dl_state_global": {
                "literal_source_address": "0x101BEB30",
                "payload_offset": "0x12EB30",
                "value": hex(u32(raw, 0x12EB30)),
            },
            "register_base_for_set_ht_dl": {
                "literal_source_address": "0x101BA190",
                "payload_offset": "0x12A190",
                "value": hex(u32(raw, 0x12A190)),
            },
            "ancht_state_structure_base": {
                "literal_source_address": "0x1019F7AC",
                "payload_offset": "0x10F7AC",
                "value": hex(u32(raw, 0x10F7AC)),
            },
        },
        "regions": [{k:v for k,v in item.items() if k != "instructions"} for item in regions],
        "limitations": [
            "Linear disassembly windows do not prove function boundaries.",
            "Direct branch references are static code evidence, not runtime execution.",
            "No external AT ingress or physical transport is established.",
            "No real-time head-pose telemetry is established."
        ]
    }
    (args.out / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    (args.out / "command-table.json").write_text(json.dumps(command_entries, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({"stored_size": source["stored"]["size_bytes"],
                      "stored_sha256": source["stored"]["sha256"],
                      "raw_size": source["raw_size_bytes"], "raw_sha256": source["raw_sha256"],
                      "region_count": len(regions),
                      "decoded_instructions": sum(x["decoded_instruction_count"] for x in regions),
                      "out": str(args.out)}, indent=2))
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
