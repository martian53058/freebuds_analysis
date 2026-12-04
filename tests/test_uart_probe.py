import importlib.util
import pathlib
import subprocess
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "tools" / "fbpro3_uart_probe.py"
SPEC = importlib.util.spec_from_file_location("fbpro3_uart_probe", SCRIPT)
assert SPEC and SPEC.loader
probe = importlib.util.module_from_spec(SPEC)
# dataclasses resolves postponed annotations through sys.modules while the
# module is being executed; register it before exec_module().
sys.modules[SPEC.name] = probe
SPEC.loader.exec_module(probe)


class ProbeTests(unittest.TestCase):
    def test_signed_integer_response(self):
        self.assertEqual(
            probe.parse_line(b'^TSENSOR:1,"123,-456,0"\r\n'),
            probe.Sample(1, 123, -456, 0),
        )

    def test_second_sensor_response(self):
        self.assertEqual(
            probe.parse_line(b'^TSENSOR:2,"-1,-2,-3"'),
            probe.Sample(2, -1, -2, -3),
        )

    def test_rejects_invalid_response(self):
        for line in (b'^TSENSOR:3,"1,2,3"', b'^TSENSOR:1,"1,2"', b'OK', b''):
            self.assertIsNone(probe.parse_line(line))

    def test_exact_read_only_commands(self):
        self.assertEqual(
            probe.COMMANDS,
            {
                "sensor_type_1": b"AT^TSENSOR=1,3,-1\r",
                "sensor_type_2": b"AT^TSENSOR=2,3,-1\r",
            },
        )

    def test_cli_dry_run(self):
        result = subprocess.run(
            [sys.executable, str(SCRIPT), "--port", "TESTPORT", "--dry-run"],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("AT^TSENSOR=1,3,-1", result.stdout)
        self.assertIn("AT^TSENSOR=2,3,-1", result.stdout)


if __name__ == "__main__":
    unittest.main()
