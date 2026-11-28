import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/network/endpoint_config.dart';
import '../models/device_settings.dart';

/// SharedPreferencesAsync storage: no blocking platform call on startup.
class DeviceSettingsRepository {
  DeviceSettingsRepository([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  static const _deviceIdKey = 'device_id';
  static const _hostKey = 'uno_q_host';
  static const _portKey = 'uno_q_port';

  Future<DeviceSettings> load() async {
    final deviceId =
        await _preferences.getString(_deviceIdKey) ??
        AppConstants.defaultDeviceId;
    final host = await _preferences.getString(_hostKey) ?? '';
    final port = int.tryParse(await _preferences.getString(_portKey) ?? '');

    return DeviceSettings(
      deviceId: deviceId,
      endpoint: (host.isEmpty || port == null)
          ? null
          : EndpointConfig(host: host, port: port),
    );
  }

  Future<void> save(DeviceSettings settings) async {
    await _preferences.setString(_deviceIdKey, settings.deviceId);
    final endpoint = settings.endpoint;
    if (endpoint == null) {
      await _preferences.remove(_hostKey);
      await _preferences.remove(_portKey);
      return;
    }
    await _preferences.setString(_hostKey, endpoint.host);
    await _preferences.setString(_portKey, endpoint.port.toString());
  }
}
