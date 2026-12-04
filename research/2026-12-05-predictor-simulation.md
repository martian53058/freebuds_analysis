# Research checkpoint — 2026-12-05: model-based rotation predictor simulator

## What is simulated

The static component-05 analysis identifies a four-sample, four-component least-squares extrapolation followed by normalization. A host-side reference model and JSON CLI have been added:
- `tools/predictor_reference.py` — mathematical reference;
- `tools/simulate_rotation_predictor.py` — reads four timestamped four-component samples and emits the predicted normalized four-component vector;
- `tests/test_predictor_simulation.py` — dynamic tests for identity, small constant-axis rotation, model-only output labeling and degenerate timestamps.

## Example input

~~~json
{
  "times": [0, 1, 2, 3],
  "samples": [
    [0, 0, 0, 1],
    [0, 0, 0.01, 0.99995],
    [0, 0, 0.02, 0.9998],
    [0, 0, 0.03, 0.99955]
  ],
  "target_time": 4
}
~~~

Run:

~~~bash
python tools/simulate_rotation_predictor.py input.json --output prediction.json
~~~

## Validation

Local dynamic test batch:
- task metadata parser tests: 2;
- AT^AUDIO command resolver synthetic tests: 3;
- predictor simulator tests: 4.

The tests are host-side parser/math tests. They do not emulate the earbud RTOS, IMU driver, AHRS, DSP, Bluetooth link or phone-side consumer.

## Limits

The predictor model is not yet bit-exact:
- exact float precision and compiler/VFP behavior not reproduced;
- quaternion component order and multiplication convention not confirmed;
- timestamp units and prediction horizon unknown;
- q/-q sign-continuity behavior unknown;
- sensor calibration, bias, coordinate transforms and AHRS not simulated;
- no final output packet format or Bluetooth consumer identified.

## Conclusion

The predictor mathematics can be simulated on a PC with synthetic quaternion histories. A complete head-tracking simulation is not yet possible from current evidence. The next prerequisites are exact sensor/timebase mapping, predictor input/output contract, ANCHT state transition semantics, and final transport packet format.
