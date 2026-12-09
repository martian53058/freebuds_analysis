import json
import math
import struct
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from decode_hvs_pose_body import encode, decode


class HVSPoseBodyTests(unittest.TestCase):
    def test_exact_internal_fixture_roundtrip(self):
        field1 = bytes.fromhex("78563412")
        field2 = struct.pack("<4f", 1.0, 0.0, 0.0, 0.0)
        body = encode(field1, field2)
        self.assertEqual(len(body), 26)
        self.assertEqual(body[:10].hex(), "2b590104785634120210")
        result = decode(body)
        self.assertEqual(result["sequence"], 0x12345678)
        self.assertEqual(result["quaternion_wxyz"], [1.0, 0.0, 0.0, 0.0])
        self.assertEqual(result["rotation_vector_radians"], [0.0, 0.0, 0.0])
        self.assertEqual(encode(bytes.fromhex(result["field1_hex"]), bytes.fromhex(result["field2_hex"])), body)

    def test_quaternion_to_rotation_vector(self):
        half = math.sqrt(0.5)
        body = encode((7).to_bytes(4, "little"), struct.pack("<4f", half, 0, 0, half))
        result = decode(body)
        self.assertAlmostEqual(result["rotation_vector_radians"][2], math.pi / 2, places=6)

    def test_reject_bad_type_length_and_trailing(self):
        good = encode(bytes(4), bytes(16))
        for bad in (good[:-1], good+b"\x00", b"\x00"+good[1:], good[:9]+b"\x0f"+good[10:]):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                decode(bad)
        with self.assertRaises(ValueError):
            encode(bytes(3), bytes(16))

    def test_nonfinite_float_preserved_as_raw(self):
        raw = struct.pack("<4f", float("nan"), float("inf"), 0, -1)
        result = decode(encode(bytes(4), raw))
        self.assertEqual(result["quaternion_wxyz"], [None, None, 0.0, -1.0])
        self.assertIsNone(result["quaternion_norm"])
        self.assertIsNone(result["normalized_quaternion_wxyz"])
        self.assertEqual(result["field2_hex"], raw.hex())

    def test_real_firmware_anchors(self):
        checkpoint = json.loads((ROOT / "analysis/component05/hvs-pose-output.json").read_text())
        raw = (ROOT / checkpoint["input"]["path"]).read_bytes()
        for item in checkpoint["anchors"]:
            offset = int(item["address"], 16) - int(checkpoint["input"]["source_base"], 16)
            expected = bytes.fromhex(item["hex"])
            with self.subTest(address=item["address"]):
                self.assertEqual(raw[offset:offset+len(expected)], expected)


if __name__ == "__main__":
    unittest.main()
