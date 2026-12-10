#!/usr/bin/env python3
"""Small dependency-free structural validator for the embedded AOSP HID descriptor."""
from pathlib import Path
import re
import unittest

SOURCE = Path(__file__).resolve().parents[1] / "android/kernelsu/native/headtracker_bridge.c"


def read_descriptor():
    source = SOURCE.read_text(encoding="utf-8")
    match = re.search(r"static const uint8_t descriptor\[\] = \{(.*?)\};", source, re.S)
    if not match:
        raise AssertionError("descriptor array not found")
    return [int(x, 16) for x in re.findall(r"0x([0-9A-Fa-f]{2})", match.group(1))]


def parse_short_items(data):
    i = 0
    globals_ = {"usage_page": 0, "report_size": 0, "report_count": 0, "report_id": 0}
    local_usages = []
    stack = []
    bits = {}
    collections = []
    while i < len(data):
        prefix = data[i]
        i += 1
        if prefix == 0xFE:
            raise AssertionError("unexpected long HID item")
        size_code = prefix & 0x03
        size = 4 if size_code == 3 else size_code
        item_type = (prefix >> 2) & 0x03
        tag = (prefix >> 4) & 0x0F
        if i + size > len(data):
            raise AssertionError("truncated HID item")
        value = int.from_bytes(bytes(data[i:i + size]), "little", signed=False) if size else 0
        i += size

        if item_type == 1:  # Global
            if tag == 0:
                globals_["usage_page"] = value
            elif tag == 7:
                globals_["report_size"] = value
            elif tag == 8:
                globals_["report_id"] = value
            elif tag == 9:
                globals_["report_count"] = value
        elif item_type == 2:  # Local
            if tag == 0:
                local_usages.append((globals_["usage_page"], value))
        elif item_type == 0:  # Main
            if tag == 10:  # Collection
                collections.append((value, tuple(local_usages)))
                stack.append(value)
            elif tag == 12:  # End Collection
                if not stack:
                    raise AssertionError("unbalanced End Collection")
                stack.pop()
            elif tag in (8, 9, 11):  # Input, Output, Feature
                kind = {8: "input", 9: "output", 11: "feature"}[tag]
                key = (globals_["report_id"], kind)
                bits[key] = bits.get(key, 0) + globals_["report_size"] * globals_["report_count"]
            local_usages = []
    if stack:
        raise AssertionError("unclosed HID Collection")
    return bits, collections


class HidDescriptorTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.descriptor = read_descriptor()
        cls.bits, cls.collections = parse_short_items(cls.descriptor)

    def test_top_level_sensor_custom_application_collection(self):
        self.assertIn((1, ((0x20, 0xE1),)), self.collections)

    def test_feature_and_input_report_lengths(self):
        self.assertEqual(self.bits[(2, "feature")], 39 * 8)
        self.assertEqual(self.bits[(1, "feature")], 1 * 8)
        self.assertEqual(self.bits[(1, "input")], 13 * 8)
        self.assertNotIn((2, "input"), self.bits)
        self.assertNotIn((1, "output"), self.bits)

    def test_descriptor_contains_required_aosp_usages(self):
        required = {
            0x200308, 0x200302, 0x200316, 0x200319, 0x20030E,
            0x200840, 0x200841, 0x200855, 0x200851,
            0x200544, 0x200545, 0x200546, 0x200110,
        }
        found = set()
        i = 0
        usage_page = 0
        while i < len(self.descriptor):
            prefix = self.descriptor[i]
            i += 1
            size_code = prefix & 3
            size = 4 if size_code == 3 else size_code
            item_type = (prefix >> 2) & 3
            tag = (prefix >> 4) & 15
            value = int.from_bytes(bytes(self.descriptor[i:i + size]), "little") if size else 0
            i += size
            if item_type == 1 and tag == 0:
                usage_page = value
            elif item_type == 2 and tag == 0:
                found.add((usage_page << 16) | value)
        self.assertTrue(required.issubset(found), f"missing usages: {sorted(required - found)}")

    def test_low_rate_pose_stream_is_not_gated(self):
        source = SOURCE.read_text(encoding="utf-8")
        self.assertNotIn("RATE_WINDOW", source)
        self.assertNotIn("MIN_SOURCE_HZ", source)
        self.assertNotIn("source_rate_ok", source)
        self.assertNotIn("rate_ready", source)
        accepted = source.index("if (n != POSE_SIZE || !valid_pose_payload(payload)) continue;")
        created = source.index("uhid = open_uhid();", accepted)
        self.assertLess(accepted, created)
        self.assertIn("first valid real pose sample", source)
        self.assertIn("check_now - last_sample_ns > 500000000ULL", source)

    def test_report_interval_zero_is_twenty_ms_not_disabled(self):
        source = SOURCE.read_text(encoding="utf-8")
        start = source.index("static uint64_t interval_ns(uint8_t code) {")
        end = source.index("static void send_input_report", start)
        body = source[start:end]
        self.assertNotIn("if (code == 0) return 0", body)
        self.assertIn("20U + ((uint64_t)code * 80U + 31U) / 63U", body)
        self.assertEqual(20, 20 + (0 * 80 + 31) // 63)
        self.assertEqual(100, 20 + (63 * 80 + 31) // 63)

    def test_protocol_description_and_standalone_uuid(self):
        source = SOURCE.read_text(encoding="utf-8")
        self.assertIn("'#','A','n','d','r','o','i','d','H','e','a','d','T','r','a','c','k','e','r','#','1','.','0'", source)
        self.assertIn("memset(reply.u.get_report_reply.data + sizeof(sensor_description), 0, 16)", source)


if __name__ == "__main__":
    unittest.main(verbosity=2)
