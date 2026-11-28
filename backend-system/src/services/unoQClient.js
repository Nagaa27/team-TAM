const DEFAULT_SCENARIO_TELEMETRY = {
    HEALTHY: {
        soil_ph: 6.2,
        ndvi_raw: 0.84,
        pri_raw: 0.08,
        voc_ppm: 120.5,
        stem_impedance_kohm: 45.1,
        stem_moisture_pct: 70.0,
        ambient_temp_c: 30.8,
        ambient_humidity_rh: 79.0
    },
    GANODERMA_RISK: {
        soil_ph: 5.1,
        ndvi_raw: 0.48,
        pri_raw: 0.03,
        voc_ppm: 745.2,
        stem_impedance_kohm: 12.4,
        stem_moisture_pct: 42.5,
        ambient_temp_c: 31.2,
        ambient_humidity_rh: 84.0
    },
    LEAF_SPOT: {
        soil_ph: 5.8,
        ndvi_raw: 0.51,
        pri_raw: 0.02,
        voc_ppm: 165.0,
        stem_impedance_kohm: 41.0,
        stem_moisture_pct: 66.0,
        ambient_temp_c: 31.5,
        ambient_humidity_rh: 86.0
    },
    NUTRIENT_DEFICIENCY: {
        soil_ph: 4.6,
        ndvi_raw: 0.61,
        pri_raw: 0.04,
        voc_ppm: 140.0,
        stem_impedance_kohm: 39.8,
        stem_moisture_pct: 64.5,
        ambient_temp_c: 32.0,
        ambient_humidity_rh: 78.0
    },
    SENSOR_FAULT: {
        soil_ph: null,
        ndvi_raw: 0,
        pri_raw: 0,
        voc_ppm: 99999,
        stem_impedance_kohm: 0,
        stem_moisture_pct: 0,
        ambient_temp_c: 0,
        ambient_humidity_rh: 0
    }
};

function getConfig() {
    return {
        baseUrl: (process.env.UNO_Q_BASE_URL || 'http://127.0.0.1:8081').replace(/\/+$/, ''),
        deviceToken: process.env.UNO_Q_DEVICE_TOKEN || '',
        timeoutMs: Number(process.env.UNO_Q_TIMEOUT_MS || 15000)
    };
}

/**
 * Extract only the telemetry fields accepted by uno-q-gemini (voc_ppm and ndvi_raw).
 */
function toUnoQTelemetry(telemetry = {}) {
    const clean = {};
    if (typeof telemetry.voc_ppm === 'number' && Number.isFinite(telemetry.voc_ppm)) {
        clean.voc_ppm = Math.min(100000, Math.max(0, telemetry.voc_ppm));
    }
    if (typeof telemetry.ndvi_raw === 'number' && Number.isFinite(telemetry.ndvi_raw)) {
        clean.ndvi_raw = Math.min(1, Math.max(-1, telemetry.ndvi_raw));
    }
    if (Object.keys(clean).length === 0) {
        clean.voc_ppm = 120.5;
        clean.ndvi_raw = 0.84;
    }
    return clean;
}

/**
 * Create a 503 error when UNO Q is unreachable or unavailable.
 */
function createUnavailableError(message, code = 'UNO_Q_UNAVAILABLE', cause) {
    const error = new Error(message);
    error.statusCode = 503;
    error.code = code;
    error.cause = cause;
    return error;
}

/**
 * Execute an HTTP request against uno-q-gemini with an AbortController timeout.
 */
async function fetchJsonWithTimeout(url, options = {}) {
    const { timeoutMs } = getConfig();
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), timeoutMs);

    try {
        const response = await fetch(url, {
            ...options,
            signal: controller.signal
        });
        const text = await response.text();
        let data = null;
        try {
            data = text ? JSON.parse(text) : null;
        } catch {
            data = { raw: text };
        }
        return { ok: response.ok, status: response.status, data };
    } catch (err) {
        const reason = err.name === 'AbortError' ? `timeout after ${timeoutMs}ms` : err.message;
        throw createUnavailableError(`UNO Q Gemini bridge unreachable (${reason})`, 'UNO_Q_UNAVAILABLE', err);
    } finally {
        clearTimeout(timer);
    }
}

/**
 * Check uno-q-gemini health endpoint. Never throws; returns reachability status.
 */
async function checkHealth() {
    const { baseUrl } = getConfig();
    try {
        const res = await fetchJsonWithTimeout(`${baseUrl}/api/health`, { method: 'GET' });
        return {
            reachable: res.ok,
            status_code: res.status,
            data: res.data
        };
    } catch (err) {
        return {
            reachable: false,
            status_code: 503,
            error: err.message
        };
    }
}

/**
 * Fetch sensor telemetry from UNO Q if /api/demo/sensors exists,
 * falling back cleanly to deterministic demo telemetry (with soil_ph) on 404.
 */
async function fetchSensors(scenario = 'HEALTHY') {
    const { baseUrl } = getConfig();
    const fallback = DEFAULT_SCENARIO_TELEMETRY[scenario] || DEFAULT_SCENARIO_TELEMETRY.HEALTHY;

    const res = await fetchJsonWithTimeout(
        `${baseUrl}/api/demo/sensors?scenario=${encodeURIComponent(scenario)}`,
        { method: 'GET' }
    );

    if (res.ok && res.data && res.data.sensor_telemetry) {
        return {
            source: 'uno_q',
            sensor_telemetry: res.data.sensor_telemetry
        };
    }

    if (res.status >= 500) {
        throw createUnavailableError(`UNO Q sensor endpoint failed with HTTP ${res.status}`);
    }

    return {
        source: 'demo_fallback',
        sensor_telemetry: { ...fallback }
    };
}

/**
 * Forward clean payload to uno-q-gemini POST /api/analyze with X-Device-Token.
 */
async function analyzeGemini(payload) {
    const { baseUrl, deviceToken } = getConfig();
    const headers = { 'Content-Type': 'application/json' };
    if (deviceToken) {
        headers['X-Device-Token'] = deviceToken;
    }

    const unoQBody = {
        request_id: payload.request_id,
        device_id: payload.device_id,
        block_id: payload.block_id,
        tree_number: payload.tree_number,
        scenario: payload.scenario,
        simulation: true,
        sensor_telemetry: toUnoQTelemetry(payload.sensor_telemetry)
    };

    const res = await fetchJsonWithTimeout(`${baseUrl}/api/analyze`, {
        method: 'POST',
        headers,
        body: JSON.stringify(unoQBody)
    });

    if (!res.ok) {
        const errorCode = res.data?.error_code || 'UNO_Q_ERROR';
        const error = new Error(`UNO Q Gemini returned ${res.status}: ${errorCode}`);
        error.statusCode = res.status;
        error.code = errorCode;
        error.details = res.data;
        throw error;
    }

    return res.data;
}

module.exports = {
    DEFAULT_SCENARIO_TELEMETRY,
    toUnoQTelemetry,
    checkHealth,
    fetchSensors,
    analyzeGemini
};
