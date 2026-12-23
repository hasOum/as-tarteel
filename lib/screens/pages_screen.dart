import 'package:flutter/services.dart' show HapticFeedback;
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/dictation_field.dart';
import 'history_screen.dart';
import 'home_shell.dart';

enum _Filter { plan, all, review, fresh, yellow, red, none }

class PagesScreen extends StatefulWidget {
  const PagesScreen({super.key});
  @override
  State<PagesScreen> createState() => _PagesScreenState();
}

class _PagesScreenState extends State<PagesScreen> {
  _Filter _f = _Filter.plan;
  bool _selecting = false;
  final _selected = <int>{};
  int? _anchor; // the last page tapped: holding another page selects everything between the two
  final _undo = <Map<String, PageState>>[]; // the colours before each change, latest last

  void _color(Iterable<int> pages, PageColor c) {
    if (pages.isEmpty) return;
    final t = AppLocalizations.of(context);
    final what = pages.length == 1 ? t.pageN(pages.first) : t.pagesN(pages.length);
    HapticFeedback.selectionClick();
    final old = context.read<AppState>().colorPages(pages, c);
    setState(() {
      _undo.add(old);
      if (_undo.length > 50) _undo.removeAt(0);
      _stopSelecting();
    });
    _say('$what: ${pageColorName(t, c)}', undo: true);
  }

  void _undoLast() {
    if (_undo.isEmpty) return;
    context.read<AppState>().restoreColors(_undo.last);
    setState(_undo.removeLast);
    _say(AppLocalizations.of(context).undone);
  }

  void _say(String text, {bool undo = false}) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(text),
        duration: const Duration(seconds: 4),
        persist: false,
        action: undo ? SnackBarAction(label: AppLocalizations.of(context).undo, onPressed: _undoLast) : null,
      ));
  }

  void _stopSelecting() {
    _selecting = false;
    _selected.clear();
    _anchor = null;
  }

  void _toggle(int p) => setState(() {
        if (!_selected.remove(p)) _selected.add(p);
        _anchor = p;
      });

  void _selectTo(int p, List<int> shown) => setState(() {
        final a = _anchor ?? p;
        _selected.addAll(shown.where((x) => a <= p ? x >= a && x <= p : x >= p && x <= a));
        _anchor = p;
      });

  /// Selects a whole juz (the pages shown), or clears it when it is all selected.
  void _toggleAll(List<int> pages) {
    if (!_selecting) ScaffoldMessenger.of(context).removeCurrentSnackBar();
    setState(() {
      _selecting = true;
      _selected.containsAll(pages) ? _selected.removeAll(pages) : _selected.addAll(pages);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final theme = Theme.of(context);
    final plan = s.plan!;
    final planPages = {...plan.reviewPages, ...plan.newPages}.toList()..sort();

    final counts = {for (final c in PageColor.values) c: 0};
    for (final p in planPages) {
      counts[s.page(p).color] = counts[s.page(p).color]! + 1;
    }
    final done = planPages.where((p) => s.page(p).done).length;

    bool show(int p) => switch (_f) {
          _Filter.plan => s.inPlan(p),
          _Filter.all => true,
          _Filter.review => plan.reviewPages.contains(p),
          _Filter.fresh => s.isNew(p),
          _Filter.yellow => s.page(p).color == PageColor.yellow,
          _Filter.red => s.page(p).color == PageColor.red,
          _Filter.none => s.inPlan(p) && s.page(p).color == PageColor.none,
        };

    final byJuz = <int, List<int>>{};
    for (var p = 1; p <= Quran.pageCount; p++) {
      if (show(p)) byJuz.putIfAbsent(Quran.juzOfPage(s.riwayah, p), () => []).add(p);
    }

    Widget stat(String label, int v, Color c) => Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: .6), borderRadius: BorderRadius.circular(14)),
            child: Column(children: [
              Text('$v', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: c)),
              Text(label, style: TextStyle(fontSize: 12, color: theme.hintColor), maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
        );

    final filters = [
      (_Filter.plan, t.filterPlan),
      (_Filter.review, t.filterReview),
      (_Filter.fresh, t.filterNew),
      (_Filter.yellow, t.yellow),
      (_Filter.red, t.red),
      (_Filter.none, t.noColor),
      (_Filter.all, t.filterAll),
    ];

    final shown = [for (final e in byJuz.values) ...e];
    final list = CustomScrollView(slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        sliver: SliverToBoxAdapter(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.statusTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Row(children: [
                  stat(t.green, counts[PageColor.green]!, AppColors.onColor(PageColor.green, theme.brightness)),
                  stat(t.yellow, counts[PageColor.yellow]!, AppColors.onColor(PageColor.yellow, theme.brightness)),
                  stat(t.red, counts[PageColor.red]!, AppColors.onColor(PageColor.red, theme.brightness)),
                  stat(t.doneLabel, done, theme.colorScheme.primary),
                ]),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    height: 10,
                    child: Row(children: [
                      for (final c in [PageColor.green, PageColor.yellow, PageColor.red])
                        if (counts[c]! > 0) Expanded(flex: counts[c]!, child: Container(color: AppColors.mark(c))),
                      if (counts[PageColor.none]! > 0)
                        Expanded(flex: counts[PageColor.none]!, child: Container(color: theme.colorScheme.surfaceContainerHighest)),
                    ]),
                  ),
                ),
                const SizedBox(height: 8),
                Text(_selecting ? t.selectHint : t.pagesHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
                const SizedBox(height: 4),
                Wrap(spacing: 8, children: [
                  TextButton.icon(
                    onPressed: () {
                      if (!_selecting) ScaffoldMessenger.of(context).removeCurrentSnackBar(); // it would cover the colour buttons
                      setState(() => _selecting ? _stopSelecting() : _selecting = true);
                    },
                    icon: Icon(_selecting ? Icons.close : Icons.checklist),
                    label: Text(_selecting ? t.cancel : t.selectPages),
                  ),
                  TextButton.icon(onPressed: _undo.isEmpty ? null : _undoLast, icon: const Icon(Icons.undo), label: Text(t.undo)),
                  TextButton.icon(onPressed: () => HistoryScreen.open(context), icon: const Icon(Icons.history), label: Text(t.reviewHistory)),
                ]),
              ]),
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            children: [
              for (final (f, label) in filters)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(label: Text(label), selected: _f == f, onSelected: (_) => setState(() {
                    _f = f;
                    _selected.clear(); // never colour pages that are no longer shown
                    _anchor = null;
                  })),
                ),
            ],
          ),
        ),
      ),
      for (final e in byJuz.entries) ...[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 6, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Row(children: [
              Expanded(child: Text(t.juzN(e.key), style: TextStyle(color: theme.hintColor, fontWeight: FontWeight.w500))),
              IconButton(
                tooltip: t.selectJuz(e.key),
                icon: Icon(_selecting && _selected.containsAll(e.value) ? Icons.check_box : Icons.check_box_outline_blank, size: 20),
                color: theme.hintColor,
                onPressed: () => _toggleAll(e.value),
              ),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 62, mainAxisSpacing: 6, crossAxisSpacing: 6),
            delegate: SliverChildBuilderDelegate(
              (_, i) {
                final p = e.value[i];
                return _Tile(
                  key: ValueKey(p),
                  page: p,
                  selecting: _selecting,
                  selected: _selected.contains(p),
                  onTap: () => _selecting ? _toggle(p) : showPageSheet(context, p),
                  onHold: () => _selecting ? _selectTo(p, shown) : _color([p], PageColor.yellow),
                  onSwipe: (c) => _color([p], c),
                );
              },
              childCount: e.value.length,
            ),
          ),
        ),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: 24)),
    ]);
    return Column(children: [
      Expanded(child: list),
      if (_selecting) _selectionBar(t, theme),
    ]);
  }

  Widget _selectionBar(AppLocalizations t, ThemeData theme) {
    final none = _selected.isEmpty;
    return Material(
      color: theme.cardTheme.color,
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Expanded(child: Text(t.selectedN(_selected.length), style: const TextStyle(fontWeight: FontWeight.w700))),
            TextButton(onPressed: none ? null : () => _color({..._selected}, PageColor.none), child: Text(t.clearColor)),
          ]),
          Row(children: [
            for (final c in [PageColor.green, PageColor.yellow, PageColor.red])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilledButton(
                    style: filledStyle(AppColors.of(c, theme.brightness), foreground: AppColors.onColor(c, theme.brightness)),
                    onPressed: none ? null : () => _color({..._selected}, c),
                    child: Text(pageColorName(t, c)),
                  ),
                ),
              ),
          ]),
        ]),
      ),
    );
  }
}

/// One page. Swiped right it turns green and left red (the same sides in Arabic); held, yellow.
class _Tile extends StatefulWidget {
  const _Tile({
    super.key,
    required this.page,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onHold,
    required this.onSwipe,
  });
  final int page;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onHold;
  final ValueChanged<PageColor> onSwipe;

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  static const _enough = 24.0; // how far a swipe goes before it colours the page
  double _dx = 0;

  PageColor? get _swiped => _dx.abs() < _enough ? null : (_dx > 0 ? PageColor.green : PageColor.red);

  void _end() {
    final c = _swiped;
    setState(() => _dx = 0);
    if (c != null) widget.onSwipe(c);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final page = widget.page;
    final st = s.page(page);
    final theme = Theme.of(context);
    final isNew = s.isNew(page);
    final c = _swiped ?? st.color; // the colour it will take shows during the swipe
    final fg = c == PageColor.none ? theme.colorScheme.onSurface : AppColors.onColor(c, theme.brightness);
    final tile = Material(
      color: c == PageColor.none ? theme.cardTheme.color : AppColors.of(c, theme.brightness),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: widget.selected
              ? theme.colorScheme.onSurface
              : isNew && c == PageColor.none
                  ? AppColors.gold
                  : theme.dividerColor.withValues(alpha: .5),
          width: widget.selected ? 3 : (isNew ? 2 : 1),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: widget.onTap,
        onLongPress: widget.onHold,
        child: Ink(
          decoration: BoxDecoration(color: c == PageColor.none ? null : AppColors.of(c, theme.brightness)),
          child: Stack(children: [
            Center(child: Text('$page', style: TextStyle(fontWeight: FontWeight.w700, color: fg))),
            if (st.done) PositionedDirectional(top: 3, start: 5, child: Text('✓', style: TextStyle(fontSize: 11, color: fg))),
            if (widget.selected) PositionedDirectional(top: 3, end: 3, child: Icon(Icons.check_circle, size: 16, color: fg)),
            if (st.note.isNotEmpty)
              PositionedDirectional(
                bottom: 5,
                end: 6,
                child: Container(width: 6, height: 6, decoration: BoxDecoration(color: fg.withValues(alpha: .8), shape: BoxShape.circle)),
              ),
          ]),
        ),
      ),
    );
    return GestureDetector(
      onHorizontalDragUpdate: widget.selecting ? null : (d) => setState(() => _dx += d.delta.dx),
      onHorizontalDragEnd: widget.selecting ? null : (_) => _end(),
      onHorizontalDragCancel: widget.selecting ? null : () => setState(() => _dx = 0),
      child: Transform.translate(offset: Offset(_dx.clamp(-16, 16), 0), child: tile),
    );
  }
}

Future<void> showPageSheet(BuildContext context, int page) {
  final s = context.read<AppState>();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ChangeNotifierProvider.value(value: s, child: _PageSheet(page: page, parent: context)),
  );
}

class _PageSheet extends StatefulWidget {
  const _PageSheet({required this.page, required this.parent});
  final int page;
  final BuildContext parent;
  @override
  State<_PageSheet> createState() => _PageSheetState();
}

class _PageSheetState extends State<_PageSheet> {
  late PageColor _c;
  late bool _done;
  late final TextEditingController _note;

  @override
  void initState() {
    super.initState();
    final st = context.read<AppState>().page(widget.page);
    _c = st.color;
    _done = st.done;
    _note = TextEditingController(text: st.note);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = context.read<AppState>();
    final old = s.page(widget.page);
    final next = PageState(
      color: _c,
      done: _done,
      note: _note.text.trim(),
      doneAt: _done ? (old.doneAt ?? DateTime.now()) : null,
    );
    Navigator.pop(context);
    await s.setPage(widget.page, next);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final s = context.read<AppState>();
    final brightness = Theme.of(context).brightness;
    Widget colorBtn(PageColor c, String label, String hint) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Material(
              color: AppColors.of(c, brightness),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: _c == c ? Theme.of(context).colorScheme.onSurface : Colors.transparent, width: 3),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => _c = c),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                  child: Column(children: [
                    Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.onColor(c, brightness))),
                    Text(hint, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: AppColors.onColor(c, brightness))),
                  ]),
                ),
              ),
            ),
          ),
        );
    final history = s.history(page: widget.page);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(18, 0, 18, MediaQuery.viewInsetsOf(context).bottom + 18),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t.pageN(widget.page), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        Text(
          '${Quran.pageLabel(s.riwayah, widget.page, arabic: ar)} · ${t.juzN(Quran.juzOfPage(s.riwayah, widget.page))}${s.isNew(widget.page) ? ' · ${t.toMemorize}' : ''}',
          style: TextStyle(color: Theme.of(context).hintColor),
        ),
        const SizedBox(height: 14),
        Row(children: [
          colorBtn(PageColor.green, t.green, t.greenHint),
          colorBtn(PageColor.yellow, t.yellow, t.yellowHint),
          colorBtn(PageColor.red, t.red, t.redHint),
        ]),
        const SizedBox(height: 6),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _done,
          onChanged: (v) => setState(() => _done = v ?? false),
          title: Text(t.markDone),
          subtitle: Text(t.markDoneSub),
          controlAffinity: ListTileControlAffinity.leading,
        ),
        DictationField(controller: _note, label: t.mistakes, hint: t.mistakesHint),
        if (history.isNotEmpty) ...[
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: Text(t.reviewHistory, style: const TextStyle(fontWeight: FontWeight.w700))),
            if (history.length > 3)
              TextButton(onPressed: () => HistoryScreen.open(context, page: widget.page), child: Text('${t.filterAll} ›')),
          ]),
          for (final d in history.take(3))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                  width: 92,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(intl.DateFormat.MMMd(ar ? 'ar' : 'en').format(d.date), style: TextStyle(color: Theme.of(context).hintColor)),
                  ),
                ),
                Expanded(child: HistoryLines(d, showPages: false)),
              ]),
            ),
        ],
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: Wrap(alignment: WrapAlignment.spaceBetween, children: [
            TextButton(onPressed: () => setState(() => _c = PageColor.none), child: Text(t.clearColor)),
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                HomeShell.openMushaf(widget.parent, widget.page);
              },
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(t.openInMushaf),
            ),
          ]),
        ),
        const SizedBox(height: 6),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: _save, child: Text(t.save))),
      ]),
    );
  }
}
