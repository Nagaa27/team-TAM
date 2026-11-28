import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/endpoint_config.dart';
import '../data/backend_health_api.dart';
import '../data/device_settings_repository.dart';
import '../models/device_connection_status.dart';
import '../models/device_settings.dart';
import 'device_state.dart';

class DeviceCubit extends Cubit<DeviceState> {
  DeviceCubit(this._repository, this._healthFactory)
    : super(const DeviceState());

  final DeviceSettingsRepository _repository;
  final BackendHealthApi Function(EndpointConfig endpoint) _healthFactory;

  Future<void> load() async {
    final settings = await _repository.load();
    emit(
      DeviceState(
        settings: settings,
        status: settings.endpoint == null
            ? DeviceConnectionStatus.notConfigured
            : DeviceConnectionStatus.disconnected,
      ),
    );
  }

  Future<void> saveSettings(DeviceSettings settings) async {
    await _repository.save(settings);
    emit(
      DeviceState(
        settings: settings,
        status: settings.endpoint == null
            ? DeviceConnectionStatus.notConfigured
            : DeviceConnectionStatus.disconnected,
      ),
    );
  }

  /// Calls the documented `GET /api/health` on backend-system.
  Future<void> testConnection() async {
    final settings = state.settings;
    final endpoint = settings?.endpoint;

    if (endpoint == null || !endpoint.isConfigured) {
      emit(
        DeviceState(
          settings: settings,
          status: DeviceConnectionStatus.notConfigured,
          note: 'Atur host dan port backend terlebih dahulu.',
        ),
      );
      return;
    }
    if (state.status == DeviceConnectionStatus.connecting) {
      return;
    }

    emit(
      DeviceState(
        settings: settings,
        status: DeviceConnectionStatus.connecting,
      ),
    );

    try {
      final health = await _healthFactory(endpoint).check();
      emit(
        DeviceState(
          settings: settings,
          status: DeviceConnectionStatus.connected,
          note: health.unoQReady
              ? 'Backend terhubung, UNO Q siap.'
              : 'Backend terhubung, UNO Q belum tersedia.',
        ),
      );
    } on ApiException catch (error) {
      emit(
        DeviceState(
          settings: settings,
          status: DeviceConnectionStatus.connectionError,
          note: error.toString(),
        ),
      );
    }
  }
}
