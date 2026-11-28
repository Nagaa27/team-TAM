import '../models/device_connection_status.dart';
import '../models/device_settings.dart';

/// State of the demo connection.
///
/// `connected` only comes from a successful health check against the documented
/// backend endpoint, never from Wi-Fi presence alone.
class DeviceState {
  const DeviceState({
    this.settings,
    this.status = DeviceConnectionStatus.notConfigured,
    this.note,
  });

  final DeviceSettings? settings;
  final DeviceConnectionStatus status;

  /// Short, human readable result of the last health check.
  final String? note;

  String get endpointLabel => settings?.endpointLabel ?? 'Belum dikonfigurasi';

  String? get deviceId => settings?.deviceId;
}
