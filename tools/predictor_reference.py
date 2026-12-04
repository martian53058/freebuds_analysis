#!/usr/bin/env python3
"""Mathematical reference for the recovered four-sample rotation predictor.

The firmware disassembly shows four component-wise linear least-squares fits,
followed by quaternion normalization. This Python reference is for test vectors;
it is not a cycle-accurate or bit-exact emulation of the firmware's VFP code.
"""
from __future__ import annotations

import math
from collections.abc import Sequence


def fit_component(
    times: Sequence[float],
    values: Sequence[float],
    target_time: float,
) -> float:
    if len(times) != 4 or len(values) != 4:
        raise ValueError("the recovered predictor uses exactly four samples")
    sum_x = sum(times)
    sum_y = sum(values)
    sum_xx = sum(x * x for x in times)
    sum_xy = sum(x * y for x, y in zip(times, values))
    denominator = 4.0 * sum_xx - sum_x * sum_x
    if abs(denominator) < 1e-12:
        raise ValueError("degenerate sample timestamps")
    intercept = (sum_xx * sum_y - sum_xy * sum_x) / denominator
    slope = (4.0 * sum_xy - sum_x * sum_y) / denominator
    return intercept + slope * target_time


def predict_quaternion(
    samples: Sequence[Sequence[float]],
    times: Sequence[float],
    target_time: float,
    norm_epsilon: float = 1e-6,
) -> tuple[float, float, float, float]:
    if len(samples) != 4 or any(len(sample) != 4 for sample in samples):
        raise ValueError("expected four quaternion samples of four components")
    if len(times) != 4:
        raise ValueError("expected four sample timestamps")

    predicted = [
        fit_component(times, [sample[component] for sample in samples], target_time)
        for component in range(4)
    ]
    norm = math.sqrt(sum(value * value for value in predicted))
    if norm < norm_epsilon:
        raise ValueError("predicted quaternion norm is below the normalization threshold")
    return tuple(value / norm for value in predicted)  # type: ignore[return-value]


if __name__ == "__main__":
    sample_times = [0.0, 1.0, 2.0, 3.0]
    identity = [(0.0, 0.0, 0.0, 1.0)] * 4
    print(predict_quaternion(identity, sample_times, 4.0))
