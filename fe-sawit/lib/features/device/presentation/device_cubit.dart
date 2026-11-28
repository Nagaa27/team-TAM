import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/device_settings_repository.dart';
import '../models/device_connection_status.dart';
import '../models/device_settings.dart';
import 'device_state.dart';

class DeviceCubit extends Cubit<DeviceState> {
  DeviceCubit(this._repository) : super(const DeviceState());

  final DeviceSettingsRepository _repository;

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
}
