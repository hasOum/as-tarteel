import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'home_shell.dart';
import 'onboarding_screen.dart';
import 'schedule_screen.dart' show showDaySheet;
import '../logic/schedule.dart';
import '../widgets/common.dart';
import 'package:intl/intl.dart' as intl;

enum _Filter { plan, all, review, fresh, yellow, red, none }

class PagesScreen extends StatefulWidget {
  const PagesScreen({super.key});
  @override
  State<PagesScreen> createState() => _PagesScreenState();
}

class _PagesScreenState extends State<PagesScreen> {
  _Filter _f = _Filter.plan;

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

    final sched = s.schedule!;
    final ar = isArabic(context);
    final fmt = intl.DateFormat.MMMEd(ar ? 'ar' : 'en');
    final cycle = plan.reviewPages.isEmpty ? 0 : (plan.reviewPages.length + plan.reviewPerDay - 1) ~/ plan.reviewPerDay;
    final next7 = [for (var i = 0; i < 7; i++) sched.dayFor(addDays(s.now, i))];

    return CustomScrollView(slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        sliver: SliverToBoxAdapter(
          child: Card(
            color: AppColors.deep,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.murajaah, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(t.reviewCount(plan.reviewPages.length),
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                if (cycle > 0)
                  Text(t.reviewCycle(plan.reviewPerDay, cycle), style: const TextStyle(color: Colors.white70)),
                Text(t.methodReview, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 8),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: const Color(0xFF14231D)),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider.value(
                      value: s,
                      child: OnboardingScreen(initial: plan, mode: SetupMode.review),
                    ),
                  )),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(t.editReview),
                ),
              ]),
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        sliver: SliverToBoxAdapter(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.next7, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                for (final d in next7)
                  Builder(builder: (_) {
                    final st = d.index < 0 ? DayStatus.upcoming : d.status(s.days[d.key], s.now);
                    final parts = [
                      if (d.minor.isNotEmpty) '${t.minorShort} ${shortRange(t, d.minor)}',
                      if (d.major.isNotEmpty) '${t.majorShort} ${shortRange(t, d.major)}',
                    ];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(statusIcon(st), color: statusColor(st, theme.colorScheme)),
                      title: Text(fmt.format(d.date), style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(parts.isEmpty ? '—' : parts.join(' · ')),
                      onTap: d.index < 0 ? null : () => showDaySheet(context, d),
                    );
                  }),
              ]),
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        sliver: SliverToBoxAdapter(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.statusTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Row(children: [
                  stat(t.green, counts[PageColor.green]!, AppColors.green),
                  stat(t.yellow, counts[PageColor.yellow]!, AppColors.yellow),
                  stat(t.red, counts[PageColor.red]!, AppColors.red),
                  stat(t.doneLabel, done, theme.colorScheme.primary),
                ]),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    height: 10,
                    child: Row(children: [
                      for (final c in [PageColor.green, PageColor.yellow, PageColor.red])
                        if (counts[c]! > 0) Expanded(flex: counts[c]!, child: Container(color: AppColors.of(c))),
                      if (counts[PageColor.none]! > 0)
                        Expanded(flex: counts[PageColor.none]!, child: Container(color: theme.colorScheme.surfaceContainerHighest)),
                    ]),
                  ),
                ),
                const SizedBox(height: 8),
                Text(t.pagesHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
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
                  child: ChoiceChip(label: Text(label), selected: _f == f, onSelected: (_) => setState(() => _f = f)),
                ),
            ],
          ),
        ),
      ),
      for (final e in byJuz.entries) ...[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
          sliver: SliverToBoxAdapter(child: Text(t.juzN(e.key), style: TextStyle(color: theme.hintColor, fontWeight: FontWeight.w500))),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 62, mainAxisSpacing: 6, crossAxisSpacing: 6),
            delegate: SliverChildBuilderDelegate(
              (_, i) => _Tile(page: e.value[i]),
              childCount: e.value.length,
            ),
          ),
        ),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: 24)),
    ]);
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.page});
  final int page;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final st = s.page(page);
    final theme = Theme.of(context);
    final isNew = s.isNew(page);
    final c = st.color;
    final fg = c == PageColor.none ? theme.colorScheme.onSurface : AppColors.onColor(c);
    return Material(
      color: c == PageColor.none ? theme.cardTheme.color : AppColors.of(c),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isNew && c == PageColor.none ? AppColors.gold : theme.dividerColor.withValues(alpha: .5),
          width: isNew ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showPageSheet(context, page),
        child: Stack(children: [
          Center(child: Text('$page', style: TextStyle(fontWeight: FontWeight.w700, color: fg))),
          if (st.done) PositionedDirectional(top: 3, start: 5, child: Text('✓', style: TextStyle(fontSize: 11, color: fg))),
          if (st.note.isNotEmpty)
            PositionedDirectional(
              bottom: 5,
              end: 6,
              child: Container(width: 6, height: 6, decoration: BoxDecoration(color: fg.withValues(alpha: .8), shape: BoxShape.circle)),
            ),
        ]),
      ),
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
    Widget colorBtn(PageColor c, String label, String hint) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Material(
              color: AppColors.of(c),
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
                    Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.onColor(c))),
                    Text(hint, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: AppColors.onColor(c))),
                  ]),
                ),
              ),
            ),
          ),
        );
    return Padding(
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
        TextField(
          controller: _note,
          minLines: 2,
          maxLines: 5,
          decoration: InputDecoration(labelText: t.mistakes, hintText: t.mistakesHint),
        ),
        const SizedBox(height: 14),
        Row(children: [
          TextButton(onPressed: () => setState(() => _c = PageColor.none), child: Text(t.clearColor)),
          const Spacer(),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              HomeShell.openMushaf(widget.parent, widget.page);
            },
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(t.openInMushaf),
          ),
        ]),
        const SizedBox(height: 6),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: _save, child: Text(t.save))),
      ]),
    );
  }
}
