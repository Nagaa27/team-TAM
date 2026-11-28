import '../../../core/constants/analysis_scenario.dart';

/// Deterministic presentation fixtures from PRD section 7.
///
/// These are NOT sensor measurements and not classification thresholds.
/// SENSOR_FAULT deliberately carries nulls instead of fake readings.
class ScenarioFixture {
  const ScenarioFixture._();

  static Map<String, double?> telemetryFor(AnalysisScenario scenario) {
    return Map<String, double?>.of(switch (scenario) {
      AnalysisScenario.healthy => _healthy,
      AnalysisScenario.ganodermaRisk => _ganodermaRisk,
      AnalysisScenario.leafSpot => _leafSpot,
      AnalysisScenario.nutrientDeficiency => _nutrientDeficiency,
      AnalysisScenario.sensorFault => _sensorFault,
    });
  }

  static const Map<String, double?> _healthy = {
    'ndvi_raw': 0.72,
    'pri_raw': 0.08,
    'voc_ppm': 120.5,
    'stem_impedance_kohm': 45.1,
    'stem_moisture_pct': 42.0,
    'ambient_temp_c': 32.5,
    'ambient_humidity_rh': 79.0,
  };

  static const Map<String, double?> _ganodermaRisk = {
    'ndvi_raw': 0.48,
    'pri_raw': 0.03,
    'voc_ppm': 745.2,
    'stem_impedance_kohm': 12.4,
    'stem_moisture_pct': 68.5,
    'ambient_temp_c': 31.2,
    'ambient_humidity_rh': 84.0,
  };

  static const Map<String, double?> _leafSpot = {
    'ndvi_raw': 0.52,
    'pri_raw': 0.04,
    'voc_ppm': 180.0,
    'stem_impedance_kohm': 38.0,
    'stem_moisture_pct': 48.0,
    'ambient_temp_c': 30.5,
    'ambient_humidity_rh': 82.0,
  };

  static const Map<String, double?> _nutrientDeficiency = {
    'ndvi_raw': 0.42,
    'pri_raw': 0.02,
    'voc_ppm': 140.0,
    'stem_impedance_kohm': 40.0,
    'stem_moisture_pct': 45.0,
    'ambient_temp_c': 31.0,
    'ambient_humidity_rh': 80.0,
  };

  static const Map<String, double?> _sensorFault = {
    'ndvi_raw': null,
    'pri_raw': null,
    'voc_ppm': null,
    'stem_impedance_kohm': null,
    'stem_moisture_pct': null,
    'ambient_temp_c': null,
    'ambient_humidity_rh': null,
  };
}
