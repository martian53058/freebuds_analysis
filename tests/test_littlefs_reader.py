import importlib.util
import pathlib
import sys
import unittest
import zlib

ROOT = pathlib.Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "tools" / "extract_littlefs.py"
SPEC = importlib.util.spec_from_file_location("extract_littlefs", SCRIPT)
assert SPEC and SPEC.loader
reader = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = reader
SPEC.loader.exec_module(reader)


def make_metadata_block(revision, tags):
    block = bytearray(reader.BLOCK_SIZE)
    block[:4] = revision.to_bytes(4, "little")
    pos = 4
    previous = 0xFFFFFFFF
    for actual_tag, data in tags:
        raw_tag = actual_tag ^ previous
        block[pos:pos + 4] = raw_tag.to_bytes(4, "big")
        block[pos + 4:pos + 4 + len(data)] = data
        pos += 4 + len(data)
        previous = actual_tag

    crc_tag = (0x501 << 20) | (0x3FF << 10) | 4
    block[pos:pos + 4] = (crc_tag ^ previous).to_bytes(4, "big")
    data_start = pos + 4
    crc = zlib.crc32(block[:data_start]) ^ 0xFFFFFFFF
    block[data_start:data_start + 4] = crc.to_bytes(4, "little")
    return bytes(block)


class LittleFSTests(unittest.TestCase):
    def test_ctz_index_first_and_second_block(self):
        self.assertEqual(reader.ctz_index(4095), (0, 4095))
        self.assertEqual(reader.ctz_index(4096), (1, 4))

    def test_ctz_read_crosses_one_block_boundary(self):
        image = bytearray(4 * reader.BLOCK_SIZE)
        expected = bytes((i % 251 for i in range(4097)))
        image[2 * reader.BLOCK_SIZE:3 * reader.BLOCK_SIZE] = expected[:4096]
        image[3 * reader.BLOCK_SIZE:3 * reader.BLOCK_SIZE + 4] = (2).to_bytes(4, "little")
        image[3 * reader.BLOCK_SIZE + 4] = expected[4096]
        self.assertEqual(reader.read_ctz(bytes(image), 3, len(expected)), expected)

    def test_metadata_crc_and_root_commit(self):
        name = b"test.sbc"
        name_tag = (0x001 << 20) | (1 << 10) | len(name)
        ctz_data = (3).to_bytes(4, "little") + (4097).to_bytes(4, "little")
        ctz_tag = (0x202 << 20) | (1 << 10) | len(ctz_data)
        block0 = make_metadata_block(5, [(name_tag, name), (ctz_tag, ctz_data)])
        block1 = make_metadata_block(4, [(name_tag, name), (ctz_tag, ctz_data)])
        image = bytearray(reader.BLOCK_SIZE * reader.BLOCK_COUNT)
        image[:reader.BLOCK_SIZE] = block0
        image[reader.BLOCK_SIZE:2 * reader.BLOCK_SIZE] = block1
        root = reader.get_root_entries(bytes(image))
        self.assertEqual(root["root_block"], 0)
        self.assertEqual(root["root_revision"], 5)
        self.assertEqual(root["records"][1]["name"], "test.sbc")
        self.assertEqual(root["records"][1]["head"], 3)
        self.assertEqual(root["records"][1]["size"], 4097)


if __name__ == "__main__":
    unittest.main()
