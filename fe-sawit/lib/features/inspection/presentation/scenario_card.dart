import 'package:material_ui/material_ui.dart';

import '../../../core/constants/analysis_scenario.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';

/// One selectable demo scenario.
class ScenarioCard extends StatelessWidget {
  const ScenarioCard({
    super.key,
    required this.scenario,
    required this.selected,
    required this.onTap,
  });

  final AnalysisScenario scenario;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            _iconFor(scenario),
            color: selected ? AppColors.primary : AppColors.unknown,
          ),
          const SizedBox(width: AppSpacing.sm + 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scenario.label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _descriptionFor(scenario),
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle : Icons.radio_button_unchecked,
            color: selected ? AppColors.healthy : AppColors.border,
          ),
        ],
      ),
    );
  }

  static IconData _iconFor(AnalysisScenario scenario) => switch (scenario) {
        AnalysisScenario.healthy => Icons.eco_outlined,
        AnalysisScenario.ganodermaRisk => Icons.warning_amber_outlined,
        AnalysisScenario.leafSpot => Icons.local_florist_outlined,
        AnalysisScenario.nutrientDeficiency => Icons.grass_outlined,
        AnalysisScenario.sensorFault => Icons.sensors_off_outlined,
      };

  static String _descriptionFor(AnalysisScenario scenario) => switch (scenario) {
        AnalysisScenario.healthy => 'Tidak ada indikasi risiko pada fixture simulasi.',
        AnalysisScenario.ganodermaRisk => 'Risiko Ganoderma pada fixture simulasi.',
        AnalysisScenario.leafSpot => 'Risiko bercak daun pada fixture simulasi.',
        AnalysisScenario.nutrientDeficiency => 'Defisiensi hara pada fixture simulasi.',
        AnalysisScenario.sensorFault => 'Sensor perlu diperiksa. Bukan diagnosis penyakit.',
      };
}
