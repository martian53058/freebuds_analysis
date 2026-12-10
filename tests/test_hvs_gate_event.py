import unittest
from pathlib import Path
from tools.trace_hvs_gate_event import extract
class GateEventTest(unittest.TestCase):
    def test_real_firmware_dispatch_table(self):
        data=Path("firmware/components/component_03.bin").read_bytes()
        r=extract(data)
        self.assertEqual(r["outer_10e_jump_target"],"0xb43cd")
        self.assertEqual(r["inner_type0_jump_target"],"0xbb96a")
        self.assertEqual([x for x in r["subtype_table"] if x["id"]==15],
                         [{"id":15,"thumb_pointer":"0xb1745","payload_offset":"0x74930"}])
