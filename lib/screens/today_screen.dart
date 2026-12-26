import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../logic/schedule.dart';
import '../models/models.dart';
import '../models/worship.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/gradients.dart';
import '../widgets/home_cards.dart';
import '../logic/weekly.dart';
import '../state/prefs.dart';
import '../widgets/prayer_prefs.dart';
import 'help_screen.dart';
import 'summary_screen.dart';
import '../widgets/worship_common.dart' show worshipItemName;
import 'home_shell.dart';
import 'onboarding_screen.dart';
import '../widgets/more_cards.dart';
import '../widgets/portion.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});
  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  int? _newActive;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final day = s.today!;
    final log = s.todayLog;
    final ar = isArabic(context);
    final theme = Theme.of(context);
    final tasks = day.tasks(log);
    final done = tasks.where((e) => e.$2).length;
    final status = day.status(log, s.now);
    final before = day.index < 0;
    final prefs = context.watch<Prefs>();

    final cards = <HomeCard, Widget>{
      if (day.newPages.isNotEmpty)
        HomeCard.newPages: Builder(builder: (_) {
          final active = day.newPages.contains(_newActive) ? _newActive! : day.newPages.first;
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                    [
                      t.newToday,
                      if (day.half > 0) day.half == 1 ? t.firstHalf : t.secondHalf,
                      methodName(t, s.pageCount(s.todayKey, active).method),
                    ].where((e) => e.isNotEmpty).join(' · '),
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                if (day.half == 2) Text(t.secondHalfHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 6, children: [
                  for (final p in day.newPages)
                    ChoiceChip(
                      avatar: (log.items[p]?.complete ?? false) ? const Icon(Icons.check, size: 16) : null,
                      label: Text(t.pageN(p)),
                      selected: p == active,
                      onSelected: (_) => setState(() => _newActive = p),
                    ),
                ]),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () => HomeShell.openMushaf(context, active),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '${Quran.pageLabel(s.riwayah, active, arabic: ar)} · ${t.juzN(Quran.juzOfPage(s.riwayah, active))} ›',
                      style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                PageCounter(dayKey: s.todayKey, page: active),
              ]),
            ),
          );
        }),
      if (day.kind == DayKind.weekly || day.minor.isNotEmpty || day.major.isNotEmpty)
        HomeCard.reviews: Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(children: [
              if (day.kind == DayKind.weekly)
                TaskTile(
                  title: t.weeklyTask,
                  subtitle: rangeText(t, day.weekPages),
                  value: log.weekly,
                  onChanged: (v) => s.setLog(s.todayKey, log.copyWith(weekly: v)),
                ),
              if (day.minor.isNotEmpty)
                TaskTile(
                  title: t.minorReview,
                  subtitle: '${rangeText(t, day.minor)}\n${t.minorHint}',
                  value: log.minor,
                  onChanged: (v) => s.setLog(s.todayKey, log.copyWith(minor: v)),
                ),
              if (day.major.isNotEmpty)
                TaskTile(
                  title: t.majorReview,
                  subtitle: '${rangeText(t, day.major)}\n${t.majorHint}',
                  value: log.major,
                  onChanged: (v) => s.setLog(s.todayKey, log.copyWith(major: v)),
                  trailing: IconButton(
                    icon: const Icon(Icons.menu_book_outlined),
                    onPressed: () => HomeShell.openMushaf(context, day.major.first),
                  ),
                ),
            ]),
          ),
        ),
      if (!before && prefs.suggestCount > 0) HomeCard.suggested: _suggestions(context, t, s, prefs.suggestCount, ar),
      HomeCard.worship: _worship(context, t, s, prefs),
      HomeCard.streak: _streak(context, t, s, ar),
      HomeCard.week: _week(context, t, s),
      if (showRamadanSoon(s)) HomeCard.ramadan: const RamadanCard(),
      HomeCard.more: const MoreCard(),
      HomeCard.myReview: _box(
        context,
        icon: Icons.autorenew,
        title: t.myReview,
        lines: [
          s.plan!.reviewPages.isEmpty
              ? t.noReviewYet
              : describePortion(t, s.riwayah, s.plan!.reviewUnit, s.plan!.reviewPages, arabic: ar),
          if (s.plan!.reviewPages.isNotEmpty)
            t.reviewCycle(s.plan!.reviewPerDay, (s.plan!.reviewPages.length + s.plan!.reviewPerDay - 1) ~/ s.plan!.reviewPerDay),
        ],
        button: t.editReview,
        mode: SetupMode.review,
      ),
      HomeCard.myHifz: _box(
        context,
        icon: Icons.add_task,
        title: t.myHifz,
        lines: [
          s.plan!.newPages.isEmpty
              ? t.noHifzYet
              : describePortion(t, s.riwayah, s.plan!.newUnit, s.plan!.newPages, arabic: ar),
          if (s.plan!.newPages.isNotEmpty) s.plan!.halfPage
                ? t.hifzInfoHalf(s.plan!.newPages.length, s.plan!.weekdays.length)
                : t.hifzInfo(s.plan!.newPages.length, s.plan!.newPerDay, s.plan!.weekdays.length),
          if (s.plan!.newPages.isNotEmpty)
            t.finishDate(intl.DateFormat.yMMMd(ar ? 'ar' : 'en').format(s.schedule!.lastNewDay)),
        ],
        button: t.editHifz,
        mode: SetupMode.hifz,
      ),
      HomeCard.planWords: PlanWordsCard(
        plan: s.plan!,
        schedule: s.schedule!,
        footer: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: context.palette.onMain, side: BorderSide(color: context.palette.onMainFaint)),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HelpScreen())),
          icon: const Icon(Icons.help_outline),
          label: Text(t.howItWorks),
        ),
      ),
    };

    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      // ---------- header ----------
      GradientCard(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(
                  before ? t.statusUpcoming : '${t.weekN(day.week)} · ${t.dayN(day.index + 1)}',
                  style: TextStyle(color: context.palette.onMain, fontWeight: FontWeight.w700),
                ),
              ),
              if (!before && tasks.isNotEmpty) StatusChip(status, onDark: true),
            ]),
            const SizedBox(height: 6),
            Text(
              before
                  ? t.beforeStart(intl.DateFormat.MMMMd(ar ? 'ar' : 'en').format(s.plan!.start))
                  : kindName(t, day.kind),
              style: TextStyle(color: context.palette.onMain, fontSize: 22, fontWeight: FontWeight.w700),
            ),
            Text(intl.DateFormat.yMMMMEEEEd(ar ? 'ar' : 'en').format(s.now), style: TextStyle(color: context.palette.onMainMuted)),
            if (tasks.isNotEmpty) ...[
              const SizedBox(height: 12),
              GradientProgress(value: done / tasks.length),
              const SizedBox(height: 6),
              Text(done == tasks.length ? t.allDone : t.tasksDone(done, tasks.length),
                  style: TextStyle(color: context.palette.onMain)),
            ],
          ]),
        ),
      ),

      // ---------- day one: how to begin ----------
      if (!s.begun && s.plan!.reviewPages.isNotEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.stepBegin, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              Text(t.beginTodayHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
              const SizedBox(height: 8),
              BeginChoice(
                testWeek: s.plan!.testWeek,
                hasNew: s.plan!.newPages.isNotEmpty,
                onChanged: (v) => s.setPlan(s.plan!.copyWith(testWeek: v)),
              ),
            ]),
          ),
        ),

      // ---------- test week ----------
      if (day.kind == DayKind.test || day.kind == DayKind.retest)
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              TaskTile(
                title: day.kind == DayKind.test ? t.testTask : t.retestTask,
                subtitle: rangeText(t, day.testPages),
                value: log.test,
                onChanged: (v) => s.setLog(s.todayKey, log.copyWith(test: v)),
              ),
              OutlinedButton.icon(
                onPressed: () => HomeShell.goTo(context, HomeShell.pages),
                icon: const Icon(Icons.palette_outlined),
                label: Text(t.openPages),
              ),
              if (s.begun)
                TextButton.icon(
                  onPressed: () => _endCheck(context, t, s),
                  icon: const Icon(Icons.skip_next_outlined),
                  label: Text(t.endCheck),
                ),
            ]),
          ),
        ),

      // ---------- the other cards, pinned ones first ----------
      for (final c in orderCards(prefs.pinnedCards)) ?cards[c],
    ]);
  }

  /// Ends the checking days early: memorization and murajaa start today.
  Future<void> _endCheck(BuildContext context, AppLocalizations t, AppState s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(t.endCheck),
        content: Text(t.endCheckConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dctx, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(dctx, true), child: Text(t.letsStart)),
        ],
      ),
    );
    if (ok == true) await s.restartFromToday();
  }

  Widget _box(BuildContext context,
      {required IconData icon, required String title, required List<String> lines, required String button, required SetupMode mode}) {
    final s = context.read<AppState>();
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 4),
          for (final (i, l) in lines.indexed)
            Text(l, style: i == 0 ? const TextStyle(fontSize: 16, fontWeight: FontWeight.w500) : TextStyle(color: theme.hintColor)),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider.value(value: s, child: OnboardingScreen(initial: s.plan, mode: mode)),
              )),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(button),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _suggestions(BuildContext context, AppLocalizations t, AppState s, int count, bool ar) {
    final list = s.suggestions(count);
    if (list.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final done = list.where((e) => s.reviewedToday(e.page)).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.auto_fix_high, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(child: Text(t.suggestedTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700))),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Text('$done / ${list.length}', textDirection: TextDirection.ltr, style: TextStyle(color: theme.hintColor, fontWeight: FontWeight.w700)),
            ),
          ]),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8, top: 2, bottom: 4),
            child: Text(t.suggestedHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
          ),
          for (final r in list)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.trailing,
              value: s.reviewedToday(r.page),
              onChanged: (v) => s.setReviewed(r.page, v ?? false),
              secondary: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _recolor(context, t, s, r.page),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: r.color == PageColor.none ? theme.dividerColor : AppColors.of(r.color, theme.brightness),
                  child: Icon(Icons.palette_outlined, size: 16, color: r.color == PageColor.none ? theme.hintColor : AppColors.onColor(r.color, theme.brightness)),
                ),
              ),
              title: InkWell(
                onTap: () => HomeShell.openMushaf(context, r.page),
                child: Text('${t.pageN(r.page)} · ${Quran.pageLabel(s.riwayah, r.page, arabic: ar)} ›',
                    style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500)),
              ),
              subtitle: Text(_reason(t, r.color, r.daysSince, s.reviewedToday(r.page))),
            ),
        ]),
      ),
    );
  }

  String _reason(AppLocalizations t, PageColor c, int? days, bool today) {
    final color = switch (c) {
      PageColor.red => t.reasonRed,
      PageColor.yellow => t.reasonYellow,
      PageColor.green => t.reasonGreen,
      PageColor.none => t.reasonNone,
    };
    if (today) return color;
    return '$color · ${days == null ? t.reasonNever : t.reasonDays(days)}';
  }

  Future<void> _recolor(BuildContext context, AppLocalizations t, AppState s, int p) async {
    final c = await showModalBottomSheet<PageColor>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(t.howStrong(p), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 8),
          for (final (c, label) in [(PageColor.green, t.reasonGreen), (PageColor.yellow, t.reasonYellow), (PageColor.red, t.reasonRed)])
            ListTile(
              leading: CircleAvatar(radius: 12, backgroundColor: AppColors.mark(c)),
              title: Text(label),
              onTap: () => Navigator.pop(ctx, c),
            ),
        ]),
      ),
    );
    if (c == null) return;
    // Saying how strong the page is means it was just recited.
    s.colorPages([p], c);
    if (!s.reviewedToday(p)) await s.setReviewed(p, true);
  }

  Widget _worship(BuildContext context, AppLocalizations t, AppState s, Prefs prefs) {
    final theme = Theme.of(context);
    final items = s.worship.tracked;
    final log = s.worshipLog(s.todayKey);
    final times = s.prayerTimesOn(s.now);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.mosque, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(child: Text(t.worshipToday, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700))),
            if (items.isNotEmpty) Text('${log.count(items)} / ${items.length}', textDirection: TextDirection.ltr, style: TextStyle(color: theme.hintColor, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 10),
          if (times != null)
            PrayerTimesRow(times: times, now: s.now)
          else
            OutlinedButton.icon(
              onPressed: () => pickPrayerPlace(context),
              icon: const Icon(Icons.place_outlined),
              label: Text(t.setCityForTimes),
            ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: [
              // The prayers, adhkar and Quran here; everything else in the Worship tab.
              for (final i in items.where((i) => const {WorshipGroup.prayers, WorshipGroup.adhkar, WorshipGroup.quran}.contains(i.group)))
                FilterChip(
                  label: Text(worshipItemName(t, i)),
                  selected: log.has(i.id),
                  onSelected: (v) => s.setWorshipTick(s.todayKey, i.id, v),
                ),
            ]),
          ],
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(onPressed: () => HomeShell.goTo(context, HomeShell.worship), child: Text('${t.worship} ›')),
          ),
        ]),
      ),
    );
  }

  Widget _week(BuildContext context, AppLocalizations t, AppState s) {
    final theme = Theme.of(context);
    final w = weekStats(s.schedule, s.days, s.worshipDays, s.worship, addDays(s.weekStart, 6), s.now).first(s.planWeek?.elapsed ?? 7);
    final number = s.planWeek?.number;
    Widget n(String v, String label) => Expanded(
          child: Column(children: [
            Text(v, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
            Text(label, textAlign: TextAlign.center, style: TextStyle(color: theme.hintColor, fontSize: 12)),
          ]),
        );
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider.value(value: s, child: const SummaryScreen()),
        )),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(number == null ? t.thisWeek : t.weekN(number), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700))),
              Text('${t.weeklySummary} ›', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              n('${w.hifz}', t.statMemorized),
              n('${w.review}', t.statReviewed),
              if (s.worship.tracked.isNotEmpty) n('${w.worshipPercent}%', t.statWorship),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _streak(BuildContext context, AppLocalizations t, AppState s, bool ar) {
    final theme = Theme.of(context);
    final wd = intl.DateFormat.E(ar ? 'ar' : 'en');
    final sched = s.schedule!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.streakTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text.rich(TextSpan(children: [
            TextSpan(text: '${s.streak} ', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
            TextSpan(text: t.daysInARow, style: TextStyle(color: theme.hintColor)),
          ])),
          const SizedBox(height: 10),
          Row(children: [
            for (var i = 0; i < 7; i++) // the plan's week, from day one
              Builder(builder: (_) {
                final date = addDays(s.weekStart, i);
                final dp = sched.dayFor(date);
                final st = dp.index < 0 ? DayStatus.upcoming : s.statusOf(dp);
                return Expanded(
                  child: Column(children: [
                    Icon(statusIcon(st), color: statusColor(st, theme.colorScheme), size: 26),
                    const SizedBox(height: 2),
                    Text(wd.format(date), style: TextStyle(fontSize: 11, color: theme.hintColor), maxLines: 1, overflow: TextOverflow.clip),
                  ]),
                );
              }),
          ]),
          const SizedBox(height: 8),
          Text(t.streakHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
        ]),
      ),
    );
  }
}
