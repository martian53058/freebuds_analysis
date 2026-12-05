import importlib.util
import pathlib
import sys
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "tools" / "run_tests_with_timeout.py"
SPEC = importlib.util.spec_from_file_location("run_tests_with_timeout", SCRIPT)
assert SPEC and SPEC.loader
runner = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = runner
SPEC.loader.exec_module(runner)


class TimeoutRunnerTests(unittest.TestCase):
    def test_timeout_is_reported_and_next_module_can_run(self):
        with tempfile.TemporaryDirectory() as temp:
            test_dir = pathlib.Path(temp)
            slow = test_dir / "test_slow.py"
            slow.write_text("import time\ntime.sleep(2)\n", encoding="utf-8")
            ok = test_dir / "test_ok.py"
            ok.write_text(
                "import unittest\nclass T(unittest.TestCase):\n def test_ok(self): self.assertTrue(True)\n",
                encoding="utf-8",
            )
            first = runner.run_test_file(slow, test_dir, test_dir, 0.1)
            second = runner.run_test_file(ok, test_dir, test_dir, 3.0)
            self.assertEqual(first["status"], "timeout")
            self.assertEqual(second["status"], "passed")


if __name__ == "__main__":
    unittest.main()
