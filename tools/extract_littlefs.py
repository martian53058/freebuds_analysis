#!/usr/bin/env python3
"""Read-only reconstruction of the FreeBuds Pro 3 component-07 LittleFS image.

The recovered image is LittleFS v2.0, 4096-byte blocks, 190 blocks. This
image-specific reader validates the root metadata pair and every metadata
commit CRC, merges append-only commits, and reconstructs CTZ-backed root files.
It never mounts read-write, formats, or changes the source image.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import zlib
from pathlib import Path

BLOCK_SIZE = 4096
BLOCK_COUNT = 190
NULL_BLOCK = 0xFFFFFFFF


def parse_tags(block: bytes) -> tuple[int, list[dict]]:
    if len(block) != BLOCK_SIZE:
        raise ValueError("metadata block must be exactly 4096 bytes")
    revision = int.from_bytes(block[:4], "little")
    pos = 4
    previous = 0xFFFFFFFF
    commit_start = 0
    commits = []
    tags = []

    while pos + 4 <= BLOCK_SIZE:
        raw = int.from_bytes(block[pos:pos + 4], "big")
        tag = raw ^ previous
        if tag in (0, 0xFFFFFFFF) or (tag >> 31):
            break

        type3 = (tag >> 20) & 0x7FF
        type1 = (tag >> 28) & 0x7
        chunk = (tag >> 20) & 0xFF
        file_id = (tag >> 10) & 0x3FF
        size = tag & 0x3FF
        if size == 0x3FF:
            size = 0
        data_start = pos + 4
        data_end = data_start + size
        if data_end > BLOCK_SIZE:
            break

        data = block[data_start:data_end]
        tags.append({
            "tag": tag,
            "type3": type3,
            "type1": type1,
            "chunk": chunk,
            "id": file_id,
            "size": size,
            "data": data,
            "offset": pos,
        })

        if type1 == 5:
            stored = int.from_bytes(data[:4], "little") if len(data) >= 4 else None
            calculated = zlib.crc32(block[commit_start:data_start]) ^ 0xFFFFFFFF
            if stored != calculated:
                raise ValueError(
                    f"metadata CRC mismatch at {pos:#x}: "
                    f"{stored!r} != {calculated:#x}"
                )
            commits.append({
                "start": commit_start,
                "crc_tag_offset": pos,
                "stored_crc": stored,
                "calculated_crc": calculated,
                "tags": tags,
            })
            previous = tag ^ 0x80000000
            commit_start = data_end
            pos = data_end
            tags = []
            continue

        previous = tag
        pos = data_end

    return revision, commits


def ctz_index(size: int, block_size: int = BLOCK_SIZE) -> tuple[int, int]:
    """Return CTZ block index and byte offset for a logical file position."""
    b = block_size - 8
    index = size // b
    if index == 0:
        return 0, size
    index = (size - 4 * ((index - 1).bit_count() + 2)) // b
    offset = size - b * index - 4 * index.bit_count()
    return index, offset


def trailing_zeros(value: int) -> int:
    if value == 0:
        return 32
    return (value & -value).bit_length() - 1


def ctz_find(
    image: bytes, head: int, file_size: int, position: int,
    block_size: int = BLOCK_SIZE,
) -> tuple[int, int]:
    block_count = len(image) // block_size
    current, _ = ctz_index(file_size - 1, block_size)
    target, offset = ctz_index(position, block_size)
    while current > target:
        skip = min((current - target).bit_length() - 1, trailing_zeros(current))
        if not 0 <= head < block_count:
            raise ValueError(f"CTZ block out of range: {head}")
        pointer_offset = 4 * skip
        pointer = image[
            head * block_size + pointer_offset:
            head * block_size + pointer_offset + 4
        ]
        if len(pointer) != 4:
            raise ValueError("truncated CTZ pointer")
        head = int.from_bytes(pointer, "little")
        current -= 1 << skip
    if not 0 <= head < block_count:
        raise ValueError(f"CTZ head out of range: {head}")
    return head, offset


def read_ctz(
    image: bytes, head: int, size: int, block_size: int = BLOCK_SIZE,
) -> bytes:
    output = bytearray()
    position = 0
    while position < size:
        block, offset = ctz_find(image, head, size, position, block_size)
        count = min(size - position, block_size - offset)
        if count <= 0:
            raise ValueError("invalid CTZ data range")
        start = block * block_size + offset
        chunk = image[start:start + count]
        if len(chunk) != count:
            raise ValueError("truncated CTZ data block")
        output.extend(chunk)
        position += count
    if len(output) != size:
        raise ValueError("reconstructed file size mismatch")
    return bytes(output)


def get_root_entries(image: bytes) -> dict:
    if len(image) != BLOCK_SIZE * BLOCK_COUNT:
        raise ValueError(
            f"unexpected filesystem size {len(image)}; "
            f"expected {BLOCK_SIZE * BLOCK_COUNT}"
        )
    pair = []
    for block_id in (0, 1):
        block = image[block_id * BLOCK_SIZE:(block_id + 1) * BLOCK_SIZE]
        revision, commits = parse_tags(block)
        if not commits:
            raise ValueError(f"no valid metadata commit in root block {block_id}")
        pair.append((revision, block_id, commits))

    revision, block_id, commits = max(pair, key=lambda item: item[0])
    records: dict[int, dict] = {}
    # Metadata commits are deltas; merge them in commit order.
    for commit in commits:
        for tag in commit["tags"]:
            file_id = tag["id"]
            if tag["type3"] == 0x4FF:
                records.pop(file_id, None)
            elif tag["type3"] == 0x401:
                records.setdefault(file_id, {})
            elif tag["type1"] == 0:
                records.setdefault(file_id, {})["name"] = tag["data"].decode("ascii")
                records[file_id]["file_type"] = tag["chunk"]
            elif tag["type3"] == 0x201:
                records.setdefault(file_id, {})["inline"] = tag["data"]
                records[file_id].pop("head", None)
                records[file_id].pop("size", None)
            elif tag["type3"] == 0x202:
                if len(tag["data"]) != 8:
                    raise ValueError("invalid CTZ structure")
                records.setdefault(file_id, {}).pop("inline", None)
                records[file_id]["head"] = int.from_bytes(tag["data"][:4], "little")
                records[file_id]["size"] = int.from_bytes(tag["data"][4:8], "little")
            elif tag["type3"] == 0x200:
                records.setdefault(file_id, {})["dir_pair"] = [
                    int.from_bytes(tag["data"][:4], "little"),
                    int.from_bytes(tag["data"][4:8], "little"),
                ]

    return {
        "root_block": block_id,
        "root_revision": revision,
        "commit_count": len(commits),
        "records": records,
    }


def extract(image_path: Path, output_dir: Path) -> dict:
    image = image_path.read_bytes()
    root = get_root_entries(image)
    output_dir.mkdir(parents=True, exist_ok=True)
    files = []

    for file_id, record in sorted(root["records"].items()):
        if "name" not in record or record.get("file_type") != 1:
            continue
        if "head" in record:
            data = read_ctz(image, record["head"], record["size"])
        elif "inline" in record:
            data = record["inline"]
        else:
            raise ValueError(f"{record['name']} has no file data structure")

        destination = output_dir / record["name"]
        destination.write_bytes(data)
        files.append({
            "id": file_id,
            "name": record["name"],
            "head_block": record.get("head"),
            "size": len(data),
            "sha256": hashlib.sha256(data).hexdigest(),
        })

    report = {
        "filesystem": "LittleFS v2.0",
        "block_size": BLOCK_SIZE,
        "block_count": BLOCK_COUNT,
        "root_block": root["root_block"],
        "root_revision": root["root_revision"],
        "valid_commit_count": root["commit_count"],
        "file_count": len(files),
        "files": files,
        "limitations": [
            "This reader handles the recovered image's root directory and CTZ/inline files.",
            "It does not implement generic nested-directory traversal or write operations.",
            "The source image is read-only and is never modified.",
        ],
    }
    (output_dir / "manifest.json").write_text(
        json.dumps(report, indent=2) + "\n", encoding="utf-8"
    )
    print(json.dumps(report, indent=2))
    return report


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("image", type=Path)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    report = extract(args.image, args.out)
    return 0 if report["file_count"] > 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
