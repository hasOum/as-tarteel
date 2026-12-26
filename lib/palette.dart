import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

/// The app's main colour and every shade made from it: bars, cards, buttons, page background, light and dark.
/// Gold and the page colours (green, yellow, red) stay the same in every palette; they are in AppColors.
///
/// The blue is the original, drawn by hand. Another colour takes the same shades, moved to its own hue with
/// the same tone, so text is as easy to read on it as on the blue.
class Palette extends ThemeExtension<Palette> {
  Palette(this.seed);

  static const blueSeed = Color(0xFF7A94EB);
  static final blue = Palette(blueSeed);

  /// The colours offered in Settings, by name. Any other colour can be chosen too ([Palette.custom]).
  static const presets = <String, Color>{
    'blue': blueSeed,
    'teal': Color(0xFF47A6A4),
    'green': Color(0xFF69A66F),
    'sand': Color(0xFFBC9144),
    'terracotta': Color(0xFFE27D53),
    'rose': Color(0xFFDD7A92),
    'purple': Color(0xFFAE86DD),
    'graphite': Color(0xFF97979F),
  };

  /// The strongest colour that can be chosen, about that of the blue.
  static const maxChroma = 50.0;
  static final _blue = Hct.fromInt(blueSeed.toARGB32());

  /// A palette from a [hue] (0 to 360) and a strength (0, grey, to 1).
  factory Palette.custom(double hue, double strength) =>
      Palette(Color(Hct.from(hue, strength.clamp(0, 1) * maxChroma, _blue.tone).toInt()));

  final Color seed;
  late final _hct = Hct.fromInt(seed.toARGB32());

  double get hue => _hct.hue;
  double get strength => (_hct.chroma / maxChroma).clamp(0, 1);

  /// The shade that takes the place of [c], a shade of the blue.
  Color _shade(int c) {
    if (seed == blueSeed) return Color(c);
    final from = Hct.fromInt(0xFF000000 | c);
    final to = Hct.from(_hct.hue, from.chroma * (_hct.chroma / _blue.chroma).clamp(0.0, 1.1), from.tone);
    return Color((c & 0xFF000000) | (to.toInt() & 0x00FFFFFF));
  }

  /// Bars and cards. Text on it is [onMain], because white is too faint there.
  late final main = _shade(0xFF7A94EB);
  late final onMain = _shade(0xFF0F1B40);
  late final onMainMuted = _shade(0xD90F1B40);
  late final onMainFaint = _shade(0x800F1B40);
  late final onMainLine = _shade(0x330F1B40);

  /// The empty part of gold bars and rings on [main], dark so the gold stands out.
  late final onMainTrack = _shade(0xFF22306B);

  /// Buttons (with white text), ticks, and text and icons on light pages.
  late final deep = _shade(0xFF4D68BE);

  /// A pale box, with dark text on it in light and dark mode.
  late final pale = _shade(0xFFE8EDFF);

  // Directional gradients, so they mirror in Arabic.
  late final gradient = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [_shade(0xFF8FA5F1), main, _shade(0xFF6F8AE6)],
  );
  late final bar = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: gradient.colors,
  );

  Color _by(Brightness b, int light, int dark) => _shade(b == Brightness.dark ? dark : light);

  LinearGradient page(Brightness b) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_by(b, 0xFFF8F9FF, 0xFF141A30), _by(b, 0xFFE8EDFF, 0xFF090C17)],
      );

  /// Behind the bottom navigation bar.
  LinearGradient nav(Brightness b) => LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [_by(b, 0xFFF8F9FF, 0xFF1D2747), _by(b, 0xFFF1F4FF, 0xFF0F1428)],
      );

  Color card(Brightness b) => b == Brightness.dark ? _shade(0xFF161C31) : Colors.white;
  Color cardLine(Brightness b) => _by(b, 0xFFDFE4F5, 0xFF2A3352);
  Color box(Brightness b) => _by(b, 0xFFF1F4FE, 0xFF1D2440);

  ColorScheme scheme(Brightness b) {
    final dark = b == Brightness.dark;
    return ColorScheme.fromSeed(
      seedColor: deep,
      brightness: b,
      primary: dark ? main : deep,
      onPrimary: dark ? onMain : Colors.white,
      secondaryContainer: _by(b, 0xFFDCE4FF, 0xFF333F6E),
      onSecondaryContainer: _by(b, 0xFF2A3A75, 0xFFDFE6FD),
      surface: _by(b, 0xFFF5F7FD, 0xFF0D1120),
      surfaceContainerLow: _by(b, 0xFFF7F9FF, 0xFF161C31), // sheets
      surfaceContainerHigh: _by(b, 0xFFF1F4FE, 0xFF1B2340), // dialogs
      surfaceContainerHighest: _by(b, 0xFFDFE5FA, 0xFF28325A), // empty bars, switches
      outline: _by(b, 0xFF6B76A0, 0xFF8490B8),
      outlineVariant: _by(b, 0xFFC5CEEE, 0xFF37426B),
      inverseSurface: _by(b, 0xFF22306B, 0xFFDFE6FD), // snack bars
      onInverseSurface: dark ? onMain : Colors.white,
      inversePrimary: dark ? deep : _shade(0xFFB4C4FF),
    );
  }

  @override
  Palette copyWith({Color? seed}) => Palette(seed ?? this.seed);

  @override
  Palette lerp(Palette? other, double t) => other == null || t < .5 ? this : other;

  @override
  bool operator ==(Object other) => other is Palette && other.seed == seed;

  @override
  int get hashCode => seed.hashCode;
}

extension PaletteContext on BuildContext {
  /// The palette chosen in Settings.
  Palette get palette => Theme.of(this).extension<Palette>() ?? Palette.blue;
}
