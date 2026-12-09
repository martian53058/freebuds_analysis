import itertools
import unittest
from pathlib import Path
from tools.trace_pro3_hvs_session import extract, model_2b58, model_restore, model_stream

class HVSSessionTest(unittest.TestCase):
    def run_model(self, state, requested, active, saved, peer, **kw):
        return model_2b58(state,requested,global_state=kw.get("global_state",0),
                          active_peer=active,saved_peer=saved,command_peer=peer,
                          gate1=kw.get("gate1",1),gate3=kw.get("gate3",1),
                          block_flag=kw.get("block_flag",0))
    def test_first_activation_does_not_require_saved_peer_match(self):
        self.assertEqual(self.run_model(0,1,b"A",b"0",b"A"),
                         {"ack":0,"runtime_state":1,"event8":1})
    def test_conflicting_current_peer(self):
        for old,req in itertools.product((0,1),repeat=2):
            self.assertEqual(self.run_model(old,req,b"A",b"A",b"B")["ack"],2 if old or req else 0)
    def test_ack_not_stream(self):
        for g1,g3,block in itertools.product((0,1),repeat=3):
            d=self.run_model(0,1,b"A",b"0",b"A",gate1=g1,gate3=g3,block_flag=block)
            self.assertEqual(d["ack"],0)
            self.assertEqual(d["event8"],1 if g1 and g3 and not block else None)
            for role in (0,1,2,3):
                self.assertEqual(model_stream(1,g1,g3,block,role)["serialize"],
                                 bool(g1 and g3 and not block and role==2))
    def test_disable_zero_event_and_global_block(self):
        self.assertEqual(self.run_model(1,0,b"A",b"A",b"A",gate1=0,gate3=0)["event8"],0)
        self.assertEqual(self.run_model(1,0,b"A",b"A",b"A",global_state=2)["ack"],1)
    def test_restore_preference_not_identical_to_enable(self):
        for desired,g1,g3,block in itertools.product((0,1),repeat=4):
            actual=model_restore(desired,g1,g3,block,0)
            self.assertEqual(actual["runtime_state"], int(desired and g1 and g3))
            self.assertEqual(actual["event8"],1 if desired and g1 and g3 and not block else None)
    def test_extract_tables(self):
        root=Path(__file__).resolve().parents[1]
        c=root/"firmware/components"
        r=extract((c/"component_03.bin").read_bytes(),(c/"component_05.bin").read_bytes())
        rows={(a["component"],a["id"],a["thumb_pointer"]) for a in r["tables"]}
        self.assertIn(("03","0x811d","0xbdc25"),rows)
        self.assertIn(("05","0x8400","0x10155691"),rows)
        self.assertIn(("05","0xa7","0x10164715"),rows)
        self.assertIn(("05","0x58","0x101646a5"),rows)
        self.assertIn(("03","0xaa","0x9833d"),rows)
        self.assertIn(("05","0x841a","0x1015627d"),rows)
        self.assertEqual(r["component03_8128_type_f_target_runtime"],"0xbefd0")
        self.assertTrue(any(a["id"]=="0x841a" and a["length"]==4 for a in r["component03_event_descriptors"]))
        self.assertTrue(any(a["id"]=="0x8400" and a["length"]==8 for a in r["component03_event_descriptors"]))

if __name__ == "__main__":
    unittest.main()
