import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../features/device/models/device_connection_status.dart';
import 'app_card.dart';
import 'status_badge.dart';

/// Shows what the app actually knows about the UNO Q link.
class DeviceStatusCard extends StatelessWidget {
  const DeviceStatusCard({
    super.key,
    required this.status,
    required this.endpointLabel,
    this.deviceId,
    this.note,
    this.onConfigure,
  });

  final DeviceConnectionStatus status;
  final String endpointLabel;
  final String? deviceId;
  final String? note;
  final VoidCallback? onConfigure;

  StatusTone get _tone => switch (status) {
    DeviceConnectionStatus.connected => StatusTone.healthy,
    DeviceConnectionStatus.connecting => StatusTone.warning,
    DeviceConnectionStatus.disconnected => StatusTone.warning,
    DeviceConnectionStatus.connectionError => StatusTone.risk,
    DeviceConnectionStatus.notConfigured => StatusTone.unknown,
  };

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Status Perangkat',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              StatusBadge(label: status.label, tone: _tone),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            endpointLabel,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          if (deviceId != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Device ID: $deviceId',
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ],
          if (note != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              note!,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
          if (onConfigure != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onConfigure,
                child: const Text('Atur koneksi'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
