import importlib.util
import os
import pathlib
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "tools" / "inspect_task_registry.py"
SPEC = importlib.util.spec_from_file_location("inspect_task_registry", SCRIPT)
assert SPEC and SPEC.loader
parser = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = parser
SPEC.loader.exec_module(parser)


class TaskRegistryTests(unittest.TestCase):
    def test_real_component05_task_entries(self):
        component = os.environ.get("FBPRO3_COMPONENT05")
        if not component:
            self.skipTest("set FBPRO3_COMPONENT05 to a local verified component_05.bin")
        parsed = parser.parse_tasks(pathlib.Path(component).read_bytes())
        tasks = {task["name"]: task for task in parsed["tasks"]}

        self.assertEqual(tasks["sensors_data_task"]["stack_size_bytes"], 0x600)
        self.assertEqual(tasks["sensors_data_task"]["entry_thumb_pointer"], "0x100e3951")
        self.assertEqual(tasks["rotation_perdict_task"]["stack_size_bytes"], 0x640)
        self.assertEqual(tasks["rotation_perdict_task"]["entry_thumb_pointer"], "0x100e3b4d")
        self.assertEqual(tasks["mts_upload_data_task"]["stack_size_bytes"], 0x800)
        self.assertEqual(tasks["mts_upload_data_task"]["entry_thumb_pointer"], "0x10188289")
        self.assertEqual(tasks["mts_uart_service_task"]["stack_size_bytes"], 0x800)
        self.assertEqual(tasks["mts_uart_service_task"]["entry_thumb_pointer"], "0x101885c9")


if __name__ == "__main__":
    unittest.main()
