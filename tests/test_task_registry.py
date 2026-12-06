import importlib.util
import os
import pathlib
import struct
import sys
import unittest

ROOT=pathlib.Path(__file__).resolve().parents[1]
SCRIPT=ROOT/"tools"/"inspect_task_registry.py"
SPEC=importlib.util.spec_from_file_location("inspect_task_registry",SCRIPT)
assert SPEC and SPEC.loader
parser=importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name]=parser
SPEC.loader.exec_module(parser)

class TaskTableTests(unittest.TestCase):
    def make_image(self):
        data=bytearray(0x33B4)
        specs={
          15:("sensors_data_task","sensors_data_task",0x600),
          37:("rotation_perdict_task","rotation_perdict_task",0x640),
          44:("mts_upload_data_task","mts_upload_data_task",0x800),
          47:("mts_uart_service_task","mts_uart_service",0x800),
        }
        for i,(meta_name,stack_name,size) in specs.items():
            mo=0x1000+i*0x40
            raw=meta_name.encode()+b"\0";data[mo:mo+len(raw)]=raw
            mptr=0x20001000+(mo-0x1E0)
            so=mo+0x20
            raw2=stack_name.encode()+b"\0";data[so:so+len(raw2)]=raw2
            sptr=0x20001000+(so-0x1E0)
            struct.pack_into("<III",data,0x2FF4+i*12,mptr,0x1e,0x2c)
            struct.pack_into("<II",data,0x3234+i*8,sptr,size)
        return bytes(data)

    def test_synthetic_task_tables_do_not_claim_entrypoints(self):
        result=parser.parse_tasks(self.make_image())
        by_index={x["index"]:x for x in result["tasks"]}
        self.assertEqual(by_index[15]["name"],"sensors_data_task")
        self.assertEqual(by_index[37]["stack_size_bytes"],0x640)
        self.assertEqual(by_index[47]["stack_name"],"mts_uart_service")
        self.assertFalse(by_index[47]["name_matches_stack_record"])
        self.assertIsNone(by_index[37]["entrypoint_pointer"])

    def test_real_component05(self):
        component=os.environ.get("FBPRO3_COMPONENT05")
        if not component:
            candidate=ROOT/"components"/"component_05.bin"
            if not candidate.exists():
                self.skipTest("set FBPRO3_COMPONENT05 to a local verified component_05.bin")
            component=str(candidate)
        result=parser.parse_tasks(pathlib.Path(component).read_bytes())
        by_index={x["index"]:x for x in result["tasks"]}
        expected={
          15:("sensors_data_task","sensors_data_task",0x600),
          37:("rotation_perdict_task","rotation_perdict_task",0x640),
          44:("mts_upload_data_task","mts_upload_data_task",0x800),
          47:("mts_uart_service_task","mts_uart_service",0x800),
        }
        for i,(name,stack_name,size) in expected.items():
            self.assertEqual(by_index[i]["name"],name)
            self.assertEqual(by_index[i]["stack_name"],stack_name)
            self.assertEqual(by_index[i]["stack_size_bytes"],size)
            self.assertIsNone(by_index[i]["entrypoint_pointer"])

if __name__=="__main__":unittest.main()
