import binascii
import io
import socket
import struct
import sys
import threading
import unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
from decode_hvs_pose_body import encode
from receive_hvs_candidate import Parser, frame_fixture, receive

class ReceiverTest(unittest.TestCase):
    def setUp(self):
        self.body=encode(b"\x01\0\0\0",struct.pack("<4f",1,0,0,0))
        self.frame=frame_fixture(self.body)

    def test_every_fragment_boundary(self):
        for n in range(len(self.frame)+1):
            p=Parser()
            rows=list(p.feed(self.frame[:n]))+list(p.feed(self.frame[n:]))
            self.assertEqual(len(rows),1)
            self.assertEqual(rows[0]["candidate_float_components"],[1,0,0,0])
            self.assertEqual(p.stats()["trailing_bytes"],0)

    def test_known_other_model_crc_and_filter(self):
        p=Parser()
        # Published SE2 channel-open frame; independent CRC test, not Pro 3 evidence.
        self.assertEqual(list(p.feed(bytes.fromhex("5a00030001063ebd"))),[])
        self.assertEqual(p.stats()["valid_frames"],1)
        self.assertEqual(p.stats()["other"],1)

    def test_stream_noise_crc_malformed_and_truncated(self):
        p=Parser()
        corrupt=self.frame[:-1]+bytes([self.frame[-1]^1])
        invalid=frame_fixture(b"\x2b\x59\x01\x00")
        rows=list(p.feed(b"noise\x5a\0\0"+corrupt+invalid+self.frame+self.frame[:7]))
        self.assertEqual(len(rows),1)
        self.assertEqual(p.stats()["bad_length"],1)
        self.assertEqual(p.stats()["bad_crc"],1)
        self.assertEqual(p.stats()["invalid_pose"],1)
        self.assertEqual(p.stats()["trailing_bytes"],7)

    def test_firmware_nested_candidate(self):
        header=bytearray(12)
        header[7]=9
        header[10:12]=len(self.body).to_bytes(2,"little")
        payload=bytes([0,17,0x83,0x07])+header+self.body
        raw=b"\x5a"+len(payload).to_bytes(2,"big")+payload
        frame=raw+binascii.crc_hqx(raw,0).to_bytes(2,"big")
        p=Parser()
        row=list(p.feed(frame))[0]
        self.assertEqual(row["message_id"],0x8307)
        self.assertEqual(row["sequence"],17)
        self.assertEqual(row["candidate_float_components"],[1,0,0,0])
        self.assertEqual(row["framing"],"component05 nested commu candidate")

    def test_real_socket_stream_end_to_end(self):
        a,b=socket.socketpair()
        try:
            def writer():
                b.sendall(self.frame[:5]);b.sendall(self.frame[5:]+self.frame)
                b.shutdown(socket.SHUT_WR)
            t=threading.Thread(target=writer);t.start()
            rows=[]
            raw=io.BytesIO()
            stats=receive(a,Parser(),2,rows.append,raw)
            self.assertEqual(raw.getvalue(),self.frame*2)
            t.join(2)
            self.assertEqual(stats["pose_frames"],2)
            self.assertEqual(len(rows),2)
        finally:
            a.close();b.close()
    def test_absolute_deadline_no_data(self):
        a,b=socket.socketpair()
        try:self.assertEqual(receive(a,Parser(),0.02,lambda _:None)["valid_frames"],0)
        finally:a.close();b.close()

if __name__=="__main__":unittest.main()
