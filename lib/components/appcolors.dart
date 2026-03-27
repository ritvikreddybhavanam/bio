import 'package:flutter/material.dart';

class AppColors {
  static const light = _LightColors();
  static const dark = _DarkColors();
}

class _LightColors {
  const _LightColors();

  final Color primaryGreen = const Color(0xFF14AE5C);
  final Color primaryBlue = const Color(0xFF2482F2);
  final Color textField = const Color(0xFF9E9292);
  final Color forgotPassword = const Color(0xFF6D6868);
  final Color buttonName = const Color(0xFF000000);
  final Color background = const Color(0xFFFFFFFF);
}

class _DarkColors {
  const _DarkColors();

  final Color primaryGreen = const Color(0xFF1ED760);
  final Color primaryBlue = const Color(0xFF4D9FFF);
  final Color textField = const Color(0xFFB0B0B0);
  final Color forgotPassword = const Color(0xFFA0A0A0);
  final Color buttonName = const Color(0xFFFFFFFF);
  final Color background = const Color(0xFF121212);
}

class ThemeController extends ChangeNotifier {
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  // get current color set
  _LightColors get light => AppColors.light;
  _DarkColors get dark => AppColors.dark;

  // return correct colors based on mode
  dynamic get colors => _isDarkMode ? dark : light;

  // toggle function
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}
