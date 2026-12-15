import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/language_switch.dart';

/// Three steps: what you know, what you'll memorize, when you start.
/// Also used to edit an existing plan (pass [initial]).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.initial});
  final Plan? initial;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  Set<int> _known = {};
  Set<int> _next = {};
  late DateTime _start;
  int _yellow = 2, _red = 1, _new = 1;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    final now = DateTime.now();
    _start = DateTime(now.year, now.month, now.day + 1);
    if (p != null) {
      _known = _surahsCovering(p.memorized.toSet());
      _next = _surahsCovering(p.newPages.toSet(), partial: true).difference(_known);
      _start = p.start;
      _yellow = p.yellowPerDay;
      _red = p.redPerDay;
      _new = p.newPerDay;
    }
  }

  static Set<int> _surahsCovering(Set<int> pages, {bool partial = false}) => {
        for (var s = 1; s <= 114; s++)
          if (partial
              ? Quran.pagesOfSurahs([s]).any(pages.contains)
              : Quran.pagesOfSurahs([s]).every(pages.contains))
            s,
      };

  void _preset(Set<int> known, Set<int> next) => setState(() {
        _known = known;
        _next = next;
      });

  List<int> get _knownPages => Quran.pagesOfSurahs(_known);
  List<int> get _newPages {
    final k = _knownPages.toSet();
    return Quran.pagesOfSurahs(_next).where((p) => !k.contains(p)).toList();
  }

  Future<void> _finish() async {
    final plan = Plan(
      start: _start,
      memorized: _knownPages,
      newPages: _newPages,
      yellowPerDay: _yellow,
      redPerDay: _red,
      newPerDay: _new,
    );
    final nav = Navigator.of(context);
    await context.read<AppState>().setPlan(plan);
    if (widget.initial != null && nav.canPop()) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final titles = [t.step1, t.step2, t.step3];
    final hints = [t.step1Hint, t.step2Hint, ''];
    return Scaffold(
      appBar: AppBar(
        title: Text(t.setupTitle),
        actions: const [Padding(padding: EdgeInsetsDirectional.only(end: 12), child: LanguageSwitch(onDark: true))],
      ),
      body: Column(children: [
        LinearProgressIndicator(value: (_step + 1) / 3, color: AppColors.gold, minHeight: 4),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titles[_step], style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            if (hints[_step].isNotEmpty) Text(hints[_step], style: TextStyle(color: Theme.of(context).hintColor)),
          ]),
        ),
        Expanded(
          child: switch (_step) {
            0 => Column(children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Wrap(spacing: 8, runSpacing: 8, children: [
                    ActionChip(
                      avatar: const Icon(Icons.bolt, size: 18),
                      label: Text(t.presetMine),
                      onPressed: () => _preset(
                        {36, 37, 38, for (var s = 48; s <= 114; s++) s},
                        {for (var s = 39; s <= 47; s++) s},
                      ),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.bolt, size: 18),
                      label: Text(t.presetJuz30),
                      onPressed: () => _preset(
                        {for (var s = 78; s <= 114; s++) s},
                        {for (var s = 67; s <= 77; s++) s},
                      ),
                    ),
                  ]),
                ),
                Expanded(
                  child: SurahPicker(
                    selected: _known,
                    arabic: ar,
                    onChanged: (s) => setState(() {
                      _known = s;
                      _next = _next.difference(s);
                    }),
                  ),
                ),
              ]),
            1 => SurahPicker(
                selected: _next,
                disabled: _known,
                arabic: ar,
                onChanged: (s) => setState(() => _next = s),
              ),
            _ => _settings(t, ar),
          },
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(children: [
              if (_step > 0)
                Expanded(child: OutlinedButton(onPressed: () => setState(() => _step--), child: Text(t.back))),
              if (_step > 0) const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: switch (_step) {
                    0 => _known.isEmpty && _next.isEmpty ? null : () => setState(() => _step++),
                    1 => _known.isEmpty && _next.isEmpty ? null : () => setState(() => _step++),
                    _ => _finish,
                  },
                  child: Text(_step < 2
                      ? '${t.next} · ${t.selectedPages(_step == 0 ? _knownPages.length : _newPages.length)}'
                      : (widget.initial == null ? t.startPlan : t.save)),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _settings(AppLocalizations t, bool ar) {
    final fmt = intl.DateFormat.yMMMMEEEEd(ar ? 'ar' : 'en');
    Widget stepper(String label, int v, ValueChanged<int> on) => ListTile(
          title: Text(label),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton.filledTonal(onPressed: v > 1 ? () => on(v - 1) : null, icon: const Icon(Icons.remove)),
            SizedBox(width: 36, child: Text('$v', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
            IconButton.filledTonal(onPressed: v < 5 ? () => on(v + 1) : null, icon: const Icon(Icons.add)),
          ]),
        );
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(
        child: ListTile(
          leading: const Icon(Icons.event),
          title: Text(t.startDate),
          subtitle: Text(fmt.format(_start)),
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _start,
              firstDate: DateTime(2024),
              lastDate: DateTime(2035),
            );
            if (d != null) setState(() => _start = d);
          },
        ),
      ),
      Card(
        child: Column(children: [
          ListTile(title: Text(t.perDay, style: const TextStyle(fontWeight: FontWeight.w700))),
          stepper(t.yellowPerDay, _yellow, (v) => setState(() => _yellow = v)),
          stepper(t.redPerDay, _red, (v) => setState(() => _red = v)),
          stepper(t.newPerDay, _new, (v) => setState(() => _new = v)),
        ]),
      ),
      Card(
        child: ListTile(
          leading: const Icon(Icons.menu_book_outlined),
          title: Text(t.memorizedCount(_knownPages.length)),
          subtitle: Text(t.newCount(_newPages.length)),
        ),
      ),
    ]);
  }
}

/// Searchable list of the 114 surahs with checkboxes.
class SurahPicker extends StatefulWidget {
  const SurahPicker({super.key, required this.selected, required this.onChanged, required this.arabic, this.disabled = const {}});
  final Set<int> selected;
  final Set<int> disabled;
  final bool arabic;
  final ValueChanged<Set<int>> onChanged;

  @override
  State<SurahPicker> createState() => _SurahPickerState();
}

class _SurahPickerState extends State<SurahPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final items = [
      for (var s = 1; s <= 114; s++)
        if (_q.isEmpty ||
            Quran.surahName(s, arabic: true).contains(_q) ||
            Quran.surahName(s, arabic: false).toLowerCase().contains(_q.toLowerCase()) ||
            '$s' == _q)
          s,
    ];
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
        child: TextField(
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: t.searchSurah, isDense: true),
          onChanged: (v) => setState(() => _q = v.trim()),
        ),
      ),
      Expanded(
        child: ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final s = items[i];
            final off = widget.disabled.contains(s);
            final on = widget.selected.contains(s) || off;
            return CheckboxListTile(
              value: on,
              onChanged: off
                  ? null
                  : (v) {
                      final n = {...widget.selected};
                      v == true ? n.add(s) : n.remove(s);
                      widget.onChanged(n);
                    },
              title: Text('$s. ${Quran.surahName(s, arabic: widget.arabic)}'),
              subtitle: Text(
                '${t.juzN(Quran.juzOfPage(Quran.startPageOfSurah(s)))} · ${t.pageN(Quran.startPageOfSurah(s))}',
                style: const TextStyle(fontSize: 13),
              ),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
            );
          },
        ),
      ),
    ]);
  }
}
