import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/network/endpoint_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/demo_banner.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../device/models/device_connection_status.dart';
import '../../device/models/device_settings.dart';
import '../../device/presentation/device_cubit.dart';
import '../../device/presentation/device_state.dart';

/// Device identity and backend endpoint. `Tes koneksi` calls the documented
/// `GET /api/health`; Wi-Fi presence alone never counts as connected.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _deviceIdController = TextEditingController();
  final _hostController = TextEditingController();
  final _portController = TextEditingController();
  bool _controllersReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controllersReady) {
      return;
    }
    _controllersReady = true;
    final settings = context.read<DeviceCubit>().state.settings;
    _deviceIdController.text =
        settings?.deviceId ?? AppConstants.defaultDeviceId;
    _hostController.text = settings?.endpoint?.host ?? '';
    _portController.text = settings?.endpoint?.port.toString() ?? '';
  }

  @override
  void dispose() {
    _deviceIdController.dispose();
    _hostController.dispose();
    _portController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final settings = DeviceSettings(
      deviceId: _deviceIdController.text.trim(),
      endpoint: EndpointConfig(
        host: _hostController.text.trim(),
        port: int.parse(_portController.text.trim()),
      ),
    );

    await context.read<DeviceCubit>().saveSettings(settings);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pengaturan perangkat disimpan.')),
    );
  }

  Future<void> _testConnection() async {
    await context.read<DeviceCubit>().testConnection();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Perangkat')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const DemoBanner(),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Identitas & endpoint UNO Q',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Alamat backend demo (backend-system). Emulator Android: 10.0.2.2, '
                    'HP fisik: IP laptop pada Wi-Fi yang sama, port default backend 3000.',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _deviceIdController,
                    decoration: const InputDecoration(labelText: 'Device ID'),
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? 'Device ID wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _hostController,
                    decoration: const InputDecoration(
                      labelText: 'Host backend',
                      hintText: 'contoh: 10.0.2.2',
                    ),
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        EndpointConfig.validateHost(value ?? ''),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _portController,
                    decoration: const InputDecoration(
                      labelText: 'Port',
                      hintText: 'contoh: 3000',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        EndpointConfig.validatePort(value ?? ''),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(label: 'Simpan pengaturan', onPressed: _save),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            BlocBuilder<DeviceCubit, DeviceState>(
              builder: (context, state) {
                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Status koneksi backend',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        state.endpointLabel,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          StatusBadge(
                            label: state.status.label,
                            tone: switch (state.status) {
                              DeviceConnectionStatus.connected =>
                                StatusTone.healthy,
                              DeviceConnectionStatus.connecting =>
                                StatusTone.warning,
                              DeviceConnectionStatus.connectionError =>
                                StatusTone.risk,
                              DeviceConnectionStatus.disconnected =>
                                StatusTone.warning,
                              DeviceConnectionStatus.notConfigured =>
                                StatusTone.unknown,
                            },
                          ),
                        ],
                      ),
                      if (state.note != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          state.note!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed:
                              state.status == DeviceConnectionStatus.connecting
                              ? null
                              : _testConnection,
                          child: const Text('Tes koneksi'),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      const Text(
                        'Tes memanggil GET /api/health pada backend demo. Tersambung ke '
                        'Wi-Fi tidak berarti backend atau UNO Q terhubung.',
                        style: TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
