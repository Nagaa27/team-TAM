import '../../../core/constants/analysis_scenario.dart';
import '../../../core/database/app_database.dart';
import '../models/inspection_record.dart';

/// All SQLite access for inspection history lives here.
class InspectionRepository {
  InspectionRepository(this._database);

  final AppDatabase _database;

  /// Rejects records that would break the demo rules instead of storing them.
  Future<int> save(InspectionRecord record) async {
    if (!record.simulation) {
      throw ArgumentError('Hanya hasil simulasi yang boleh disimpan.');
    }
    final isSensorFault = record.scenario == AnalysisScenario.sensorFault.code;
    if (isSensorFault &&
        (record.diagnosis != null ||
            record.confidence != null ||
            record.severityLevel != null)) {
      throw ArgumentError(
        'SENSOR_FAULT tidak boleh menyimpan diagnosis, confidence, atau severity.',
      );
    }

    final db = await _database.database;
    return db.insert(AppDatabase.inspectionsTable, record.toMap());
  }

  /// Newest first; history is readable with no network at all.
  Future<List<InspectionRecord>> latest({int limit = 50}) async {
    final db = await _database.database;
    final rows = await db.query(
      AppDatabase.inspectionsTable,
      orderBy: 'inspection_timestamp DESC, id DESC',
      limit: limit,
    );
    return rows.map(InspectionRecord.fromMap).toList(growable: false);
  }

  Future<int> count() async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM ${AppDatabase.inspectionsTable}',
    );
    return (rows.first['total'] as int?) ?? 0;
  }
}
