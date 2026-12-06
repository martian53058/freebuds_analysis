from __future__ import annotations
import hashlib,json,pathlib,subprocess,sys,tempfile,unittest
ROOT=pathlib.Path(__file__).resolve().parents[1]
RAW=ROOT/".ci"/"component_05.bin"
SCRIPT=ROOT/"tools"/"analyze_task_create_callsites.py"
EXPECTED_SHA="7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9"
EXPECTED=[0,1,2,3,5,9,10,13,16,19,28,34]
class TaskCreateCallsiteTests(unittest.TestCase):
 def test_real_component05_task_create_callers(self):
  if not RAW.is_file(): self.skipTest("CI raw component path not available")
  self.assertEqual(hashlib.sha256(RAW.read_bytes()).hexdigest(),EXPECTED_SHA)
  with tempfile.TemporaryDirectory(prefix="component05-task-create-") as tmp:
   out=pathlib.Path(tmp)/"callsites.json"
   r=subprocess.run([sys.executable,str(SCRIPT),str(RAW),"--out",str(out)],capture_output=True,text=True,timeout=60)
   self.assertEqual(r.returncode,0,r.stdout+r.stderr)
   o=json.loads(out.read_text(encoding="utf-8"))
   self.assertEqual(o["direct_callsite_count"],12)
   self.assertEqual(o["validated_task_indices"],EXPECTED)
   self.assertEqual(o["unresolved_target_indices"],[15,37,44,47])
   self.assertTrue(all(len(x["entry_prologue"])>=3 for x in o["callsites"]))
   self.assertEqual(next(x["stack_size_bytes"] for x in o["callsites"] if x["index"]==19),0)
if __name__=="__main__": unittest.main(verbosity=2)
