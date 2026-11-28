import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_palm_oil/core/network/api_client.dart';
import 'package:smart_palm_oil/features/device/data/backend_health_api.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

Dio buildDio(ResponseBody Function(RequestOptions) handler) {
  final dio = Dio(BaseOptions(baseUrl: 'http://192.168.1.10:3000'));
  dio.httpClientAdapter = _FakeAdapter(handler);
  return dio;
}

ResponseBody okBody(Map<String, dynamic> body) => ResponseBody.fromString(
  jsonEncode(body),
  200,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  test('reads uno_q_status from GET /api/health', () async {
    RequestOptions? captured;
    final api = BackendHealthApi(
      buildDio((options) {
        captured = options;
        return okBody({
          'status': 'ok',
          'mode': 'DEMO',
          'service': 'backend-system-bridge',
          'uno_q_status': 'ok',
        });
      }),
    );

    final health = await api.check();

    expect(captured!.uri.path, '/api/health');
    expect(health.backendReachable, isTrue);
    expect(health.unoQReady, isTrue);
  });

  test('reports uno Q unavailable without throwing', () async {
    final api = BackendHealthApi(
      buildDio(
        (options) => okBody({
          'status': 'ok',
          'uno_q_status': 'unavailable',
        }),
      ),
    );

    final health = await api.check();

    expect(health.backendReachable, isTrue);
    expect(health.unoQReady, isFalse);
  });

  test('maps an unreachable backend to ApiException', () async {
    final api = BackendHealthApi(
      buildDio(
        (options) => throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      ),
    );

    await expectLater(api.check(), throwsA(isA<ApiException>()));
  });
}
