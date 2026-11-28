import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/demo_analysis_result.dart';

/// Client for the team's `backend-system` bridge.
///
/// Endpoint is the documented contract (`backend-system/FLUTTER_INTEGRATION.md`):
/// `POST /api/inspections/analyze`. The base URL always comes from the user's
/// device settings.
class DemoAnalysisApi {
  DemoAnalysisApi(this._dio);

  final Dio _dio;

  static const analyzePath = '/api/inspections/analyze';

  Future<DemoAnalysisResult> analyze(Map<String, dynamic> payload) async {
    final requestId = payload['request_id'];
    if (requestId is! String || requestId.isEmpty) {
      throw ArgumentError('Payload wajib memiliki request_id.');
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        analyzePath,
        data: payload,
      );
      final data = response.data;
      if (data == null) {
        throw const FormatException('Respons perangkat kosong.');
      }
      return DemoAnalysisResult.fromResponse(
        data,
        expectedRequestId: requestId,
      );
    } on DioException catch (error) {
      throw ApiClient.toApiException(error);
    }
  }
}
