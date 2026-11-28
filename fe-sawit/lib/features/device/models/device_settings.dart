import '../../../core/network/endpoint_config.dart';

/// Persisted device identity plus the (not yet agreed) bridge endpoint.
class DeviceSettings {
  const DeviceSettings({required this.deviceId, this.endpoint});

  final String deviceId;
  final EndpointConfig? endpoint;

  String get endpointLabel => endpoint?.baseUrl ?? 'Belum dikonfigurasi';
}
