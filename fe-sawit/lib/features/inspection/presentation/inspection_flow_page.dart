import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/analysis_scenario.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/demo_banner.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../device/presentation/device_cubit.dart';
import '../models/demo_analyze_request.dart';
import 'inspection_cubit.dart';
import 'inspection_result_view.dart';
import 'inspection_state.dart';
import 'scenario_card.dart';

enum _Step { scenario, form, preview, result }

/// One inspection wizard: scenario, form, payload preview, result.
/// Nothing is sent until the user presses the send button.
class InspectionFlowPage extends StatefulWidget {
  const InspectionFlowPage({super.key});

  @override
  State<InspectionFlowPage> createState() => _InspectionFlowPageState();
}

class _InspectionFlowPageState extends State<InspectionFlowPage> {
  final _formKey = GlobalKey<FormState>();
  final _deviceIdController = TextEditingController();
  final _blockIdController = TextEditingController();
  final _treeController = TextEditingController();

  _Step _step = _Step.scenario;
  AnalysisScenario? _scenario;
  DemoAnalyzeRequest? _request;
  bool _deviceIdSeeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_deviceIdSeeded) {
      return;
    }
    _deviceIdSeeded = true;
    _deviceIdController.text =
        context.read<DeviceCubit>().state.deviceId ?? AppConstants.defaultDeviceId;
  }

  @override
  void dispose() {
    _deviceIdController.dispose();
    _blockIdController.dispose();
    _treeController.dispose();
    super.dispose();
  }

  void _goTo(_Step step) {
    setState(() => _step = step);
  }

  void _back() {
    switch (_step) {
      case _Step.form:
        _goTo(_Step.scenario);
      case _Step.preview:
        _goTo(_Step.form);
      case _Step.result:
        _restart();
      case _Step.scenario:
        break;
    }
  }

  void _restart() {
    context.read<InspectionCubit>().reset();
    setState(() {
      _step = _Step.scenario;
      _scenario = null;
      _request = null;
    });
  }

  void _buildRequest() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    context.read<InspectionCubit>().reset();
    setState(() {
      _request = DemoAnalyzeRequest.create(
        deviceId: _deviceIdController.text.trim(),
        blockId: _blockIdController.text.trim(),
        treeNumber: int.parse(_treeController.text.trim()),
        scenario: _scenario!,
      );
      _step = _Step.preview;
    });
  }

  Future<void> _send() async {
    final request = _request;
    if (request == null) {
      return;
    }
    final endpoint = context.read<DeviceCubit>().state.settings?.endpoint;
    await context.read<InspectionCubit>().submit(request, endpoint: endpoint);
  }

  Future<void> _runLocalSimulation() async {
    final request = _request;
    if (request == null) {
      return;
    }
    await context.read<InspectionCubit>().runLocalFallback(request);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspeksi Demo'),
        leading: _step == _Step.scenario
            ? null
            : IconButton(
                onPressed: _back,
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Kembali',
              ),
      ),
      body: BlocConsumer<InspectionCubit, InspectionState>(
        listener: (context, state) {
          if (state.phase == InspectionPhase.success ||
              state.phase == InspectionPhase.localFallback) {
            if (_step != _Step.result) {
              _goTo(_Step.result);
            }
          }
        },
        builder: (context, state) {
          return switch (_step) {
            _Step.scenario => _buildScenarioStep(),
            _Step.form => _buildFormStep(),
            _Step.preview => _buildPreviewStep(state),
            _Step.result => InspectionResultView(state: state, onRestart: _restart),
          };
        },
      ),
    );
  }

  Widget _buildScenarioStep() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        const DemoBanner(),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Pilih skenario simulasi',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final scenario in AnalysisScenario.values)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ScenarioCard(
              scenario: scenario,
              selected: _scenario == scenario,
              onTap: () => setState(() => _scenario = scenario),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: 'Lanjut',
          onPressed: _scenario == null ? null : () => _goTo(_Step.form),
        ),
      ],
    );
  }


  Widget _buildFormStep() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          DemoBanner(message: 'Skenario terpilih: ${_scenario?.label ?? '-'}'),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              children: [
                TextFormField(
                  controller: _deviceIdController,
                  decoration: const InputDecoration(labelText: 'Device ID'),
                  textInputAction: TextInputAction.next,
                  validator: DemoAnalyzeRequest.validateDeviceId,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _blockIdController,
                  decoration: const InputDecoration(
                    labelText: 'Block ID',
                    hintText: 'contoh: BLK-DEMO-001',
                  ),
                  textInputAction: TextInputAction.next,
                  validator: DemoAnalyzeRequest.validateBlockId,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _treeController,
                  decoration: const InputDecoration(
                    labelText: 'Nomor pohon',
                    hintText: 'contoh: 142',
                  ),
                  keyboardType: TextInputType.number,
                  validator: DemoAnalyzeRequest.validateTreeNumber,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Nilai sensor pada payload adalah fixture simulasi, bukan pengukuran lapangan.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Lihat payload', onPressed: _buildRequest),
        ],
      ),
    );
  }


  Widget _buildPreviewStep(InspectionState state) {
    final request = _request;
    if (request == null) {
      return const SizedBox.shrink();
    }

    final pretty = const JsonEncoder.withIndent('  ').convert(request.toJson());
    final endpointLabel = context.watch<DeviceCubit>().state.endpointLabel;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        const DemoBanner(
          message: 'Periksa payload sebelum dikirim. Nilai telemetry adalah fixture simulasi.',
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: SelectableText(
            pretty,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Endpoint: $endpointLabel',
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.phase == InspectionPhase.failure) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pengiriman gagal',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  state.errorMessage ?? 'Terjadi kesalahan yang tidak dikenali.',
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Perangkat tidak mengembalikan hasil. Simulasi lokal hanya berjalan bila Anda memilihnya.',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Coba lagi (request ID sama)', onPressed: _send),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _runLocalSimulation,
              child: const Text('Lanjutkan dengan simulasi lokal'),
            ),
          ),
        ] else if (state.isBusy)
          const LoadingIndicator(label: 'Mengirim payload ke UNO Q...')
        else
          AppButton(label: 'Kirim ke UNO Q', onPressed: _send),
      ],
    );
  }
}

