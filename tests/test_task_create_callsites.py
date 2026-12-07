from __future__ import annotations
import hashlib,json,pathlib,subprocess,sys,tempfile,unittest
ROOT=pathlib.Path(__file__).resolve().parents[1]
RAW=ROOT/".ci"/"component_05.bin"
SCRIPT=ROOT/"tools"/"analyze_task_create_callsites.py"
EXPECTED_SHA="7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9"
class TaskCreateCallsiteTests(unittest.TestCase):
 def test_real_component05_task_creation_paths(self):
  if not RAW.is_file(): self.skipTest("CI raw component path not available")
  self.assertEqual(hashlib.sha256(RAW.read_bytes()).hexdigest(),EXPECTED_SHA)
  with tempfile.TemporaryDirectory(prefix="component05-task-create-") as tmp:
   out=pathlib.Path(tmp)/"callsites.json"
   r=subprocess.run([sys.executable,str(SCRIPT),str(RAW),"--out",str(out)],capture_output=True,text=True,timeout=60)
   self.assertEqual(r.returncode,0,r.stdout+r.stderr)
   o=json.loads(out.read_text(encoding="utf-8"))
   self.assertEqual(o["wrappers"]["indexed_task_create"]["direct_callsite_count"],12)
   self.assertEqual(o["wrappers"]["descriptor_task_create"]["direct_callsite_count"],4)
   self.assertEqual(o["wrappers"]["cmsis_task_object_create_candidate"]["direct_callsite_count"],2)
   self.assertEqual(o["unresolved_target_indices"],[])
   self.assertEqual(o["resolved_indexed_task_indices"],[0,1,2,3,4,5,7,8,9,10,11,12,13,14,15,16,19,21,22,23,24,25,28,29,30,34,37,38,39,40,41,44,45,46,47])
   self.assertEqual(o["wrappers"]["indexed_task_create"]["direct_callsite_count"],12)
   self.assertEqual(o["wrappers"]["indexed_task_create"]["veneer_callsite_count"],23)
   self.assertEqual(o["wrappers"]["indexed_task_create"]["total_callsite_count"],35)
   task15=next(x for x in o["wrappers"]["indexed_task_create"]["callsites"] if x["callsite"]=="0x10187c68")
   self.assertEqual(task15["r0_task_index_if_small"],15)
   self.assertEqual(task15["r1_value"],"0x101885c5")
   self.assertEqual(task15["r1_resolved_source_code"],"0x101885c4")
   self.assertEqual(task15["r1_pointer_region"],"source-image")
   self.assertEqual(o["wrappers"]["task_create_wrapper_veneer"]["resolved_target"],"0x100A0248")
   target_entries={15:"0x101885c4",37:"0x1018aba8",44:"0x1017cf44",47:"0x1017d1bc"}
   for idx,entry in target_entries.items():
    row=next(x for x in o["wrappers"]["indexed_task_create"]["callsites"] if x["r0_task_index_if_small"]==idx)
    self.assertEqual(row["r1_resolved_source_code"],entry)
    self.assertIn(row["r1_pointer_region"],["source-image","startup-copy-destination"])
   veneer_rows=o["wrappers"]["task_create_wrapper_veneer"]["callsites"]
   self.assertEqual(len(veneer_rows),23)
   for row in veneer_rows:
    self.assertTrue(0 <= row["r0_task_index_if_small"] < 48)
    self.assertIsNotNone(row["r1_resolved_source_code"])
    self.assertEqual(row["context"][-1]["op_str"],"#0x101cecd8")
    setup=row["context"][-3:-1]
    self.assertTrue(any(i["mnemonic"].startswith("movs") and i["op_str"].startswith("r0,") for i in setup))
    self.assertTrue(any(i["mnemonic"].startswith("ldr") and i["op_str"].startswith("r1,") for i in setup))
   self.assertEqual(o["resolved_indexed_task_indices"],[0,1,2,3,5,9,10,13,16,19,28,34])
   self.assertEqual(o["wrappers"]["descriptor_task_create"]["external_direct_callsite_count"],3)
   self.assertEqual(o["wrappers"]["descriptor_task_create"]["nested_direct_callsite_count"],1)
   self.assertEqual(o["wrappers"]["cmsis_task_object_create_candidate"]["external_direct_callsite_count"],1)
   self.assertEqual(o["wrappers"]["cmsis_task_object_create_candidate"]["nested_direct_callsite_count"],1)
   app_call=next(x for x in o["wrappers"]["indexed_task_create"]["callsites"] if x["callsite"]=="0x10094984")
   self.assertEqual(app_call["r0_task_index_if_small"],0)
   self.assertEqual(app_call["r0_resolution_method"],"path-conditioned-zero-after-success-helper")
   self.assertTrue(o["counts_match_expected_static_scan"])
if __name__=="__main__": unittest.main(verbosity=2)
