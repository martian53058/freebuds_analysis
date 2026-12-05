# CI failure root cause — 2026-12-05

## Observed failure

GitHub Actions run 47389023039 (head `e40075cad84d558eb8823952034830626ac63df1`) failed in `python -m unittest discover -s tests -v`.

The exact failing assertion was:

~~~text
AssertionError: 'sensors_data_tassensors_data_task' != 'sensors_data_task'
Ran 27 tests
FAILED (failures=1, skipped=2)
~~~

The error is deterministic and occurs in the synthetic fixture builder in `tests/test_task_registry.py`.

## Root cause

The fixture used:
- metadata name at `mo = 0x1D00 + index * 0x20`;
- stack name at `so = mo + 0x10`.

For `sensors_data_task`, the metadata string is longer than 0x10 bytes, so the stack-name bytes overwrite its tail. The parser correctly reads the resulting concatenated bytes. This is a test-data overlap, not a parser defect or firmware defect.

## Fix

Use non-overlapping 0x40-byte slots:
- metadata name at `mo = 0x1000 + index * 0x40`;
- stack name at `so = mo + 0x20`.

The corrected synthetic test and the real-image parser test were run locally against component 05 extracted from the user's archive. Both passed (2/2).

## Why the project appeared to stall

The previous sync procedure made one GitHub commit per file. Every push triggered the same workflow, creating a large series of redundant failing runs. The workflow now uses a per-ref concurrency group with `cancel-in-progress: true`. Research updates should be batched into a single Git tree and commit, then verified by reading back the branch head and workflow result.

## What remains

- Wait for the full GitHub Actions suite on the corrected commit.
- Run firmware-only integration tests locally against the exact component hash; do not commit proprietary firmware payloads.
- Continue task creation callsite tracing and the sensor → predictor → output path. The four target task entrypoints remain unresolved.
