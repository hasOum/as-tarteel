import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../state/prefs.dart';
import '../theme.dart';
import 'palette_picker.dart';

/// Light or dark, the app's colour, text size, Quran text size and bold text (Settings and the welcome screen).
class DisplayPrefs extends StatelessWidget {
  const DisplayPrefs({super.key, this.showQuran = true});
  final bool showQuran;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = context.watch<Prefs>();
    final theme = Theme.of(context);
    final sizes = [t.sizeSmall, t.sizeNormal, t.sizeLarge, t.sizeLarger, t.sizeLargest];
    int index(List<double> steps, double v) {
      var best = 0;
      for (var i = 0; i < steps.length; i++) {
        if ((steps[i] - v).abs() < (steps[best] - v).abs()) best = i;
      }
      return best;
    }

    final ti = index(Prefs.textScales, p.textScale);
    final qi = index(Prefs.quranScales, p.quranScale);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ListTile(
        leading: const Icon(Icons.dark_mode_outlined),
        title: Text(t.appearance, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          width: double.infinity,
          child: SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(value: ThemeMode.system, icon: const Icon(Icons.brightness_auto_outlined), label: Text(t.themeAuto)),
              ButtonSegment(value: ThemeMode.light, icon: const Icon(Icons.light_mode_outlined), label: Text(t.themeLight)),
              ButtonSegment(value: ThemeMode.dark, icon: const Icon(Icons.dark_mode_outlined), label: Text(t.themeDark)),
            ],
            selected: {p.themeMode},
            showSelectedIcon: false,
            onSelectionChanged: (v) => p.setThemeMode(v.first),
          ),
        ),
      ),
      const SizedBox(height: 8),
      const PalettePicker(),
      ListTile(
        leading: const Icon(Icons.format_size),
        title: Text(t.textSize, style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: Text(sizes[ti], style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w700)),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(children: [
          const Text('A', style: TextStyle(fontSize: 13)),
          Expanded(
            child: Slider(
              value: ti.toDouble(),
              max: Prefs.textScales.length - 1.0,
              divisions: Prefs.textScales.length - 1,
              label: sizes[ti],
              onChanged: (v) => p.setTextScale(Prefs.textScales[v.round()]),
            ),
          ),
          const Text('A', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
        ]),
      ),
      SwitchListTile(
        secondary: const Icon(Icons.format_bold),
        value: p.boldText,
        onChanged: p.setBoldText,
        title: Text(t.boldText),
      ),
      if (showQuran) ...[
        ListTile(
          leading: const Icon(Icons.menu_book_outlined),
          title: Text(t.quranTextSize, style: const TextStyle(fontWeight: FontWeight.w700)),
          trailing: Text(sizes[qi], style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w700)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Slider(
            value: qi.toDouble(),
            max: Prefs.quranScales.length - 1.0,
            divisions: Prefs.quranScales.length - 1,
            label: sizes[qi],
            onChanged: (v) => p.setQuranScale(Prefs.quranScales[v.round()]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.palette.box(theme.brightness),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.gold.withValues(alpha: .4)),
            ),
            child: Text(
              'ٱلۡحَمۡدُ لِلَّهِ رَبِّ ٱلۡعَٰلَمِينَ',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(fontFamily: 'KFGQPCHafs', fontSize: 22 * p.quranScale, height: 1.9),
            ),
          ),
        ),
      ],
    ]);
  }
}
