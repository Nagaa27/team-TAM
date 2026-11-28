import '../../../core/constants/analysis_scenario.dart';
import '../../../core/constants/app_constants.dart';
import 'demo_analysis_result.dart';
import 'demo_analyze_request.dart';

/// Deterministic local fallback for the presentation when UNO Q is unavailable.
///
/// It never pretends to be a device response: `processed_by` is
/// `LOCAL_SIMULATION` and `latency_ms` stays null because nothing was measured.
class LocalSimulation {
  const LocalSimulation._();

  static DemoAnalysisResult run(DemoAnalyzeRequest request) {
    return DemoAnalysisResult.fromResponse(
      responseJson(request),
      expectedRequestId: request.requestId,
    );
  }

  /// Same shape as the demo contract so one UI and one DB path serve both.
  static Map<String, dynamic> responseJson(DemoAnalyzeRequest request) {
    final scenario = request.scenario;
    final isFault = scenario.isSensorFault;

    return {
      'status': isFault ? 'hardware_fault' : 'success',
      'mode': 'DEMO',
      'request_id': request.requestId,
      'processed_by': 'LOCAL_SIMULATION',
      'latency_ms': null,
      'diagnosis': isFault
          ? null
          : {
              'primary_condition': _condition[scenario],
              'confidence': _confidence[scenario],
              'severity_level': _severity[scenario],
              'severity_label': _severityLabel[scenario],
            },
      'evidence': isFault
          ? const [
              'Simulasi: sensor dinyatakan terputus',
              'Tidak ada confidence penyakit yang dihitung',
            ]
          : [
              'Fixture simulasi ${scenario.code}',
              'Nilai telemetry adalah data presentasi, bukan pengukuran sensor',
            ],
      'recommended_action': isFault
          ? 'Demo: periksa koneksi dan kalibrasi sensor'
          : 'Demo: tandai pohon untuk pemeriksaan visual agronomis',
      'disclaimer': AppConstants.demoDisclaimer,
    };
  }

  static const _condition = {
    AnalysisScenario.healthy: 'HEALTHY',
    AnalysisScenario.ganodermaRisk: 'GANODERMA_RISK',
    AnalysisScenario.leafSpot: 'LEAF_SPOT',
    AnalysisScenario.nutrientDeficiency: 'NUTRIENT_DEFICIENCY',
  };

  static const _confidence = {
    AnalysisScenario.healthy: 0.95,
    AnalysisScenario.ganodermaRisk: 0.91,
    AnalysisScenario.leafSpot: 0.89,
    AnalysisScenario.nutrientDeficiency: 0.87,
  };

  static const _severity = {
    AnalysisScenario.healthy: 0,
    AnalysisScenario.ganodermaRisk: 2,
    AnalysisScenario.leafSpot: 2,
    AnalysisScenario.nutrientDeficiency: 1,
  };

  static const _severityLabel = {
    AnalysisScenario.healthy: 'HEALTHY_SIMULATION',
    AnalysisScenario.ganodermaRisk: 'HIGH_RISK_SIMULATION',
    AnalysisScenario.leafSpot: 'HIGH_RISK_SIMULATION',
    AnalysisScenario.nutrientDeficiency: 'MILD_RISK_SIMULATION',
  };
}
