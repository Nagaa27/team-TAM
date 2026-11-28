import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/demo_banner.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../inspection/models/inspection_record.dart';
import '../../inspection/models/processing_source.dart';

/// Offline detail of one stored inspection. Never calls the device.
class HistoryDetailPage extends StatelessWidget {
  const HistoryDetailPage({super.key, required this.record});

  final InspectionRecord record;

  @override
  Widget build(BuildContext context) {
    final isLocal = record.processingSource == ProcessingSource.localSimulation;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Riwayat')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          DemoBanner(
            message: isLocal
                ? 'Hasil ini berasal dari simulasi lokal, bukan dari perangkat UNO Q.'
                : 'Hasil ini tersimpan dari respons perangkat UNO Q (mode demo).',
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
                        record.diagnosis ?? 'Sensor Perlu Diperiksa',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    StatusBadge(
                      label: record.processingSource.dbValue,
                      tone: isLocal ? StatusTone.warning : StatusTone.healthy,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _Row(label: 'Status', value: record.resultStatus),
                if (record.confidence != null)
                  _Row(
                    label: 'Confidence',
                    value: '${(record.confidence! * 100).round()}%',
                  ),
                if (record.severityLevel != null)
                  _Row(
                    label: 'Severity',
                    value: 'Level ${record.severityLevel}',
                  ),
                _Row(label: 'Skenario', value: record.scenario),
                _Row(label: 'Device ID', value: record.deviceId),
                _Row(label: 'Block ID', value: record.blockId),
                _Row(label: 'Pohon', value: record.treeNumber.toString()),
                _Row(label: 'Processed by', value: record.processedBy),
                _Row(
                  label: 'Latency',
                  value: record.latencyMs == null
                      ? 'Tidak tersedia'
                      : '${record.latencyMs} ms',
                ),
                _Row(
                  label: 'Waktu',
                  value: formatTimestamp(record.inspectionTimestamp),
                ),
                _Row(label: 'Request ID', value: record.requestId),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Respons tersimpan',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.sm),
                SelectableText(
                  _prettyJson(record.responseJson),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            AppConstants.demoDisclaimer,
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  static String _prettyJson(String raw) {
    try {
      return const JsonEncoder.withIndent('  ').convert(jsonDecode(raw));
    } on FormatException {
      return raw;
    }
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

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
