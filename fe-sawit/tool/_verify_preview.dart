// Temporary pure-Dart check: flutter_tester is blocked by OS policy here.
import 'dart:convert';

import 'package:smart_palm_oil/core/constants/analysis_scenario.dart';
import 'package:smart_palm_oil/features/inspection/models/demo_analyze_request.dart';
import 'package:smart_palm_oil/features/inspection/models/local_simulation.dart';
import 'package:smart_palm_oil/features/inspection/models/scenario_fixture.dart';
import 'package:smart_palm_oil/features/inspection/models/telemetry_parameter.dart';

void check(bool condition, String label) {
  if (!condition) {
    throw StateError('FAILED: $label');
  }
  print('ok: $label');
}

void main() {
  DemoAnalyzeRequest requestFor(AnalysisScenario scenario) => DemoAnalyzeRequest.create(
        deviceId: 'UNOQ-DEMO-001',
        blockId: 'BLK-A01',
        treeNumber: 142,
        scenario: scenario,
      );

  final ganoderma = ScenarioFixture.telemetryFor(AnalysisScenario.ganodermaRisk);
  check(telemetryParameters.first.displayValue(ganoderma) == '0.48', 'NDVI 0.48');
  check(telemetryParameters[2].displayValue(ganoderma) == '745.2', 'VOC 745.2');
  check(telemetryParameters[3].displayValue(ganoderma) == '12.4', 'Impedance 12.4');
  check(telemetryParameters[6].displayValue(ganoderma) == '84', 'Humidity 84');

  final fault = ScenarioFixture.telemetryFor(AnalysisScenario.sensorFault);
  check(telemetryParameters.every((p) => p.displayValue(fault) == 'n/a'), 'fault shows n/a');

  final request = requestFor(AnalysisScenario.ganodermaRisk);
  final payload = request.toJson();
  check(payload['scenario'] == 'GANODERMA_RISK', 'scenario code');
  check(payload['simulation'] == true, 'simulation true');
  check((payload['sensor_telemetry'] as Map).length == 7, 'seven telemetry keys');

  final encoded = const JsonEncoder.withIndent('  ').convert(payload);
  final decoded = jsonDecode(encoded) as Map<String, dynamic>;
  check(decoded['request_id'] == request.requestId, 'payload json roundtrip');

  final local = LocalSimulation.run(request);
  check(local.primaryCondition == 'GANODERMA_RISK', 'local condition');
  check(local.confidence == 0.91, 'local confidence');
  check(local.processedBy == 'LOCAL_SIMULATION', 'local processed_by');
  check(local.latencyMs == null, 'local latency not fabricated');

  final faultResult = LocalSimulation.run(requestFor(AnalysisScenario.sensorFault));
  check(faultResult.status == 'hardware_fault', 'fault status');
  check(faultResult.primaryCondition == null, 'fault no diagnosis');
  check(faultResult.confidence == null && faultResult.severityLevel == null, 'fault no metrics');

  print('ALL CHECKS PASSED');
}
