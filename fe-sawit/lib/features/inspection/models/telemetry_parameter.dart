/// One telemetry field shown as a card on the preview screen.
///
/// Data only: the widget layer decides how to render these.
class TelemetryParameter {
  const TelemetryParameter({
    required this.key,
    required this.label,
    required this.unit,
  });

  /// Key inside `sensor_telemetry`.
  final String key;
  final String label;
  final String unit;

  /// `n/a` for null (sensor fault), never 0.
  String displayValue(Map<String, double?> telemetry) {
    final value = telemetry[key];
    if (value == null) {
      return 'n/a';
    }
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }
}

/// The seven PRD telemetry fields, in display order.
const telemetryParameters = <TelemetryParameter>[
  TelemetryParameter(key: 'ndvi_raw', label: 'NDVI', unit: 'index'),
  TelemetryParameter(key: 'pri_raw', label: 'PRI', unit: 'index'),
  TelemetryParameter(key: 'voc_ppm', label: 'VOC', unit: 'ppm'),
  TelemetryParameter(
    key: 'stem_impedance_kohm',
    label: 'Impedance',
    unit: 'kΩ',
  ),
  TelemetryParameter(key: 'stem_moisture_pct', label: 'Moisture', unit: '%'),
  TelemetryParameter(key: 'ambient_temp_c', label: 'Temperature', unit: '°C'),
  TelemetryParameter(
    key: 'ambient_humidity_rh',
    label: 'Humidity',
    unit: '% RH',
  ),
];
