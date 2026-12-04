#!/usr/bin/env python3
"""Reference model of the recovered four-sample component-wise predictor.

This is a mathematical model, not a bit-exact firmware emulator. Quaternion
component order, time units and prediction horizon must come from the caller.
"""
from __future__ import annotations
import math
from collections.abc import Sequence

def fit_component(times:Sequence[float],values:Sequence[float],target_time:float)->float:
    if len(times)!=4 or len(values)!=4:raise ValueError("exactly four samples are required")
    sx=sum(times);sy=sum(values);sxx=sum(x*x for x in times);sxy=sum(x*y for x,y in zip(times,values))
    den=4.0*sxx-sx*sx
    if abs(den)<1e-12:raise ValueError("degenerate sample timestamps")
    intercept=(sxx*sy-sxy*sx)/den
    slope=(4.0*sxy-sx*sy)/den
    return intercept+slope*target_time

def predict_quaternion(samples:Sequence[Sequence[float]],times:Sequence[float],target_time:float,norm_epsilon:float=1e-6):
    if len(samples)!=4 or any(len(x)!=4 for x in samples):raise ValueError("expected four samples of four components")
    if len(times)!=4:raise ValueError("expected four timestamps")
    pred=[fit_component(times,[sample[i] for sample in samples],target_time) for i in range(4)]
    norm=math.sqrt(sum(x*x for x in pred))
    if norm<norm_epsilon:raise ValueError("predicted quaternion norm below threshold")
    return tuple(x/norm for x in pred)
