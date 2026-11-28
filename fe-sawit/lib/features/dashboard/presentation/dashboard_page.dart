import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/demo_banner.dart';
import '../../../shared/widgets/device_status_card.dart';
import '../../device/presentation/device_cubit.dart';
import '../../device/presentation/device_state.dart';
import '../../inspection/data/inspection_repository.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    required this.historyRepository,
    required this.onStartInspection,
    required this.onOpenSettings,
  });

  final InspectionRepository historyRepository;
  final VoidCallback onStartInspection;
  final VoidCallback onOpenSettings;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<int> _historyCount;

  @override
  void initState() {
    super.initState();
    _historyCount = widget.historyRepository.count();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const DemoBanner(),
          const SizedBox(height: AppSpacing.md),
          BlocBuilder<DeviceCubit, DeviceState>(
            builder: (context, state) {
              return DeviceStatusCard(
                status: state.status,
                endpointLabel: state.endpointLabel,
                deviceId: state.deviceId,
                note: state.note,
                onConfigure: widget.onOpenSettings,
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Row(
              children: [
                const Icon(Icons.history, color: AppColors.secondary),
                const SizedBox(width: AppSpacing.sm + 4),
                const Expanded(
                  child: Text(
                    'Riwayat simulasi tersimpan',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                FutureBuilder<int>(
                  future: _historyCount,
                  builder: (context, snapshot) {
                    final text = snapshot.hasData
                        ? '${snapshot.data}'
                        : snapshot.hasError
                        ? 'n/a'
                        : '…';
                    return Text(
                      text,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppConstants.appTagline,
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Mulai inspeksi demo',
                  onPressed: widget.onStartInspection,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
