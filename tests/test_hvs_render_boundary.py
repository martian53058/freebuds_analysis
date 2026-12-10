import json
import struct
import unittest
from pathlib import Path
from tools.inspect_hvs_render_boundary import analyze, mapped_name_refs, offsets

ROOT = Path(__file__).resolve().parents[1]

class RenderBoundaryTest(unittest.TestCase):
    def test_real_modules_and_codec_evidence(self):
        out = analyze((ROOT / "firmware/components/component_05.bin").read_bytes(),
                      (ROOT / "firmware/components/component_04.bin").read_bytes(),
                      json.loads((ROOT / "analysis/component04/hif-directory.json").read_text()))
        self.assertIn("audio_fx_histen", out["arm_module_descriptors"])
        self.assertIn("audio_fx_ancht_hal", out["arm_module_descriptors"])
        self.assertTrue(out["arm_anc_context"]["wind_microphone"])
        self.assertTrue(out["dsp_marker_payload_offsets"]["L2HC3.0"])
        self.assertTrue(out["dsp_named_literal_candidates"]["module_histen_mini"][0]["literal_payload_offsets"])

    def test_candidate_mapping_and_missing_name(self):
        data = bytearray(128)
        data[32:37] = b"test\0"
        data[8:12] = struct.pack("<I", 0x1010)
        directory = {"segments": [{"id": 68, "offset_field": "0x10",
                                    "load_address_candidate": "0x1000", "size_candidate": "0x40"}]}
        got = mapped_name_refs(bytes(data), directory, ("test", "missing"))
        self.assertEqual(got["test"], [{"payload_offset":"0x20", "mapped_address_candidate":"0x1010",
                                        "literal_payload_offsets":["0x8"]}])
        self.assertEqual(got["missing"], [])

    def test_marker_matches_all_and_missing(self):
        self.assertEqual(offsets(b"abc-abc", b"abc"), [0,4])
        self.assertEqual(offsets(b"abc", b"xyz"), [])

if __name__ == "__main__":
    unittest.main()
