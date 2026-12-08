import os
import sys
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
from inspect_hvs_class_binding import inspect

class BindingTests(unittest.TestCase):
    def test_reject_invalid_image(self):
        with self.assertRaises(ValueError):inspect(b"invalid")
    def test_six_real_nodes(self):
        path=Path(os.getenv("FBPRO3_COMPONENT05",str(ROOT/"firmware/components/component_05.bin")))
        if not path.exists():self.skipTest("component05 unavailable")
        d=inspect(path.read_bytes())
        self.assertEqual(len(d["registrants"]),6)
        self.assertEqual([r["class_byte"] for r in d["registrants"]],[15,12,13,14,60,3])
        node=d["registrants"][-1]
        self.assertEqual(node["node_ram"],"0x2a4f98")
        self.assertEqual(node["callback_table_ram"],"0x2a4f80")
        self.assertEqual(node["send_thumb_pointer"],"0x101c29a1")
        self.assertEqual(node["candidate_initializer_offset"],"0x5c0a0")
if __name__=="__main__":unittest.main()
