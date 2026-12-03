import 'package:flutter/material.dart';

//Dark mode setting//
final ValueNotifier<bool> darkModeNotifier = ValueNotifier<bool>(false);

void toggleDarkMode() {
  darkModeNotifier.value = !darkModeNotifier.value;
}

const Color _ecoGreen = Color(0xFF09510A);

final ThemeData lightTheme = ThemeData( // basic light mode
  colorScheme: ColorScheme.fromSeed(seedColor: _ecoGreen),
  scaffoldBackgroundColor: Colors.white,
);

final ThemeData darkTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: _ecoGreen,
    brightness: Brightness.dark,
  ),
  scaffoldBackgroundColor: const Color(0xFF121212),
);

extension AppColors on BuildContext { //dark mode extension colors
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  Color get backgroundColor =>
      isDarkMode ? const Color(0xFF121211) : Colors.white;

  Color get cardColor => isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
  Color get borderColor => isDarkMode ? Colors.white38 : Colors.black;
  Color get textColor => isDarkMode ? Colors.white : Colors.black;
  Color get softTextColor => isDarkMode ? Colors.white70 : Colors.black87;
  Color get ecoGreenColor => isDarkMode ? const Color(0xFF81C784) : _ecoGreen;
  Color get navyColor =>
      isDarkMode ? const Color(0xFF9DB8E8) : const Color(0xFF203D70);
  Color get linkBlueColor =>
      isDarkMode ? const Color(0xFF8FB0EC) : const Color(0xFF416DBA);

  Color themed(Color light, Color dark) => isDarkMode ? dark : light;
}
