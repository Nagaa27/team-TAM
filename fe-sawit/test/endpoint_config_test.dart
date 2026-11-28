import 'package:flutter_test/flutter_test.dart';
import 'package:smart_palm_oil/core/network/endpoint_config.dart';

void main() {
  group('EndpointConfig', () {
    test('builds the base URL from host and port', () {
      const config = EndpointConfig(host: '192.168.4.1', port: 8080);

      expect(config.isConfigured, isTrue);
      expect(config.baseUrl, 'http://192.168.4.1:8080');
    });

    test('rejects a host that already contains a scheme or port', () {
      expect(EndpointConfig.validateHost(''), isNotNull);
      expect(EndpointConfig.validateHost('http://192.168.4.1'), isNotNull);
      expect(EndpointConfig.validateHost('192.168.4.1:8080'), isNotNull);
      expect(EndpointConfig.validateHost('192.168.4.1'), isNull);
    });

    test('rejects ports outside 1..65535', () {
      expect(EndpointConfig.validatePort('0'), isNotNull);
      expect(EndpointConfig.validatePort('65536'), isNotNull);
      expect(EndpointConfig.validatePort('abc'), isNotNull);
      expect(EndpointConfig.validatePort('8080'), isNull);
    });
  });
}
