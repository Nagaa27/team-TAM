import 'package:material_ui/material_ui.dart';

/// Modern AgriTech: Smart Plantation Intelligence palette.
/// Every screen pulls colors from here; no page-level hex values.
class AppColors {
  const AppColors._();

  static const primary = Color(0xFF173F35);
  static const secondary = Color(0xFF245C49);
  static const accent = Color(0xFFA5C96A);
  static const background = Color(0xFFF5F7F2);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE6EBE3);

  static const healthy = Color(0xFF299D65);
  static const warning = Color(0xFFE5A12A);
  static const risk = Color(0xFFD94B4B);
  static const unknown = Color(0xFF788493);

  /// Text tokens derived from the palette above.
  static const ink = Color(0xFF1C2A24);
  static const muted = Color(0xFF5C6B63);
}
