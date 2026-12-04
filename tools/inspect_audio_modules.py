#!/usr/bin/env python3
"""Inspect component-05 AT^AUDIO module descriptors and command tables.

This read-only parser is pinned to the recovered BTFT0018 image layout.
Module descriptors are [module_name_ptr, command_table_ptr, command_count].
Command entries are [command_name_ptr, type, handler_thumb_ptr].
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
from pathlib import Path

BASE = 0x10090000
DESCRIPTOR_START = 0x5B000
DESCRIPTOR_END = 0x5C100
MAX_COMMANDS = 0x80


def cstring(data: bytes, address: int, base: int = BASE) -> str | None:
    offset = address - base
    if offset < 0 or offset >= len(data):
        return None
    end = data.find(b"\0", offset, min(len(data), offset + 128))
    if end < 0 or end - offset > 100:
        return None
    raw = data[offset:end]
    if not raw or any(byte < 0x20 or byte > 0x7E for byte in raw):
        return None
    try:
        return raw.decode("ascii")
    except UnicodeDecodeError:
        return None


def parse_module_descriptors(
    data: bytes,
    base: int = BASE,
    start: int = DESCRIPTOR_START,
    end: int = DESCRIPTOR_END,
) -> list[dict]:
    modules = []
    for offset in range(start, min(end, len(data) - 12) + 1, 4):
        name_ptr = int.from_bytes(data[offset:offset + 4], "little")
        table_ptr = int.from_bytes(data[offset + 4:offset + 8], "little")
        count = int.from_bytes(data[offset + 8:offset + 12], "little")
        name = cstring(data, name_ptr, base)
        table_offset = table_ptr - base
        if not name or not re.fullmatch(r"[A-Za-z0-9_]+", name):
            continue
        if count > MAX_COMMANDS or table_offset < 0:
            continue
        if table_offset + count * 12 > len(data):
            continue
        commands = []
        valid_entries = 0
        for index in range(count):
            entry_offset = table_offset + index * 12
            command_ptr = int.from_bytes(data[entry_offset:entry_offset + 4], "little")
            command_type = int.from_bytes(data[entry_offset + 4:entry_offset + 8], "little")
            handler_ptr = int.from_bytes(data[entry_offset + 8:entry_offset + 12], "little")
            command_name = cstring(data, command_ptr, base)
            if command_name and re.fullmatch(r"[A-Za-z0-9_]+", command_name):
                valid_entries += 1
            commands.append({
                "index": index,
                "entry_payload_offset": hex(entry_offset),
                "name": command_name,
                "name_pointer": hex(command_ptr),
                "type": command_type,
                "handler_thumb_pointer": hex(handler_ptr),
                "handler_instruction_address": hex(handler_ptr & ~1),
            })
        if count and valid_entries != count:
            continue
        modules.append({
            "descriptor_payload_offset": hex(offset),
            "name": name,
            "name_pointer": hex(name_ptr),
            "table_pointer": hex(table_ptr),
            "table_payload_offset": hex(table_offset),
            "command_count": count,
            "commands": commands,
        })
    unique = {item["descriptor_payload_offset"]: item for item in modules}
    return list(unique.values())


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("component05", type=Path)
    parser.add_argument("--json", type=Path)
    args = parser.parse_args()
    data = args.component05.read_bytes()
    modules = parse_module_descriptors(data)
    report = {
        "component_size": len(data),
        "component_sha256": hashlib.sha256(data).hexdigest(),
        "descriptor_scan": [hex(DESCRIPTOR_START), hex(DESCRIPTOR_END)],
        "modules_found": len(modules),
        "modules": modules,
    }
    rendered = json.dumps(report, indent=2, ensure_ascii=False)
    print(rendered)
    if args.json:
        args.json.write_text(rendered + "\n", encoding="utf-8")
    return 0 if modules else 1


if __name__ == "__main__":
    raise SystemExit(main())
