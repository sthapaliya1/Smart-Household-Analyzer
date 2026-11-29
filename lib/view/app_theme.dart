import 'package:flutter/material.dart';

// The theme currently shown. SessionController sets it from the signed-in
// account's saved settings in Firestore and resets it on sign out.
// To change it, call sessionController.toggleDarkMode() so it is saved.
final ValueNotifier<bool> darkModeNotifier = ValueNotifier<bool>(false);

const Color _ecoGreen = Color(0xFF09510A);

final ThemeData lightTheme = ThemeData(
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

// Colors that switch between light and dark mode. In light mode each one
// returns the color the screens used before dark mode was added.
extension AppColors on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  // Page and app bar background.
  Color get backgroundColor =>
      isDarkMode ? const Color(0xFF121212) : Colors.white;

  // Card and panel background.
  Color get cardColor => isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;

  // Card outline.
  Color get borderColor => isDarkMode ? Colors.white38 : Colors.black;

  // Main text color where the screens forced black text.
  Color get textColor => isDarkMode ? Colors.white : Colors.black;

  // Secondary text where the screens used black87.
  Color get softTextColor => isDarkMode ? Colors.white70 : Colors.black87;

  // The EcoPulse green, lightened in dark mode so it stays readable.
  Color get ecoGreenColor => isDarkMode ? const Color(0xFF81C784) : _ecoGreen;

  // Navy heading color, lightened in dark mode.
  Color get navyColor =>
      isDarkMode ? const Color(0xFF9DB8E8) : const Color(0xFF203D70);

  // Link blue, lightened in dark mode.
  Color get linkBlueColor =>
      isDarkMode ? const Color(0xFF8FB0EC) : const Color(0xFF416DBA);

  // Picks [light] or [dark] for one-off tinted panels.
  Color themed(Color light, Color dark) => isDarkMode ? dark : light;
}
