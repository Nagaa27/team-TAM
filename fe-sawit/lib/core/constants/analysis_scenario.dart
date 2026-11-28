/// The five deterministic demo scenarios defined by the PRD.
enum AnalysisScenario {
  healthy('HEALTHY', 'Healthy Plant'),
  ganodermaRisk('GANODERMA_RISK', 'Ganoderma Risk'),
  leafSpot('LEAF_SPOT', 'Leaf Spot'),
  nutrientDeficiency('NUTRIENT_DEFICIENCY', 'Nutrient Deficiency'),
  sensorFault('SENSOR_FAULT', 'Sensor Fault');

  const AnalysisScenario(this.code, this.label);

  /// Value sent as `scenario` in the demo request.
  final String code;

  /// Human readable label used by the UI.
  final String label;

  bool get isSensorFault => this == AnalysisScenario.sensorFault;

  static AnalysisScenario? fromCode(String? code) {
    for (final scenario in values) {
      if (scenario.code == code) {
        return scenario;
      }
    }
    return null;
  }
}
