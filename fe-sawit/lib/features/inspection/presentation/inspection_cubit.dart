import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/endpoint_config.dart';
import '../data/demo_analysis_api.dart';
import '../data/inspection_repository.dart';
import '../models/demo_analyze_request.dart';
import '../models/local_simulation.dart';
import '../models/processing_source.dart';
import 'inspection_state.dart';

/// Drives one inspection at a time. Never invents a result: a local fallback
/// only runs when the caller explicitly asks for it.
class InspectionCubit extends Cubit<InspectionState> {
  InspectionCubit({required InspectionRepository repository, required DemoAnalysisApi Function(EndpointConfig) apiFactory})
      : _repository = repository,
        _apiFactory = apiFactory,
        super(const InspectionState());

  final InspectionRepository _repository;
  final DemoAnalysisApi Function(EndpointConfig endpoint) _apiFactory;

  Future<void> submit(DemoAnalyzeRequest request, {required EndpointConfig? endpoint}) async {
    if (state.isBusy) {
      return; // double-tap guard
    }

    emit(InspectionState(phase: InspectionPhase.validating, request: request));
    if (endpoint == null || !endpoint.isConfigured) {
      _fail(request, 'Endpoint UNO Q belum dikonfigurasi. Atur IP dan port di Pengaturan Perangkat.');
      return;
    }

    emit(InspectionState(phase: InspectionPhase.sending, request: request));

    final DemoAnalysisResult result;
    try {
      result = await _apiFactory(endpoint).analyze(request.toJson());
    } on ApiException catch (error) {
      _fail(request, error.toString());
      return;
    } on FormatException catch (error) {
      _fail(request, 'Respons perangkat tidak valid: ${error.message}');
      return;
    }

    final timestamp = DateTime.now();
    try {
      await _repository.save(
        result.toRecord(
          deviceId: request.deviceId,
          blockId: request.blockId,
          treeNumber: request.treeNumber,
          scenario: request.scenario,
          processingSource: ProcessingSource.unoQ,
          timestamp: timestamp,
        ),
      );
    } catch (_) {
      _fail(request, 'Hasil diterima tetapi gagal disimpan ke riwayat lokal.');
      return;
    }

    if (isClosed) {
      return;
    }
    emit(
      InspectionState(
        phase: InspectionPhase.success,
        request: request,
        result: result,
        source: ProcessingSource.unoQ,
        resultTimestamp: timestamp,
      ),
    );
  }

  /// Explicit user choice after a device failure. Source stays LOCAL_SIMULATION.
  Future<void> runLocalFallback(DemoAnalyzeRequest request) async {
    if (state.isBusy) {
      return;
    }
    emit(InspectionState(phase: InspectionPhase.validating, request: request));

    final DemoAnalysisResult result;
    try {
      result = LocalSimulation.run(request);
    } on FormatException catch (error) {
      _fail(request, 'Fixture simulasi lokal tidak valid: ${error.message}');
      return;
    }

    final timestamp = DateTime.now();
    try {
      await _repository.save(
        result.toRecord(
          deviceId: request.deviceId,
          blockId: request.blockId,
          treeNumber: request.treeNumber,
          scenario: request.scenario,
          processingSource: ProcessingSource.localSimulation,
          timestamp: timestamp,
        ),
      );
    } catch (_) {
      _fail(request, 'Hasil simulasi lokal gagal disimpan ke riwayat.');
      return;
    }

    if (isClosed) {
      return;
    }
    emit(
      InspectionState(
        phase: InspectionPhase.localFallback,
        request: request,
        result: result,
        source: ProcessingSource.localSimulation,
        resultTimestamp: timestamp,
      ),
    );
  }

  void reset() => emit(const InspectionState());

  void _fail(DemoAnalyzeRequest request, String message) {
    if (isClosed) {
      return;
    }
    emit(
      InspectionState(
        phase: InspectionPhase.failure,
        request: request,
        errorMessage: message,
      ),
    );
  }
}
