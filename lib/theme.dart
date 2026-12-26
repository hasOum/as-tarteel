import 'package:material_ui/material_ui.dart';

import 'models/models.dart';
import 'palette.dart';

export 'palette.dart';

/// The colours that are the same in every [Palette]. The rest come from `context.palette`.
class AppColors {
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
        (PageColor.none, Brightness.light) => const Color(0xFF0F1B40),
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

/// The gradients that are the same in every [Palette]. Directional, so they mirror in Arabic.
class AppGradients {
  static const gold = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [AppColors.gold, AppColors.goldLight],
  );

  /// [c] running to a darker shade of itself, so white or black text on it stays readable.
  static LinearGradient shade(Color c) => LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [c, Color.lerp(c, Colors.black, .22)!],
      );

}

const _buttonRadius = BorderRadius.all(Radius.circular(14));

/// A filled button in [color] instead of the theme's.
ButtonStyle filledStyle(Color color, {Color foreground = Colors.white}) => FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: foreground,
    );

ThemeData buildTheme(Brightness b, [Palette? palette]) {
  final p = palette ?? Palette.blue;
  final scheme = p.scheme(b).copyWith(secondary: AppColors.gold);
  final base = ThemeData(colorScheme: scheme, useMaterial3: true, fontFamily: 'Plex', fontFamilyFallback: const ['MihrabLatin'], brightness: b);
  return base.copyWith(
    extensions: [p],
    scaffoldBackgroundColor: scheme.surface,
    cardTheme: CardThemeData(
      color: p.card(b),
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: p.cardLine(b)),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.main,
      foregroundColor: p.onMain,
      centerTitle: false,
      elevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.deep,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 50),
        shape: const RoundedRectangleBorder(borderRadius: _buttonRadius),
        textStyle: const TextStyle(fontFamily: 'Plex', fontFamilyFallback: ['MihrabLatin'], fontWeight: FontWeight.w700, fontSize: 16),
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
      fillColor: p.card(b),
    ),
  );
}
