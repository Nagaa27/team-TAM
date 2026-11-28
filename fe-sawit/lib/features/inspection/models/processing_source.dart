/// Where a stored result was processed. One record has exactly one source.
enum ProcessingSource {
  unoQ('UNO_Q'),
  localSimulation('LOCAL_SIMULATION');

  const ProcessingSource(this.dbValue);

  final String dbValue;

  static ProcessingSource fromDb(String value) =>
      values.firstWhere((source) => source.dbValue == value);
}
