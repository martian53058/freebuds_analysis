#!/usr/bin/env python3
"""Dynamically validate reconstructed SBC resources with FFmpeg."""
from __future__ import annotations

import argparse
import json
import shutil
import subprocess
from pathlib import Path


def validate(directory: Path, ffmpeg: str) -> dict:
    files = sorted(directory.glob("*.sbc"))
    results = []
    for path in files:
        process = subprocess.run(
            [
                ffmpeg, "-hide_banner", "-v", "error",
                "-f", "sbc", "-i", str(path), "-f", "null", "-",
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        results.append({
            "file": path.name,
            "size": path.stat().st_size,
            "exit_code": process.returncode,
            "stderr": process.stderr.strip(),
        })
    report = {
        "ffmpeg": ffmpeg,
        "file_count": len(results),
        "passed": sum(item["exit_code"] == 0 for item in results),
        "failed": sum(item["exit_code"] != 0 for item in results),
        "files": results,
    }
    print(json.dumps(report, indent=2))
    (directory / "ffmpeg_validation.json").write_text(
        json.dumps(report, indent=2) + "\n", encoding="utf-8"
    )
    return report


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--ffmpeg", default="ffmpeg")
    args = parser.parse_args()
    executable = shutil.which(args.ffmpeg)
    if not executable:
        parser.error(f"FFmpeg not found: {args.ffmpeg}")
    report = validate(args.directory, executable)
    return 0 if report["file_count"] and report["failed"] == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
