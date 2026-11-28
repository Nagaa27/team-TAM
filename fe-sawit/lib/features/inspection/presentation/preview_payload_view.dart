import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/brand_header.dart';
import '../models/demo_analyze_request.dart';
import '../models/scenario_fixture.dart';
import '../models/telemetry_parameter.dart';

/// Screen / Preview Payload: inspection summary, simulated telemetry, the JSON
/// payload that will be sent, and the send / edit actions.
class PreviewPayloadView extends StatefulWidget {
  const PreviewPayloadView({
    super.key,
    required this.request,
    required this.errorMessage,
    required this.isBusy,
    required this.onSend,
    required this.onEditData,
    required this.onLocalFallback,
  });

  final DemoAnalyzeRequest request;
  final String? errorMessage;
  final bool isBusy;
  final VoidCallback onSend;
  final VoidCallback onEditData;
  final VoidCallback onLocalFallback;

  @override
  State<PreviewPayloadView> createState() => _PreviewPayloadViewState();
}

class _PreviewPayloadViewState extends State<PreviewPayloadView> {
  bool _jsonExpanded = false;

  String get _payloadJson =>
      const JsonEncoder.withIndent('  ').convert(widget.request.toJson());

  Future<void> _copyPayload() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await Clipboard.setData(ClipboardData(text: _payloadJson));
      messenger.showSnackBar(
        const SnackBar(content: Text('Payload disalin ke clipboard.')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menyalin payload. Coba lagi.')),
      );
    }
  }

  void _toggleJson() => setState(() => _jsonExpanded = !_jsonExpanded);

  @override
  Widget build(BuildContext context) {
    final telemetry = ScenarioFixture.telemetryFor(widget.request.scenario);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        children: [
          const BrandHeader(title: 'Preview Payload'),
          const SizedBox(height: AppSpacing.lg),
          _InspectionInfo(request: widget.request),
          const SizedBox(height: AppSpacing.md),
          const _SimulationNote(),
          const SizedBox(height: AppSpacing.md),
          _TelemetryGrid(telemetry: telemetry),
          const SizedBox(height: AppSpacing.md),
          _JsonAccordion(
            payloadJson: _payloadJson,
            expanded: _jsonExpanded,
            onToggle: _toggleJson,
            onCopy: _copyPayload,
          ),
          if (widget.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.md),
            _ErrorCard(message: widget.errorMessage!),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Kirim untuk simulasi',
            isLoading: widget.isBusy,
            onPressed: widget.isBusy ? null : widget.onSend,
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: widget.isBusy ? null : widget.onEditData,
              child: const Text('Ubah data'),
            ),
          ),
          if (widget.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: widget.isBusy ? null : widget.onLocalFallback,
                child: const Text('Lanjutkan dengan simulasi lokal (DEMO / SIMULATION)'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InspectionInfo extends StatelessWidget {
  const _InspectionInfo({required this.request});

  final DemoAnalyzeRequest request;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Expanded(child: _InfoField(label: 'Block ID', value: request.blockId)),
          Container(width: 1, height: 34, color: AppColors.border),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: _InfoField(
              label: 'Nomor pohon',
              value: request.treeNumber.toString(),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoField extends StatelessWidget {
  const _InfoField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _SimulationNote extends StatelessWidget {
  const _SimulationNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + 4),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadii.control),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.55)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: AppColors.primary),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Nilai telemetry adalah data contoh demo, bukan pembacaan sensor aktual.',
              style: TextStyle(fontSize: 12, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _TelemetryGrid extends StatelessWidget {
  const _TelemetryGrid({required this.telemetry});

  final Map<String, double?> telemetry;

  @override
  Widget build(BuildContext context) {
    const gap = AppSpacing.sm + 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final parameter in telemetryParameters)
              SizedBox(
                width: itemWidth,
                child: _TelemetryCard(
                  parameter: parameter,
                  value: parameter.displayValue(telemetry),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _TelemetryCard extends StatelessWidget {
  const _TelemetryCard({required this.parameter, required this.value});

  final TelemetryParameter parameter;
  final String value;

  @override
  Widget build(BuildContext context) {
    final hasValue = value != 'n/a';

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            parameter.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              if (hasValue) ...[
                const SizedBox(width: AppSpacing.xs),
                Text(
                  parameter.unit,
                  style: const TextStyle(fontSize: 10, color: AppColors.muted),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

