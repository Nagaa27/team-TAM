import 'package:flutter_test/flutter_test.dart';
import 'package:smart_palm_oil/core/constants/analysis_scenario.dart';
import 'package:smart_palm_oil/features/inspection/models/demo_analyze_request.dart';
import 'package:smart_palm_oil/features/inspection/models/local_simulation.dart';
import 'package:smart_palm_oil/features/inspection/models/processing_source.dart';

void main() {
  group('LocalSimulation', () {
    DemoAnalyzeRequest requestFor(AnalysisScenario scenario) =>
        DemoAnalyzeRequest.create(
          deviceId: 'UNOQ-DEMO-001',
          blockId: 'BLK-A01',
          treeNumber: 7,
          scenario: scenario,
        );

    test('maps every scenario deterministically', () {
      final expected = {
        AnalysisScenario.healthy: (0.95, 0),
        AnalysisScenario.ganodermaRisk: (0.91, 2),
        AnalysisScenario.leafSpot: (0.89, 2),
        AnalysisScenario.nutrientDeficiency: (0.87, 1),
      };

      expected.forEach((scenario, match) {
        final result = LocalSimulation.run(requestFor(scenario));
        expect(result.primaryCondition, scenario.code);
        expect(result.confidence, match.$1);
        expect(result.severityLevel, match.$2);
        expect(result.processedBy, 'LOCAL_SIMULATION');
        expect(result.latencyMs, isNull);
      });
    });

    test('sensor fault has no diagnosis, confidence, or severity', () {
      final result = LocalSimulation.run(
        requestFor(AnalysisScenario.sensorFault),
      );

      expect(result.status, 'hardware_fault');
      expect(result.primaryCondition, isNull);
      expect(result.confidence, isNull);
      expect(result.severityLevel, isNull);
      expect(result.processedBy, 'LOCAL_SIMULATION');
    });

    test('produces a record tagged LOCAL_SIMULATION, never UNO_Q', () {
      final result = LocalSimulation.run(
        requestFor(AnalysisScenario.ganodermaRisk),
      );

      final record = result.toRecord(
        deviceId: 'UNOQ-DEMO-001',
        blockId: 'BLK-A01',
        treeNumber: 7,
        scenario: AnalysisScenario.ganodermaRisk,
        processingSource: ProcessingSource.localSimulation,
        timestamp: DateTime.utc(2026, 11, 28),
      );

      expect(record.processingSource.dbValue, 'LOCAL_SIMULATION');
      expect(record.processedBy, 'LOCAL_SIMULATION');
      expect(record.simulation, isTrue);
    });

    test('response json matches the request id', () {
      final request = requestFor(AnalysisScenario.healthy);
      final json = LocalSimulation.responseJson(request);
      expect(json['request_id'], request.requestId);
      expect(json['mode'], 'DEMO');
    });
  });
}
