import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/network/endpoint_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/demo_banner.dart';
import '../../device/models/device_settings.dart';
import '../../device/presentation/device_cubit.dart';
import '../../device/presentation/device_state.dart';

/// Device identity and bridge address. No health-check call is made: the
/// endpoint contract is still pending with the UNO Q developer.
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
                    'Alamat dan port belum disepakati dengan developer UNO Q; '
                    'isikan sesuai bridge yang dipakai saat presentasi.',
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
                      labelText: 'IP address / host UNO Q',
                      hintText: 'contoh: 192.168.4.1',
                    ),
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        EndpointConfig.validateHost(value ?? ''),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _portController,
                    decoration: const InputDecoration(labelText: 'Port'),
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
                        'Status endpoint',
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
                      const SizedBox(height: AppSpacing.sm),
                      const Text(
                        'Pengujian koneksi belum tersedia: endpoint health-check menunggu '
                        'kesepakatan dengan developer UNO Q. Tersambung ke Wi-Fi tidak '
                        'berarti perangkat terhubung.',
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
