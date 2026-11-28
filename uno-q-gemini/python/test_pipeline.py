import unittest

from pipeline import PipelineError, analyze


PAYLOAD = {
    "request_id": "demo-001", "device_id": "UNOQ-DEMO-01", "block_id": "BLK-A01",
    "tree_number": 42, "scenario": "GANODERMA_RISK", "simulation": True,
    "sensor_telemetry": {"voc_ppm": 745.2, "ndvi_raw": 0.48},
}


class PipelineTests(unittest.TestCase):
    def test_processed_values_reach_gemini_and_response(self):
        calls = []

        def process(name, value):
            calls.append(name)
            return value / 2

        def generate(prompt):
            self.assertIn('"voc_ppm": 372.6', prompt)
            return '{"summary":"Simulasi", "next_step":"Periksa secara visual"}'

        result = analyze(PAYLOAD, process, generate)
        self.assertEqual(calls, ["voc_ppm", "ndvi_raw"])
        self.assertEqual(result["processed_telemetry"]["voc_ppm"], 372.6)
        self.assertEqual(result["mode"], "DEMO")
        self.assertIn("BUKAN DIAGNOSIS", result["disclaimer"])

    def test_rejects_bad_input_before_processing(self):
        for update in ({"simulation": False}, {"scenario": "UNKNOWN"}, {"scenario": []},
                       {"sensor_telemetry": {"ndvi_raw": 2}}, {"sensor_telemetry": {}}):
            with self.subTest(update=update), self.assertRaises(PipelineError) as raised:
                analyze({**PAYLOAD, **update}, lambda *_: self.fail("MCU called"))
            self.assertEqual(raised.exception.code, "INVALID_PAYLOAD")

    def test_errors_are_not_reported_as_success(self):
        with self.assertRaises(PipelineError) as raised:
            analyze(PAYLOAD, lambda *_: (_ for _ in ()).throw(TimeoutError()))
        self.assertEqual(raised.exception.code, "ARDUINO_PROCESSING_FAILED")
        with self.assertRaises(PipelineError) as raised:
            analyze(PAYLOAD, lambda _, value: value, lambda _: '{"summary":1}')
        self.assertEqual(raised.exception.code, "GEMINI_REQUEST_FAILED")


if __name__ == "__main__":
    unittest.main()