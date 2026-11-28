import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Severity tone of a demo result. `sensorFault` stays neutral on purpose.
enum StatusTone { healthy, warning, risk, unknown }

/// Small pill that never encodes a status by color alone: the label is text.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.unknown,
  });

  final String label;
  final StatusTone tone;

  Color get _color => switch (tone) {
    StatusTone.healthy => AppColors.healthy,
    StatusTone.warning => AppColors.warning,
    StatusTone.risk => AppColors.risk,
    StatusTone.unknown => AppColors.unknown,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
