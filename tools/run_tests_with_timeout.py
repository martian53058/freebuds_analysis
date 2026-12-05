#!/usr/bin/env python3
"""Run each unittest file in its own process and continue after a timeout."""
from __future__ import annotations
import argparse
import subprocess
import sys
import time
from pathlib import Path


def run_test_file(test_file: Path, test_dir: Path, repo_root: Path, timeout_seconds: float):
    command = [sys.executable, "-m", "unittest", "discover", "-s", str(test_dir), "-p", test_file.name, "-v"]
    started = time.monotonic()
    try:
        result = subprocess.run(command, cwd=repo_root, text=True, stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT, timeout=timeout_seconds, check=False)
    except subprocess.TimeoutExpired as exc:
        output = exc.stdout or b""
        if isinstance(output, bytes):
            output = output.decode("utf-8", "replace")
        return {"file": test_file.name, "status": "timeout",
                "elapsed_seconds": round(time.monotonic() - started, 3),
                "returncode": None, "output": output}
    return {"file": test_file.name,
            "status": "passed" if result.returncode == 0 else "failed",
            "elapsed_seconds": round(time.monotonic() - started, 3),
            "returncode": result.returncode, "output": result.stdout}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--per-module-timeout", type=float, default=60.0)
    parser.add_argument("--overall-timeout", type=float, default=720.0)
    args = parser.parse_args()
    if args.per_module_timeout <= 0 or args.overall_timeout <= 0:
        parser.error("timeouts must be positive")
    root = Path(__file__).resolve().parents[1]
    test_dir = root / "tests"
    test_files = sorted(test_dir.glob("test_*.py"))
    if not test_files:
        print("No test_*.py files found", file=sys.stderr)
        return 2
    started = time.monotonic()
    results = []
    for index, test_file in enumerate(test_files):
        elapsed = time.monotonic() - started
        if elapsed >= args.overall_timeout:
            results.extend({"file": f.name, "status": "not_run_overall_timeout"} for f in test_files[index:])
            break
        module_timeout = min(args.per_module_timeout, args.overall_timeout - elapsed)
        print(f"\n=== {test_file.name} (timeout {module_timeout:.1f}s) ===", flush=True)
        result = run_test_file(test_file, test_dir, root, module_timeout)
        results.append(result)
        output = result.get("output", "")
        if output:
            print(output, end="" if output.endswith("\n") else "\n", flush=True)
        print(f"[{result['status']}] {test_file.name} ({result.get('elapsed_seconds', 0):.3f}s)", flush=True)
        # Continue after failed/timed-out modules; report all failures at the end.
    passed = sum(r["status"] == "passed" for r in results)
    failed = sum(r["status"] == "failed" for r in results)
    timed_out = sum(r["status"] == "timeout" for r in results)
    not_run = sum(r["status"] == "not_run_overall_timeout" for r in results)
    print(f"\nSUMMARY: passed={passed} failed={failed} timed_out={timed_out} not_run={not_run}")
    return 0 if failed == 0 and timed_out == 0 and not_run == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
