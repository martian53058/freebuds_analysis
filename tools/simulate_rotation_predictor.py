#!/usr/bin/env python3
"""Run the model-based FreeBuds rotation predictor on four supplied samples.

Input JSON: {"times":[t0,t1,t2,t3],"samples":[[q0..q3],...],"target_time":t}.
This script does not communicate with an earbud.
"""
from __future__ import annotations
import argparse,json,math
from pathlib import Path
from predictor_reference import predict_quaternion

def run(payload):
    q=predict_quaternion(payload["samples"],payload["times"],payload["target_time"])
    return {
        "model":"component-wise least-squares + normalization",
        "predicted_components":list(q),
        "norm":math.sqrt(sum(x*x for x in q)),
        "hardware_execution":False,
        "limitations":[
            "not bit-exact VFP emulation",
            "component order not yet established",
            "timestamp units and firmware prediction horizon not yet established",
            "AHRS and Bluetooth transport are not simulated"
        ]
    }

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("input",type=Path)
    ap.add_argument("--output",type=Path)
    args=ap.parse_args()
    result=run(json.loads(args.input.read_text(encoding="utf-8")))
    rendered=json.dumps(result,indent=2)
    print(rendered)
    if args.output:args.output.write_text(rendered+"\n",encoding="utf-8")
    return 0
if __name__=="__main__":raise SystemExit(main())
