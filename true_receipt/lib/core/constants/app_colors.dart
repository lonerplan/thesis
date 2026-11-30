import 'package:flutter/material.dart';

import '../theme/app_theme_mode.dart';

/// Defines the centralized brand and UI colors used across the application.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF155EEF);
  static const Color secondary = Color(0xFF2563EB);

  static bool get _darkModeEnabled => AppThemeMode.isDarkMode.value;

  static Color get background =>
      _darkModeEnabled ? Colors.black : const Color(0xFFF7F9FC);
  static Color get surface =>
      _darkModeEnabled ? const Color(0xFF121212) : const Color(0xFFFFFFFF);
  static Color get mainText =>
      _darkModeEnabled ? const Color(0xFFF2F4F7) : const Color(0xFF101828);
  static Color get secondaryText =>
      _darkModeEnabled ? const Color(0xFF98A2B3) : const Color(0xFF667085);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFDC2626);
  static Color get border =>
      _darkModeEnabled ? const Color(0xFF344054) : const Color(0xFFEAECF0);
  static Color get muted =>
      _darkModeEnabled ? const Color(0xFF344054) : const Color(0xFFE5E7EB);
}
