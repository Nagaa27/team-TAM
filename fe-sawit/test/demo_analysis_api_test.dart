import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_palm_oil/core/network/api_client.dart';
import 'package:smart_palm_oil/features/inspection/data/demo_analysis_api.dart';
import 'package:smart_palm_oil/features/inspection/models/demo_analyze_request.dart';
import 'package:smart_palm_oil/core/constants/analysis_scenario.dart';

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

DemoAnalysisApi buildApi(ResponseBody Function(RequestOptions) handler) {
  final dio = Dio(BaseOptions(baseUrl: 'http://192.168.4.1:8080'));
  dio.httpClientAdapter = _FakeAdapter(handler);
  return DemoAnalysisApi(dio);
}

DemoAnalyzeRequest buildRequest() => DemoAnalyzeRequest.create(
      deviceId: 'UNOQ-DEMO-001',
      blockId: 'BLK-A01',
      treeNumber: 42,
      scenario: AnalysisScenario.ganodermaRisk,
    );

ResponseBody ok(Map<String, dynamic> body, [int statusCode = 200]) =>
    ResponseBody.fromString(jsonEncode(body), statusCode, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });

Map<String, dynamic> successBody(DemoAnalyzeRequest request) => {
      'status': 'success',
      'mode': 'DEMO',
      'request_id': request.requestId,
      'processed_by': 'UNO-Q-LOCAL-BRIDGE',
      'latency_ms': 25,
      'diagnosis': {
        'primary_condition': 'GANODERMA_RISK',
        'confidence': 0.91,
        'severity_level': 2,
        'severity_label': 'HIGH_RISK_SIMULATION',
      },
      'evidence': <String>[],
      'recommended_action': 'review',
      'disclaimer': 'SIMULATION ONLY.',
    };

void main() {
  test('posts to /api/demo/analyze and parses a valid response', () async {
    final request = buildRequest();
    RequestOptions? captured;

    final api = buildApi((options) {
      captured = options;
      return ok(successBody(request));
    });

    final result = await api.analyze(request.toJson());

    expect(captured!.method, 'POST');
    expect(captured!.uri.path, '/api/demo/analyze');
    expect((captured!.data as Map)['simulation'], isTrue);
    expect(result.primaryCondition, 'GANODERMA_RISK');
    expect(result.processedBy, 'UNO-Q-LOCAL-BRIDGE');
  });

  test('maps HTTP 400 to a readable ApiException', () async {
    final request = buildRequest();

    final api = buildApi(
      (options) => ok({
        'status': 'error',
        'mode': 'DEMO',
        'error_code': 'INVALID_PAYLOAD',
      }, 400),
    );

    await expectLater(
      api.analyze(request.toJson()),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 400)
            .having((e) => e.message, 'message', contains('INVALID_PAYLOAD')),
      ),
    );
  });

  test('maps HTTP 503 to the bridge unavailable message', () async {
    final request = buildRequest();

    final api = buildApi((options) => ok({'status': 'error'}, 503));

    await expectLater(
      api.analyze(request.toJson()),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 503)
            .having((e) => e.message, 'message', contains('tidak tersedia')),
      ),
    );
  });

  test('rejects a response that is not demo mode', () async {
    final request = buildRequest();
    final body = successBody(request)..['mode'] = 'LIVE';

    final api = buildApi((options) => ok(body));

    await expectLater(
      api.analyze(request.toJson()),
      throwsFormatException,
    );
  });

  test('rejects a response for another request id', () async {
    final request = buildRequest();
    final body = successBody(request)..['request_id'] = 'other-request-id';

    final api = buildApi((options) => ok(body));

    await expectLater(
      api.analyze(request.toJson()),
      throwsFormatException,
    );
  });
}
