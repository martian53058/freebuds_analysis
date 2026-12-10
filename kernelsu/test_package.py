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
                self.assertIn(b"'listen':['request-listen'",z.read("webroot/app.js"))
                self.assertEqual(z.getinfo("service.sh").external_attr>>16&0o777,0o755)

    def test_auto_transport_reuses_one_reference_but_preserves_manual_limit(self):
        root = Path(__file__).resolve().parent
        shell = (root / "module/bin/web-ctl").read_text(encoding="utf-8")
        backend = (root / "websrc/WebBackend.java").read_text(encoding="utf-8")
        self.assertIn("wall_limit=300", shell)
        self.assertIn("wall_limit=21600", shell)
        self.assertIn("transport_duration=0", shell)
        self.assertIn('durationSeconds==0 ? Long.MAX_VALUE', backend)
        self.assertIn("is_original_media", shell)
        self.assertIn('touch "$STATE/attempt-stop"', shell)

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
        enable_dispatch = control.index('  enable|disable-tracking)')
        lock = control.index('if ! mkdir "$STATE/lock"')
        self.assertLess(route_dispatch, lock)
        self.assertLess(enable_dispatch, lock)
        self.assertIn('id="route"', page)
        self.assertIn('id="tracking-toggle" role="switch"', page)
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
                "dumpsys": '#!/bin/sh\nfor arg do if [ "$arg" = media.audio_policy ]; then cat "$MOCK_ROUTE"; break; fi; done\n',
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


    def test_auto_watch_starts_only_after_unlock_on_enrolled_media(self):
        shell = os.environ.get("FREEBUDS_TEST_SH") or shutil.which("sh")
        if not shell:
            self.skipTest("POSIX shell not available")
        src = Path(__file__).resolve().parent / "module/bin/auto-ctl"
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            state, mock, bindir = base/"state", base/"mock", base/"bin"
            for d in (state,mock,bindir): d.mkdir()
            route, unlocked, log = base/"route", base/"unlocked", base/"events"
            original, other = "12:34:56:78:90:AB", "12:34:56:78:90:CD"
            auto = bindir/"auto-ctl"
            auto.write_bytes(src.read_text(encoding="utf8").replace(
                "STATE=/data/adb/freebuds_hvs_webui", 'STATE="'+state.as_posix()+'"'
            ).encode())
            fixtures = {
                mock/"getprop": '#!/bin/sh\ncase "$1" in sys.boot_completed) echo 1;; *) cat "$MOCK_UNLOCK";; esac\n',
                mock/"dumpsys": '#!/bin/sh\ncat "$MOCK_ROUTE"\n',
                bindir/"web-ctl": '#!/bin/sh\ncase "$1" in identify) echo "audio_route_address=$MOCK_ORIGINAL"; echo identity_matches_route=true;; auto-listen) printf "%s\\n" "$2" >>"$MOCK_EVENTS";; esac\n',
            }
            for name, body in fixtures.items():
                name.write_bytes(body.encode())
                name.chmod(0o755)
            env = dict(os.environ, MOCK_ROUTE=route.as_posix(), MOCK_UNLOCK=unlocked.as_posix(),
                       MOCK_EVENTS=log.as_posix(), MOCK_ORIGINAL=original, MOCK_TOOLS=mock.as_posix())
            def command(action):
                return [shell, "-c", 'if command -v cygpath >/dev/null; then MOCK_TOOLS=$(cygpath -u "$MOCK_TOOLS"); fi; PATH="$MOCK_TOOLS:$PATH"; sh "$0" "$1"', auto.as_posix(), action]
            def setroute(address):
                route.write_bytes(("  -STRATEGY_MEDIA (id: 0)\n  Selected Device: {AUDIO_DEVICE_OUT_BLUETOOTH_A2DP, @:"+address+"}\n").encode())
            def wait_for(path, marker, deadline=20):
                end=time.monotonic()+deadline
                while time.monotonic()<end:
                    if path.exists() and marker in path.read_text():
                        return
                    time.sleep(.1)
                self.fail(f"Missing marker {marker}: {path.read_text() if path.exists() else ''}")
            setroute(other)
            self.assertNotEqual(subprocess.run(command("pin"),env=env,capture_output=True,timeout=5).returncode,0)
            self.assertFalse((state/"auto-target").exists())
            setroute(original)
            subprocess.run(command("pin"),env=env,capture_output=True,timeout=5,check=True)
            unlocked.write_text("false")
            watcher=subprocess.Popen(command("watch"),env=env,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
            try:
                wait_for(state/"auto-status","waiting_for_unlock")
                self.assertFalse(log.exists())
                setroute(other); unlocked.write_text("true")
                wait_for(state/"auto-status","waiting_for_bound_media")
                self.assertFalse(log.exists())
                setroute(original)
                wait_for(log,original)
                self.assertNotIn(other,log.read_text())
            finally:
                subprocess.run(command("unpin"),env=env,capture_output=True,timeout=5,check=True)
                try: watcher.communicate(timeout=17)
                except subprocess.TimeoutExpired:
                    watcher.kill(); watcher.communicate(); raise
            self.assertEqual(watcher.returncode,0)


if __name__ == "__main__":
    unittest.main()
