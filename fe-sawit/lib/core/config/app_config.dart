/// Network budget for the demo bridge (PRD target: under 2 s on demo LAN).
class AppConfig {
  const AppConfig._();

  static const connectTimeout = Duration(seconds: 5);
  static const receiveTimeout = Duration(seconds: 10);
  static const sendTimeout = Duration(seconds: 10);
}
