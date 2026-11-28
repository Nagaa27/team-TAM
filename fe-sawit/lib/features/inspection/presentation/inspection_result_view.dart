import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/demo_banner.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/processing_source.dart';
import 'inspection_state.dart';

/// Renders one processed result. Confidence and severity are hidden when the
/// response leaves them null (sensor fault), never shown as zero.
class InspectionResultView extends StatelessWidget {
  const InspectionResultView({super.key, required this.state, this.onRestart});

  final InspectionState state;
  final VoidCallback? onRestart;

  @override
  Widget build(BuildContext context) {
    final result = state.result;
    final source = state.source;
    if (result == null || source == null) {
      return const Center(child: Text('Belum ada hasil simulasi.'));
    }

    final isLocal = source == ProcessingSource.localSimulation;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        DemoBanner(
          message: isLocal
              ? 'Hasil dihitung dari fixture simulasi lokal, bukan dari perangkat UNO Q.'
              : 'Hasil diterima dari perangkat UNO Q (mode demo).',
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      result.primaryCondition ?? 'Sensor Perlu Diperiksa',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  StatusBadge(
                    label: isLocal ? 'SIMULASI LOKAL' : 'UNO Q',
                    tone: isLocal ? StatusTone.warning : StatusTone.healthy,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (result.confidence != null)
                _MetricRow(
                  label: 'Confidence',
                  value: '${(result.confidence! * 100).round()}%',
                ),
              if (result.priority != null)
                _MetricRow(label: 'Prioritas', value: result.priority!),
              if (result.severityLevel != null)
                _MetricRow(
                  label: 'Severity',
                  value:
                      'Level ${result.severityLevel}'
                      '${result.severityLabel == null ? '' : ' (${result.severityLabel})'}',
                ),
              if (result.primaryCondition == null &&
                  result.confidence == null &&
                  result.severityLevel == null)
                const Text(
                  'Kondisi ini tidak memiliki diagnosis penyakit, confidence, atau severity numerik.',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              const Divider(height: AppSpacing.lg),
              if (result.evidence.isNotEmpty) ...[
                const Text(
                  'Evidence simulasi',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final item in result.evidence)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Text(
                      '• ${_evidenceText(item)}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
              ],
              const Text(
                'Rekomendasi simulasi',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                _recommendationText(result.recommendedAction),
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MetaRow(
                label: 'Device ID',
                value: state.request?.deviceId ?? '-',
              ),
              _MetaRow(label: 'Block ID', value: state.request?.blockId ?? '-'),
              _MetaRow(
                label: 'Pohon',
                value: state.request?.treeNumber.toString() ?? '-',
              ),
              _MetaRow(
                label: 'Skenario',
                value: state.request?.scenario.code ?? '-',
              ),
              _MetaRow(label: 'Processed by', value: result.processedBy),
              _MetaRow(
                label: 'Latency',
                value: result.latencyMs == null
                    ? 'Tidak tersedia'
                    : '${result.latencyMs} ms',
              ),
              _MetaRow(
                label: 'Waktu',
                value: state.resultTimestamp == null
                    ? '-'
                    : formatTimestamp(state.resultTimestamp!),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          result.disclaimer ?? AppConstants.demoDisclaimer,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (onRestart != null)
          AppButton(label: 'Inspeksi lagi', onPressed: onRestart),
      ],
    );
  }

  static String _evidenceText(dynamic item) {
    if (item is String) {
      return item;
    }
    if (item is Map) {
      final parameter = item['parameter'];
      final value = item['value'];
      final unit = item['unit'];
      final description = item['description'];
      final measurement = parameter == null
          ? null
          : '$parameter: $value${unit == null ? '' : ' $unit'}';
      return [
        ?measurement,
        if (description != null) '$description',
      ].join(' - ');
    }
    return item.toString();
  }

  static String _recommendationText(dynamic action) {
    if (action is String) {
      return action;
    }
    if (action is List) {
      return action.map((step) => '• $step').join('\n');
    }
    return 'Tidak tersedia';
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.muted)),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }
}
