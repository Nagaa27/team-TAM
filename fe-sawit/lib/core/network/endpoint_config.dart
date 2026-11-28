/// Host and port of the UNO Q demo bridge.
///
/// There is deliberately no default IP or port: the bridge address is not yet
/// agreed with the UNO Q developer, so the user must enter it on the settings
/// screen.
class EndpointConfig {
  const EndpointConfig({required this.host, required this.port});

  final String host;
  final int port;

  bool get isConfigured => host.isNotEmpty && port > 0 && port <= 65535;

  String get baseUrl => 'http://$host:$port';

  static String? validateHost(String value) {
    final host = value.trim();
    if (host.isEmpty) {
      return 'Alamat IP atau hostname wajib diisi.';
    }
    if (host.contains(RegExp(r'\s'))) {
      return 'Alamat tidak boleh mengandung spasi.';
    }
    if (host.contains('://') || host.contains('/') || host.contains(':')) {
      return 'Isi host saja, tanpa http:// maupun port.';
    }
    return null;
  }

  static String? validatePort(String value) {
    final port = int.tryParse(value.trim());
    if (port == null) {
      return 'Port harus berupa angka.';
    }
    if (port < 1 || port > 65535) {
      return 'Port harus di antara 1 dan 65535.';
    }
    return null;
  }
}
