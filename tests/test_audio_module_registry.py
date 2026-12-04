import importlib.util
import os
import pathlib
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "tools" / "inspect_audio_modules.py"
SPEC = importlib.util.spec_from_file_location("inspect_audio_modules", SCRIPT)
assert SPEC and SPEC.loader
parser = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = parser
SPEC.loader.exec_module(parser)


class AudioModuleRegistryTests(unittest.TestCase):
    def test_real_component05_registry(self):
        component = os.environ.get("FBPRO3_COMPONENT05")
        if not component:
            self.skipTest("set FBPRO3_COMPONENT05 to a local verified component_05.bin")
        data = pathlib.Path(component).read_bytes()
        modules = {item["name"]: item for item in parser.parse_module_descriptors(data)}

        self.assertIn("audio_manager", modules)
        self.assertEqual(modules["audio_manager"]["command_count"], 52)
        audio_manager_commands = {
            item["name"]: item for item in modules["audio_manager"]["commands"]
        }
        self.assertEqual(
            audio_manager_commands["ancht_set_param"]["handler_thumb_pointer"],
            "0x101a0bfd",
        )

        self.assertIn("cc0401", modules)
        self.assertEqual(modules["cc0401"]["command_count"], 14)
        cc0401_commands = {
            item["name"]: item for item in modules["cc0401"]["commands"]
        }
        self.assertEqual(
            cc0401_commands["set_ht_dl"]["handler_thumb_pointer"],
            "0x101bbe85",
        )

        self.assertIn("cc0401_aha", modules)
        self.assertEqual(modules["cc0401_aha"]["command_count"], 1)
        self.assertEqual(
            [item["name"] for item in modules["cc0401_aha"]["commands"]],
            ["filter_dump"],
        )

        self.assertIn("audio_fx_ancht_hal", modules)
        self.assertEqual(modules["audio_fx_ancht_hal"]["command_count"], 11)


if __name__ == "__main__":
    unittest.main()
