import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'features/inspection/data/inspection_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // The database opens lazily on first query, so a slow disk never blocks the
  // first frame.
  runApp(
    SmartPalmOilApp(
      inspectionRepository: InspectionRepository(AppDatabase.instance),
    ),
  );
}
