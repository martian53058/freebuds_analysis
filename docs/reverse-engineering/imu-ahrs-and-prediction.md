# IMU, AHRS and rotation prediction

**Superseded cross-image attribution (2026-12-09):** 0x2032 is strongly inferred HCI LE Set PHY in component03. The earlier component03-to-component05 sensor edge is withdrawn. See the latest class3/commu report in research/2026-12-09-class3-commu-and-component03-correction.md. Historical text follows.


**Status:** static component-05 disassembly has been revalidated against the exact extracted component payload. The full runtime data path is not yet established.

## Working pipeline hypothesis

~~~text
IMU sensor acquisition
        |
        v
calibration / bias / axis-side transform
        |
        v
accelerometer + gyroscope preprocessing
        |
        v
sensor filtering / attitude update / AHRS
        |
        v
timestamped four-component attitude history
        |
        v
four-sample least-squares rotation prediction
        |
        v
transport/reporting to phone spatial-audio stack
~~~

The middle predictor arithmetic is statically identified. The complete first and last edges remain open until task creation, buffer ownership and transport consumers are traced.

## Confirmed static leads

- Component 05 is ARM ELF32 little-endian Thumb code.
- Candidate task strings include sensors_data_task and rotation_perdict_task; strings alone do not prove the corresponding tasks are created or scheduled.
- Predictor routine at payload offset 0x53B4C reads four historical samples, processes four values per sample, performs component-wise linear least-squares extrapolation, and normalizes the result.
- Quaternion interpretation is strongly supported by nearby quaternion multiply, normalization and interpolation helpers around 0x5435C–0x5472C.
- Routine at 0x53F14 contains multi-sample history and threshold/filter logic. Its physical input units remain unknown.
- LiteAIRotationPredict is a descriptor/name at 0x621B1; descriptor callbacks are documented in liteai-module.md. The name does not prove neural-network inference.

## Predictor questions

1. Are the four samples uniformly spaced?
2. Does fitting use timestamps or sample indices?
3. Is quaternion sign continuity enforced before fitting?
4. Is the horizon fixed, adaptive or consumer-supplied?
5. What happens with incomplete/stale history?
6. Is near-zero norm handled safely?
7. Are angular velocity or prediction magnitude clamped?
8. Which function consumes the predicted orientation?

## Dynamic test vectors after exact behavior is recovered

- constant identity orientation;
- constant angular velocity around each principal axis;
- combined-axis rotation;
- noisy gyro and timestamp jitter;
- missing/stale samples;
- quaternion sign flips (q, -q, q, -q);
- near-zero norm and invalid floats;
- zero, nominal and maximum prediction horizon.

A plausible reimplementation is not proof of matching firmware behavior. Compare against recovered instructions with justified floating-point tolerances and explicitly test boundary conditions.

## Current next step

Trace task creation and buffer ownership before attempting to rewrite the predictor. The root uncertainty is no longer the existence of the predictor arithmetic; it is how the RTOS tasks feed and consume it.


## Task-entry distinction (2026-12-05)

The routine at payload offset 0x53B4C is confirmed by disassembly as the four-sample, four-component least-squares predictor. It is **not** confirmed as the RTOS entrypoint for the task named rotation_perdict_task. The 48-entry task metadata and stack tables do not store entrypoint pointers; the entrypoint is passed separately by callers to the generic task-create wrapper at 0x100A0248. No caller mapping for task index 37 has yet been found. Treat the function at 0x53B4C as the predictor routine, not as a proven task entry.


## Cross-component sensor callback (2026-12-05)

Component03 contains a static message table at payload offset 0x92CE8. The message ID 0x2032 record includes callback Thumb pointer 0x000CF489, which maps through component05's startup copy table to source function 0x100E3950. That routine updates sensor history and calls the filter at 0x100E3F14 plus quaternion helpers. Treat this as a static component03→component05 sensor callback path; the semantic label for message 0x2032 and the task-entry relationship remain unresolved.
