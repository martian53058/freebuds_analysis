import binascii
import io
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from analyze_hvs_btsnoop import analyze
from decode_hvs_pose_body import encode
from receive_hvs_candidate import frame_fixture

HEADER = b"btsnoop\0" + struct.pack(">II", 1, 1002)


def record(packet, ts=1000000, received=False, drops=0, truncated=False):
    return struct.pack(">IIIIQ", len(packet) + int(truncated), len(packet), int(received), drops, ts) + packet


def acl(data, pb=2, handle=0x40):
    return b"\x02" + struct.pack("<HH", handle | pb << 12, len(data)) + data


def l2cap(payload, cid=0x42):
    return struct.pack("<HH", len(payload), cid) + payload


class CaptureTests(unittest.TestCase):
    def setUp(self):
        self.pose = frame_fixture(encode(b"\0"*4, struct.pack("<4f", 1,0,0,0)))
        self.on = frame_fixture(bytes.fromhex("2b58010101"))
        self.off = frame_fixture(bytes.fromhex("2b58010100"))

    def run_capture(self, *rows, **kwargs):
        return analyze(io.BytesIO(HEADER + b"".join(rows)), **kwargs)

    def test_interleaved_fragmented_directions_and_control(self):
        data = l2cap(b"header" + self.pose, 0x43)
        x = self.run_capture(
            record(acl(l2cap(self.on)), 1000000),
            record(acl(data[:11]), 1500000, True),
            record(acl(l2cap(b"unrelated"), handle=0x41), 2000000, True),
            record(acl(data[11:], pb=1), 2500000, True),
            record(acl(l2cap(self.off)), 3000000))
        self.assertEqual(x["acl_stats"]["complete_l2cap"], 4)
        self.assertEqual([e["kind"] for e in x["candidate_events"]], ["control","pose","control"])
        self.assertEqual([e["seconds"] for e in x["candidate_events"]], [0,1.5,2])
        self.assertEqual(x["candidate_events"][1]["candidate"]["candidate_float_components"], [1,0,0,0])
        self.assertEqual(x["candidate_events"][1]["offset_in_l2cap"], 6)
        self.assertTrue(x["candidate_events"][0]["candidate"]["enable"])
        self.assertFalse(x["candidate_events"][2]["candidate"]["enable"])

    def test_noise_bad_crc_and_no_cross_pdu_concatenation(self):
        bad = self.pose[:-1] + bytes([self.pose[-1] ^ 1])
        x = self.run_capture(
            record(acl(l2cap(b"\x5a\xff\xff"+bad+self.pose))),
            record(acl(l2cap(self.pose[:8]))),
            record(acl(l2cap(self.pose[8:]))))
        self.assertEqual(len(x["candidate_events"]),1)

    def test_disconnect_handle_reuse_and_dropped_fragment(self):
        data=l2cap(self.pose)
        disc=b"\x04\x05\x04\x00\x40\x00\x13"
        x=self.run_capture(record(acl(data[:9])),record(disc,received=True),
            record(acl(data[9:],pb=1)),record(acl(data)),record(acl(data[:9])),
            record(acl(data[9:],pb=1),drops=1))
        self.assertEqual(x["acl_stats"]["orphan_continuations"],2)
        self.assertEqual(x["stats"]["drop_counter_changes"],1)
        self.assertEqual(len(x["candidate_events"]),1)
        self.assertEqual(x["candidate_events"][0]["generation"],1)

    def test_truncation_and_filter_and_event_limit(self):
        data=l2cap(self.pose)
        x=self.run_capture(record(acl(data[:9])),record(acl(data[9:],pb=1),truncated=True),
            record(acl(data)),record(acl(data,handle=0x41)),
            handle_filter=0x40,max_events=0)
        self.assertEqual(x["stats"]["truncated_records"],1)
        self.assertEqual(x["stats"]["omitted_candidate_events"],1)
        self.assertEqual(x["channels"][0]["pose_candidates"],1)
        self.assertEqual(x["candidate_events"],[])

    def test_invalid_header_and_record_count_and_truncation(self):
        for data in (b"bad", HEADER+b"abc", HEADER+record(acl(l2cap(self.on)))[:-1]):
            with self.assertRaises(ValueError):
                analyze(io.BytesIO(data))
        with self.assertRaises(ValueError):
            self.run_capture(record(acl(l2cap(b"x"))),record(acl(l2cap(b"y"))),max_records=1)

    def test_cli_real_file(self):
        with tempfile.TemporaryDirectory() as tmp:
            path=Path(tmp)/"synthetic.btsnoop"
            path.write_bytes(HEADER+record(acl(l2cap(self.pose))))
            script=Path(__file__).resolve().parents[1]/"tools/analyze_hvs_btsnoop.py"
            result=subprocess.run([sys.executable,str(script),str(path),"--handle","0x40"],
                                  capture_output=True,text=True)
            self.assertEqual(result.returncode,0,result.stderr)
            import json
            self.assertEqual(json.loads(result.stdout)["candidate_events"][0]["kind"],"pose")


if __name__ == "__main__":
    unittest.main()
