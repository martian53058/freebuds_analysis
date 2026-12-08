import binascii
import os
import struct
import sys
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]

class CommuTest(unittest.TestCase):
    def test_real_component05_crc_and_framing(self):
        file=Path(os.getenv("FBPRO3_COMPONENT05",str(ROOT/"firmware/components/component_05.bin")))
        if not file.exists():self.skipTest("component05 unavailable")
        import capstone
        data=file.read_bytes()
        table=struct.unpack_from("<256H",data,0x6703c)
        self.assertEqual(table,tuple(binascii.crc_hqx(bytes([i]),0) for i in range(256)))
        cs=capstone.Cs(capstone.CS_ARCH_ARM,capstone.CS_MODE_THUMB)
        def check(start,end,expected):
            ins={i.address:(i.mnemonic,i.op_str) for i in cs.disasm(data[start-0x10090000:end-0x10090000],start)}
            for a,v in expected.items():self.assertEqual(ins[a],v)
        check(0x101c274c,0x101c2846,{
            0x101c27c0:("movs","r3, #0x5a"),0x101c27c2:("strb","r3, [r4, #7]"),
            0x101c27d0:("strb","r5, [r4, #0xa]"),0x101c27da:("strbpl","r6, [r4, #0xd]"),
            0x101c2818:("strb","r2, [r4, #8]"),0x101c2820:("strb","r3, [r4, #9]"),
            0x101c2822:("movs","r0, #0"),0x101c2826:("bl","#0x101ce448"),
            0x101c282c:("strb.w","r3, [fp, r5]"),0x101c2834:("strb.w","r0, [fp, r3]")})
        check(0x101411e0,0x10141204,{0x101411ee:("eor.w","r4, r4, r0, lsr #8"),
                                    0x101411f2:("ldrh.w","r4, [r5, r4, lsl #1]"),
                                    0x101411f6:("eor.w","r0, r4, r0, lsl #8")})
        check(0x101c2b48,0x101c2b64,{0x101c2b56:("adds","r1, #0xc"),0x101c2b60:("bl","#0x101c274c")})
if __name__=="__main__":unittest.main()
