import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

from tools.verify_handoff_artifacts import verify


class HandoffArtifactTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.name = "firmware/components/test.bin"
        self.path = self.root / self.name
        self.path.parent.mkdir(parents=True)
        self.path.write_bytes(b"test layer")
        self.manifest = self.root / "manifest.json"
        self.row = {"path": self.name, "size_bytes": 10,
                    "sha256": hashlib.sha256(b"test layer").hexdigest(),
                    "status": "historical_only"}
        self.write_manifest([self.row])

    def write_manifest(self, rows):
        self.manifest.write_text(json.dumps({"inventory": rows}), encoding="utf-8")

    def test_verified(self):
        self.assertTrue(verify(self.root, self.manifest)["all_verified"])

    def test_same_size_tampered(self):
        self.path.write_bytes(b"xxxx layer")
        report = verify(self.root, self.manifest)
        self.assertFalse(report["all_verified"])
        self.assertEqual(report["results"][0]["status"], "mismatch")

    def test_missing(self):
        self.path.unlink()
        report = verify(self.root, self.manifest)
        self.assertFalse(report["all_verified"])
        self.assertEqual(report["results"][0]["status"], "missing")

    def test_stage_subset_and_unknown(self):
        self.write_manifest([self.row, {**self.row, "path": "missing.bin"}])
        self.assertTrue(verify(self.root, self.manifest, [self.name])["all_verified"])
        self.assertFalse(verify(self.root, self.manifest)["all_verified"])
        with self.assertRaises(ValueError):
            verify(self.root, self.manifest, ["nonexistent-in-manifest"])

    def test_traversal_and_duplicate_rejected(self):
        for rows in ([{**self.row, "path": "../escape"}], [self.row, self.row]):
            self.write_manifest(rows)
            with self.assertRaises(ValueError):
                verify(self.root, self.manifest)

    def test_cli_fail_closed(self):
        self.path.unlink()
        tool = Path(__file__).resolve().parents[1] / "tools/verify_handoff_artifacts.py"
        result = subprocess.run([sys.executable, str(tool), "--root", str(self.root),
                                 "--manifest", str(self.manifest)], capture_output=True, text=True)
        self.assertEqual(result.returncode, 1)
        self.assertFalse(json.loads(result.stdout)["all_verified"])


if __name__ == "__main__":
    unittest.main()
