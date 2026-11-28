import '../models/device_connection_status.dart';
import '../models/device_settings.dart';

/// State of the demo connection.
///
/// `connected` is never set here: no health-check endpoint has been agreed with
/// the UNO Q developer, so nothing can prove the device is reachable yet.
class DeviceState {
  const DeviceState({
    this.settings,
    this.status = DeviceConnectionStatus.notConfigured,
  });

  final DeviceSettings? settings;
  final DeviceConnectionStatus status;

  String get endpointLabel => settings?.endpointLabel ?? 'Belum dikonfigurasi';

  String? get deviceId => settings?.deviceId;
}
