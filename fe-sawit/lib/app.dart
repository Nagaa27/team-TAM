import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'app_shell.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/device/data/device_settings_repository.dart';
import 'features/device/presentation/device_cubit.dart';
import 'features/inspection/data/inspection_repository.dart';

class SmartPalmOilApp extends StatelessWidget {
  const SmartPalmOilApp({super.key, required this.inspectionRepository});

  final InspectionRepository inspectionRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DeviceCubit(DeviceSettingsRepository())..load(),
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: AppShell(inspectionRepository: inspectionRepository),
      ),
    );
  }
}
