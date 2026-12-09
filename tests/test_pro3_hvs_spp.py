import math
import struct
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tools"))

from decode_pro3_hvs_spp import Pro3SppParser, crc16_xmodem, decode_frame
from decode_hvs_pose_body import encode as encode_pose_body


def make_frame(body: bytes) -> bytes:
    payload_length = len(body) + 1
    without_crc = b"\x5a" + payload_length.to_bytes(2, "big") + b"\x00" + body
    return without_crc + crc16_xmodem(without_crc).to_bytes(2, "big")


class Pro3SppDecoderTests(unittest.TestCase):
    def test_known_pro3_anc_query_frame_crc(self):
        frame = bytes.fromhex("5a0005002b2a0100427e")
        decoded = decode_frame(frame)
        self.assertEqual(decoded["command"], 0x2A)
        self.assertEqual(decoded["crc16_xmodem"], "0x427e")

    def test_hvs_enable_disable_candidate_frames(self):
        enable = bytes.fromhex("5a0006002b580101014209")
        disable = bytes.fromhex("5a0006002b580101005228")
        self.assertEqual(decode_frame(enable)["hvs_control_value"], 1)
        self.assertEqual(decode_frame(disable)["hvs_control_value"], 0)

    def test_pose_sequence_and_scalar_first_quaternion(self):
        seq = 0x12345678
        body = encode_pose_body(seq.to_bytes(4, "little"), struct.pack("<4f", 1, 0, 0, 0))
        decoded = decode_frame(make_frame(body))
        self.assertEqual(decoded["sequence"], seq)
        self.assertEqual(decoded["quaternion_wxyz"], [1.0, 0.0, 0.0, 0.0])
        self.assertEqual(decoded["rotation_vector_radians"], [0.0, 0.0, 0.0])

    def test_quaternion_to_rotation_vector(self):
        half = math.sqrt(0.5)
        body = encode_pose_body((7).to_bytes(4, "little"), struct.pack("<4f", half, 0, 0, half))
        decoded = decode_frame(make_frame(body))
        self.assertAlmostEqual(decoded["rotation_vector_radians"][2], math.pi / 2, places=6)

    def test_fragmented_stream_and_noise(self):
        frame = bytes.fromhex("5a0005002b2a0100427e")
        parser = Pro3SppParser()
        self.assertEqual(list(parser.feed(b"noise" + frame[:3])), [])
        rows = list(parser.feed(frame[3:]))
        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0]["command"], 0x2A)
        self.assertEqual(parser.finish()["valid_frames"], 1)

    def test_big_endian_multibyte_length_and_fragmentation(self):
        body = bytes.fromhex("2b5a") + bytes([1, 255]) + bytes(255)
        frame = make_frame(body)
        self.assertEqual(frame[:4], bytes.fromhex("5a010400"))
        parser = Pro3SppParser()
        rows = []
        for byte in frame:
            rows.extend(parser.feed(bytes([byte])))
        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0]["payload_length"], 260)
        self.assertEqual(rows[0]["flags"], 0)

    def test_ack_and_restore_semantics(self):
        ack = decode_frame(make_frame(bytes.fromhex("2b58020102")))
        self.assertIn("ownership", ack["hvs_ack_status_meaning"])
        restore = decode_frame(make_frame(bytes.fromhex("2ba7010101")))
        self.assertEqual(restore["hvs_restore_value_raw"], 1)
        self.assertIn("not immediate", restore["interpretation"])

    def test_bad_crc_is_discarded(self):
        frame = bytearray(bytes.fromhex("5a0005002b2a0100427e"))
        frame[-1] ^= 1
        parser = Pro3SppParser()
        self.assertEqual(list(parser.feed(bytes(frame))), [])
        self.assertEqual(parser.finish()["bad_crc"], 1)

    def test_truncated_tlv_is_rejected(self):
        malformed_body = b"\x2b\x59\x01\x04" + b"\x00\x00\x00\x00"
        frame = make_frame(malformed_body)
        parser = Pro3SppParser()
        self.assertEqual(list(parser.feed(frame)), [])
        self.assertEqual(parser.finish()["invalid_tlv_or_body"], 1)


if __name__ == "__main__":
    unittest.main()
