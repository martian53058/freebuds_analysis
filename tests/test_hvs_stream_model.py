import copy
import hashlib
import json
import math
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from simulate_hvs_stream import run

class HVSStreamModelTests(unittest.TestCase):
    def setUp(self):
        self.fixture = json.loads((ROOT / "examples/hvs_model_input.json").read_text())

    def test_integrated_predict_encode_decode(self):
        result = run(self.fixture)
        self.assertFalse(result["hardware_execution"])
        self.assertEqual(len(result["frames"]), 3)
        last = -1
        for n, frame in enumerate(result["frames"]):
            self.assertEqual(frame["window"], [n, n+3])
            body = bytes.fromhex(frame["body_hex"])
            self.assertEqual(len(body), 26)
            self.assertEqual(body[:4].hex(), "2b590104")
            components = frame["decoded"]["candidate_float_components"]
            self.assertAlmostEqual(sum(v*v for v in components), 1.0, places=6)
            self.assertGreater(components[2], last)
            last = components[2]
            for a, b in zip(components, frame["model_components"]):
                self.assertAlmostEqual(a, b, places=6)

    def test_bad_inputs(self):
        for key, value in (("field1_hex", "0000"), ("times", [0,0,2,3,4,5]),
                           ("target_times", [2,4.5,5.5]), ("target_times", [3.5])):
            bad = copy.deepcopy(self.fixture)
            bad[key] = value
            with self.subTest(key=key, value=value), self.assertRaises(ValueError):
                run(bad)

    def test_real_event4_branch(self):
        c = json.loads((ROOT / "analysis/component05/event4-output-gate.json").read_text())
        raw = (ROOT / c["input"]["path"]).read_bytes()
        self.assertEqual(hashlib.sha256(raw).hexdigest(), c["input"]["sha256"])
        base = int(c["input"]["source_base"], 16)
        for item in c["anchors"]:
            off = int(item["address"], 16) - base
            expected = bytes.fromhex(item["hex"])
            self.assertEqual(raw[off:off+len(expected)], expected)
        loc = int(c["gate"]["event4_branch"], 16)
        instruction = int.from_bytes(raw[loc-base:loc-base+2], "little")
        self.assertEqual(instruction & 0xf800, 0xe000)
        displacement = instruction & 0x7ff
        if displacement & 0x400:
            displacement -= 0x800
        self.assertEqual(loc + 4 + displacement*2, int(c["gate"]["gate_block"], 16))
        self.assertEqual(raw[loc-base-2:loc-base], bytes.fromhex("0124"))

if __name__ == "__main__":
    unittest.main()
