import importlib.util,math,pathlib,sys,unittest
ROOT=pathlib.Path(__file__).resolve().parents[1]
for name in ("predictor_reference","simulate_rotation_predictor"):
    spec=importlib.util.spec_from_file_location(name,ROOT/"tools"/f"{name}.py")
    module=importlib.util.module_from_spec(spec);sys.modules[name]=module;spec.loader.exec_module(module);globals()[name]=module
class PredictorSimulationTests(unittest.TestCase):
    def test_identity_quaternion_extrapolates(self):
        q=[(0,0,0,1)]*4
        r=predictor_reference.predict_quaternion(q,[0,1,2,3],4)
        self.assertAlmostEqual(r[3],1.0,places=7)
    def test_constant_small_z_rotation_stays_unit(self):
        times=[0,1,2,3];samples=[]
        for t in times:
            a=0.02*t;samples.append((0.0,0.0,math.sin(a/2),math.cos(a/2)))
        r=predictor_reference.predict_quaternion(samples,times,4)
        self.assertAlmostEqual(sum(x*x for x in r),1.0,places=7)
        self.assertGreater(r[2],0)
    def test_simulator_marks_model_only(self):
        payload={"times":[0,1,2,3],"samples":[(0,0,0,1)]*4,"target_time":4}
        result=simulate_rotation_predictor.run(payload)
        self.assertFalse(result["hardware_execution"])
        self.assertEqual(len(result["predicted_components"]),4)
    def test_rejects_degenerate_timestamps(self):
        with self.assertRaises(ValueError):
            predictor_reference.predict_quaternion([(0,0,0,1)]*4,[1,1,1,1],2)
if __name__=="__main__":unittest.main()
