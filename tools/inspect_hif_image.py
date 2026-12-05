#!/usr/bin/env python3
"""Read-only parser for the recovered HIF component-04 segment directory.

The offset field is preserved verbatim: repeated values mean it must not be
naively treated as an independent file offset for each segment.
"""
from __future__ import annotations

import argparse
import collections
import hashlib
import json
import struct
from pathlib import Path

MAGIC = b"HIF:"
SIGNATURE = bytes.fromhex("ca fe d0 0d")
MARKER = b"B270"
HEADER_VALUE_OFFSET = 0x78
SEGMENT_COUNT_OFFSET = 0x7C
SEGMENT_TABLE_OFFSET = 0x80
SEGMENT_STRIDE = 16


def _field_end(data: bytes, start: int, limit: int) -> int:
    """Return the first NUL/newline/CR terminator used by HIF metadata."""
    ends = [
        pos for pos in (
            data.find(b"\0", start, limit),
            data.find(b"\n", start, limit),
            data.find(b"\r", start, limit),
        )
        if pos >= 0
    ]
    return min(ends) if ends else -1


def extract_ascii_assignment(data: bytes, key: str):
    marker = key.encode("ascii") + b"="
    start = data.find(marker)
    if start < 0:
        return None
    start += len(marker)
    end = _field_end(data, start, min(len(data), start + 160))
    if end < 0:
        return None
    value = data[start:end].decode("ascii", "replace").strip()
    return value.strip('"')
def parse_hif(data: bytes) -> dict:
    if len(data) < SEGMENT_TABLE_OFFSET:
        raise ValueError("truncated HIF header")
    if data[:4] != MAGIC:
        raise ValueError("missing HIF: magic")
    if data[8:12] != SIGNATURE:
        raise ValueError("unexpected HIF signature")
    if data[20:24] != MARKER:
        raise ValueError("unexpected HIF marker")

    header_value = int.from_bytes(
        data[HEADER_VALUE_OFFSET:HEADER_VALUE_OFFSET + 4], "little"
    )
    count = int.from_bytes(
        data[SEGMENT_COUNT_OFFSET:SEGMENT_COUNT_OFFSET + 4], "little"
    )
    table_end = SEGMENT_TABLE_OFFSET + count * SEGMENT_STRIDE
    if count == 0 or table_end > len(data):
        raise ValueError("invalid HIF segment table bounds")

    xtensa_info = {
        key: extract_ascii_assignment(data, key)
        for key in ("HW_CONFIGID0", "HW_CONFIGID1", "HW_VERSION", "CORE_NAME")
    }
    compiler_marker = b"Xtensa Compiler Version "
    compiler_pos = data.find(compiler_marker)
    compiler_version = None
    if compiler_pos >= 0:
        compiler_start = compiler_pos + len(compiler_marker)
        compiler_end = _field_end(data, compiler_start, min(len(data), compiler_start + 64))
        if compiler_end >= 0:
            compiler_text = data[compiler_start:compiler_end].decode("ascii", "replace").strip()
            compiler_version = compiler_text.split()[0] if compiler_text else None

    rows = []
    for index in range(count):
        offset = SEGMENT_TABLE_OFFSET + index * SEGMENT_STRIDE
        segment_id, segment_type, offset_field, load_address, size = (
            struct.unpack_from("<HHIII", data, offset)
        )
        rows.append({
            "id": segment_id,
            "type": segment_type,
            "offset_field": hex(offset_field),
            "load_address_candidate": hex(load_address),
            "size_candidate": hex(size),
            "record_offset": hex(offset),
        })

    type_counts = collections.Counter(row["type"] for row in rows)
    offset_counts = collections.Counter(row["offset_field"] for row in rows)
    return {
        "format": "HIF",
        "signature": data[8:12].hex(" "),
        "marker": MARKER.decode("ascii"),
        "component_size": len(data),
        "component_sha256": hashlib.sha256(data).hexdigest(),
        "header_value_0x78": header_value,
        "header_value_0x78_hex": hex(header_value),
        "segment_count": count,
        "xtensa_info": xtensa_info,
        "xtensa_compiler_version": compiler_version,
        "segment_table_offset": hex(SEGMENT_TABLE_OFFSET),
        "segment_record_size": SEGMENT_STRIDE,
        "segment_table_end": hex(table_end),
        "segment_type_counts": {
            hex(key): value for key, value in sorted(type_counts.items())
        },
        "repeated_offset_fields": {
            key: value for key, value in sorted(offset_counts.items()) if value > 1
        },
        "segments": rows,
        "limitations": [
            "offset_field semantics are unresolved; repeated values prevent naive per-record slicing",
            "load_address and size are preserved as candidate fields only",
            "no segment extraction or execution is performed",
        ],
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("image", type=Path)
    parser.add_argument("--json", type=Path)
    args = parser.parse_args()
    report = parse_hif(args.image.read_bytes())
    rendered = json.dumps(report, indent=2)
    print(rendered)
    if args.json:
        args.json.write_text(rendered + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
