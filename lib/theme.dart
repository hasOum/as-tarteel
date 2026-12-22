import 'package:material_ui/material_ui.dart';

import 'models/models.dart';

class AppColors {
  static const deep = Color(0xFF0F4D3A);
  static const gold = Color(0xFFC9A227);
  /// Gold for text and icons on the green gradient, light enough to read on its brightest part.
  static const goldLight = Color(0xFFF2D27A);
  static const onGold = Color(0xFF14231D);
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

/// The app's gradients. Directional, so they mirror in Arabic.
class AppGradients {
  static const deep = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFF17674D), AppColors.deep, Color(0xFF07323A)],
  );
  static const bar = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [Color(0xFF17674D), AppColors.deep, Color(0xFF07323A)],
  );
  static const gold = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [AppColors.gold, AppColors.goldLight],
  );

  static LinearGradient page(Brightness b) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: b == Brightness.dark ? const [Color(0xFF10231C), Color(0xFF08110F)] : const [Color(0xFFF8FAF6), Color(0xFFDDEDE5)],
      );

  /// Behind the bottom navigation bar.
  static LinearGradient nav(Brightness b) => LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: b == Brightness.dark ? const [Color(0xFF173A2D), Color(0xFF0C2226)] : const [Color(0xFFDDF0E6), Color(0xFFF6EFD6)],
      );

  /// [c] running to a darker shade of itself, so white or black text on it stays readable.
  static LinearGradient shade(Color c) => LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [c, Color.lerp(c, Colors.black, .22)!],
      );

  /// Behind buttons and counters in the theme's main colour.
  static LinearGradient solid(Brightness b, Color primary) => b == Brightness.dark ? shade(primary) : deep;
}

const _buttonRadius = BorderRadius.all(Radius.circular(14));

/// Paints a filled button with [gradient]. Disabled buttons keep their plain grey.
ButtonLayerBuilder _buttonGradient(Gradient gradient) => (context, states, child) =>
    states.contains(WidgetState.disabled) ? child! : Ink(decoration: BoxDecoration(gradient: gradient, borderRadius: _buttonRadius), child: child);

/// A filled button in [color] instead of the theme's green.
ButtonStyle filledStyle(Color color, {Color foreground = Colors.white, Gradient? gradient}) => FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: foreground,
      backgroundBuilder: _buttonGradient(gradient ?? AppGradients.shade(color)),
    );

ButtonStyle goldButtonStyle() => filledStyle(AppColors.gold, foreground: AppColors.onGold, gradient: AppGradients.gold);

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
        backgroundBuilder: _buttonGradient(AppGradients.solid(b, scheme.primary)),
        minimumSize: const Size(48, 50),
        shape: const RoundedRectangleBorder(borderRadius: _buttonRadius),
        textStyle: const TextStyle(fontFamily: 'Plex', fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 50),
        shape: const RoundedRectangleBorder(borderRadius: _buttonRadius),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      filled: true,
      fillColor: dark ? const Color(0xFF13221C) : Colors.white,
    ),
  );
}
