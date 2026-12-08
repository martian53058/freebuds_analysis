import os
import struct
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
class MailboxTests(unittest.TestCase):
    def test_real_backend_initialization_and_notify(self):
        path=Path(os.getenv("FBPRO3_COMPONENT05",str(ROOT/"firmware/components/component_05.bin")))
        if not path.exists():self.skipTest("component05 unavailable")
        import capstone
        data=path.read_bytes()
        cs=capstone.Cs(capstone.CS_ARCH_ARM,capstone.CS_MODE_THUMB)
        def check(start,end,expected):
            ins={i.address:(i.mnemonic,i.op_str) for i in cs.disasm(data[start-0x10090000:end-0x10090000],start)}
            for a,v in expected.items():self.assertEqual(ins[a],v)
        check(0x100a1934,0x100a19c0,{0x100a197a:("mov","r0, sp"),
               0x100a1998:("str","r3, [sp, #0x18]"),0x100a1994:("str","r3, [sp, #0x1c]"),
               0x100a19a4:("str","r3, [sp, #0x28]"),0x100a19a6:("bl","#0x100a1e08")})
        check(0x100a1e08,0x100a1e54,{0x100a1e10:("movs","r3, #0x2c"),0x100a1e3e:("bl","#0x100bea56")})
        self.assertEqual(struct.unpack_from("<I",data,0x11e58)[0],0x200078a8)
        check(0x100aba00,0x100aba10,{0x100aba00:("mov.w","r2, #0x52000000"),0x100aba08:("orr","r3, r3, #1"),0x100aba0c:("strh","r3, [r2, #0x34]")})
        check(0x100aebb8,0x100aec58,{0x100aec30:("strb.w","r3, [r5, #0xc0e]"),0x100aec4c:("bl","#0x100aba30")})
if __name__=="__main__":unittest.main()
