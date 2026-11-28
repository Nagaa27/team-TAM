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
