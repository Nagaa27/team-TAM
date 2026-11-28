import '../models/demo_analysis_result.dart';
import '../models/demo_analyze_request.dart';
import '../models/processing_source.dart';

/// Steps of one demo inspection. `processing` is recorded by the device, so the
/// app only knows validating, sending and the outcome.
enum InspectionPhase {
  idle,
  validating,
  sending,
  success,
  failure,
  localFallback,
}

class InspectionState {
  const InspectionState({
    this.phase = InspectionPhase.idle,
    this.request,
    this.result,
    this.source,
    this.errorMessage,
    this.resultTimestamp,
  });

  final InspectionPhase phase;

  /// Kept so a retry reuses the same request id, per PRD.
  final DemoAnalyzeRequest? request;
  final DemoAnalysisResult? result;
  final ProcessingSource? source;
  final String? errorMessage;
  final DateTime? resultTimestamp;

  bool get isBusy =>
      phase == InspectionPhase.validating || phase == InspectionPhase.sending;
  bool get hasResult => result != null;
}
