import 'package:material_ui/material_ui.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import 'common.dart';

String unitName(AppLocalizations t, Unit u) => switch (u) {
      Unit.surah => t.unitSurah,
      Unit.juz => t.unitJuz,
      Unit.hizb => t.unitHizb,
      Unit.pages => t.unitPages,
    };

String _groupName(AppLocalizations t, Unit u, int n, bool arabic) => switch (u) {
      Unit.surah => Quran.surahName(n, arabic: arabic),
      Unit.juz => t.juzN(n),
      Unit.hizb => t.hizbN(n),
      Unit.pages => t.pageN(n),
    };

/// Describes a set of pages in the unit the user chose: "Juz 26–30", "Ya-Sin – Sad, Al-Fath – An-Nas", "Hizb 59–60".
/// Falls back to page ranges when the pages don't make whole groups.
String describePortion(AppLocalizations t, Riwayah r, Unit u, Iterable<int> pages, {required bool arabic}) {
  final set = pages.toSet();
  if (set.isEmpty) return t.nothingChosen;
  if (u == Unit.pages) return rangeText(t, set.toList());
  final full = [
    for (final (n, ps) in Quran.groups(r, u))
      if (ps.isNotEmpty && ps.every(set.contains)) n,
  ];
  final covered = {for (final (n, ps) in Quran.groups(r, u)) if (full.contains(n)) ...ps};
  if (full.isEmpty || !set.every(covered.contains)) return rangeText(t, set.toList());
  final runs = <(int, int)>[];
  for (final n in full) {
    if (runs.isNotEmpty && runs.last.$2 == n - 1) {
      runs[runs.length - 1] = (runs.last.$1, n);
    } else {
      runs.add((n, n));
    }
  }
  final sep = arabic ? '، ' : ', ';
  final parts = [
    for (final (a, b) in runs.take(4))
      a == b ? _groupName(t, u, a, arabic) : '${_groupName(t, u, a, arabic)} – ${u == Unit.surah ? Quran.surahName(b, arabic: arabic) : '$b'}',
  ];
  return parts.join(sep) + (runs.length > 4 ? '…' : '');
}

/// Choose a portion of the Quran by surah, juz, hizb or page range. Works on a set of pages.
class PortionPicker extends StatefulWidget {
  const PortionPicker({
    super.key,
    required this.riwayah,
    required this.unit,
    required this.pages,
    required this.onChanged,
    this.disabled = const {},
  });
  final Riwayah riwayah;
  final Unit unit;
  final Set<int> pages;
  final Set<int> disabled; // pages already used elsewhere (shown as taken)
  final void Function(Unit unit, Set<int> pages) onChanged;

  @override
  State<PortionPicker> createState() => _PortionPickerState();
}

class _PortionPickerState extends State<PortionPicker> {
  String _q = '';
  final _from = TextEditingController();
  final _to = TextEditingController();

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  void _toggle(List<int> ps, bool on) {
    final n = {...widget.pages};
    for (final p in ps) {
      if (widget.disabled.contains(p)) continue;
      on ? n.add(p) : n.remove(p);
    }
    widget.onChanged(widget.unit, n);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final ar = isArabic(context);
    final r = widget.riwayah;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
        child: SizedBox(
          width: double.infinity,
          child: SegmentedButton<Unit>(
            showSelectedIcon: false,
            segments: [for (final u in Unit.values) ButtonSegment(value: u, label: Text(unitName(t, u)))],
            selected: {widget.unit},
            onSelectionChanged: (v) => widget.onChanged(v.first, widget.pages),
          ),
        ),
      ),
      Expanded(
        child: switch (widget.unit) {
          Unit.surah => _surahs(t, ar, r),
          Unit.juz => _grid(t, Quran.groups(r, Unit.juz), (n) => t.juzN(n)),
          Unit.hizb => _grid(t, Quran.groups(r, Unit.hizb), (n) => t.hizbN(n)),
          Unit.pages => _pageRanges(t),
        },
      ),
    ]);
  }

  bool _on(List<int> ps) => ps.isNotEmpty && ps.every((p) => widget.pages.contains(p) || widget.disabled.contains(p));
  bool _off(List<int> ps) => ps.every(widget.disabled.contains);

  Widget _surahs(AppLocalizations t, bool ar, Riwayah r) {
    final items = [
      for (final (s, ps) in Quran.groups(r, Unit.surah))
        if (_q.isEmpty ||
            Quran.surahName(s, arabic: true).contains(_q) ||
            Quran.surahName(s, arabic: false).toLowerCase().contains(_q.toLowerCase()) ||
            '$s' == _q)
          (s, ps),
    ];
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
        child: TextField(
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: t.searchSurah, isDense: true),
          onChanged: (v) => setState(() => _q = v.trim()),
        ),
      ),
      Expanded(
        child: ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final (s, ps) = items[i];
            final off = _off(ps);
            return CheckboxListTile(
              value: _on(ps),
              onChanged: off ? null : (v) => _toggle(ps, v ?? false),
              title: Text('$s. ${Quran.surahName(s, arabic: ar)}'),
              subtitle: Text('${t.juzN(Quran.juzOfPage(r, ps.first))} · ${t.pageN(ps.first)}', style: const TextStyle(fontSize: 13)),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
            );
          },
        ),
      ),
    ]);
  }

  Widget _grid(AppLocalizations t, List<(int, List<int>)> gs, String Function(int) label) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (n, ps) in gs)
            FilterChip(
              label: Text(label(n)),
              tooltip: rangeText(t, ps),
              selected: _on(ps),
              onSelected: _off(ps) ? null : (v) => _toggle(ps, v),
            ),
        ]),
      );

  Widget _pageRanges(AppLocalizations t) {
    final runs = pageRuns(widget.pages.toList());
    void add() {
      final a = int.tryParse(_from.text.trim());
      final b = int.tryParse(_to.text.trim()) ?? a;
      if (a == null || b == null) return;
      final lo = a < b ? a : b;
      final hi = a < b ? b : a;
      _toggle([for (var p = lo.clamp(1, 604); p <= hi.clamp(1, 604); p++) p], true);
      _from.clear();
      _to.clear();
    }

    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), children: [
      Row(children: [
        Expanded(
          child: TextField(
            controller: _from,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: t.fromPage, isDense: true),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _to,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: t.toPage, isDense: true),
            onSubmitted: (_) => add(),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(onPressed: add, child: Text(t.add)),
      ]),
      const SizedBox(height: 10),
      for (final (a, b) in runs)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.menu_book_outlined),
          title: Text(a == b ? t.pageN(a) : t.pagesRange(a, b, b - a + 1)),
          trailing: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => _toggle([for (var p = a; p <= b; p++) p], false),
          ),
        ),
    ]);
  }
}
