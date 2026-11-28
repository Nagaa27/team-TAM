import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'app_shell.dart';
import 'core/constants/app_constants.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/device/data/backend_health_api.dart';
import 'features/device/data/device_settings_repository.dart';
import 'features/device/presentation/device_cubit.dart';
import 'features/inspection/data/demo_analysis_api.dart';
import 'features/inspection/data/inspection_repository.dart';
import 'features/inspection/presentation/inspection_cubit.dart';

class SmartPalmOilApp extends StatelessWidget {
  const SmartPalmOilApp({super.key, required this.inspectionRepository});

  final InspectionRepository inspectionRepository;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => DeviceCubit(
            DeviceSettingsRepository(),
            (endpoint) =>
                BackendHealthApi(ApiClient.create(baseUrl: endpoint.baseUrl)),
          )..load(),
        ),
        BlocProvider(
          create: (_) => InspectionCubit(
            inspectionRepository,
            // One Dio client per endpoint so changing the host needs no rebuild.
            (endpoint) =>
                DemoAnalysisApi(ApiClient.create(baseUrl: endpoint.baseUrl)),
          ),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: AppShell(inspectionRepository: inspectionRepository),
      ),
    );
  }
}
