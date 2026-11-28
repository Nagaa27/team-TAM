import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/endpoint_config.dart';

/// Result of `GET /api/health` on `backend-system`.
class BackendHealth {
  const BackendHealth({
    required this.backendReachable,
    required this.unoQStatus,
  });

  final bool backendReachable;

  /// `ok` or `unavailable`, as reported by the backend.
  final String unoQStatus;

  bool get unoQReady => unoQStatus == 'ok';
}

class BackendHealthApi {
  BackendHealthApi(this._dio);

  final Dio _dio;

  static const healthPath = '/api/health';

  Future<BackendHealth> check() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(healthPath);
      final data = response.data ?? const <String, dynamic>{};
      return BackendHealth(
        backendReachable: true,
        unoQStatus: data['uno_q_status'] as String? ?? 'unknown',
      );
    } on DioException catch (error) {
      throw ApiClient.toApiException(error);
    }
  }
}
