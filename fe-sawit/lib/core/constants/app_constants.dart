/// App-wide text that must never drift between screens.
///
/// Every result in this app is a deterministic demo scenario, so the demo
/// marker and the disclaimer are constants instead of per-page strings.
class AppConstants {
  const AppConstants._();

  static const appName = 'Smart Palm Oil';
  static const brandName = 'PalmGuard';
  static const appTagline =
      'Deteksi Dini Penyakit Kelapa Sawit • IoT & AI Multi-Modal';
  static const headerSubtitle = 'Demo sistem deteksi dini tanaman kelapa sawit';

  static const demoLabel = 'DEMO / SIMULATION';
  static const demoBannerMessage =
      'Semua hasil merupakan simulasi deterministik, bukan diagnosis lapangan.';

  static const demoDisclaimer =
      'Hasil ini merupakan estimasi risiko simulasi untuk kebutuhan demonstrasi. '
      'Hasil bukan diagnosis aktual, bukan hasil pengukuran sensor terverifikasi, '
      'dan tidak dapat digunakan sebagai dasar keputusan penanganan tanaman di lapangan.';

  /// Placeholder identity from the PRD; editable on the settings screen.
  static const defaultDeviceId = 'UNOQ-DEMO-001';
}
