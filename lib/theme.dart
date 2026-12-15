import 'package:material_ui/material_ui.dart';

import 'models/models.dart';

class AppColors {
  static const deep = Color(0xFF0F4D3A);
  static const deepNight = Color(0xFF1D6B52);
  static const gold = Color(0xFFC9A227);
  static const green = Color(0xFF2E8B57);
  static const yellow = Color(0xFFD9A514);
  static const red = Color(0xFFD0453A);

  static Color of(PageColor c) => switch (c) {
        PageColor.green => green,
        PageColor.yellow => yellow,
        PageColor.red => red,
        PageColor.none => Colors.transparent,
      };

  static Color onColor(PageColor c) => c == PageColor.yellow ? const Color(0xFF1A1405) : Colors.white;
}

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.deep,
    brightness: b,
    primary: dark ? const Color(0xFF7FD1AE) : AppColors.deep,
    secondary: AppColors.gold,
    surface: dark ? const Color(0xFF0B1612) : const Color(0xFFF4F7F5),
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true, fontFamily: 'Plex', brightness: b);
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    cardTheme: CardThemeData(
      color: dark ? const Color(0xFF13221C) : Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: dark ? const Color(0xFF24362E) : const Color(0xFFDDE7E1)),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.deep,
      foregroundColor: Colors.white,
      centerTitle: false,
      elevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: 'Plex', fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      filled: true,
      fillColor: dark ? const Color(0xFF13221C) : Colors.white,
    ),
  );
}
