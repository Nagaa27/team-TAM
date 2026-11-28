const express = require("express");
const cors = require("cors");
const helmet = require("helmet");

const app = express();
const PORT = Number(process.env.PORT || 8080);
const DEMO_DEVICE_ID = process.env.DEMO_DEVICE_ID || "UNOQ-DEMO-01";

app.use(helmet());
app.use(cors({
  origin: (origin, callback) => {
    if (!origin || /^http:\/\/localhost:\d+$/.test(origin) || /^http:\/\/192\.168\./.test(origin)) {
      callback(null, true);
      return;
    }
    callback(new Error("CORS origin not allowed"));
  }
}));
app.use(express.json({ limit: "1mb" }));

const scenarios = {
  HEALTHY: {
    primary_condition: "HEALTHY",
    confidence: 0.95,
    severity_level: 0,
    severity_label: "HEALTHY_SIMULATION"
  },
  GANODERMA_RISK: {
    primary_condition: "GANODERMA_RISK",
    confidence: 0.91,
    severity_level: 2,
    severity_label: "HIGH_RISK_SIMULATION"
  },
  LEAF_SPOT: {
    primary_condition: "LEAF_SPOT",
    confidence: 0.89,
    severity_level: 2,
    severity_label: "HIGH_RISK_SIMULATION"
  },
  NUTRIENT_DEFICIENCY: {
    primary_condition: "NUTRIENT_DEFICIENCY",
    confidence: 0.87,
    severity_level: 1,
    severity_label: "MILD_RISK_SIMULATION"
  }
};

app.get("/api/health", (_request, response) => {
  response.status(200).json({
    status: "ok",
    mode: "DEMO",
    device: DEMO_DEVICE_ID
  });
});

app.post("/api/demo/analyze", (request, response) => {
  const startedAt = Date.now();
  const {
    request_id,
    device_id,
    block_id,
    tree_number,
    scenario,
    simulation,
    sensor_telemetry
  } = request.body || {};

  if (!request_id || !device_id || !block_id || tree_number == null || !scenario || !sensor_telemetry) {
    return response.status(400).json({
      status: "error",
      mode: "DEMO",
      error_code: "INVALID_PAYLOAD"
    });
  }

  if (simulation !== true) {
    return response.status(400).json({
      status: "error",
      mode: "DEMO",
      error_code: "SIMULATION_REQUIRED"
    });
  }

  if (scenario === "SENSOR_FAULT") {
    return response.status(200).json({
      status: "hardware_fault",
      mode: "DEMO",
      request_id,
      processed_by: "UNO-Q-LOCAL-BRIDGE",
      latency_ms: Date.now() - startedAt,
      diagnosis: null,
      evidence: [
        "Simulated sensor disconnected",
        "No disease confidence calculated"
      ],
      recommended_action: "Demo: check the sensor connection and calibration",
      disclaimer: "SIMULATION ONLY. NOT A FIELD DIAGNOSIS.",
      context: { device_id, block_id, tree_number }
    });
  }

  const diagnosis = scenarios[scenario];
  if (!diagnosis) {
    return response.status(400).json({
      status: "error",
      mode: "DEMO",
      error_code: "UNKNOWN_SCENARIO"
    });
  }

  return response.status(200).json({
    status: "success",
    mode: "DEMO",
    request_id,
    processed_by: "UNO-Q-LOCAL-BRIDGE",
    latency_ms: Date.now() - startedAt,
    diagnosis,
    evidence: [
      `Scenario ${scenario} is deterministic`,
      "Sensor values are presentation data, not field measurements"
    ],
    recommended_action: "Demo: mark as needing visual agronomist review",
    disclaimer: "SIMULATION ONLY. NOT A FIELD DIAGNOSIS.",
    context: { device_id, block_id, tree_number }
  });
});

app.listen(PORT, "0.0.0.0", () => {
  console.log(`UNO Q demo bridge listening on http://0.0.0.0:${PORT}`);
});
