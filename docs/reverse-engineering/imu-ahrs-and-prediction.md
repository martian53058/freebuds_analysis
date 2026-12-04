# IMU, AHRS and rotation prediction

**Status:** historical reconstruction. All offsets and semantic labels require binary revalidation.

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
AHRS attitude update and quaternion integration
        |
        v
timestamped attitude history
        |
        v
rotation prediction (reported four-sample least squares)
        |
        v
transport/reporting to phone spatial-audio stack
~~~

This is a hypothesis to guide call-graph work, not a proven end-to-end architecture. The first and last edges remain open.

## Reported AHRS operations
Historical notes describe sensor coordinate/left-right transformation, gyro bias handling, accelerometer normalization, gravity-direction feedback, quaternion integration and normalization.

Candidate offsets:
- 0x53950: attitude update.
- 0x53F14: AHRS fusion.
- 0x549F8: reference attitude/static/relocalization.
- 0x14EB28: coordinate/side transform candidate; address space unresolved.

Do not label the algorithm Madgwick, Mahony, EKF, or another named filter unless the recovered equations establish it.

## Quaternion predictor
Historical summary for payload offset 0x53B4C:
- four historical quaternion samples;
- component-wise linear least-squares extrapolation;
- normalization of output quaternion.

Questions:
1. Are samples uniformly spaced?
2. Does fitting use timestamps or sample indices?
3. Is sign continuity enforced before fitting?
4. Is horizon fixed, adaptive, or consumer-supplied?
5. What happens with incomplete/stale history?
6. Is near-zero norm handled?
7. Are angular velocity or prediction magnitude clamped?

## Test vectors after exact algorithm recovery
- constant identity orientation;
- constant angular velocity around each principal axis;
- combined-axis rotation;
- noisy gyro and timestamp jitter;
- missing/stale samples;
- quaternion sign flips (q, -q, q, -q);
- near-zero norm and invalid floats;
- zero, nominal and maximum prediction horizon.

A plausible implementation is not proof of matching firmware behavior. Compare against recovered instructions with justified floating-point tolerances.
