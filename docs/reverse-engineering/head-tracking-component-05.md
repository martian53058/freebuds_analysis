# Component 05 — head-tracking findings

**Evidence status:** all binary-specific claims below are inherited historical findings and remain **UNVERIFIED** until rechecked against the exact firmware.

## Why component 05
Earlier analysis identified component 05 as the strongest candidate for the earbud motion/rotation pipeline. Decompressed payload size was reported as 1,307,384 bytes and architecture as ARM Thumb-2.

## Candidate strings

| String | Reported component-05 payload offset | Interpretation |
|---|---:|---|
| sensors_data_task | 0x1D03 | Candidate sensor acquisition task |
| rotation_perdict_task | 0x1DF3 | Candidate rotation prediction task; spelling preserved |
| LiteAIRotationPredict | 0x621B1 | Predictor-related symbol/string |

A string occurrence is only a lead. It does not prove that a task is created, scheduled, or used in the shipping configuration.

## Reported functions

| Offset | Historical label | Required verification |
|---:|---|---|
| 0x53950 | Attitude update | Boundaries, inputs, outputs, callers |
| 0x53B4C | Quaternion prediction | Exact arithmetic, history layout, time base, horizon |
| 0x53F14 | AHRS fusion | Inputs, correction terms, update rate |
| 0x549F8 | Reference/static/relocalization | State machine, thresholds, reset semantics |
| 0x14EB28 | Sensor coordinate/side transform | Address space unresolved; do not assume payload offset |

## Predictor summary
The inherited analysis describes offset 0x53B4C as reading four historical quaternion samples, fitting/extrapolating each component using linear least squares, and normalizing the resulting quaternion.

Unknowns:
- sample timestamps and spacing;
- quaternion sign continuity (q and -q);
- prediction horizon and target timestamp;
- numerical guards and normalization fallback;
- frame convention and multiplication order;
- whether predictor output reaches Bluetooth transport or another task.

## Reported data regions

| Address | Historical interpretation | Status |
|---:|---|---|
| 0x2C9420 | Attitude history buffer | UNVERIFIED; address space unknown |
| 0x2C94E0 | Predicted attitude buffer | UNVERIFIED; address space unknown |
| 0x2C9560 | Bias region | UNVERIFIED; address space unknown |
| 0x2A5484 | Prediction target parameter | UNVERIFIED; address space unknown |
| 0x2A0348 | Time coordinate | UNVERIFIED; address space unknown |

Do not use these as absolute RAM addresses until memory mapping and relocation are recovered.

## Required method
1. Restore exact ZIP and hash it.
2. Extract component 05 and hash payload.
3. Re-find strings and compute xrefs.
4. Trace xrefs to task registration/creation.
5. Recover function boundaries from control flow, literal pools, calls and Thumb state.
6. Annotate callers, callees, arguments, globals and side effects.
7. Reconstruct raw sensor → AHRS → predicted rotation data flow.
8. Trace predicted rotation to transport/reporting.
9. Add deterministic parsing and math-validation scripts.

## Current conclusion
Component 05 is a strong target and quaternion prediction appears to be a key primitive. Complete runtime flow and phone-control interface are not established.
