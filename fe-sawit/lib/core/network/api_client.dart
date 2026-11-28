import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Failure that the UI can show as-is. Never contains device internals.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      statusCode == null ? message : '$message (HTTP $statusCode)';
}

/// Dio factory plus error mapping for the demo endpoint.
class ApiClient {
  const ApiClient._();

  static Dio create({required String baseUrl}) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        sendTimeout: AppConfig.sendTimeout,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: const {'Accept': 'application/json'},
      ),
    );
  }

  /// Maps transport and HTTP failures to a single message the presenter
  /// can act on: what failed and what to check.
  static ApiException toApiException(DioException error) {
    final statusCode = error.response?.statusCode;
    final body = error.response?.data;
    final errorCode = body is Map ? body['error_code'] as String? : null;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          'Waktu koneksi ke perangkat habis. Periksa jaringan demo dan alamat UNO Q.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          'Tidak dapat menghubungi perangkat. Pastikan ponsel terhubung ke Wi-Fi hotspot/LAN UNO Q.',
        );
      case DioExceptionType.badResponse:
        if (statusCode == 503) {
          return const ApiException(
            'Bridge UNO Q atau processor demo sedang tidak tersedia.',
            statusCode: 503,
          );
        }
        if (statusCode == 400) {
          return ApiException(
            'Payload ditolak perangkat${errorCode == null ? '' : ' ($errorCode)'}.',
            statusCode: 400,
          );
        }
        return ApiException(
          'Perangkat mengembalikan respons gagal${statusCode == null ? '' : ' HTTP $statusCode'}.',
          statusCode: statusCode,
        );
      case DioExceptionType.cancel:
        return const ApiException('Permintaan dibatalkan.');
      case DioExceptionType.badCertificate:
        return const ApiException('Sertifikat TLS perangkat tidak valid.');
      case DioExceptionType.unknown:
        return const ApiException(
          'Terjadi kesalahan jaringan yang tidak dikenali.',
        );
    }
  }
}
