import os
import struct
import sys
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
from decode_hvs_internal_envelope import decode_envelope
from decode_hvs_pose_body import encode

class EnvelopeTest(unittest.TestCase):
    def test_roundtrip_fixture(self):
        body=encode(bytes(4),struct.pack("<4f",1,0,0,0))
        header=bytearray(12)
        header[7]=9
        header[10:12]=len(body).to_bytes(2,"little")
        row=decode_envelope(header+body)
        self.assertEqual(row["body_length"],26)
        self.assertEqual(row["subtype"],9)
        self.assertEqual(row["pose"]["candidate_float_components"],[1,0,0,0])
        for bad in (header[:10],header+body[:-1],header+body+b"\0",header+bytes(26)):
            with self.assertRaises(ValueError):decode_envelope(bad)

    def test_real_image_instruction_anchors(self):
        file=Path(os.getenv("FBPRO3_COMPONENT05",str(ROOT/"firmware/components/component_05.bin")))
        if not file.exists():self.skipTest("component05 unavailable")
        import capstone
        data=file.read_bytes()
        cs=capstone.Cs(capstone.CS_ARCH_ARM,capstone.CS_MODE_THUMB)
        ins={i.address:(i.mnemonic,i.op_str) for i in cs.disasm(data[0xd3cc4:0xd3e2c],0x10163cc4)}
        expected={0x10163cc8:("add.w","r6, r1, #0xc"),0x10163d14:("movs","r3, #0xc"),
                  0x10163dc6:("strb","r3, [r4, #0xb]"),0x10163dce:("strb.w","r8, [r4, #0xa]"),
                  0x10163dd2:("add.w","r0, r4, #0xc"),0x10163df2:("movw","r2, #0x8307"),
                  0x10163e02:("movs","r1, #3"),0x10163e04:("bl","#0x1014d12c")}
        for a,v in expected.items():self.assertEqual(ins[a],v)
if __name__=="__main__":unittest.main()
