/// Connection state for the UNO Q bridge.
///
/// Wi-Fi presence is not proof of a reachable device: `connected` may only be
/// set after an endpoint the UNO Q developer has agreed on answers.
enum DeviceConnectionStatus {
  notConfigured('Belum dikonfigurasi'),
  connecting('Menghubungkan'),
  connected('Terhubung'),
  disconnected('Terputus'),
  connectionError('Koneksi gagal');

  const DeviceConnectionStatus(this.label);

  final String label;
}
