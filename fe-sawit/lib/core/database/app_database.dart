import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Local SQLite store for demo inspection history.
///
/// The schema mirrors the PRD field list. Bump [schemaVersion] and add a branch
/// in [_upgradeSchema] for every future change; never edit version 1 in place.
class AppDatabase {
  AppDatabase._({DatabaseFactory? factory, String? path})
      : _factory = factory,
        _pathOverride = path;

  /// Device instance.
  static final AppDatabase instance = AppDatabase._();

  /// Test instance backed by `sqflite_common_ffi`.
  AppDatabase.forTesting({required DatabaseFactory factory, required String path})
      : _factory = factory,
        _pathOverride = path;

  static const databaseName = 'smart_palm_oil.db';
  static const schemaVersion = 1;
  static const inspectionsTable = 'inspections';

  final DatabaseFactory? _factory;
  final String? _pathOverride;
  Database? _database;

  Future<Database> get database async => _database ??= await _open();

  /// Closes the handle so the next access reopens it (used by tests/tools).
  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<Database> _open() async {
    final factory = _factory ?? databaseFactory;
    final path = _pathOverride ?? p.join(await factory.getDatabasesPath(), databaseName);
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onCreate: _createSchema,
        onUpgrade: _upgradeSchema,
      ),
    );
  }

  static Future<void> _createSchema(Database db, int version) async {
    await db.execute(_createInspectionsTable);
    for (final statement in _indexStatements) {
      await db.execute(statement);
    }
  }

  /// Add `case <version>:` branches here when the schema grows.
  static Future<void> _upgradeSchema(Database db, int oldVersion, int newVersion) async {}

  static const _createInspectionsTable = '''
CREATE TABLE $inspectionsTable (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  request_id TEXT NOT NULL UNIQUE,
  device_id TEXT NOT NULL,
  block_id TEXT NOT NULL,
  tree_number INTEGER NOT NULL,
  scenario TEXT NOT NULL,
  simulation INTEGER NOT NULL CHECK (simulation = 1),
  result_status TEXT NOT NULL,
  diagnosis TEXT,
  confidence REAL,
  severity_level INTEGER,
  processed_by TEXT NOT NULL,
  latency_ms INTEGER,
  inspection_timestamp TEXT NOT NULL,
  response_json TEXT NOT NULL,
  processing_source TEXT NOT NULL CHECK (processing_source IN ('UNO_Q', 'LOCAL_SIMULATION'))
)''';

  static const _indexStatements = [
    'CREATE INDEX idx_inspections_block_id ON $inspectionsTable(block_id)',
    'CREATE INDEX idx_inspections_tree_number ON $inspectionsTable(tree_number)',
    'CREATE INDEX idx_inspections_timestamp ON $inspectionsTable(inspection_timestamp)',
  ];
}
