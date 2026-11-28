import 'dart:convert';

import 'package:flutter/services.dart';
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
                child: const Text(
                  'Lanjutkan dengan simulasi lokal (DEMO / SIMULATION)',
                ),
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
          Expanded(
            child: _InfoField(label: 'Block ID', value: request.blockId),
          ),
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

class _JsonAccordion extends StatelessWidget {
  const _JsonAccordion({
    required this.payloadJson,
    required this.expanded,
    required this.onToggle,
    required this.onCopy,
  });

  final String payloadJson;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onCopy;

  static final _actionStyle = TextButton.styleFrom(
    minimumSize: const Size(0, 32),
    padding: const EdgeInsets.symmetric(horizontal: 8),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    foregroundColor: AppColors.primary,
    textStyle: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.4,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
              child: Row(
                children: [
                  Container(
                    height: 34,
                    width: 34,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(AppRadii.control),
                    ),
                    child: const Icon(
                      Icons.code,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lihat JSON Payload',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Detail request • 7 parameter telemetry',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: onCopy,
                    style: _actionStyle,
                    child: const Text('SALIN'),
                  ),
                  TextButton(
                    onPressed: onToggle,
                    style: _actionStyle,
                    child: Text(expanded ? 'TUTUP' : 'BUKA'),
                  ),
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                    color: AppColors.muted,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.sm + 4),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadii.control),
                  border: Border.all(color: AppColors.border),
                ),
                child: SelectableText(
                  payloadJson,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11.5,
                    height: 1.45,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.error_outline, size: 18, color: AppColors.risk),
              SizedBox(width: AppSpacing.sm),
              Text(
                'Pengiriman gagal',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(message, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Perangkat tidak mengembalikan hasil. Simulasi lokal hanya berjalan bila Anda memilihnya.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
