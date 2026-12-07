from __future__ import annotations
import hashlib, importlib.util, json, lzma, pathlib, subprocess, sys, tempfile, unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
TOOLS = ROOT / "tools"
sys.path.insert(0, str(TOOLS))
SCRIPT = TOOLS / "verify_component05_layer.py"
SPEC = importlib.util.spec_from_file_location("verify_component05_layer", SCRIPT)
assert SPEC and SPEC.loader
verifier = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = verifier
SPEC.loader.exec_module(verifier)
COMPRESSED = ROOT / "firmware" / "components" / "component_05.bin.xz"
EXPECTED_XZ_SHA = "d8ab9a0f33517a67f7b1745fe55c9cd6f976cc0f4dbff7758c6f474a5ef17157"
EXPECTED_RAW_SHA = "7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9"

class UploadedComponent05Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not COMPRESSED.is_file():
            raise FileNotFoundError("required GitHub layer missing: " + str(COMPRESSED))
        cls.raw, cls.source = verifier.load_component(COMPRESSED)

    def test_uploaded_compressed_and_raw_hashes(self):
        stored = COMPRESSED.read_bytes()
        self.assertEqual(len(stored), 660232)
        self.assertEqual(hashlib.sha256(stored).hexdigest(), EXPECTED_XZ_SHA)
        self.assertEqual(len(self.raw), 1307384)
        self.assertEqual(hashlib.sha256(self.raw).hexdigest(), EXPECTED_RAW_SHA)
        self.assertEqual(lzma.decompress(stored), self.raw)

    def test_canonical_source_address_mapping(self):
        base = 0x10090000
        expected = {
            0x101AAB6C: 0x11AB6C, 0x101AB168: 0x11B168,
            0x101A0BFC: 0x110BFC, 0x1019F764: 0x10F764,
            0x101BBE84: 0x12BE84, 0x101CE718: 0x13E718,
            0x101CE408: 0x13E408, 0x101CE988: 0x13E988,
            0x101CECB8: 0x13ECB8,
        }
        for address, offset in expected.items():
            with self.subTest(address=hex(address)):
                self.assertEqual(address - base, offset)
                self.assertLess(offset, len(self.raw))

    def test_top_level_command_table_entries(self):
        u32 = lambda off: int.from_bytes(self.raw[off:off + 4], "little")
        self.assertEqual(u32(0x9512C), 0x101AB455)
        self.assertEqual(u32(0x95138), 0x101AAB6D)
        self.assertEqual(u32(0x95134), 2)

    def test_real_audio_module_registry(self):
        from inspect_audio_modules import parse_module_descriptors
        modules = {m["name"]: m for m in parse_module_descriptors(self.raw)}
        self.assertEqual(modules["audio_manager"]["command_count"], 52)
        audio = {c["name"]: c for c in modules["audio_manager"]["commands"]}
        self.assertEqual(audio["ancht_set_param"]["handler_thumb_pointer"], "0x101a0bfd")
        self.assertEqual(modules["cc0401"]["command_count"], 14)
        cc = {c["name"]: c for c in modules["cc0401"]["commands"]}
        self.assertEqual(cc["set_ht_dl"]["handler_thumb_pointer"], "0x101bbe85")
        self.assertEqual([c["name"] for c in modules["cc0401_aha"]["commands"]], ["filter_dump"])

    def test_real_task_table_and_unresolved_entrypoints(self):
        from inspect_task_registry import parse_tasks
        tasks = {x["index"]: x for x in parse_tasks(self.raw)["tasks"]}
        expected = {
            15: ("sensors_data_task", "sensors_data_task", 0x600),
            37: ("rotation_perdict_task", "rotation_perdict_task", 0x640),
            44: ("mts_upload_data_task", "mts_upload_data_task", 0x800),
            47: ("mts_uart_service_task", "mts_uart_service", 0x800),
        }
        for index, (name, stack_name, size) in expected.items():
            with self.subTest(index=index):
                self.assertEqual(tasks[index]["name"], name)
                self.assertEqual(tasks[index]["stack_name"], stack_name)
                self.assertEqual(tasks[index]["stack_size_bytes"], size)
                self.assertIsNone(tasks[index]["entrypoint_pointer"])

    def test_thumb_disassembly_windows_and_manifest(self):
        with tempfile.TemporaryDirectory(prefix="component05-verify-") as tmp:
            out = pathlib.Path(tmp) / "out"
            raw_out = pathlib.Path(tmp) / "component_05.bin"
            result = subprocess.run(
                [sys.executable, str(SCRIPT), str(COMPRESSED),
                 "--raw-output", str(raw_out), "--out", str(out)],
                check=False, timeout=60, capture_output=True, text=True,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertEqual(hashlib.sha256(raw_out.read_bytes()).hexdigest(), EXPECTED_RAW_SHA)
            manifest = json.loads((out / "manifest.json").read_text(encoding="utf-8"))
            self.assertEqual(len(manifest["regions"]), 77)
            self.assertEqual(len({x["name"] for x in manifest["regions"]}), len(manifest["regions"]))
            self.assertEqual(len({x["name"] for x in manifest["regions"]}), len(manifest["regions"]))
            by_name = {x["name"]: x for x in manifest["regions"]}
            branch_a_targets = {x["target"] for x in by_name["mts_upload_branch_a"]["calls"]}
            branch_b_targets = {x["target"] for x in by_name["mts_upload_branch_b"]["calls"]}
            self.assertIn("0x10188288", branch_a_targets)
            self.assertIn("0x101ce678", branch_a_targets)
            self.assertIn("0x10188288", branch_b_targets)
            veneers = {x["name"]: x for x in manifest["veneer_targets"]}
            self.assertIsNotNone(veneers["mts_api_a"]["literal_target_thumb_pointer"])
            self.assertIsNotNone(veneers["mts_api_b"]["literal_target_thumb_pointer"])
            self.assertEqual(veneers["mts_api_a"]["copied_code_source_target"], "0x100994f4")
            self.assertEqual(veneers["mts_api_b"]["copied_code_source_target"], "0x100bea56")
            self.assertEqual(veneers["mts_service_startup"]["literal_target_thumb_pointer"], "0x8a9b1")
            self.assertEqual(veneers["mts_service_startup"]["copied_code_source_target"], "0x1009ee78")
            self.assertEqual(veneers["mts_registration_status"]["literal_target_thumb_pointer"], "0xab1eb")
            self.assertEqual(veneers["mts_registration_status"]["copied_code_source_target"], "0x100bf6b2")
            self.assertEqual(veneers["mts_event_record_validation"]["literal_target_thumb_pointer"], "0x822a5")
            self.assertEqual(veneers["mts_event_record_validation"]["copied_code_source_target"], "0x1009676c")
            self.assertEqual(veneers["task_create_wrapper"]["literal_target_thumb_pointer"], "0x8bd81")
            self.assertEqual(veneers["task_create_wrapper"]["copied_code_source_target"], "0x100a0248")
            self.assertTrue(by_name["task_create_wrapper"]["decoded_instruction_count"] > 10)
            self.assertTrue(by_name["sensor_ingest_callback"]["decoded_instruction_count"] > 10)
            self.assertEqual(by_name["sensors_data_task_entry_mts_event_loop"]["source_address"], "0x101885c4")
            self.assertEqual(by_name["task_index_37_entry"]["source_address"], "0x1018aba8")
            self.assertEqual(by_name["task_index_44_entry"]["source_address"], "0x1017cf44")
            self.assertEqual(by_name["task_index_47_entry"]["source_address"], "0x1017d1bc")
            self.assertTrue(by_name["task_create_wrapper_veneer"]["decoded_instruction_count"] > 0)
            self.assertTrue(by_name["component05_session_state_handler_candidate"]["decoded_instruction_count"] > 10)
            self.assertTrue(by_name["component05_frame_processing_candidate_a"]["decoded_instruction_count"] > 10)
            self.assertTrue(by_name["quaternion_vector_transform_candidate"]["decoded_instruction_count"] > 10)
            registration_asm = (out / "disassembly" / "mts_event_table_registration.asm").read_text(encoding="utf-8")
            service_asm = (out / "disassembly" / "sensors_data_task_entry_mts_event_loop.asm").read_text(encoding="utf-8")
            self.assertIn("0x10187b30", registration_asm)
            self.assertIn("strls.w", registration_asm)
            self.assertIn("0x10187b4e", registration_asm)
            service_init_targets = {x["target"] for x in by_name["mts_service_init_helper"]["calls"]}
            self.assertIn("0x101ceb20", service_init_targets)
            self.assertIn("0x101ce4c0", service_init_targets)
            event_registration_targets = {x["target"] for x in by_name["mts_event_table_registration"]["calls"]}
            self.assertIn("0x101ce4a0", event_registration_targets)
            self.assertIn("0x101886a4", service_asm)
            self.assertIn("blx", service_asm)
            self.assertIn("0x10188660", service_asm)
            self.assertIn("0x10188694", service_asm)
            self.assertIn("0x101886a4", service_asm)
            self.assertRegex(service_asm, r"0x101886a4\\s+9047\\s+blx\\s+r2")
            factory_targets = {x["target"] for x in by_name["task_descriptor_factory"]["calls"]}
            self.assertIn("0x100b5184", factory_targets)
            self.assertIn("0x100b8664", {x["target"] for x in by_name["cmsis_thread_create_caller"]["calls"]})
            by_name = {x["name"]: x for x in manifest["regions"]}
            def targets(name):
                return {c["target"] for c in by_name[name]["calls"] if c.get("target") != "indirect"}
            self.assertTrue({"0x101ce718", "0x101c03c8", "0x101c042c"} <= targets("at_ht_handler"))
            self.assertIn("0x1019f764", targets("ancht_set_param_handler"))
            self.assertIn("0x1019f7b0", targets("ht_value_one_helper"))
            self.assertIn("0x1019f7b6", targets("ht_value_zero_helper"))
            self.assertTrue({"0x101beb28", "0x101ba164"} <= targets("set_ht_dl_handler"))
            self.assertIn("0x101c0560", targets("ancht_state_helper_6"))
            self.assertIn("0x101c0d2c", targets("ancht_state_helper_6"))
            self.assertIn("0x101ab356", {c["instruction"] for c in by_name["at_audio_dispatcher"]["calls"] if c["target"] == "indirect"})
            literals = manifest["global_pointer_literals"]
            self.assertEqual(literals["set_ht_dl_state_global"]["value"], "0x2a4eb8")
            self.assertEqual(literals["register_base_for_set_ht_dl"]["value"], "0x58379000")
            self.assertEqual(literals["ancht_state_structure_base"]["value"], "0x2a3ed0")
            veneers = {x["name"]: x for x in manifest["veneer_targets"]}
            expected_veneers = {
                "at_audio_token": ("0xa79fd", "0x100bbec4"),
                "at_ht_numeric_parser": ("0x8f7dd", "0x100a3ca4"),
                "set_ht_dl_numeric_parser": ("0xa7bf5", "0x100bc0bc"),
                "at_response_output": ("0x8acd5", "0x1009f19c"),
            }
            for name, (target, source) in expected_veneers.items():
                self.assertEqual(veneers[name]["literal_target_thumb_pointer"], target)
                self.assertEqual(veneers[name]["copied_code_source_target"], source)
            self.assertTrue(all(x["decoded_instruction_count"] > 0 for x in manifest["regions"]))
            self.assertTrue((out / "disassembly" / "at_ht_handler.asm").is_file())
            self.assertTrue((out / "disassembly" / "at_audio_dispatcher.asm").is_file())

if __name__ == "__main__":
    unittest.main(verbosity=2)
