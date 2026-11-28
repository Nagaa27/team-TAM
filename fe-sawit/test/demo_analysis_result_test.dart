import 'package:flutter_test/flutter_test.dart';
import 'package:smart_palm_oil/core/constants/analysis_scenario.dart';
import 'package:smart_palm_oil/features/inspection/models/demo_analysis_result.dart';
import 'package:smart_palm_oil/features/inspection/models/processing_source.dart';

Map<String, dynamic> _successResponse() {
  return {
    'status': 'success',
    'mode': 'DEMO',
    'request_id': 'demo-request-1',
    'processed_by': 'UNO-Q-LOCAL-BRIDGE',
    'latency_ms': 12,
    'diagnosis': {
      'primary_condition': 'GANODERMA_RISK',
      'confidence': 0.91,
      'severity_level': 2,
      'severity_label': 'HIGH_RISK_SIMULATION',
    },
    'evidence': ['Scenario GANODERMA_RISK is deterministic'],
    'recommended_action': 'Demo: mark as needing visual agronomist review',
    'disclaimer': 'SIMULATION ONLY. NOT A FIELD DIAGNOSIS.',
  };
}

void main() {
  group('DemoAnalysisResult', () {
    test('parses a valid demo response', () {
      final result = DemoAnalysisResult.fromResponse(
        _successResponse(),
        expectedRequestId: 'demo-request-1',
      );

      expect(result.primaryCondition, 'GANODERMA_RISK');
      expect(result.confidence, 0.91);
      expect(result.severityLevel, 2);
      expect(result.processedBy, 'UNO-Q-LOCAL-BRIDGE');
    });

    test('parses the backend-system bridge response shape', () {
      final result = DemoAnalysisResult.fromResponse({
        'status': 'success',
        'mode': 'DEMO',
        'simulation': true,
        'request_id': 'demo-request-1',
        'processed_by': 'BACKEND-BRIDGE -> UNO-Q-GEMINI',
        'scenario': 'GANODERMA_RISK',
        'diagnosis': {
          'scenario': 'GANODERMA_RISK',
          'summary': 'Simulasi risiko.',
        },
        'sensor_telemetry': {
          'soil_ph': 5.1,
          'voc_ppm': 745.2,
          'ndvi_raw': 0.48,
        },
        'recommendation': {
          'priority': 'HIGH',
          'summary': 'Simulasi risiko.',
          'next_step': 'Pemeriksaan visual.',
          'actions': ['Pemeriksaan visual.', 'Jadwalkan ulang.'],
          'agronomic_explanation': 'VOC tinggi, NDVI menurun.',
        },
        'bridge_latency_ms': 31,
        'disclaimer': 'SIMULASI SAJA. BUKAN DIAGNOSIS LAPANGAN.',
      }, expectedRequestId: 'demo-request-1');

      expect(result.primaryCondition, 'GANODERMA_RISK');
      expect(result.priority, 'HIGH');
      expect(result.confidence, isNull);
      expect(result.latencyMs, 31);
      expect(result.evidence, ['VOC tinggi, NDVI menurun.']);
      expect(result.recommendedAction, contains('Pemeriksaan visual.'));
    });

    test('rejects a response that is not demo mode', () {
      final body = _successResponse()..['mode'] = 'LIVE';

      expect(
        () => DemoAnalysisResult.fromResponse(
          body,
          expectedRequestId: 'demo-request-1',
        ),
        throwsFormatException,
      );
    });

    test('rejects a response for another request', () {
      expect(
        () => DemoAnalysisResult.fromResponse(
          _successResponse(),
          expectedRequestId: 'other-request',
        ),
        throwsFormatException,
      );
    });

    test('keeps sensor fault free of diagnosis fields', () {
      final result = DemoAnalysisResult.fromResponse({
        'status': 'hardware_fault',
        'mode': 'DEMO',
        'request_id': 'demo-request-2',
        'processed_by': 'UNO-Q-LOCAL-BRIDGE',
        'latency_ms': 8,
        'diagnosis': null,
        'evidence': <String>[],
        'recommended_action':
            'Demo: check the sensor connection and calibration',
        'disclaimer': 'SIMULATION ONLY. NOT A FIELD DIAGNOSIS.',
      }, expectedRequestId: 'demo-request-2');

      expect(result.primaryCondition, isNull);
      expect(result.confidence, isNull);
      expect(result.severityLevel, isNull);

      final record = result.toRecord(
        deviceId: 'UNOQ-DEMO-001',
        blockId: 'BLK-A01',
        treeNumber: 42,
        scenario: AnalysisScenario.sensorFault,
        processingSource: ProcessingSource.unoQ,
        timestamp: DateTime.utc(2026, 11, 28),
      );
      expect(record.diagnosis, isNull);
      expect(record.simulation, isTrue);
    });
  });
}
