#!/usr/bin/env python3
"""Verify immutable input layers in an authorized checkout; never fetch or write them."""
from __future__ import annotations

import argparse
import hashlib
import json
import re
from pathlib import Path, PurePosixPath


def load_inventory(manifest: Path) -> dict[str, dict]:
    data = json.loads(manifest.read_text(encoding="utf-8"))
    entries = {}
    for row in data["inventory"]:
        name = row["path"]
        p = PurePosixPath(name)
        if not name or name == "." or p.is_absolute() or ".." in p.parts or "\\" in name or ":" in name or str(p) != name:
            raise ValueError(f"invalid canonical artifact path: {name!r}")
        if name in entries:
            raise ValueError(f"duplicate path: {name}")
        if type(row["size_bytes"]) is not int or row["size_bytes"] < 0:
            raise ValueError(f"invalid size: {name}")
        if not re.fullmatch(r"[0-9a-f]{64}", row["sha256"]):
            raise ValueError(f"invalid SHA-256: {name}")
        entries[name] = row
    if not entries:
        raise ValueError("empty artifact inventory")
    return entries


def verify(root: Path, manifest: Path, required: list[str] | None = None) -> dict:
    root = root.resolve(strict=True)
    entries = load_inventory(manifest)
    selected = list(dict.fromkeys(required)) if required else list(entries)
    unknown = set(selected).difference(entries)
    if unknown:
        raise ValueError("unknown required paths: " + ", ".join(sorted(unknown)))
    results = []
    for name in selected:
        expected = entries[name]
        p = (root / name).resolve()
        if not p.is_relative_to(root):
            results.append({"path": name, "status": "outside_root"})
            continue
        if not p.is_file():
            results.append({"path": name, "status": "missing"})
            continue
        digest = hashlib.sha256()
        size = 0
        try:
            with p.open("rb") as stream:
                for block in iter(lambda: stream.read(1024 * 1024), b""):
                    digest.update(block)
                    size += len(block)
        except OSError as exc:
            results.append({"path": name, "status": "unreadable", "error": str(exc)})
            continue
        sha = digest.hexdigest()
        status = "verified" if size == expected["size_bytes"] and sha == expected["sha256"] else "mismatch"
        results.append({"path": name, "status": status, "size_bytes": size, "sha256": sha})
    return {"all_verified": all(r["status"] == "verified" for r in results), "results": results}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--manifest", type=Path, default=Path(__file__).resolve().parents[1] / "docs/artifacts/source-custody-audit-2026-12-09.json")
    parser.add_argument("--require", action="append", help="Exact manifest path; repeat to verify a stage subset. Default: all.")
    args = parser.parse_args()
    try:
        report = verify(args.root, args.manifest, args.require)
    except (OSError, ValueError, KeyError, TypeError) as exc:
        parser.exit(2, f"Invalid verification input: {exc}\n")
    print(json.dumps(report, indent=2))
    return 0 if report["all_verified"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
