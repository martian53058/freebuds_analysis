import os
import pathlib
import shutil
import subprocess
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parent
SHELL = os.environ.get("FREEBUDS_TEST_SH") or shutil.which("sh")
AUDIO = b"""<?xml version="1.0"?>
<modules>
  <mixPort name="spatializer" role="source" flags="SPATIALIZER">
    <profile samplingRates="48000" channelLayouts="LAYOUT_STEREO" formatType="PCM" pcmType="INT_24_BIT" />
  </mixPort>
</modules>
"""
APPS = b"""<?xml version="1.0"?>
<filter-conf>
  <filter-name>Multimedia_Daemon_List</filter-name>
  <spatializer-whitelist>
    <name>com.example.stock</name>
    <attribute>null</attribute>
  </spatializer-whitelist>
  <other-whitelist>
    <name>com.example.other</name>
    <attribute>7</attribute>
  </other-whitelist>
</filter-conf>
"""


@unittest.skipUnless(SHELL, "POSIX shell required")
class Compatibility(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        d = pathlib.Path(self.temp.name)
        self.module = d / "modules" / "ours"
        self.state, self.tools = d / "state", d / "tools"
        for x in (self.module / "bin", self.tools, self.state):
            x.mkdir(parents=True)
        self.rate_src = d / "audio.xml"
        self.app_src = d / "apps.xml"
        self.online = d / "online.xml"
        self.rate_src.write_bytes(AUDIO)
        self.app_src.write_bytes(APPS)
        self.reset_log, self.boot_id = d / "resetprop.log", d / "boot_id"
        self.boot_id.write_bytes(b"test-boot-id\n")
        fake_meta = self.tools / "hybrid-mount"
        reset = self.tools / "resetprop"
        fixtures = {
            fake_meta: "#!/bin/sh\nexit 0\n",
            reset: '#!/bin/sh\nprintf "%s %s %s\\n" "$1" "$2" "$3" >>"$RESET_LOG"\n',
            self.tools / "pm": '#!/bin/sh\ncase "$1:$2" in path:com.example.player) echo package:/fake.apk;; "list:packages") echo package:com.example.player;; esac\n',
            self.tools / "getprop": '#!/bin/sh\ncase "$1" in ro.product.model) echo PJZ110;; ro.build.version.sdk) echo 37;; ro.build.fingerprint) echo oplus/test/build;; esac\n',
        }
        for f, t in fixtures.items():
            f.write_bytes(t.encode("utf8"))
            f.chmod(0o755)
        self.env = dict(os.environ, RESET_LOG=self.reset_log.as_posix(), FIXTURE_TOOLS=self.tools.as_posix())
        script = (ROOT / "module/bin/compat-ctl").read_text(encoding="utf8")
        for old, new in {
            'STATE=/data/adb/freebuds_hvs_webui': 'STATE="' + self.state.as_posix() + '"',
            'MODULES=/data/adb/modules': 'MODULES="' + (d/"modules").as_posix() + '"',
            'AUDIO=/odm/etc/audio/audio_module_config_primary.xml': 'AUDIO="' + self.rate_src.as_posix() + '"',
            'APPS=/system_ext/etc/Multimedia_Daemon_List.xml': 'APPS="' + self.app_src.as_posix() + '"',
            'ONLINE=/data/oplus/multimedia/Multimedia_Daemon_Online_List.xml': 'ONLINE="' + self.online.as_posix() + '"',
            '/proc/sys/kernel/random/boot_id': '"' + self.boot_id.as_posix() + '"',
            '/data/adb/metamodule/hybrid-mount': '"' + fake_meta.as_posix() + '"',
            '/data/adb/ksu/bin/resetprop': '"' + reset.as_posix() + '"',
            '[ "$(id -u)" = 0 ] && ': '',
            'chmod 0644 "$1" && chown 0:0 "$1" && chcon "$2" "$1"': 'chmod 0644 "$1"',
            'ln -s "./system/$1" "$MOD/$1"': 'test -d "$MOD/system/$1"',
            '[ "$d" != "$MOD" ]': '[ "$d" != "$MODULES/ours" ]',
        }.items():
            assert old in script, old
            script = script.replace(old, new)
        self.script = self.module / "bin" / "compat-ctl"
        self.script.write_bytes(script.encode("utf8"))
        for name in ("prepare-rates", "prepare-apps"):
            f = self.module / "bin" / name
            f.write_bytes((ROOT/"module"/"bin"/name).read_bytes().replace(b"#!/system/bin/sh", b"#!/bin/sh", 1))
            f.chmod(0o755)
        self.rate_dest = self.module / "system/odm/etc/audio/audio_module_config_primary.xml"
        self.app_dest = self.module / "system/system_ext/etc/Multimedia_Daemon_List.xml"

    def call(self, *args, check=True):
        return subprocess.run([SHELL, "-c", 'if command -v cygpath >/dev/null; then FIXTURE_TOOLS=$(cygpath -u "$FIXTURE_TOOLS"); fi; PATH="$FIXTURE_TOOLS:$PATH"; sh "$0" "$@"', self.script.as_posix(), *args],
                              env=self.env, capture_output=True, timeout=12, check=check)

    def test_default_has_only_scoped_rates_overlay(self):
        self.call("boot")
        self.assertFalse((self.module/"skip_mount").exists())
        self.assertEqual(self.rate_dest.read_bytes(), AUDIO.replace(b'48000"', b'48000 88200 96000 176400 192000"'))
        self.assertFalse(self.app_dest.exists())
        self.assertFalse(self.reset_log.exists())

    def test_explicit_off_persists_across_boots(self):
        self.call("audio-rate","off")
        self.assertIn(b"compat_rate_user_disabled=true",self.call("audio-status").stdout)
        self.call("boot")
        self.boot_id.write_bytes(b"another-boot\n")
        self.call("boot")
        self.assertTrue((self.module/"skip_mount").exists())
        self.assertFalse(self.rate_dest.exists())
        self.call("audio-rate","on")
        self.assertNotIn(b"compat_rate_user_disabled",self.call("audio-status").stdout)

    def test_default_conflict_does_not_claim_or_mount(self):
        override=self.module.parent/"other"/"system/odm/etc/audio/audio_module_config_primary.xml"
        override.parent.mkdir(parents=True)
        override.write_bytes(AUDIO)
        self.call("boot")
        self.assertFalse(self.rate_dest.exists())
        self.assertFalse((self.state/"compat-rates").exists())
        self.assertIn(b"source_changed_or_conflict",self.call("audio-status").stdout)

    def test_record_failure_has_explicit_code(self):
        bad=self.tools/"sha256sum"
        bad.write_bytes(b"#!/bin/sh\nexit 1\n")
        bad.chmod(0o755)
        r=self.call("audio-rate","on",check=False)
        self.assertEqual(r.returncode,4)
        self.assertIn(b"compat_error=source_record_failed",r.stdout)

    def test_storage_only_until_boot_and_restore_after_failed_boot(self):
        self.call("audio-rate", "on")
        self.call("audio-offload", "on")
        self.call("apps-add", "com.example.player")
        self.assertFalse(self.rate_dest.exists())
        self.assertFalse(self.app_dest.exists())
        self.assertFalse(self.reset_log.exists())
        self.assertIn(b"CUSTOM\tcom.example.player", self.call("apps-list").stdout)
        self.call("boot")
        self.assertFalse((self.module/"skip_mount").exists())
        self.assertEqual(self.rate_dest.read_bytes(), AUDIO.replace(b'48000"', b'48000 88200 96000 176400 192000"'))
        self.assertIn(b"<name>com.example.player</name>", self.app_dest.read_bytes())
        self.assertIn(b"<name>com.example.stock</name>", self.app_dest.read_bytes())
        self.assertIn(b"-n audio.offload.disable true", self.reset_log.read_bytes())
        self.assertEqual(self.rate_src.read_bytes(), AUDIO)
        self.assertEqual(self.app_src.read_bytes(), APPS)
        self.boot_id.write_bytes(b"second-test-boot-id\n")
        self.call("boot")
        self.assertTrue((self.module/"skip_mount").exists())
        self.assertFalse(self.rate_dest.exists())
        self.assertFalse(self.app_dest.exists())
        self.assertEqual(self.reset_log.read_bytes().count(b"audio.offload"), 1)
        self.call("compat-reset")
        self.assertNotIn(b"compat_rate_requested=true", self.call("audio-status").stdout)

    def test_invalid_app_online_list_and_changed_source_fail_closed(self):
        self.assertNotEqual(self.call("apps-add", "com.test;id", check=False).returncode, 0)
        self.assertNotEqual(self.call("apps-add", "com.example.missing", check=False).returncode, 0)
        self.online.write_text("online")
        self.assertNotEqual(self.call("apps-add", "com.example.player", check=False).returncode, 0)
        self.call("audio-rate", "on")
        self.rate_src.write_bytes(AUDIO + b"\n")
        self.call("boot")
        self.assertTrue((self.module/"skip_mount").exists())
        self.assertFalse(self.rate_dest.exists())
        self.assertIn(b"source_changed_or_conflict", self.call("audio-status").stdout)

    def test_system_whitelist_only_uses_expected_xml_section(self):
        original = self.call("apps-system").stdout
        self.assertIn(b"SYSTEM\tcom.example.stock", original)
        self.assertNotIn(b"com.example.other", original)
        self.assertIn(b"compat_system_source=stock", original)
        self.app_src.write_bytes(APPS.replace(b"<attribute>null</attribute>", b""))
        bad = self.call("apps-system", check=False)
        self.assertNotEqual(bad.returncode, 0)
        self.assertNotIn(b"SYSTEM\t", bad.stdout)

    def test_system_whitelist_does_not_misclassify_tombstoned_addition(self):
        self.call("apps-add", "com.example.player")
        self.call("boot")
        self.app_src.write_bytes(self.app_dest.read_bytes())
        self.call("apps-remove", "com.example.player")
        shown = self.call("apps-system").stdout
        self.assertIn(b"SYSTEM\tcom.example.stock", shown)
        self.assertIn(b"EFFECTIVE_CUSTOM\tcom.example.player", shown)
        self.assertNotIn(b"SYSTEM\tcom.example.player", shown)


if __name__ == "__main__":
    unittest.main()
