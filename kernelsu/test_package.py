import tempfile
import unittest
import zipfile
from pathlib import Path

from package import package


class PackageTest(unittest.TestCase):
    def test_layout_and_repeatability(self):
        with tempfile.TemporaryDirectory() as tmp:
            d = Path(tmp)
            binary = d / "fake-elf-for-zip-test"
            elf = bytearray(64)
            elf[:6] = b"\x7fELF\x02\x01"
            elf[16:20] = bytes((3, 0, 183, 0))
            binary.write_bytes(elf)
            a, b = d / "first.zip", d / "second.zip"
            package(binary, a)
            package(binary, b)
            self.assertEqual(a.read_bytes(), b.read_bytes())
            with zipfile.ZipFile(a) as z:
                self.assertEqual(set(z.namelist()),
                                 {"module.prop", "customize.sh", "skip_mount", "bin/freebuds-hid-bridge"})
                self.assertEqual(z.getinfo("bin/freebuds-hid-bridge").external_attr >> 16 & 0o777, 0o755)
                self.assertNotIn(b"\r", z.read("customize.sh"))
                self.assertEqual(z.read("bin/freebuds-hid-bridge"), elf)
            binary.write_bytes(b"x86-or-corrupt")
            with self.assertRaises(ValueError):
                package(binary, a)

    def test_identity_address_is_used_for_head_tracker_uuid(self):
        root = Path(__file__).resolve().parent
        backend = (root / "websrc/WebBackend.java").read_text(encoding="utf-8")
        self.assertIn('getIdentityAddress', backend)
        self.assertIn('new ProcessBuilder(a[6],identityAddress)', backend)
        self.assertNotIn('new ProcessBuilder(a[6],a[1])', backend)
        self.assertIn('nativeInput.flush()', backend)
        self.assertIn('native_bridge_restart=idle_timeout', backend)
        self.assertIn('reconnect_connected=', backend)

    def test_idle_gap_recovery_and_reconnect_controls(self):
        root = Path(__file__).resolve().parent
        bridge = (root / "native/bridge.c").read_text(encoding="utf-8")
        control = (root / "module/bin/web-ctl").read_text(encoding="utf-8")
        page = (root / "module/webroot/index.html").read_text(encoding="utf-8")
        script = (root / "module/webroot/app.js").read_text(encoding="utf-8")
        self.assertIn("const uint64_t limit = 30000;", bridge)
        self.assertIn("reconnect)", control)
        self.assertIn('id="reconnect"', page)
        self.assertIn("byId('reconnect').onclick", script)

    def test_webui_can_enable_tracker_while_hvs_session_runs(self):
        root = Path(__file__).resolve().parent
        route = (root / "websrc/RouteDiagnostic.java").read_text(encoding="utf-8")
        control = (root / "module/bin/web-ctl").read_text(encoding="utf-8")
        page = (root / "module/webroot/index.html").read_text(encoding="utf-8")
        self.assertIn('setHeadTrackerEnabled', route)
        self.assertIn('hasHeadTracker', route)
        route_dispatch = control.index('  route)')
        enable_dispatch = control.index('  enable)')
        lock = control.index('if ! mkdir "$STATE/lock"')
        self.assertLess(route_dispatch, lock)
        self.assertLess(enable_dispatch, lock)
        self.assertIn('id="route"', page)
        self.assertIn('id="enable"', page)


if __name__ == "__main__":
    unittest.main()
