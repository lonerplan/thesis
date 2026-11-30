import 'package:flutter/foundation.dart';

/// Holds the app-wide theme preference.
class AppThemeMode {
  AppThemeMode._();

  static final ValueNotifier<bool> isDarkMode = ValueNotifier(false);
}
