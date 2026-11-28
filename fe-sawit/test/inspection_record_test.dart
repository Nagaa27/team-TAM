import 'package:flutter_test/flutter_test.dart';
import 'package:smart_palm_oil/core/database/app_database.dart';
import 'package:smart_palm_oil/features/inspection/data/inspection_repository.dart';
import 'package:smart_palm_oil/features/inspection/models/inspection_record.dart';
import 'package:smart_palm_oil/features/inspection/models/processing_source.dart';

InspectionRecord _record({
  String scenario = 'GANODERMA_RISK',
  String? diagnosis = 'GANODERMA_RISK',
  double? confidence = 0.91,
  int? severityLevel = 2,
  bool simulation = true,
  ProcessingSource processingSource = ProcessingSource.unoQ,
}) {
  return InspectionRecord(
    requestId: 'request-1',
    deviceId: 'UNOQ-DEMO-001',
    blockId: 'BLK-A01',
    treeNumber: 42,
    scenario: scenario,
    simulation: simulation,
    resultStatus: 'success',
    diagnosis: diagnosis,
    confidence: confidence,
    severityLevel: severityLevel,
    processedBy: 'UNO-Q-LOCAL-BRIDGE',
    latencyMs: 12,
    inspectionTimestamp: DateTime.utc(2026, 11, 28, 8, 30),
    responseJson: '{}',
    processingSource: processingSource,
  );
}

void main() {
  group('InspectionRepository guards', () {
    // The guards run before any database access, so no SQLite plugin is needed.
    final repository = InspectionRepository(AppDatabase.instance);

    test('rejects SENSOR_FAULT with a diagnosis', () {
      expect(
        () => repository.save(_record(scenario: 'SENSOR_FAULT')),
        throwsArgumentError,
      );
    });

    test('rejects non-simulation records', () {
      expect(
        () => repository.save(_record(simulation: false)),
        throwsArgumentError,
      );
    });
  });

  test('keeps unoQ and local simulation sources distinct', () {
    expect(_record().processingSource.dbValue, 'UNO_Q');
    expect(
      _record(processingSource: ProcessingSource.localSimulation)
          .processingSource
          .dbValue,
      'LOCAL_SIMULATION',
    );
    expect(
      ProcessingSource.fromDb('LOCAL_SIMULATION'),
      ProcessingSource.localSimulation,
    );
  });
}
