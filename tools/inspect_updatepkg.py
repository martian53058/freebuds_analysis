#!/usr/bin/env python3
"""Inspect the FreeBuds Pro 3 updatepkg.bin container without modifying firmware.

Sequential component offsets are explicitly labelled CANDIDATE: the recorded
32-byte digest fields do not match SHA-256 of the stored byte slices. This tool
reports that mismatch rather than silently treating the layout as verified.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct
import zipfile
from pathlib import Path
from typing import Any

ZIP_MEMBER_ROOT = "data/accessory/firmware/para_data/firmware/btft0018/"
UPDATEPKG_MEMBER = ZIP_MEMBER_ROOT + "updatepkg.bin"
VERSION_MEMBER = ZIP_MEMBER_ROOT + "version.txt"
DATE_MEMBER = ZIP_MEMBER_ROOT + "date"
FILELIST_MEMBER = "data/accessory/firmware/para_meta/filelist.prop"

COMPONENT_RECORD_OFFSETS = (0xE4, 0x114, 0x144, 0x174, 0x1A4, 0x1D4, 0x204)
HWC_MAGIC = b"hwcompress10@"


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def read_c_string(data: bytes, offset: int, max_len: int = 64) -> str:
    raw = data[offset : offset + max_len].split(b"\0", 1)[0]
    return raw.decode("ascii", "replace")


def parse_component_record(package: bytes, offset: int) -> dict[str, Any]:
    if offset < 0 or offset + 48 > len(package):
        raise ValueError(f"component record at {offset:#x} is truncated")
    component_id, flags, field0, field1, field2 = struct.unpack_from(">HHIII", package, offset)
    digest = package[offset + 16 : offset + 48]
    return {
        "record_offset": offset,
        "component_id": component_id,
        "flags": flags,
        "field0": field0,
        "field1": field1,
        "field2": field2,
        "digest_field_hex": digest.hex(),
    }


def find_hwcompress_headers(data: bytes) -> list[dict[str, Any]]:
    found: list[dict[str, Any]] = []
    cursor = 0
    while True:
        pos = data.find(HWC_MAGIC, cursor)
        if pos < 0:
            break
        size_offset = pos + len(HWC_MAGIC)
        output_size = struct.unpack_from(">I", data, size_offset)[0] if size_offset + 4 <= len(data) else None
        found.append({
            "offset": pos,
            "output_size_field": output_size,
            "following_16_bytes_hex": data[size_offset : size_offset + 16].hex(),
        })
        cursor = pos + 1
    return found


def inspect_updatepkg(package: bytes) -> dict[str, Any]:
    if len(package) < 0x400:
        raise ValueError("updatepkg.bin is too small to contain the recovered header")

    header_word = struct.unpack_from(">I", package, 0)[0]
    embedded_date = read_c_string(package, 0x90, 10)
    embedded_time = read_c_string(package, 0xA0, 8)

    records = [parse_component_record(package, off) for off in COMPONENT_RECORD_OFFSETS]
    candidate_cursor = header_word
    candidate_layout: list[dict[str, Any]] = []

    for record in records:
        stored_length = record["field1"] if record["field1"] else record["field2"]
        start = candidate_cursor
        end = start + stored_length
        stored = package[start:end] if end <= len(package) else b""
        candidate_layout.append({
            **record,
            "candidate_stored_offset": start,
            "candidate_stored_end": end,
            "candidate_stored_length": len(stored),
            "candidate_stored_sha256": sha256(stored) if stored else None,
            "digest_field_matches_sha256_of_candidate_slice": bool(stored) and sha256(stored) == record["digest_field_hex"],
            "hwcompress_headers": find_hwcompress_headers(stored),
        })
        candidate_cursor = end

    special_record = {
        "record_offset": 0xB0,
        "raw_hex": package[0xB0:0xE4].hex(),
        "component_id": struct.unpack_from(">H", package, 0xB0)[0],
        "flags": struct.unpack_from(">H", package, 0xB2)[0],
        "field_a": struct.unpack_from(">I", package, 0xB4)[0],
        "field_b": struct.unpack_from(">I", package, 0xB8)[0],
        "field_c": struct.unpack_from(">I", package, 0xBC)[0],
    }
    component8_descriptor = {
        "record_offset": 0x234,
        "component_id": struct.unpack_from(">H", package, 0x234)[0],
        "field16": struct.unpack_from(">H", package, 0x236)[0],
        "model_string": read_c_string(package, 0x238, 32),
        "raw_prefix_hex": package[0x234:0x260].hex(),
    }

    return {
        "package_size": len(package),
        "package_sha256": sha256(package),
        "header_u32_be_at_0": header_word,
        "header_u32_be_at_0_hex": hex(header_word),
        "embedded_package_date": embedded_date,
        "embedded_package_time": embedded_time,
        "special_record_0xB0": special_record,
        "component8_descriptor": component8_descriptor,
        "candidate_layout_hypothesis": "sequential payloads beginning at header_u32_be_at_0; not verified by digest checks",
        "component_records": candidate_layout,
        "candidate_payload_end": candidate_cursor,
        "file_end": len(package),
        "trailing_bytes_after_candidate_components": len(package) - candidate_cursor,
        "limitations": [
            "The 32-byte digest fields do not match SHA-256 of the candidate stored slices.",
            "The candidate sequential offsets must not be treated as confirmed component offsets.",
            "The hwcompress10@ output-size fields are parsed, but the compression stream has not been decoded.",
        ],
    }


def inspect_zip(zip_path: Path) -> dict[str, Any]:
    with zipfile.ZipFile(zip_path, "r") as archive:
        names = set(archive.namelist())
        required = (UPDATEPKG_MEMBER, VERSION_MEMBER, DATE_MEMBER, FILELIST_MEMBER)
        missing = [name for name in required if name not in names]
        if missing:
            raise ValueError("ZIP is missing expected members: " + ", ".join(missing))
        package = archive.read(UPDATEPKG_MEMBER)
        version_text = archive.read(VERSION_MEMBER).decode("utf-8-sig", "replace").strip()
        date_text = archive.read(DATE_MEMBER).decode("utf-8-sig", "replace").strip()
        filelist_text = archive.read(FILELIST_MEMBER).decode("utf-8-sig", "replace").strip()
        zip_hash = sha256(zip_path.read_bytes())

    return {
        "source_zip_size": zip_path.stat().st_size,
        "source_zip_sha256": zip_hash,
        "version_txt": version_text,
        "date_file": date_text,
        "filelist_prop": filelist_text,
        "updatepkg": inspect_updatepkg(package),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("zip_path", type=Path, help="path to update_accessory_fw.zip")
    parser.add_argument("--output", type=Path, help="optional JSON output path")
    args = parser.parse_args()
    report = inspect_zip(args.zip_path)
    rendered = json.dumps(report, ensure_ascii=False, indent=2)
    if args.output:
        args.output.write_text(rendered + "\n", encoding="utf-8")
    print(rendered)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
