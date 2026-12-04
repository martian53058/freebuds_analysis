import importlib.util
import pathlib
import struct
import sys
import unittest

ROOT=pathlib.Path(__file__).resolve().parents[1]
TOOLS=ROOT/"tools"
sys.path.insert(0,str(TOOLS))
for name in ("inspect_audio_modules","resolve_audio_command"):
    spec=importlib.util.spec_from_file_location(name,TOOLS/f"{name}.py")
    assert spec and spec.loader
    module=importlib.util.module_from_spec(spec)
    sys.modules[name]=module
    spec.loader.exec_module(module)
    globals()[name]=module

class AudioCommandResolutionTests(unittest.TestCase):
    def setUp(self):
        base=inspect_audio_modules.BASE
        self.data=bytearray(0x96000)
        name=b"cc0401\0"
        command=b"set_ht_dl\0"
        self.data[0x60000:0x60000+len(name)]=name
        self.data[0x60020:0x60020+len(command)]=command
        struct.pack_into("<III",self.data,0x5BFA8,base+0x60000,base+0x95904,1)
        struct.pack_into("<III",self.data,0x95904,base+0x60020,0,0x101BBE85)

    def test_resolves_cc0401_set_ht_dl(self):
        result=resolve_audio_command.resolve(bytes(self.data),"AT^AUDIO=cc0401,set_ht_dl,1\r")
        self.assertEqual(result["handler_thumb_pointer"],"0x101bbe85")
        self.assertEqual(result["arguments"],["1"])
        self.assertFalse(result["hardware_execution"])

    def test_rejects_wrong_module(self):
        with self.assertRaises(LookupError):
            resolve_audio_command.resolve(bytes(self.data),"AT^AUDIO=cc0401_aha,set_ht_dl,1")

    def test_rejects_wrong_prefix(self):
        with self.assertRaises(ValueError):
            resolve_audio_command.parse_at_audio("AT^HT=1")

if __name__=="__main__":unittest.main()
