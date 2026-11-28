import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/demo_banner.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../inspection/data/inspection_repository.dart';
import '../../inspection/models/inspection_record.dart';
import 'history_detail_page.dart';

/// Read-only local history. Never contacts the device.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.repository});

  final InspectionRepository repository;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<InspectionRecord>> _records;

  @override
  void initState() {
    super.initState();
    _records = widget.repository.latest();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat')),
      body: FutureBuilder<List<InspectionRecord>>(
        future: _records,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator(label: 'Memuat riwayat lokal…');
          }
          if (snapshot.hasError) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Text('Riwayat lokal tidak dapat dibaca.'),
            );
          }
          final records = snapshot.data ?? const [];
          if (records.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: const [
                DemoBanner(),
                SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Text(
                    'Belum ada riwayat. Riwayat muncul setelah satu skenario demo dijalankan.',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                ),
              ],
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: records.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final record = records[index];
              return AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HistoryDetailPage(record: record),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${record.blockId} • Pohon ${record.treeNumber}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${record.scenario} • ${record.processingSource.dbValue}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: record.resultStatus,
                      tone: _toneFor(record.resultStatus),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  StatusTone _toneFor(String resultStatus) {
    return switch (resultStatus) {
      'success' => StatusTone.healthy,
      'hardware_fault' => StatusTone.unknown,
      _ => StatusTone.warning,
    };
  }
}
