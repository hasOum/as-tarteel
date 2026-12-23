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
  /// The primary blue: buttons (with white text), ticks, and text and icons on light pages.
  static const deep = Color(0xFF4D68BE);
  static const gold = Color(0xFFC9A227);
  /// The bright end of gold gradients.
  static const goldLight = Color(0xFFF2D27A);
  static const onGold = Color(0xFF141C2B);

  /// The page colours (green, yellow, red) are only for how well a page is known. Soft, with darker text of
  /// the same hue on them ([onColor]).
  static Color of(PageColor c, Brightness b) => switch ((c, b)) {
        (PageColor.green, Brightness.light) => const Color(0xFFD9F0DF),
        (PageColor.yellow, Brightness.light) => const Color(0xFFFFF0C2),
        (PageColor.red, Brightness.light) => const Color(0xFFF8DCDC),
        (PageColor.green, Brightness.dark) => const Color(0xFF234A33),
        (PageColor.yellow, Brightness.dark) => const Color(0xFF54431A),
        (PageColor.red, Brightness.dark) => const Color(0xFF5A2B30),
        (PageColor.none, _) => Colors.transparent,
      };

  static Color onColor(PageColor c, Brightness b) => switch ((c, b)) {
        (PageColor.green, Brightness.light) => const Color(0xFF2F6B3C),
        (PageColor.yellow, Brightness.light) => const Color(0xFF735410),
        (PageColor.red, Brightness.light) => const Color(0xFF8E3B40),
        (PageColor.green, Brightness.dark) => const Color(0xFFC4EBCE),
        (PageColor.yellow, Brightness.dark) => const Color(0xFFFFE9A8),
        (PageColor.red, Brightness.dark) => const Color(0xFFF8CFCF),
        (PageColor.none, Brightness.light) => onBlue,
        (PageColor.none, Brightness.dark) => Colors.white,
      };

  /// A stronger shade, for thin bars and small dots.
  static Color mark(PageColor c) => switch (c) {
        PageColor.green => const Color(0xFF86C796),
        PageColor.yellow => const Color(0xFFEBCB6B),
        PageColor.red => const Color(0xFFE39A9A),
        PageColor.none => Colors.transparent,
      };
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
        colors: b == Brightness.dark ? const [Color(0xFF141A30), Color(0xFF090C17)] : const [Color(0xFFF8F9FF), Color(0xFFE8EDFF)],
      );

  /// Behind the bottom navigation bar.
  static LinearGradient nav(Brightness b) => LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: b == Brightness.dark ? const [Color(0xFF1D2747), Color(0xFF0F1428)] : const [Color(0xFFF8F9FF), Color(0xFFF1F4FF)],
      );

  /// [c] running to a darker shade of itself, so white or black text on it stays readable.
  static LinearGradient shade(Color c) => LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [c, Color.lerp(c, Colors.black, .22)!],
      );

}

const _buttonRadius = BorderRadius.all(Radius.circular(14));

/// A filled button in [color] instead of the theme's blue.
ButtonStyle filledStyle(Color color, {Color foreground = Colors.white}) => FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: foreground,
    );

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.deep,
    brightness: b,
    primary: dark ? AppColors.blue : AppColors.deep,
    onPrimary: dark ? AppColors.onBlue : Colors.white,
    secondary: AppColors.gold,
    secondaryContainer: dark ? const Color(0xFF333F6E) : const Color(0xFFDCE4FF),
    onSecondaryContainer: dark ? const Color(0xFFDFE6FD) : const Color(0xFF2A3A75),
    surface: dark ? const Color(0xFF0D1120) : const Color(0xFFF5F7FD),
    surfaceContainerLow: dark ? const Color(0xFF161C31) : const Color(0xFFF7F9FF), // sheets
    surfaceContainerHigh: dark ? const Color(0xFF1B2340) : const Color(0xFFF1F4FE), // dialogs
    surfaceContainerHighest: dark ? const Color(0xFF28325A) : const Color(0xFFDFE5FA), // empty bars, switches
    outline: dark ? const Color(0xFF8490B8) : const Color(0xFF6B76A0),
    outlineVariant: dark ? const Color(0xFF37426B) : const Color(0xFFC5CEEE),
    inverseSurface: dark ? const Color(0xFFDFE6FD) : const Color(0xFF22306B), // snack bars
    onInverseSurface: dark ? AppColors.onBlue : Colors.white,
    inversePrimary: dark ? AppColors.deep : const Color(0xFFB4C4FF),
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
        backgroundColor: AppColors.deep,
        foregroundColor: Colors.white,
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
