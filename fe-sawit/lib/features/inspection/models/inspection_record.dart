import 'processing_source.dart';

/// One row of the `inspections` table, mirroring the PRD field list.
class InspectionRecord {
  const InspectionRecord({
    this.id,
    required this.requestId,
    required this.deviceId,
    required this.blockId,
    required this.treeNumber,
    required this.scenario,
    this.simulation = true,
    required this.resultStatus,
    this.diagnosis,
    this.confidence,
    this.severityLevel,
    required this.processedBy,
    this.latencyMs,
    required this.inspectionTimestamp,
    required this.responseJson,
    required this.processingSource,
  });

  final int? id;
  final String requestId;
  final String deviceId;
  final String blockId;
  final int treeNumber;
  final String scenario;

  /// Always true for this demo; enforced by a CHECK constraint.
  final bool simulation;

  final String resultStatus;

  /// Null for SENSOR_FAULT: a fault is not a disease.
  final String? diagnosis;
  final double? confidence;
  final int? severityLevel;
  final String processedBy;
  final int? latencyMs;
  final DateTime inspectionTimestamp;
  final String responseJson;
  final ProcessingSource processingSource;

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'request_id': requestId,
      'device_id': deviceId,
      'block_id': blockId,
      'tree_number': treeNumber,
      'scenario': scenario,
      'simulation': simulation ? 1 : 0,
      'result_status': resultStatus,
      'diagnosis': diagnosis,
      'confidence': confidence,
      'severity_level': severityLevel,
      'processed_by': processedBy,
      'latency_ms': latencyMs,
      'inspection_timestamp': inspectionTimestamp.toUtc().toIso8601String(),
      'response_json': responseJson,
      'processing_source': processingSource.dbValue,
    };
  }

  factory InspectionRecord.fromMap(Map<String, Object?> map) {
    return InspectionRecord(
      id: map['id'] as int?,
      requestId: map['request_id'] as String,
      deviceId: map['device_id'] as String,
      blockId: map['block_id'] as String,
      treeNumber: map['tree_number'] as int,
      scenario: map['scenario'] as String,
      simulation: (map['simulation'] as int) == 1,
      resultStatus: map['result_status'] as String,
      diagnosis: map['diagnosis'] as String?,
      confidence: (map['confidence'] as num?)?.toDouble(),
      severityLevel: map['severity_level'] as int?,
      processedBy: map['processed_by'] as String,
      latencyMs: map['latency_ms'] as int?,
      inspectionTimestamp: DateTime.parse(
        map['inspection_timestamp'] as String,
      ),
      responseJson: map['response_json'] as String,
      processingSource: ProcessingSource.fromDb(
        map['processing_source'] as String,
      ),
    );
  }
}
