import importlib.util
import pathlib
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "tools" / "predictor_reference.py"
SPEC = importlib.util.spec_from_file_location("predictor_reference", SCRIPT)
assert SPEC and SPEC.loader
predictor = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = predictor
SPEC.loader.exec_module(predictor)


class PredictorReferenceTests(unittest.TestCase):
    def test_constant_identity_quaternion(self):
        samples = [(0.0, 0.0, 0.0, 1.0)] * 4
        result = predictor.predict_quaternion(samples, [0.0, 1.0, 2.0, 3.0], 4.0)
        self.assertAlmostEqual(result[0], 0.0, places=7)
        self.assertAlmostEqual(result[3], 1.0, places=7)

    def test_linear_component_extrapolation_then_normalization(self):
        times = [0.0, 1.0, 2.0, 3.0]
        samples = [
            (1.0 + t, 2.0 + 2.0 * t, 3.0 - t, 4.0)
            for t in times
        ]
        raw = (5.0, 10.0, -1.0, 4.0)
        norm = sum(x * x for x in raw) ** 0.5
        result = predictor.predict_quaternion(samples, times, 4.0)
        for actual, expected in zip(result, raw):
            self.assertAlmostEqual(actual, expected / norm, places=7)

    def test_rejects_degenerate_timestamps(self):
        with self.assertRaises(ValueError):
            predictor.predict_quaternion([(0.0, 0.0, 0.0, 1.0)] * 4,
                                         [1.0, 1.0, 1.0, 1.0], 2.0)

    def test_rejects_zero_norm(self):
        with self.assertRaises(ValueError):
            predictor.predict_quaternion([(0.0, 0.0, 0.0, 0.0)] * 4,
                                         [0.0, 1.0, 2.0, 3.0], 4.0)


if __name__ == "__main__":
    unittest.main()
