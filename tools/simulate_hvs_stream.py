"""Predict supplied quaternion history and produce offline HVS internal body fixtures."""
import argparse
import json
import math
import struct
from pathlib import Path
from predictor_reference import predict_quaternion
from decode_hvs_pose_body import encode, decode

def run(payload):
    samples = payload["samples"]
    times = payload["times"]
    targets = payload["target_times"]
    field1 = bytes.fromhex(payload["field1_hex"])
    if len(field1) != 4:
        raise ValueError("field1_hex must contain four little-endian sequence bytes")
    if len(samples) < 4 or len(times) != len(samples) or len(targets) != len(samples) - 3:
        raise ValueError("expected one target for each complete four-sample window")
    if any(not math.isfinite(t) for t in [*times, *targets]):
        raise ValueError("timestamps must be finite")
    if any(a >= b for a, b in zip(times, times[1:])):
        raise ValueError("sample timestamps must be strictly increasing")
    if any(len(q) != 4 or not all(math.isfinite(x) for x in q) for q in samples):
        raise ValueError("all samples must have four finite components")
    frames = []
    for i, target in enumerate(targets):
        if target < times[i+3]:
            raise ValueError("prediction target precedes the final sample")
        prediction = predict_quaternion(samples[i:i+4], times[i:i+4], target)
        sequence = (int.from_bytes(field1, "little") + i) & 0xffffffff
        body = encode(sequence.to_bytes(4, "little"), struct.pack("<4f", *prediction))
        frames.append({"window": [i, i+3], "target_time": target,
                       "model_components": list(prediction), "body_hex": body.hex(),
                       "decoded": decode(body)})
    return {"model_only": True, "hardware_execution": False, "frames": frames,
            "limitations": ["caller-supplied quaternion history, not IMU/AHRS",
                            "not bit-exact firmware, scalar-first input, unknown actual axes and horizon",
                            "internal HVS body only, not Bluetooth framing"]}

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("input", type=Path)
    p.add_argument("--output", type=Path)
    args = p.parse_args()
    result = json.dumps(run(json.loads(args.input.read_text())), indent=2, allow_nan=False)
    print(result)
    if args.output:
        args.output.write_text(result + "\n")

if __name__ == "__main__":
    main()
