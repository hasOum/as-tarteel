import 'package:material_ui/material_ui.dart';

import 'models/models.dart';

class AppColors {
  /// The app's blue: bars, cards and buttons. Text on it is [onBlue], because white is too faint there.
  static const blue = Color(0xFF7A94EB);
  static const onBlue = Color(0xFF0F1B40);
  static const onBlueMuted = Color(0xD90F1B40);
  static const onBlueFaint = Color(0x800F1B40);
  static const onBlueLine = Color(0x330F1B40);
  /// The empty part of gold bars and rings on [blue], dark so the gold stands out.
  static const onBlueTrack = Color(0xFF22306B);
  /// A darker shade of [blue] for text and icons on light pages.
  static const deep = Color(0xFF3F56B0);
  static const gold = Color(0xFFC9A227);
  /// The bright end of gold gradients.
  static const goldLight = Color(0xFFF2D27A);
  static const onGold = Color(0xFF141C2B);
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
    colors: [Color(0xFF8FA5F1), AppColors.blue, Color(0xFF6F8AE6)],
  );
  static const bar = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [Color(0xFF8FA5F1), AppColors.blue, Color(0xFF6F8AE6)],
  );
  static const gold = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [AppColors.gold, AppColors.goldLight],
  );

  static LinearGradient page(Brightness b) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: b == Brightness.dark ? const [Color(0xFF141A30), Color(0xFF090C17)] : const [Color(0xFFF8F9FE), Color(0xFFDDE4FB)],
      );

  /// Behind the bottom navigation bar.
  static LinearGradient nav(Brightness b) => LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: b == Brightness.dark ? const [Color(0xFF1D2747), Color(0xFF0F1428)] : const [Color(0xFFDDE4FB), Color(0xFFF6EFD6)],
      );

  /// [c] running to a darker shade of itself, so white or black text on it stays readable.
  static LinearGradient shade(Color c) => LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [c, Color.lerp(c, Colors.black, .22)!],
      );

  /// Behind buttons and counters, with [AppColors.onBlue] on it.
  static const solid = deep;
}

const _buttonRadius = BorderRadius.all(Radius.circular(14));

/// Paints a filled button with [gradient]. Disabled buttons keep their plain grey.
ButtonLayerBuilder _buttonGradient(Gradient gradient) => (context, states, child) =>
    states.contains(WidgetState.disabled) ? child! : Ink(decoration: BoxDecoration(gradient: gradient, borderRadius: _buttonRadius), child: child);

/// A filled button in [color] instead of the theme's blue.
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
    primary: dark ? AppColors.blue : AppColors.deep,
    onPrimary: dark ? AppColors.onBlue : Colors.white,
    secondary: AppColors.gold,
    secondaryContainer: dark ? const Color(0xFF333F6E) : const Color(0xFFD6DFFB),
    onSecondaryContainer: dark ? const Color(0xFFDFE6FD) : const Color(0xFF22306B),
    surface: dark ? const Color(0xFF0D1120) : const Color(0xFFF5F7FD),
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true, fontFamily: 'Plex', brightness: b);
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    cardTheme: CardThemeData(
      color: dark ? const Color(0xFF161C31) : Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: dark ? const Color(0xFF2A3352) : const Color(0xFFDFE4F5)),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.blue,
      foregroundColor: AppColors.onBlue,
      centerTitle: false,
      elevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        foregroundColor: AppColors.onBlue,
        backgroundBuilder: _buttonGradient(AppGradients.solid),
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
      fillColor: dark ? const Color(0xFF161C31) : Colors.white,
    ),
  );
}
