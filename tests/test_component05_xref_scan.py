from __future__ import annotations
import os, hashlib, json, pathlib, subprocess, sys, tempfile, unittest

ROOT=pathlib.Path(__file__).resolve().parents[1]
RAW=pathlib.Path(os.environ.get("FBPRO3_COMPONENT05",str(ROOT/".ci"/"component_05.bin")))
SCRIPT=ROOT/"tools"/"scan_component05_thumb_xrefs.py"
EXPECTED_SHA="7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9"

class Component05XrefScanTests(unittest.TestCase):
    def test_real_component05_xref_scan(self):
        if not RAW.is_file():
            self.skipTest("CI raw component path not available")
        self.assertEqual(hashlib.sha256(RAW.read_bytes()).hexdigest(), EXPECTED_SHA)
        with tempfile.TemporaryDirectory(prefix="component05-xrefs-") as tmp:
            out=pathlib.Path(tmp)/"xrefs.json"
            result=subprocess.run([sys.executable,str(SCRIPT),str(RAW),"--out",str(out)],
                                  capture_output=True,text=True,timeout=60)
            self.assertEqual(result.returncode,0,result.stdout+result.stderr)
            parsed=json.loads(out.read_text(encoding="utf-8"))
            self.assertEqual(parsed["source"]["sha256"],EXPECTED_SHA)
            self.assertTrue(parsed["direct_call_xrefs"])
            self.assertTrue(all(x["context"] for x in parsed["direct_call_xrefs"]))
            refs = {x["name"]: x["payload_offsets"] for x in parsed["raw_pointer_references"]}
            self.assertTrue(refs["mts_event_table_a"])
            self.assertTrue(refs["mts_event_table_b"])
            literal_xrefs = parsed["literal_load_xrefs"]
            self.assertTrue(any(x["literal_payload_offset"] == "0xf882c" for x in literal_xrefs))
            self.assertTrue(any(x["literal_payload_offset"] == "0xf883c" for x in literal_xrefs))
            table_a = [x for x in literal_xrefs if x["literal_payload_offset"] == "0xf7ce4"]
            table_b = [x for x in literal_xrefs if x["literal_payload_offset"] == "0xf7ce8"]
            self.assertTrue(any(x["instruction_address"] == "0x10187b1e" and x["literal_value"] == "0x2a1b68" for x in table_a))
            self.assertTrue(any(x["instruction_address"] == "0x10187b3a" and x["literal_value"] == "0x2a1b04" for x in table_b))
            pointer_names = {x["name"] for x in parsed["raw_pointer_references"]}
            self.assertTrue({"task_create_wrapper_thumb", "task_descriptor_wrapper_thumb", "cmsis_task_create_thumb"} <= pointer_names)
            descriptor_loads = [x for x in literal_xrefs if x["literal_name"].startswith("mts_descriptor_table")]
            self.assertTrue(any(x["instruction_address"] == "0x10187b1e" for x in descriptor_loads))
            self.assertTrue(any(x["instruction_address"] == "0x10187b3a" for x in descriptor_loads))
            task_create_veneer_calls = [x for x in parsed["direct_call_xrefs"] if x["target_name"] == "task_create_wrapper_veneer"]
            self.assertEqual(len(task_create_veneer_calls), 23)
            self.assertTrue(any(x["source_address"] == "0x10187c68" for x in task_create_veneer_calls))
            self.assertTrue(any(x["instruction_address"] == "0x10187c64" and x["literal_value"] == "0x101885c5"
                                for x in literal_xrefs))
            pointer_refs = {x["name"]: x["payload_offsets"] for x in parsed["raw_pointer_references"]}
            self.assertIn("0x13ecdc", pointer_refs["task_create_wrapper_veneer_target_thumb"])
            self.assertIn("0xf7d1c", pointer_refs["sensors_data_task_entry_thumb"])
            self.assertTrue(any(x["name"]=="at_ht_handler_thumb" and "0x95138" in x["payload_offsets"]
                                for x in parsed["raw_pointer_references"]))
            self.assertTrue(any(x["name"]=="at_audio_handler_thumb" and "0x9512c" in x["payload_offsets"]
                                for x in parsed["raw_pointer_references"]))

if __name__=="__main__":
    unittest.main(verbosity=2)
