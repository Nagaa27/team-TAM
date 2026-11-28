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
        baseUrl: (process.env.UNO_Q_BASE_URL || 'http://127.0.0.1:8080').replace(/\/+$/, ''),
        timeoutMs: Number(process.env.UNO_Q_TIMEOUT_MS || 2000)
    };
}

/**
 * Create a 503 error when UNO Q is unreachable or returns a 5xx failure.
 */
function createUnavailableError(message, cause) {
    const error = new Error(message);
    error.statusCode = 503;
    error.code = 'UNO_Q_UNAVAILABLE';
    error.cause = cause;
    return error;
}

/**
 * Execute an HTTP request against UNO Q with an AbortController timeout.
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
        throw createUnavailableError(`UNO Q bridge unreachable (${reason})`, err);
    } finally {
        clearTimeout(timer);
    }
}

/**
 * Check UNO Q health endpoint. Never throws; returns reachability status.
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
 * Fetch pH and sensor telemetry from UNO Q if /api/demo/sensors exists,
 * falling back cleanly to deterministic demo telemetry if UNO Q returns 404.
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

    // Current uno-q-demo-backend only exposes /api/health and /api/demo/analyze.
    if (res.status === 404) {
        return {
            source: 'demo_fallback',
            sensor_telemetry: { ...fallback }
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
 * Forward clean telemetry and scenario payload to UNO Q /api/demo/analyze.
 */
async function analyzeDemo(payload) {
    const { baseUrl } = getConfig();
    const res = await fetchJsonWithTimeout(`${baseUrl}/api/demo/analyze`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
    });

    if (res.status >= 500) {
        throw createUnavailableError(`UNO Q analyze endpoint returned HTTP ${res.status}`);
    }

    if (!res.ok) {
        const error = new Error(res.data?.error_code || 'UNO_Q_BAD_REQUEST');
        error.statusCode = res.status;
        error.code = res.data?.error_code || 'UNO_Q_BAD_REQUEST';
        error.details = res.data;
        throw error;
    }

    return res.data;
}

module.exports = {
    DEFAULT_SCENARIO_TELEMETRY,
    checkHealth,
    fetchSensors,
    analyzeDemo
};
