import copy
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from verify_rotation_task_path import MANIFEST, verify

class RotationCheckpointTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.checkpoint = json.loads(MANIFEST.read_text())
        cls.raw = (ROOT / "firmware/components/component_05.bin").read_bytes()

    def test_real_uploaded_image(self):
        self.assertEqual(verify(self.raw, self.checkpoint), (22, 7))

    def test_tampered_image_rejected(self):
        bad = bytearray(self.raw)
        bad[0] ^= 1
        with self.assertRaisesRegex(ValueError, "size/hash"):
            verify(bad, self.checkpoint)

    def test_wrong_callback_mapping_rejected(self):
        wrong = copy.deepcopy(self.checkpoint)
        wrong["descriptor"]["callbacks"][0]["source_address"] = "0x1015a618"
        with self.assertRaisesRegex(ValueError, "callback mapping"):
            verify(self.raw, wrong)

if __name__ == "__main__":
    unittest.main()
