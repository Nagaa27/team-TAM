import '../../../core/constants/analysis_scenario.dart';
import '../../../core/utils/request_id.dart';
import 'scenario_fixture.dart';

/// Body of `POST /api/demo/analyze`, matching the PRD request contract.
class DemoAnalyzeRequest {
  const DemoAnalyzeRequest({
    required this.requestId,
    required this.deviceId,
    required this.blockId,
    required this.treeNumber,
    required this.scenario,
  });

  /// New inspection, new id. Retry the same inspection with the same instance.
  factory DemoAnalyzeRequest.create({
    required String deviceId,
    required String blockId,
    required int treeNumber,
    required AnalysisScenario scenario,
  }) {
    return DemoAnalyzeRequest(
      requestId: newRequestId(),
      deviceId: deviceId,
      blockId: blockId,
      treeNumber: treeNumber,
      scenario: scenario,
    );
  }

  final String requestId;
  final String deviceId;
  final String blockId;
  final int treeNumber;
  final AnalysisScenario scenario;

  /// `simulation` is always true in this app.
  Map<String, dynamic> toJson() {
    return {
      'request_id': requestId,
      'device_id': deviceId,
      'block_id': blockId,
      'tree_number': treeNumber,
      'scenario': scenario.code,
      'simulation': true,
      'sensor_telemetry': ScenarioFixture.telemetryFor(scenario),
    };
  }

  static String? validateDeviceId(String? value) {
    return (value == null || value.trim().isEmpty)
        ? 'Device ID wajib diisi.'
        : null;
  }

  static String? validateBlockId(String? value) {
    return (value == null || value.trim().isEmpty)
        ? 'Block ID wajib diisi.'
        : null;
  }

  static String? validateTreeNumber(String? value) {
    final treeNumber = int.tryParse(value?.trim() ?? '');
    if (treeNumber == null) {
      return 'Nomor pohon harus berupa angka.';
    }
    if (treeNumber <= 0) {
      return 'Nomor pohon harus lebih besar dari 0.';
    }
    return null;
  }
}
