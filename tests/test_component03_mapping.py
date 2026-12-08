import os
import struct
import sys
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
from inspect_component03_mapping import parse_directory,runtime_to_offset,offset_to_runtime,inspect

class MapTest(unittest.TestCase):
    def test_synthetic_boundary_and_invalid(self):
        b=bytearray(64)
        struct.pack_into("<II5I",b,0,1,0,3,0x100,0x110,0x101f0020,0xffffffff)
        rows=parse_directory(b)
        self.assertEqual(runtime_to_offset(rows,0x100),32)
        self.assertEqual(offset_to_runtime(rows,47),0x10f)
        self.assertIsNone(runtime_to_offset(rows,0x110))
        with self.assertRaises(ValueError):parse_directory(b[:27])
        struct.pack_into("<I",b,20,0x101f0040)
        with self.assertRaises(ValueError):parse_directory(b)

    def test_pinned_real_image(self):
        path=Path(os.getenv("FBPRO3_COMPONENT03",str(ROOT/"firmware/components/component_03.bin")))
        if not path.exists():self.skipTest("private component 03 not present; supply FBPRO3_COMPONENT03")
        d=inspect(path.read_bytes())
        self.assertEqual(d["table_runtime"],0xd0f88)
        self.assertEqual(d["table_count"],86)
        self.assertEqual(d["table"][21]["message_id"],0x2032)
        self.assertEqual([x["component03_offset"] for x in d["callbacks"]],[0x91b1c,0x910c8])
        self.assertEqual([x["direct_calls"] for x in d["callbacks"]],[["#0x139590"],["#0x139590"]])
        self.assertEqual([x["indirect_branches"] for x in d["dispatch"]],[["0xd0e72"],["0xd0e9c"]])

if __name__=="__main__":unittest.main()
