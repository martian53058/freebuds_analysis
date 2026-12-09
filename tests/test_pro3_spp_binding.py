import os
import sys
import unittest
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from inspect_pro3_spp_binding import inspect, parse_spp_record
class TestPro3SppBinding(unittest.TestCase):
    def setUp(self):
        self.c03 = Path(os.environ.get("FBPRO3_COMPONENT03", ROOT / "firmware/components/component_03.bin")).read_bytes()
        self.c05 = Path(os.environ.get("FBPRO3_COMPONENT05", ROOT / "firmware/components/component_05.bin")).read_bytes()
    def test_real_images(self):
        report = inspect(self.c03,self.c05)
        self.assertEqual(report["sdp"]["rfcomm_channel"],1)
        self.assertEqual(report["command_table"]["0x58"]["thumb_pointer"],"0x101643d1")
        self.assertEqual(report["hvs_5a_body_candidate_hex"],"2b5a010101020101030101")
        self.assertGreaterEqual(len(report["anchors"]),24)
    def test_corrupt_sd_protocol(self):
        buf = bytearray(self.c03)
        buf[0x31464]=0
        with self.assertRaises(ValueError): parse_spp_record(buf)
    def test_source_mutation(self):
        buf=bytearray(self.c05); buf[0]^=1
        with self.assertRaises(ValueError): inspect(self.c03,buf)
    def test_truncated_record(self):
        with self.assertRaises(ValueError): parse_spp_record(self.c03[:0x31464])
if __name__ == "__main__":
    unittest.main()
