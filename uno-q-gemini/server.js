const express = require("express");
const { GoogleGenAI } = require("@google/genai");

const scenarios = new Set(["HEALTHY", "GANODERMA_RISK", "LEAF_SPOT", "NUTRIENT_DEFICIENCY", "SENSOR_FAULT"]);
const responseSchema = {
  type: "object",
  properties: {
    summary: { type: "string", description: "Ringkasan singkat simulasi dalam bahasa Indonesia." },
    next_step: { type: "string", description: "Langkah pemeriksaan visual berikutnya, tanpa tindakan pengobatan." }
  },
  required: ["summary", "next_step"]
};

function validInput(body) {
  if (!body || typeof body !== "object" || Array.isArray(body)) return false;
  const { request_id, device_id, block_id, tree_number, scenario, simulation, sensor_telemetry: sensors } = body;
  if (![request_id, device_id, block_id].every(value => typeof value === "string" && value.trim().length > 0 && value.length <= 100)) return false;
  if (!Number.isSafeInteger(tree_number) || tree_number < 1 || !scenarios.has(scenario) || simulation !== true) return false;
  if (!sensors || typeof sensors !== "object" || Array.isArray(sensors)) return false;
  const keys = Object.keys(sensors);
  if (keys.length === 0 || keys.some(key => !["voc_ppm", "ndvi_raw"].includes(key))) return false;
  if (keys.some(key => typeof sensors[key] !== "number" || !Number.isFinite(sensors[key]))) return false;
  if (sensors.voc_ppm !== undefined && sensors.voc_ppm < 0) return false;
  if (sensors.ndvi_raw !== undefined && (sensors.ndvi_raw < -1 || sensors.ndvi_raw > 1)) return false;
  return true;
}

function createApp({ generate, apiKey = process.env.GEMINI_API_KEY, model = process.env.GEMINI_MODEL || "gemini-2.5-flash" } = {}) {
  const app = express();
  app.use(express.json({ limit: "16kb" }));

  app.get("/api/health", (_request, response) => {
    response.json({ status: "ok", mode: "DEMO", gemini_configured: Boolean(apiKey || generate) });
  });

  app.post("/api/analyze", async (request, response) => {
    if (!validInput(request.body)) {
      return response.status(400).json({ status: "error", error_code: "INVALID_PAYLOAD" });
    }
    if (!apiKey && !generate) {
      return response.status(503).json({ status: "error", error_code: "GEMINI_API_KEY_MISSING" });
    }

    const { request_id, device_id, block_id, tree_number, scenario, sensor_telemetry } = request.body;
    const prompt = [
      "Ini hanya demo simulasi untuk presentasi, bukan diagnosis penyakit tanaman.",
      "Ringkas skenario dan nilai input dalam bahasa Indonesia. Jangan membuat diagnosis, nilai confidence, ambang sensor, atau anjuran pengobatan.",
      "Sarankan pemeriksaan visual oleh agronomis; untuk SENSOR_FAULT sarankan memeriksa koneksi sensor.",
      `Skenario simulasi: ${scenario}. Data sensor: ${JSON.stringify(sensor_telemetry)}`
    ].join("\n");

    try {
      const getText = generate || (async () => {
        const client = new GoogleGenAI({ apiKey });
        const result = await client.models.generateContent({
          model,
          contents: prompt,
          config: { responseMimeType: "application/json", responseJsonSchema: responseSchema }
        });
        return result.text;
      });
      const result = JSON.parse(await getText({ prompt, schema: responseSchema, model }));
      if (!result || typeof result.summary !== "string" || !result.summary.trim() || typeof result.next_step !== "string" || !result.next_step.trim()) {
        throw new Error("Invalid model response");
      }
      return response.json({
        status: "success",
        mode: "DEMO",
        simulation: true,
        request_id,
        context: { device_id, block_id, tree_number },
        scenario,
        sensor_telemetry,
        result: { summary: result.summary, next_step: result.next_step },
        disclaimer: "SIMULASI SAJA. BUKAN DIAGNOSIS LAPANGAN."
      });
    } catch (_error) {
      return response.status(502).json({ status: "error", error_code: "GEMINI_REQUEST_FAILED", request_id });
    }
  });

  app.use((error, _request, response, _next) => {
    if (error.type === "entity.parse.failed" || error.type === "entity.too.large") {
      return response.status(error.status).json({ status: "error", error_code: "INVALID_JSON" });
    }
    return response.status(500).json({ status: "error", error_code: "INTERNAL_ERROR" });
  });
  return app;
}

if (require.main === module) {
  const port = Number(process.env.PORT || 8081);
  const host = process.env.HOST || "127.0.0.1";
  createApp().listen(port, host, () => console.log(`UNO Q Gemini demo listening on http://${host}:${port}`));
}

module.exports = { createApp };