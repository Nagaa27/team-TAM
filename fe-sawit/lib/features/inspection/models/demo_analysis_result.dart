import 'dart:convert';

import '../../../core/constants/analysis_scenario.dart';
import 'inspection_record.dart';
import 'processing_source.dart';

/// Validated body of `POST /api/demo/analyze`.
///
/// The contract is not final yet, so the parser accepts both field names PRD
/// and bridge use today (`primary_condition` / `primary_disease`). Anything
/// else that is missing or contradicts the demo mode is rejected, never
/// guessed.
class DemoAnalysisResult {
  const DemoAnalysisResult({
    required this.status,
    required this.mode,
    required this.requestId,
    required this.processedBy,
    required this.latencyMs,
    required this.primaryCondition,
    required this.confidence,
    required this.severityLevel,
    required this.severityLabel,
    required this.evidence,
    required this.recommendedAction,
    required this.disclaimer,
    required this.raw,
  });

  final String status;
  final String mode;
  final String requestId;
  final String processedBy;
  final int? latencyMs;

  /// Null for a sensor fault response that carries `diagnosis: null`.
  final String? primaryCondition;
  final double? confidence;
  final int? severityLevel;
  final String? severityLabel;

  /// Shapes differ between PRD (objects) and bridge (strings), so it is kept as
  /// received until the UI decides how to render it.
  final List<dynamic> evidence;
  final dynamic recommendedAction;
  final String? disclaimer;
  final Map<String, dynamic> raw;

  factory DemoAnalysisResult.fromResponse(
    Map<String, dynamic> json, {
    required String expectedRequestId,
  }) {
    if (json['mode'] != 'DEMO') {
      throw const FormatException('Respons bukan mode DEMO.');
    }
    if (json['request_id'] != expectedRequestId) {
      throw const FormatException(
        'request_id respons tidak cocok dengan permintaan.',
      );
    }

    final diagnosis = json['diagnosis'];
    final diagnosisMap = diagnosis is Map<String, dynamic> ? diagnosis : null;

    return DemoAnalysisResult(
      status: json['status'] as String? ?? 'unknown',
      mode: json['mode'] as String,
      requestId: json['request_id'] as String,
      processedBy: json['processed_by'] as String? ?? 'UNKNOWN',
      latencyMs: json['latency_ms'] as int?,
      primaryCondition:
          diagnosisMap?['primary_condition'] as String? ??
          diagnosisMap?['primary_disease'] as String?,
      confidence: (diagnosisMap?['confidence'] as num?)?.toDouble(),
      severityLevel: diagnosisMap?['severity_level'] as int?,
      severityLabel: diagnosisMap?['severity_label'] as String?,
      evidence: json['evidence'] as List<dynamic>? ?? const [],
      recommendedAction: json['recommended_action'],
      disclaimer: json['disclaimer'] as String?,
      raw: json,
    );
  }

  /// Converts the stored row. The caller decides the processing source; UNO Q
  /// and local fallback results must never share a record.
  InspectionRecord toRecord({
    required String deviceId,
    required String blockId,
    required int treeNumber,
    required AnalysisScenario scenario,
    required ProcessingSource processingSource,
    required DateTime timestamp,
  }) {
    return InspectionRecord(
      requestId: requestId,
      deviceId: deviceId,
      blockId: blockId,
      treeNumber: treeNumber,
      scenario: scenario.code,
      resultStatus: status,
      diagnosis: primaryCondition,
      confidence: confidence,
      severityLevel: severityLevel,
      processedBy: processedBy,
      latencyMs: latencyMs,
      inspectionTimestamp: timestamp,
      responseJson: jsonEncode(raw),
      processingSource: processingSource,
    );
  }
}
