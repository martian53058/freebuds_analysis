import importlib.util
import pathlib
import struct
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "tools" / "inspect_updatepkg.py"
SPEC = importlib.util.spec_from_file_location("inspect_updatepkg", SCRIPT)
inspector = importlib.util.module_from_spec(SPEC)
assert SPEC and SPEC.loader
sys.modules[SPEC.name] = inspector
SPEC.loader.exec_module(inspector)


class ComponentRecordTests(unittest.TestCase):
    def test_parse_record_fields_and_digest(self):
        blob = bytearray(64)
        struct.pack_into(">HHIII", blob, 8, 5, 0, 0xCA, 0x1234, 0x5678)
        blob[24:56] = bytes(range(32))
        record = inspector.parse_component_record(bytes(blob), 8)
        self.assertEqual(record["component_id"], 5)
        self.assertEqual(record["field0"], 0xCA)
        self.assertEqual(record["field1"], 0x1234)
        self.assertEqual(record["field2"], 0x5678)
        self.assertEqual(record["digest_field_hex"], bytes(range(32)).hex())

    def test_reject_truncated_record(self):
        with self.assertRaises(ValueError):
            inspector.parse_component_record(b"\0" * 20, 0)


class HwCompressHeaderTests(unittest.TestCase):
    def test_find_header_and_big_endian_output_size(self):
        blob = b"prefix" + b"hwcompress10@" + struct.pack(">I", 0x13F2F8) + b"\x40\x5d\x00\x20" + b"tail"
        found = inspector.find_hwcompress_headers(blob)
        self.assertEqual(len(found), 1)
        self.assertEqual(found[0]["offset"], 6)
        self.assertEqual(found[0]["output_size_field"], 0x13F2F8)

    def test_empty_when_no_marker(self):
        self.assertEqual(inspector.find_hwcompress_headers(b"not a firmware header"), [])


class PackageLayoutTests(unittest.TestCase):
    def test_candidate_layout_is_explicitly_unverified(self):
        blob = bytearray(0x10088 + 0x20)
        struct.pack_into(">I", blob, 0, 0x10088)
        struct.pack_into(">HHIII", blob, 0xE4, 3, 0, 0xAC, 0x10, 0x20)
        blob[0xF4:0x114] = b"x" * 32
        blob[0x10088:0x10098] = b"y" * 16
        report = inspector.inspect_updatepkg(bytes(blob))
        self.assertEqual(report["header_u32_be_at_0"], 0x10088)
        self.assertEqual(report["component_records"][0]["candidate_stored_offset"], 0x10088)
        self.assertFalse(report["component_records"][0]["digest_field_matches_sha256_of_candidate_slice"])
        self.assertIn("not verified", report["candidate_layout_hypothesis"])


if __name__ == "__main__":
    unittest.main()
