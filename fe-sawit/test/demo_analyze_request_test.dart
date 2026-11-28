import 'package:flutter_test/flutter_test.dart';
import 'package:smart_palm_oil/core/constants/analysis_scenario.dart';
import 'package:smart_palm_oil/features/inspection/models/demo_analyze_request.dart';
import 'package:smart_palm_oil/features/inspection/models/scenario_fixture.dart';

void main() {
  group('DemoAnalyzeRequest', () {
    test('payload matches the PRD contract and always simulates', () {
      final request = DemoAnalyzeRequest.create(
        deviceId: 'UNOQ-DEMO-001',
        blockId: 'BLK-DEMO-001',
        treeNumber: 42,
        scenario: AnalysisScenario.ganodermaRisk,
      );

      final json = request.toJson();
      expect(json['request_id'], request.requestId);
      expect(json['device_id'], 'UNOQ-DEMO-001');
      expect(json['block_id'], 'BLK-DEMO-001');
      expect(json['tree_number'], 42);
      expect(json['scenario'], 'GANODERMA_RISK');
      expect(json['simulation'], isTrue);
      expect((json['sensor_telemetry'] as Map)['ndvi_raw'], 0.48);
      expect((json['sensor_telemetry'] as Map)['voc_ppm'], 745.2);
    });

    test('uses unique request ids per inspection', () {
      final a = DemoAnalyzeRequest.create(
        deviceId: 'd',
        blockId: 'b',
        treeNumber: 1,
        scenario: AnalysisScenario.healthy,
      );
      final b = DemoAnalyzeRequest.create(
        deviceId: 'd',
        blockId: 'b',
        treeNumber: 2,
        scenario: AnalysisScenario.healthy,
      );
      expect(a.requestId, isNot(b.requestId));
    });

    test('fixture values follow the PRD table', () {
      expect(
        ScenarioFixture.telemetryFor(AnalysisScenario.healthy),
        containsPair('ndvi_raw', 0.72),
      );
      expect(
        ScenarioFixture.telemetryFor(AnalysisScenario.nutrientDeficiency),
        containsPair('stem_impedance_kohm', 40.0),
      );
    });

    test('sensor fault fixture carries no sensor readings', () {
      final telemetry = ScenarioFixture.telemetryFor(
        AnalysisScenario.sensorFault,
      );
      expect(telemetry.values.every((value) => value == null), isTrue);
    });

    test('validators reject empty and invalid input', () {
      expect(DemoAnalyzeRequest.validateDeviceId(''), isNotNull);
      expect(DemoAnalyzeRequest.validateDeviceId('UNOQ-DEMO-001'), isNull);
      expect(DemoAnalyzeRequest.validateBlockId(null), isNotNull);
      expect(DemoAnalyzeRequest.validateBlockId('BLK-A01'), isNull);
      expect(DemoAnalyzeRequest.validateTreeNumber('0'), isNotNull);
      expect(DemoAnalyzeRequest.validateTreeNumber('abc'), isNotNull);
      expect(DemoAnalyzeRequest.validateTreeNumber(' 142 '), isNull);
    });
  });
}
