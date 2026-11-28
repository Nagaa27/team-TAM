import 'package:flutter_test/flutter_test.dart';
import 'package:smart_palm_oil/core/constants/analysis_scenario.dart';
import 'package:smart_palm_oil/features/inspection/models/scenario_fixture.dart';
import 'package:smart_palm_oil/features/inspection/models/telemetry_parameter.dart';

void main() {
  group('TelemetryParameter', () {
    test('formats values without trailing zeros', () {
      TelemetryParameter parameter(String key) =>
          telemetryParameters.firstWhere((p) => p.key == key);

      final healthy = ScenarioFixture.telemetryFor(AnalysisScenario.healthy);
      expect(parameter('ndvi_raw').displayValue(healthy), '0.72');
      expect(parameter('voc_ppm').displayValue(healthy), '120.5');
      expect(parameter('ambient_humidity_rh').displayValue(healthy), '79');

      final ganoderma = ScenarioFixture.telemetryFor(
        AnalysisScenario.ganodermaRisk,
      );
      expect(parameter('voc_ppm').displayValue(ganoderma), '745.2');
      expect(parameter('stem_impedance_kohm').displayValue(ganoderma), '12.4');
    });

    test('shows n/a instead of 0 for sensor fault', () {
      final fault = ScenarioFixture.telemetryFor(AnalysisScenario.sensorFault);
      for (final parameter in telemetryParameters) {
        expect(parameter.displayValue(fault), 'n/a');
      }
    });

    test('lists exactly the seven PRD parameters', () {
      expect(telemetryParameters.map((p) => p.key).toList(), [
        'ndvi_raw',
        'pri_raw',
        'voc_ppm',
        'stem_impedance_kohm',
        'stem_moisture_pct',
        'ambient_temp_c',
        'ambient_humidity_rh',
      ]);
    });
  });
}
