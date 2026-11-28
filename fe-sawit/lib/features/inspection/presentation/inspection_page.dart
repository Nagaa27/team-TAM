import 'package:material_ui/material_ui.dart';

import '../../../core/constants/analysis_scenario.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/demo_banner.dart';

/// Placeholder for the inspection flow (scenario selection, payload preview,
/// processing, result). Intentionally not implemented in the setup stage.
class InspectionPage extends StatelessWidget {
  const InspectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inspeksi Demo')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const DemoBanner(),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alur inspeksi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Pemilihan skenario, form blok/pohon, preview payload, pemrosesan, '
                  'dan halaman hasil dibangun pada tahap berikutnya.',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
                const Divider(height: AppSpacing.lg),
                const Text(
                  'Skenario simulasi yang terdaftar',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final scenario in AnalysisScenario.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Row(
                      children: [
                        const Icon(Icons.radio_button_unchecked,
                            size: 14, color: AppColors.secondary),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          '${scenario.label} (${scenario.code})',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
