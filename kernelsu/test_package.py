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


if __name__ == "__main__":
    unittest.main()
