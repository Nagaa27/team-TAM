import json
import math
import os

SCENARIOS = {"HEALTHY", "GANODERMA_RISK", "LEAF_SPOT", "NUTRIENT_DEFICIENCY", "SENSOR_FAULT"}
RESULT_SCHEMA = {
    "type": "object",
    "properties": {
        "summary": {"type": "string", "description": "Ringkasan simulasi dalam bahasa Indonesia."},
        "next_step": {"type": "string", "description": "Langkah pemeriksaan visual berikutnya tanpa pengobatan."},
    },
    "required": ["summary", "next_step"],
}


class PipelineError(Exception):
    def __init__(self, code, status):
        self.code = code
        self.status = status
        super().__init__(code)


def validate(payload):
    if not isinstance(payload, dict):
        raise PipelineError("INVALID_PAYLOAD", 400)
    for key in ("request_id", "device_id", "block_id"):
        value = payload.get(key)
        if not isinstance(value, str) or not value.strip() or len(value) > 100:
            raise PipelineError("INVALID_PAYLOAD", 400)
    tree = payload.get("tree_number")
    if type(tree) is not int or tree < 1 or tree > 2147483647:
        raise PipelineError("INVALID_PAYLOAD", 400)
    scenario = payload.get("scenario")
    if payload.get("simulation") is not True or not isinstance(scenario, str) or scenario not in SCENARIOS:
        raise PipelineError("INVALID_PAYLOAD", 400)
    sensors = payload.get("sensor_telemetry")
    if not isinstance(sensors, dict) or not sensors or set(sensors) - {"voc_ppm", "ndvi_raw"}:
        raise PipelineError("INVALID_PAYLOAD", 400)
    for name, value in sensors.items():
        if type(value) not in (int, float) or (isinstance(value, float) and not math.isfinite(value)):
            raise PipelineError("INVALID_PAYLOAD", 400)
        if name == "voc_ppm" and not 0 <= value <= 100000:
            raise PipelineError("INVALID_PAYLOAD", 400)
        if name == "ndvi_raw" and not -1 <= value <= 1:
            raise PipelineError("INVALID_PAYLOAD", 400)
    return sensors


def generate_gemini(prompt):
    api_key = os.environ.get("GEMINI_API_KEY")
    if not api_key:
        raise PipelineError("GEMINI_API_KEY_MISSING", 503)
    from google import genai

    client = genai.Client(api_key=api_key)
    response = client.models.generate_content(
        model=os.environ.get("GEMINI_MODEL", "gemini-2.5-flash"),
        contents=prompt,
        config={"response_mime_type": "application/json", "response_json_schema": RESULT_SCHEMA},
    )
    return response.text


def analyze(payload, process_value, generate=generate_gemini):
    sensors = validate(payload)
    try:
        processed = {name: process_value(name, float(value)) for name, value in sensors.items()}
        if any(type(value) not in (int, float) or not math.isfinite(value) for value in processed.values()):
            raise ValueError("Invalid MCU result")
    except Exception as error:
        raise PipelineError("ARDUINO_PROCESSING_FAILED", 502) from error

    prompt = "\n".join([
        "Ini hanya demo simulasi untuk presentasi, bukan diagnosis penyakit tanaman.",
        "Ringkas skenario dan nilai input dalam bahasa Indonesia. Jangan membuat diagnosis, nilai confidence, ambang sensor, atau anjuran pengobatan.",
        "Sarankan pemeriksaan visual oleh agronomis; untuk SENSOR_FAULT sarankan memeriksa koneksi sensor.",
        "Skenario simulasi: " + payload["scenario"] + ". Data: " + json.dumps(processed),
    ])
    try:
        result = json.loads(generate(prompt))
        if not isinstance(result, dict) or any(not isinstance(result.get(key), str) or not result[key].strip() for key in ("summary", "next_step")):
            raise ValueError("Invalid Gemini response")
    except PipelineError:
        raise
    except Exception as error:
        raise PipelineError("GEMINI_REQUEST_FAILED", 502) from error
    return {
        "status": "success",
        "mode": "DEMO",
        "simulation": True,
        "request_id": payload["request_id"],
        "context": {key: payload[key] for key in ("device_id", "block_id", "tree_number")},
        "scenario": payload["scenario"],
        "sensor_telemetry": sensors,
        "processed_telemetry": processed,
        "result": {key: result[key] for key in ("summary", "next_step")},
        "disclaimer": "SIMULASI SAJA. BUKAN DIAGNOSIS LAPANGAN.",
    }