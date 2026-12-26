import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../state/prefs.dart';
import '../theme.dart';
import 'gradients.dart';

String paletteName(AppLocalizations t, Palette p) => switch (Palette.presets.entries.where((e) => e.value == p.seed).firstOrNull?.key) {
      'blue' => t.colorBlue,
      'teal' => t.colorTeal,
      'green' => t.colorGreen,
      'sand' => t.colorSand,
      'terracotta' => t.colorTerracotta,
      'rose' => t.colorRose,
      'purple' => t.colorPurple,
      'graphite' => t.colorGraphite,
      _ => t.colorCustom,
    };

/// The app's colour: ready palettes, or any colour of your own.
class PalettePicker extends StatelessWidget {
  const PalettePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final prefs = context.watch<Prefs>();
    final now = prefs.palette;
    final own = !Palette.presets.containsValue(now.seed);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ListTile(
        leading: const Icon(Icons.palette_outlined),
        title: Text(t.appColor, style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: Text(paletteName(t, now), style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Wrap(spacing: 10, runSpacing: 10, children: [
          for (final seed in Palette.presets.values)
            _Swatch(
              name: paletteName(t, Palette(seed)),
              gradient: Palette(seed).gradient,
              selected: seed == now.seed,
              icon: seed == now.seed ? Icons.check : null,
              iconColor: Palette(seed).onMain,
              onTap: () => prefs.setPalette(Palette(seed)),
            ),
          _Swatch(
            name: t.colorCustom,
            gradient: own ? now.gradient : SweepGradient(colors: [for (var h = 0; h <= 360; h += 30) Palette.custom(h.toDouble(), 1).main]),
            selected: own,
            icon: own ? Icons.check : Icons.colorize,
            iconColor: own ? now.onMain : Palette.blue.onMain,
            onTap: () async {
              final picked = await showModalBottomSheet<Palette>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => _CustomColorSheet(start: now),
              );
              if (picked != null) await prefs.setPalette(picked);
            },
          ),
        ]),
      ),
    ]);
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.gradient, required this.selected, this.icon, required this.iconColor, required this.onTap});
  final String name;
  final Gradient gradient;
  final bool selected;
  final IconData? icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: name,
        child: Tooltip(
          message: name,
          excludeFromSemantics: true,
          child: InkResponse(
            onTap: onTap,
            radius: 28,
            child: Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: selected ? Theme.of(context).colorScheme.primary : Colors.transparent, width: 2.5),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: gradient),
                child: icon == null ? null : Icon(icon, size: 20, color: iconColor),
              ),
            ),
          ),
        ),
      );
}

/// Two sliders, colour and strength, with a sample of the app in that colour.
class _CustomColorSheet extends StatefulWidget {
  const _CustomColorSheet({required this.start});
  final Palette start;
  @override
  State<_CustomColorSheet> createState() => _CustomColorSheetState();
}

class _CustomColorSheetState extends State<_CustomColorSheet> {
  late double _hue = widget.start.hue;
  late double _strength = widget.start.strength;

  Widget _slider(BuildContext context, String label, double value, double max, List<Color> colors, ValueChanged<double> onChanged) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        Stack(alignment: Alignment.center, children: [
          Container(
            height: 14,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              gradient: LinearGradient(begin: AlignmentDirectional.centerStart, end: AlignmentDirectional.centerEnd, colors: colors),
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(activeTrackColor: Colors.transparent, inactiveTrackColor: Colors.transparent),
            child: Semantics(label: label, child: Slider(value: value.clamp(0, max), max: max, onChanged: onChanged)),
          ),
        ]),
      ]);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = Palette.custom(_hue, _strength);
    return Theme(
      data: buildTheme(Theme.of(context).brightness, p),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(t.colorCustom, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            GradientCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.appTitle, style: TextStyle(color: p.onMain, fontSize: 20, fontWeight: FontWeight.w700)),
                  Text(t.tagline, style: TextStyle(color: p.onMainMuted)),
                  const SizedBox(height: 10),
                  const GradientProgress(value: .6),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            _slider(context, t.colorHue, _hue, 360, [for (var h = 0; h <= 360; h += 30) Palette.custom(h.toDouble(), 1).main],
                (v) => setState(() => _hue = v)),
            _slider(context, t.colorStrength, _strength, 1, [for (var i = 0; i <= 4; i++) Palette.custom(_hue, i / 4).main],
                (v) => setState(() => _strength = v)),
            const SizedBox(height: 8),
            Builder(
              builder: (context) => FilledButton(
                style: Theme.of(context).filledButtonTheme.style,
                onPressed: () => Navigator.pop(context, p),
                child: Text(t.colorUse),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
