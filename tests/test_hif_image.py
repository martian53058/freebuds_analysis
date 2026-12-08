import importlib.util
import os
import pathlib
import struct
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "tools" / "inspect_hif_image.py"
SPEC = importlib.util.spec_from_file_location("inspect_hif_image", SCRIPT)
assert SPEC and SPEC.loader
parser = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = parser
SPEC.loader.exec_module(parser)


class HifParserTests(unittest.TestCase):
    def synthetic(self):
        data = bytearray(0xA0)
        data[:4] = b"HIF:"
        data[8:12] = bytes.fromhex("ca fe d0 0d")
        data[20:24] = b"B270"
        struct.pack_into("<II", data, 0x78, 0x90, 2)
        struct.pack_into("<HHIII", data, 0x80, 0, 0x0102, 0x500, 0xE8058000, 0x20)
        struct.pack_into("<HHIII", data, 0x90, 1, 0x0100, 0x500, 0xE8080000, 0x10)
        metadata = (b"HW_CONFIGID0=0xc3b3dbfe\n"
                    b"HW_CONFIGID1=0x214698fe\n"
                    b"HW_VERSION=\"LX7.0.5\"\n"
                    b"CORE_NAME=\"H_3Z_ides\"\n"
                    b"Xtensa Compiler Version 12.0.5\0")
        data.extend(metadata)
        return bytes(data)

    def test_synthetic_hif_directory(self):
        result = parser.parse_hif(self.synthetic())
        self.assertEqual(result["segment_count"], 2)
        self.assertEqual(result["segments"][1]["load_address_candidate"], "0xe8080000")
        self.assertEqual(result["repeated_offset_fields"], {"0x500": 2})
        self.assertEqual(result["xtensa_info"]["CORE_NAME"], "H_3Z_ides")
        self.assertEqual(result["xtensa_info"]["HW_CONFIGID0"], "0xc3b3dbfe")
        self.assertEqual(result["xtensa_info"]["HW_CONFIGID1"], "0x214698fe")
        self.assertEqual(result["xtensa_compiler_version"], "12.0.5")

    def test_rejects_bad_signature(self):
        data = bytearray(self.synthetic())
        data[8] = 0
        with self.assertRaises(ValueError):
            parser.parse_hif(bytes(data))

    def test_real_component04(self):
        image = pathlib.Path(os.getenv("FBPRO3_COMPONENT04",str(ROOT / "firmware" / "components" / "component_04.bin")))
        if not image.exists():
            self.skipTest("local verified component_04.bin not present")
        result = parser.parse_hif(image.read_bytes())
        self.assertEqual(result["segment_count"], 72)
        self.assertEqual(result["header_value_0x78"], 0x89E60)
        self.assertEqual(result["segment_table_end"], "0x500")
        self.assertEqual(
            result["segment_type_counts"],
            {"0x0": 2, "0x1": 1, "0x2": 3, "0x100": 59, "0x101": 2, "0x102": 5},
        )
        self.assertEqual(result["xtensa_info"]["CORE_NAME"], "H_3Z_ides")
        self.assertEqual(result["xtensa_info"]["HW_VERSION"], "LX7.0.5")
        self.assertEqual(result["xtensa_info"]["HW_CONFIGID0"], "0xc3b3dbfe")
        self.assertEqual(result["xtensa_info"]["HW_CONFIGID1"], "0x214698fe")
        self.assertEqual(result["xtensa_compiler_version"], "12.0.5")


if __name__ == "__main__":
    unittest.main()
