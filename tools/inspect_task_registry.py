#!/usr/bin/env python3
"""Inspect the recovered component-05 RTOS task descriptor tables.

The task table is image-specific. The primary records are
[name_ptr_in_copied_data, stack_size_bytes, entry_thumb_pointer].
The name pointers refer to the initialized-data region copied from
0x100901E0 to 0x20001000. This parser is read-only.
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

BASE = 0x10090000
DATA_SOURCE = 0x100901E0
DATA_DESTINATION = 0x20001000
TASK_TABLE_OFFSET = 0x31B0
TASK_COUNT = 4
TASK_STRIDE = 12
AUX_TABLE_OFFSET = 0x2F88
AUX_TASK_COUNT = 4
AUX_TASK_STRIDE = 16


def read_cstring(data: bytes, offset: int) -> str:
    if offset < 0 or offset >= len(data):
        raise ValueError(f"string offset out of range: {offset:#x}")
    end = data.find(b"\0", offset, min(len(data), offset + 128))
    if end < 0:
        raise ValueError(f"unterminated task name at {offset:#x}")
    return data[offset:end].decode("ascii")


def ram_name_to_payload_offset(address: int) -> int:
    if address < DATA_DESTINATION:
        raise ValueError(f"task name pointer is not in initialized RAM: {address:#x}")
    return (DATA_SOURCE - BASE) + (address - DATA_DESTINATION)


def parse_tasks(data: bytes) -> dict:
    tasks = []
    for index in range(TASK_COUNT):
        off = TASK_TABLE_OFFSET + index * TASK_STRIDE
        name_ptr, stack_size, entry = (
            int.from_bytes(data[off + i:off + i + 4], "little")
            for i in (0, 4, 8)
        )
        name_off = ram_name_to_payload_offset(name_ptr)
        entry_code = entry & ~1
        tasks.append({
            "index": index,
            "descriptor_payload_offset": hex(off),
            "name": read_cstring(data, name_off),
            "name_ram_pointer": hex(name_ptr),
            "name_payload_offset": hex(name_off),
            "stack_size_bytes": stack_size,
            "entry_thumb_pointer": hex(entry),
            "entry_instruction_address": hex(entry_code),
            "entry_payload_offset": hex(entry_code - BASE),
        })

    auxiliary = []
    for index in range(AUX_TASK_COUNT):
        off = AUX_TABLE_OFFSET + index * AUX_TASK_STRIDE
        name_ptr = int.from_bytes(data[off:off + 4], "little")
        values = [
            int.from_bytes(data[off + 4 + i * 4:off + 8 + i * 4], "little")
            for i in range(3)
        ]
        name_off = ram_name_to_payload_offset(name_ptr)
        auxiliary.append({
            "index": index,
            "descriptor_payload_offset": hex(off),
            "name": read_cstring(data, name_off),
            "name_ram_pointer": hex(name_ptr),
            "values": values,
            "values_hex": [hex(value) for value in values],
            "semantics": "unresolved; do not label as priority/affinity without call-site proof",
        })

    return {"tasks": tasks, "auxiliary_config": auxiliary}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("component05", type=Path)
    parser.add_argument("--json", type=Path)
    args = parser.parse_args()
    data = args.component05.read_bytes()
    parsed = parse_tasks(data)
    report = {
        "component_size": len(data),
        "component_sha256": hashlib.sha256(data).hexdigest(),
        "task_table_payload_offset": hex(TASK_TABLE_OFFSET),
        "task_count": len(parsed["tasks"]),
        **parsed,
    }
    rendered = json.dumps(report, indent=2, ensure_ascii=False)
    print(rendered)
    if args.json:
        args.json.write_text(rendered + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
