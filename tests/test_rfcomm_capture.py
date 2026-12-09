import binascii
import sys
import unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
from analyze_rfcomm_capture import analyze
def wire(body):
    b=b"\x5a"+(len(body)+1).to_bytes(2,"big")+b"\x00"+body
    return b+binascii.crc_hqx(b,0).to_bytes(2,"big")
class CaptureTest(unittest.TestCase):
    def test_group_and_lengths(self):
        battery=wire(bytes.fromhex("010801013F02033F412B"))
        anc=wire(bytes.fromhex("2B2A01020301"))
        r=analyze(battery+anc)
        self.assertEqual(r["valid_crc_frames"],2)
        self.assertEqual(r["opcode_counts"],{"00/0108":1,"00/2B2A":1})
        self.assertEqual(r["frames"][0]["tlv_fields"][1]["value_hex"],"3f412b")
        self.assertEqual(r["frames"][1]["known_family"],"ANC status")
    def test_noise_bad_crc_and_trailing(self):
        raw=wire(bytes.fromhex("010801013F")); corrupt=raw[:-1]+bytes([raw[-1]^1])
        r=analyze(b"\xff"+corrupt+raw+b"\x5a\x00")
        self.assertEqual(r["crc_failures"],1);self.assertEqual(r["valid_crc_frames"],1);self.assertEqual(r["trailing_bytes"],2)
if __name__=="__main__":unittest.main()
