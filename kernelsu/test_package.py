import os
import shutil
import subprocess
import tempfile
import time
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

    def test_web_package_includes_worker_and_no_direct_webui_listen(self):
        root = Path(__file__).resolve().parent
        with tempfile.TemporaryDirectory() as tmp:
            d = Path(tmp)
            binary, dex, archive = d/"native", d/"classes.dex", d/"module.zip"
            elf = bytearray(64)
            elf[:6] = b"\x7fELF\x02\x01"
            elf[16:20] = bytes((3,0,183,0))
            binary.write_bytes(elf)
            dex.write_bytes(b"dex-test-payload")
            package(binary,archive,dex)
            with zipfile.ZipFile(archive) as z:
                worker=z.read("service.sh")
                self.assertIn(b'service.fifo',worker)
                self.assertIn(b'proc/self/cgroup',worker)
                self.assertIn(b'web-ctl" listen',worker)
                self.assertNotIn(b'cgroup.freeze',worker)
                self.assertIn(b"run('request-listen')",z.read("webroot/app.js"))
                self.assertEqual(z.getinfo("service.sh").external_attr>>16&0o777,0o755)

    def test_identity_address_is_used_for_head_tracker_uuid(self):
        root = Path(__file__).resolve().parent
        backend = (root / "websrc/WebBackend.java").read_text(encoding="utf-8")
        self.assertIn('getIdentityAddress', backend)
        self.assertIn('new ProcessBuilder(a[6],identityAddress)', backend)
        self.assertNotIn('new ProcessBuilder(a[6],a[1])', backend)
        self.assertIn('nativeInput.flush()', backend)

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
        self.assertLess(control.index("  recenter)"), lock)
        self.assertIn('getMethod("recenterHeadTracker")', route)
        self.assertIn("matchesCurrentMedia(audio,attributesClass,route)", route)
        self.assertIn('id="recenter"', page)


    def test_listen_pauses_for_sco_and_resumes_only_original_a2dp(self):
        shell = os.environ.get("FREEBUDS_TEST_SH") or shutil.which("sh")
        if not shell:
            self.skipTest("POSIX shell not available")
        src = Path(__file__).resolve().parent / "module/bin/web-ctl"
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            state = base / "state"
            profile = base / "route"
            events = base / "events"
            uptime = base / "uptime"
            uptime.write_text("1.00 1.00\n")
            script = base / "web-ctl"
            script.write_bytes(src.read_text(encoding="utf8").replace(
                "STATE=/data/adb/freebuds_hvs_webui", 'STATE="'+state.as_posix()+'"'
            ).replace("</proc/uptime", '<"'+uptime.as_posix()+'"').encode("utf8"))
            mock = base / "mock"
            mock.mkdir()
            # The fake app_process honours the per-attempt stop file, not
            # the outer session's user-stop file.
            fixtures = {
                "dumpsys": '#!/bin/sh\ncase "$1" in media.audio_policy) cat "$MOCK_ROUTE";; esac\n',
                "timeout": '#!/bin/sh\nshift\nexec "$@"\n',
                "app_process": '#!/bin/sh\nprintf "start %s\\n" "$5" >>"$MOCK_EVENTS"\n'
                               'while [ ! -f "${11}" ]; do sleep .05; done\n'
                               'printf "stop %s\\n" "$5" >>"$MOCK_EVENTS"\n',
            }
            for name, body in fixtures.items():
                file = mock / name
                file.write_bytes(body.encode())
                file.chmod(0o755)
            original = "01:02:03:04:05:06"
            other = "01:02:03:04:05:07"
            env = dict(os.environ, MOCK_ROUTE=profile.as_posix(), MOCK_EVENTS=events.as_posix())
            env["MOCK_TOOLS"] = mock.as_posix()
            # Construct PATH inside the POSIX shell (also works in Git for Windows).
            def call(action):
                return [shell, "-c", 'if command -v cygpath >/dev/null; then MOCK_TOOLS=$(cygpath -u "$MOCK_TOOLS"); fi; PATH="$MOCK_TOOLS:$PATH"; sh "$0" "$1"', script.as_posix(), action]
            def route(type_, addr):
                profile.write_bytes(
                    ("    -STRATEGY_MEDIA (id: 0)\n      Selected Device: {AUDIO_DEVICE_OUT_"
                     + type_ + ", @:" + addr + "}\n").encode()
                )
            def wait_for(path, expected):
                end = time.monotonic() + 9
                while time.monotonic() < end:
                    if path.exists() and expected in path.read_text():
                        return
                    time.sleep(.1)
                self.fail(f"Did not observe {expected}: {path.read_text() if path.exists() else 'no log'}")
            route("BLUETOOTH_A2DP", original)
            proc = subprocess.Popen(call("listen"), env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            try:
                wait_for(events, "start " + original)
                route("BLUETOOTH_SCO", original)
                wait_for(state / "last.log", "session_phase=paused_communication")
                wait_for(events, "stop " + original)
                route("BLUETOOTH_A2DP", other)
                wait_for(state / "last.log", "session_phase=waiting_original_media")
                self.assertNotIn(other, events.read_text())
                route("BLUETOOTH_A2DP", original)
                wait_for(events, "stop " + original + "\nstart " + original)
            finally:
                subprocess.run(call("stop"), env=env, timeout=5, check=True)
                try:
                    out, err = proc.communicate(timeout=8)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.communicate()
                    raise
            self.assertEqual(proc.returncode, 0, (out, err))
            self.assertEqual(events.read_text().splitlines(),
                             [f"start {original}", f"stop {original}"] * 2)
            self.assertFalse((state / "lock").exists())


if __name__ == "__main__":
    unittest.main()
