#!/usr/bin/env python3
"""Extract the known BTFT0018 updatepkg.bin component layout and verify hashes.

This parser is intentionally pinned to the recovered package revision. Every
output is checked against the SHA-256 recorded in the package component table.
It does not modify the source package and does not publish firmware payloads.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import lzma
import struct
from pathlib import Path

TABLE_OFFSET = 0xB4
TABLE_STRIDE = 0x30
TABLE_COUNT = 8
RAW_OFFSETS = {
    1: 0x4EA,
    6: 0x2185B0,
    7: 0x26EB49,
    9: 0x32CD4B,
    10: 0x33AC35,
}
COMPRESSED_OFFSETS = {
    3: 0x10764,
    4: 0xA23C9,
    5: 0x16D7A4,
}
COMPONENT_LABELS = {10: "0A"}
OVERHEAD = 0x202


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def parse_component_table(package: bytes) -> list[dict]:
    records = []
    for index in range(TABLE_COUNT):
        off = TABLE_OFFSET + index * TABLE_STRIDE
        record = package[off:off + TABLE_STRIDE]
        if len(record) != TABLE_STRIDE:
            raise ValueError(f"truncated component table record {index}")
        component_id, flags = struct.unpack_from(">HH", record, 0)
        field1, compressed_size, declared_size = struct.unpack_from(">III", record, 4)
        records.append({
            "id": component_id,
            "flags": flags,
            "field1": field1,
            "compressed_size": compressed_size,
            "declared_size": declared_size,
            "sha256": record[16:48].hex(),
        })
    return records


def decompress_hwcompress(data: bytes) -> tuple[bytes, dict]:
    if data[:13] != b"hwcompress10@":
        raise ValueError("missing hwcompress10@ marker")

    output_size = int.from_bytes(data[13:17], "big")
    chunk_kib = data[17]
    properties = data[18]
    dictionary_size = int.from_bytes(data[19:23], "little")
    if chunk_kib == 0 or properties > 224:
        raise ValueError("invalid LZMA container parameters")

    lc = properties % 9
    lp = (properties // 9) % 5
    pb = properties // 45
    filters = [{
        "id": lzma.FILTER_LZMA1,
        "dict_size": dictionary_size,
        "lc": lc,
        "lp": lp,
        "pb": pb,
    }]

    chunk_size = chunk_kib * 1024
    pos = 23
    output = bytearray()
    chunks = []
    while len(output) < output_size:
        if pos + 4 > len(data):
            raise ValueError("truncated compressed-block length")
        compressed_length = int.from_bytes(data[pos:pos + 4], "big")
        pos += 4
        if compressed_length <= 0 or pos + compressed_length > len(data):
            raise ValueError("invalid compressed-block length")

        compressed = data[pos:pos + compressed_length]
        pos += compressed_length
        decoded = lzma.decompress(
            compressed, format=lzma.FORMAT_RAW, filters=filters
        )
        expected = min(chunk_size, output_size - len(output))
        if len(decoded) != expected:
            raise ValueError(
                f"block decoded {len(decoded)} bytes; expected {expected}"
            )
        output.extend(decoded)
        chunks.append({
            "compressed_bytes": compressed_length,
            "output_bytes": len(decoded),
        })

    metadata = {
        "output_size": output_size,
        "chunk_size": chunk_size,
        "lzma_properties": properties,
        "lc": lc,
        "lp": lp,
        "pb": pb,
        "dictionary_size": dictionary_size,
        "chunk_count": len(chunks),
        "compressed_bytes_consumed": pos,
        "trailing_bytes": len(data) - pos,
        "chunks": chunks,
    }
    return bytes(output), metadata


def extract(package_path: Path, output_dir: Path) -> dict:
    package = package_path.read_bytes()
    table = parse_component_table(package)
    output_dir.mkdir(parents=True, exist_ok=True)
    results = []

    for entry in table:
        cid = entry["id"]
        if cid in COMPRESSED_OFFSETS:
            start = COMPRESSED_OFFSETS[cid]
            length = entry["compressed_size"]
            source = package[start:start + length]
            if len(source) != length:
                raise ValueError(f"component {cid:02X}: truncated compressed data")
            payload, compression = decompress_hwcompress(source)
            if len(payload) != entry["declared_size"] - OVERHEAD:
                raise ValueError(
                    f"component {cid:02X}: output length disagrees with table"
                )
        elif cid in RAW_OFFSETS:
            start = RAW_OFFSETS[cid]
            length = entry["declared_size"] - OVERHEAD
            payload = package[start:start + length]
            compression = {"format": "raw", "trailing_bytes": OVERHEAD}
            if len(payload) != length:
                raise ValueError(f"component {cid:02X}: truncated raw data")
        else:
            raise ValueError(f"no known payload mapping for component {cid:02X}")

        digest = sha256(payload)
        matched = digest == entry["sha256"]
        label = COMPONENT_LABELS.get(cid, f"{cid:02d}")
        filename = f"component_{label}.bin"
        destination = output_dir / filename
        destination.write_bytes(payload)
        result = {
            "component": f"{cid:02X}",
            "package_payload_offset": hex(start),
            "size": len(payload),
            "sha256": digest,
            "table_sha256": entry["sha256"],
            "matches": matched,
            "file": filename,
            "compression": compression,
        }
        results.append(result)
        print(json.dumps(result))
        if not matched:
            raise ValueError(f"component {cid:02X}: SHA-256 mismatch")

    report = {
        "updatepkg_sha256": sha256(package),
        "component_count": len(results),
        "all_hashes_match": all(row["matches"] for row in results),
        "components": results,
    }
    (output_dir / "manifest.json").write_text(
        json.dumps(report, indent=2) + "\n", encoding="utf-8"
    )
    return report


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("updatepkg", type=Path)
    parser.add_argument("--out", type=Path, default=Path("components"))
    args = parser.parse_args()
    report = extract(args.updatepkg, args.out)
    print(json.dumps({
        "updatepkg_sha256": report["updatepkg_sha256"],
        "component_count": report["component_count"],
        "all_hashes_match": report["all_hashes_match"],
    }, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
