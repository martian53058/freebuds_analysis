"""Run with Capstone 6.0.0a11, separate from the ARM toolchain."""
import sys
import unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from inspect_dsp_ancht import scan
ROOT=Path(__file__).resolve().parents[1]
class DSPTest(unittest.TestCase):
    def test_actual_ancht_and_ipc_literals(self):
        result=scan((ROOT/"firmware/components/component_04.bin").read_bytes())
        ancht=result["names"]["module_ancht"]
        self.assertEqual(ancht["string_offset"],"0x6fe3c")
        self.assertEqual(ancht["literals"][0]["offset"],"0x34190")
        self.assertTrue(any(x["offset"]=="0x341c6" for x in ancht["literals"][0]["l32r"]))
        self.assertEqual(result["windows"][1]["decoded"][2]["text"],"s32i.n a9, a3, 0x10")
        self.assertIn("ipc_base_register_handler",result["names"])
        self.assertIn("audio_fx_ipc_send_fifo",result["names"])
    def test_invalid_header(self):
        with self.assertRaises(ValueError):scan(b"short")
if __name__=="__main__":unittest.main()
