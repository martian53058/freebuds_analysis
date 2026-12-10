import os
import pathlib
import shutil
import subprocess
import tempfile
import unittest
import xml.etree.ElementTree as ET

ROOT=pathlib.Path(__file__).resolve().parent
SCRIPT=ROOT/"module"/"bin"/"prepare-rates"
SHELL=os.environ.get("FREEBUDS_TEST_SH") or shutil.which("sh")
PORT=b'<mixPort name="spatializer" role="source" flags="SPATIALIZER">'
PROFILE=b'<profile samplingRates="48000" channelLayouts="LAYOUT_STEREO" formatType="PCM" pcmType="INT_24_BIT" />'
OLD=b'  '+PORT+b'\n    '+PROFILE+b'\n  </mixPort>\n'
COMMENT=b'<!--\n'+OLD+b'-->\n'
DOC=b'<?xml version="1.0"?>\n<modules><module name="default"><mixPorts>\n'+COMMENT+OLD+b'</mixPorts></module></modules>\n'
RATES=b'48000 88200 96000 176400 192000'

@unittest.skipUnless(SHELL,"POSIX shell is required")
class PrepareRates(unittest.TestCase):
    def call(self,source,dest):
        return subprocess.run([SHELL,str(SCRIPT),str(source),str(dest)],capture_output=True)

    def test_preserve_comments_and_all_except_one_value_and_repeat(self):
        with tempfile.TemporaryDirectory() as d:
            p=pathlib.Path(d)
            src,dst,dst2=(p/n for n in ("in.xml","out.xml","out2.xml"))
            src.write_bytes(DOC)
            self.assertEqual(self.call(src,dst).returncode,0)
            index=DOC.rindex(b'48000')
            self.assertEqual(dst.read_bytes(),DOC[:index]+RATES+DOC[index+5:])
            self.assertEqual(ET.fromstring(dst.read_bytes()).find(".//profile").attrib["samplingRates"],RATES.decode())
            self.assertEqual(self.call(dst,dst2).returncode,0)
            self.assertEqual(dst.read_bytes(),dst2.read_bytes())
            self.assertEqual(src.read_bytes(),DOC)

    def test_unknown_base_or_malformed_profile_leaves_existing_dest(self):
        bads=[OLD+OLD, OLD.replace(b"INT_24_BIT",b"INT_16_BIT"),OLD.replace(b"48000",b"44100"),
              OLD.replace(b"48000",b"48000 48000"),OLD.replace(b"48000",b"48000 384000"),
              OLD.replace(PROFILE,PROFILE+b"\n"+PROFILE),OLD.replace(b"</mixPort>",b""),
              OLD.replace(b'flags="SPATIALIZER"',b'flags="DIRECT"')]
        with tempfile.TemporaryDirectory() as d:
            p=pathlib.Path(d)
            for bad in bads:
                src,dst=p/"in.xml",p/"out.xml"
                src.write_bytes(DOC.replace(COMMENT+OLD,COMMENT+bad))
                dst.write_bytes(b"existing")
                self.assertNotEqual(self.call(src,dst).returncode,0)
                self.assertEqual(dst.read_bytes(),b"existing")

    def test_same_file_rejected(self):
        with tempfile.TemporaryDirectory() as d:
            src=pathlib.Path(d)/"in.xml"
            src.write_bytes(DOC)
            self.assertNotEqual(self.call(src,src).returncode,0)
            self.assertEqual(src.read_bytes(),DOC)

if __name__=="__main__":
    unittest.main()
