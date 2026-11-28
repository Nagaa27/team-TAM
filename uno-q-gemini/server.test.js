const test = require("node:test");
const assert = require("node:assert/strict");
const { createApp } = require("./server");

const payload = {
  request_id: "demo-001",
  device_id: "UNOQ-DEMO-01",
  block_id: "BLK-A01",
  tree_number: 42,
  scenario: "GANODERMA_RISK",
  simulation: true,
  sensor_telemetry: { voc_ppm: 745.2, ndvi_raw: 0.48 }
};

async function withServer(options, run) {
  const server = createApp(options).listen(0, "127.0.0.1");
  await new Promise(resolve => server.once("listening", resolve));
  try {
    await run(`http://127.0.0.1:${server.address().port}`);
  } finally {
    await new Promise(resolve => server.close(resolve));
  }
}

async function post(base, body) {
  return fetch(`${base}/api/analyze`, {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify(body)
  });
}

test("forwards telemetry to Gemini and returns a labelled JSON result", async () => {
  let prompt;
  await withServer({ generate: async request => {
    prompt = request.prompt;
    return JSON.stringify({ summary: "Simulasi risiko.", next_step: "Periksa secara visual." });
  } }, async base => {
    const response = await post(base, payload);
    const body = await response.json();
    assert.equal(response.status, 200);
    assert.equal(body.mode, "DEMO");
    assert.equal(body.simulation, true);
    assert.deepEqual(body.sensor_telemetry, payload.sensor_telemetry);
    assert.equal(body.result.summary, "Simulasi risiko.");
    assert.match(prompt, /745\.2/);
    assert.match(body.disclaimer, /BUKAN DIAGNOSIS/);
  });
});

test("rejects invalid input without calling Gemini", async () => {
  await withServer({ generate: async () => { throw new Error("must not be called"); } }, async base => {
    for (const invalid of [
      { ...payload, simulation: false },
      { ...payload, scenario: "UNKNOWN" },
      { ...payload, sensor_telemetry: { ndvi_raw: 2 } },
      { ...payload, sensor_telemetry: {} }
    ]) {
      assert.equal((await post(base, invalid)).status, 400);
    }
  });
});

test("reports missing key and invalid model output", async () => {
  await withServer({ apiKey: "" }, async base => {
    const response = await post(base, payload);
    assert.equal(response.status, 503);
    assert.equal((await response.json()).error_code, "GEMINI_API_KEY_MISSING");
  });
  await withServer({ generate: async () => '{"summary": 1}' }, async base => {
    const response = await post(base, payload);
    assert.equal(response.status, 502);
    assert.equal((await response.json()).error_code, "GEMINI_REQUEST_FAILED");
  });
});