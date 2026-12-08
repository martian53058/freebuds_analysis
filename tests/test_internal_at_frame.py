import hashlib
import json
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from inspect_internal_at_frame import inspect, split_aa_frame, parse_command_fixture

class InternalAAFrameTests(unittest.TestCase):
    def test_fixture_roundtrip(self):
        hdr = bytes.fromhex("000102030405")
        result = inspect(hdr + b"AT^HT=1\r")
        self.assertEqual(result["selector"], 0xaa)
        self.assertEqual(result["header_hex"], hdr.hex())
        self.assertEqual(result["payload_bytes"], 8)
        self.assertEqual(result["command_fixture"]["prefix"], "AT^HT")
        self.assertEqual(result["command_fixture"]["argument"], "1")

    def test_bad_frame_and_commands(self):
        for frame in (b"", bytes(6), b"\x01"+bytes(5)+b"AT\r"):
            with self.subTest(frame=frame), self.assertRaises(ValueError):
                split_aa_frame(frame)
        for payload in (b"AT^HT=1", b"AT^HT", b"AT"+b"X"*30+b"=1\r", b"AT=\x00\r", b"AT\rMORE"):
            with self.subTest(payload=payload), self.assertRaises(ValueError):
                parse_command_fixture(payload)

    def test_real_firmware_anchors(self):
        evidence = json.loads((ROOT / "analysis/component05/at-ingress-registry.json").read_text())
        raw = (ROOT / evidence["input"]["path"]).read_bytes()
        self.assertEqual(hashlib.sha256(raw).hexdigest(), evidence["input"]["sha256"])
        for anchor in evidence["anchors"]:
            off = int(anchor["address"], 16) - int(evidence["input"]["source_base"], 16)
            expected = bytes.fromhex(anchor["hex"])
            with self.subTest(address=anchor["address"]):
                self.assertEqual(raw[off:off+len(expected)], expected)

if __name__ == "__main__":
    unittest.main()
