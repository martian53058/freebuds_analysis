# Research checkpoint — 2026-12-05: HIF parser correction and timeout-resilient execution

## CI failure root cause

GitHub Actions runs 47489231619 and 47489304397 failed in the HIF parser tests. One fixture version returned no CORE_NAME; a later fixture revision returned a value containing literal backslashes around the quotes.

Inspection of the raw component04 extracted from the user's original update archive showed:
- assignment fields in .xtensa.info are line-delimited with LF;
- quoted values are ordinary double-quoted strings;
- compiler build records use NUL termination.

The previous parser searched only for the two-character literal sequence backslash-zero, and the fixture itself used escaped text rather than the real binary delimiters. This caused the synthetic tests to disagree with the real image format.

## Root-level validation

Original archive:
- ZIP SHA-256: d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520
- updatepkg.bin SHA-256: 4dadd55cec23bb4f02608daeee83d7c20040d741bca7725b65e378d58a2a9a77

Component04:
- size: 1,266,272 bytes;
- SHA-256: e61b97ac9da242ad060c7aad3e1f08c5202e0e68b46d44f81069b048bdc116c6;
- matches package table digest.

The corrected parser extracts CORE_NAME=H_3Z_ides, HW_VERSION=LX7.0.5, HW_CONFIGID0=0xc3b3dbfe, HW_CONFIGID1=0x214698fe and Xtensa Compiler Version 12.0.5. It reports 72 HIF segment records and the expected segment type counts.

Local dynamic tests:
- synthetic HIF directory: PASS;
- invalid signature rejection: PASS;
- real component04 parsing: PASS.
Result: 3/3 passed.

## Timeout and continuation design

tools/run_tests_with_timeout.py launches each test_*.py module as an independent subprocess:
- 60-second per-module timeout;
- 720-second overall budget;
- after a module timeout, records the timeout and continues to later modules;
- final exit code remains nonzero if any module failed, timed out, or was not run.

The GitHub Actions job has a 15-minute hard timeout and keeps per-ref concurrency cancellation. This does not override the ChatGPT host's own tool-call timeout; research work is still split into short phases and saved as durable checkpoints.

## Current boundary

The HIF parser correction is locally validated against the exact component04. The full repository suite must be re-run on the new atomic commit. Firmware binaries remain local and are not committed to the public repository.
