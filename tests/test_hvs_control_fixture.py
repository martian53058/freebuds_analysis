import os
import struct
import sys
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
from hvs_control_fixture import request_fixture,decode_control,simulate_session

class ControlTests(unittest.TestCase):
    def test_canonical_control_and_rejection(self):
        self.assertEqual(request_fixture(True).hex(),"2b58010101")
        self.assertEqual(request_fixture(False).hex(),"2b58010100")
        self.assertFalse(decode_control(request_fixture(False))["enable"])
        self.assertEqual(decode_control(bytes.fromhex("2b58020102"))["raw_status"],2)
        for b in ("2b58010102","2b580100","2b59010101","2b5801010100","2b58030101"):
            with self.assertRaises(ValueError):decode_control(bytes.fromhex(b))
    def test_off_on_off_model(self):
        p=dict(samples=[[1,0,0,0]]*7,times=list(range(7)),target_times=[3,4,5,6],
               field1_hex="00000000",control_events=[dict(window=1,body_hex=request_fixture(True).hex()),
               dict(window=3,body_hex=request_fixture(False).hex())])
        r=simulate_session(p)
        self.assertEqual([x["window"] for x in r["frames"]],[[1,4],[2,5]])
        self.assertEqual(r["suppressed_windows"],2)
        self.assertFalse(r["hardware_execution"])
    def test_real_firmware_control_path(self):
        file=Path(os.getenv("FBPRO3_COMPONENT05",str(ROOT/"firmware/components/component_05.bin")))
        if not file.exists():self.skipTest("component05 unavailable")
        import capstone
        b=file.read_bytes()
        self.assertEqual(struct.unpack_from("<II",b,0x67ed8),(0x58,0x101643d1))
        cs=capstone.Cs(capstone.CS_ARCH_ARM,capstone.CS_MODE_THUMB)
        def check(start,end,expected):
            ins={i.address:(i.mnemonic,i.op_str) for i in cs.disasm(b[start-0x10090000:end-0x10090000],start)}
            for a,v in expected.items():self.assertEqual(ins[a],v)
        check(0x10160c88,0x10160d06,{0x10160cec:("bx","r3"),0x10160cf0:("cmp","r3, #0x45")})
        check(0x101643d0,0x101645ee,{0x10164418:("adds","r1, r6, #2"),0x1016442a:("movs","r1, #1"),
               0x1016442e:("bl","#0x10141502"),0x10164528:("ldrb","r3, [r7]"),0x1016452a:("strb","r3, [r4]"),
               0x101645c0:("bl","#0x10163ae8"),0x101645da:("bl","#0x1014d12c")})
        check(0x10163a90,0x10163ad8,{0x10163ace:("movs","r0, #8"),0x10163ad4:("bl","#0x1016387c")})
        check(0x1016387c,0x101638e6,{0x101638d0:("movs","r0, #0x25"),0x101638d4:("bl","#0x101ce768")})
        check(0x1018af82,0x1018b010,{0x1018af88:("cmp","r2, #1"),0x1018af8e:("strb","r2, [r4]"),
                                   0x1018afdc:("cmp","r2, #0"),0x1018afe4:("strb","r2, [r4]")})
if __name__=="__main__":unittest.main()
