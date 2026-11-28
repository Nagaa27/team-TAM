const crypto = require('crypto');
const { processImages } = require('../services/imageProcessor');
const { checkHealth, fetchSensors, analyzeGemini } = require('../services/unoQClient');
const { buildFlutterResponse } = require('../services/recommendationService');

const VALID_SCENARIOS = new Set([
    'HEALTHY',
    'GANODERMA_RISK',
    'LEAF_SPOT',
    'NUTRIENT_DEFICIENCY',
    'SENSOR_FAULT'
]);

const MAX_HISTORY = 50;
const inspectionHistory = [];

function recordHistory(entry) {
    inspectionHistory.unshift(entry);
    if (inspectionHistory.length > MAX_HISTORY) {
        inspectionHistory.length = MAX_HISTORY;
    }
}

/**
 * Parse sensor_telemetry whether sent as a JSON string (multipart/form-data)
 * or as an object (application/json).
 */
function parseSensorTelemetryInput(raw) {
    if (!raw) return null;
    if (typeof raw === 'object' && !Array.isArray(raw)) return raw;
    if (typeof raw === 'string') {
        try {
            const parsed = JSON.parse(raw);
            if (parsed && typeof parsed === 'object' && !Array.isArray(parsed)) {
                return parsed;
            }
        } catch {
            const err = new Error('sensor_telemetry must be a valid JSON object');
            err.statusCode = 400;
            err.code = 'INVALID_TELEMETRY';
            throw err;
        }
    }
    const err = new Error('sensor_telemetry must be an object');
    err.statusCode = 400;
    err.code = 'INVALID_TELEMETRY';
    throw err;
}

/**
 * GET /api/health
 */
async function healthCheck(_req, res) {
    const unoQ = await checkHealth();
    return res.status(200).json({
        status: 'ok',
        mode: 'DEMO',
        service: 'backend-system-bridge',
        uno_q_status: unoQ.reachable ? 'ok' : 'unavailable',
        uno_q: unoQ
    });
}

/**
 * POST /api/inspections/analyze
 * Bridge: Flutter (image + metadata) -> clean image -> UNO Q sensors/pH + analyze -> Flutter recommendation.
 */
async function analyzeInspection(req, res) {
    const startedAt = Date.now();
    const body = req.body || {};

    const requestId = body.request_id || `req-${crypto.randomUUID().slice(0, 8)}`;
    const deviceId = body.device_id || 'UNOQ-DEMO-01';
    const blockId = body.block_id;
    const rawTreeNumber = body.tree_number;
    const scenario = body.scenario || 'HEALTHY';

    if (!blockId || rawTreeNumber === undefined || rawTreeNumber === null || rawTreeNumber === '') {
        return res.status(400).json({
            status: 'error',
            mode: 'DEMO',
            error_code: 'INVALID_PAYLOAD',
            message: 'block_id and tree_number are required'
        });
    }

    const treeNumber = Number(rawTreeNumber);
    if (!Number.isSafeInteger(treeNumber) || treeNumber < 1) {
        return res.status(400).json({
            status: 'error',
            mode: 'DEMO',
            error_code: 'INVALID_TREE_NUMBER',
            message: 'tree_number must be a positive integer'
        });
    }

    if (!VALID_SCENARIOS.has(scenario)) {
        return res.status(400).json({
            status: 'error',
            mode: 'DEMO',
            error_code: 'UNKNOWN_SCENARIO',
            message: `scenario must be one of: ${Array.from(VALID_SCENARIOS).join(', ')}`
        });
    }

    try {
        const imageAnalysis = processImages({ files: req.files || {}, body });
        const overrideTelemetry = parseSensorTelemetryInput(body.sensor_telemetry);

        let sensorSource = 'flutter_override';
        let sensorTelemetry = overrideTelemetry;

        if (!sensorTelemetry) {
            const sensorResult = await fetchSensors(scenario);
            sensorSource = sensorResult.source;
            sensorTelemetry = sensorResult.sensor_telemetry;
        }

        const unoQPayload = {
            request_id: requestId,
            device_id: deviceId,
            block_id: blockId,
            tree_number: treeNumber,
            scenario,
            simulation: true,
            sensor_telemetry: sensorTelemetry,
            image_summary: imageAnalysis
        };

        const unoQResult = await analyzeGemini(unoQPayload);
        const flutterResponse = buildFlutterResponse({
            unoQResult,
            sensorTelemetry,
            sensorSource,
            imageAnalysis,
            scenario
        });

        flutterResponse.bridge_latency_ms = Date.now() - startedAt;

        recordHistory({
            ...flutterResponse,
            recorded_at: new Date().toISOString()
        });

        return res.status(200).json(flutterResponse);
    } catch (err) {
        const statusCode = err.statusCode || 500;
        return res.status(statusCode).json({
            status: 'error',
            mode: 'DEMO',
            error_code: err.code || 'BRIDGE_ERROR',
            message: err.message
        });
    }
}

/**
 * GET /api/inspections/history
 */
function getHistory(_req, res) {
    return res.status(200).json({
        status: 'success',
        mode: 'DEMO',
        count: inspectionHistory.length,
        items: inspectionHistory
    });
}

module.exports = {
    healthCheck,
    analyzeInspection,
    getHistory
};
