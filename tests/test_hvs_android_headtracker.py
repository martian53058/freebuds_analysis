import math,struct,unittest
from tools.hvs_android_headtracker import Converter,axis_transform,report_payload
def z(a):
    return math.cos(a/2),0,0,math.sin(a/2)
class HeadTrackerTest(unittest.TestCase):
    def test_direction_and_rate(self):
        c=Converter(axis_mapping=(1,2,3),firmware_direction="head_to_reference")
        self.assertIsNone(c.update(z(0),0)["payload"])
        r=c.update(z(.2),.1)
        self.assertAlmostEqual(r["rotation_rad"][2],-.2)
        self.assertAlmostEqual(r["velocity_rad_s"][2],2)
        self.assertEqual(len(r["payload"]),13)
    def test_sign_invariance_and_recenter(self):
        c=Converter(axis_mapping=(1,2,3),firmware_direction="reference_to_head")
        c.update(z(.1),0)
        r=c.update(tuple(-x for x in z(.1)),.1)
        self.assertAlmostEqual(r["rotation_rad"][2],0)
        self.assertAlmostEqual(r["velocity_rad_s"][2],0)
        c.recenter()
        self.assertIsNone(c.update(z(.3),.2)["payload"])
        self.assertEqual(c.update(z(.3),.3)["reset_counter"],1)
    def test_reflection_and_validation(self):
        self.assertEqual(axis_transform((1,2,3),(-1,2,3)),(1,-2,-3))
        with self.assertRaises(ValueError):Converter(axis_mapping=(1,1,3),firmware_direction="reference_to_head")
        with self.assertRaises(ValueError):report_payload((0,0,4),(0,0,0),0)
        with self.assertRaises(ValueError):report_payload((0,0,0),(0,0,33),0)
        self.assertEqual(struct.unpack("<6hB",report_payload((0,math.pi,0),(-32,0,32),255)),(0,32767,0,-32767,0,32767,255))
    def test_timestamp_and_orientation_direction(self):
        c=Converter(axis_mapping=(2,1,-3),firmware_direction="reference_to_head")
        c.update(z(0),1)
        r=c.update(z(.2),1.2)
        self.assertAlmostEqual(r["rotation_rad"][2],-.2)
        self.assertAlmostEqual(r["velocity_rad_s"][2],1)
        with self.assertRaises(ValueError):c.update(z(.3),1.1)
