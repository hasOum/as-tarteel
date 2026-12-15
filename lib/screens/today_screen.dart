import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../logic/schedule.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'help_screen.dart';
import 'home_shell.dart';
import 'onboarding_screen.dart';
import '../widgets/portion.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});
  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  int? _newActive;
  int? _weakActive;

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
    final weak = s.weakPages.where((p) => !day.newPages.contains(p)).take(3).toList();

    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      // ---------- header ----------
      Card(
        color: AppColors.deep,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(
                  before ? t.statusUpcoming : '${t.weekN(day.week)} · ${t.dayN(day.index + 1)}',
                  style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700),
                ),
              ),
              if (!before && tasks.isNotEmpty) StatusChip(status),
            ]),
            const SizedBox(height: 6),
            Text(
              before
                  ? t.beforeStart(intl.DateFormat.MMMMd(ar ? 'ar' : 'en').format(s.plan!.start))
                  : kindName(t, day.kind),
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
            ),
            Text(intl.DateFormat.yMMMMEEEEd(ar ? 'ar' : 'en').format(s.now), style: const TextStyle(color: Colors.white70)),
            if (tasks.isNotEmpty) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: done / tasks.length,
                  minHeight: 8,
                  color: AppColors.gold,
                  backgroundColor: Colors.white24,
                ),
              ),
              const SizedBox(height: 6),
              Text(done == tasks.length ? t.allDone : t.tasksDone(done, tasks.length),
                  style: const TextStyle(color: Colors.white)),
            ],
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
            ]),
          ),
        ),

      // ---------- new pages ----------
      if (day.newPages.isNotEmpty)
        Builder(builder: (_) {
          final active = day.newPages.contains(_newActive) ? _newActive! : day.newPages.first;
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${t.newToday} · ${t.counterTitle}', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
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

      // ---------- reviews ----------
      if (day.kind == DayKind.weekly || day.minor.isNotEmpty || day.major.isNotEmpty)
        Card(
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

      // ---------- weak pages (optional) ----------
      if (weak.isNotEmpty && !before)
        Builder(builder: (_) {
          final active = weak.contains(_weakActive) ? _weakActive! : weak.first;
          return Card(
            child: ExpansionTile(
              shape: const Border(),
              leading: const Icon(Icons.fitness_center, color: AppColors.yellow),
              title: Text(t.strengthen, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(t.strengthenHint),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Wrap(spacing: 8, children: [
                    for (final p in weak)
                      ChoiceChip(
                        label: Text(t.pageN(p)),
                        selected: p == active,
                        selectedColor: AppColors.of(s.page(p).color).withValues(alpha: .35),
                        onSelected: (_) => setState(() => _weakActive = p),
                      ),
                  ]),
                ),
                const SizedBox(height: 8),
                PageCounter(dayKey: s.todayKey, page: active),
              ],
            ),
          );
        }),

      // ---------- streak ----------
      _streak(context, t, s, ar),

      // ---------- my muraja'ah and my hifz ----------
      _box(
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
      _box(
        context,
        icon: Icons.add_task,
        title: t.myHifz,
        lines: [
          s.plan!.newPages.isEmpty
              ? t.noHifzYet
              : describePortion(t, s.riwayah, s.plan!.newUnit, s.plan!.newPages, arabic: ar),
          if (s.plan!.newPages.isNotEmpty) t.hifzInfo(s.plan!.newPages.length, s.plan!.newPerDay, s.plan!.daysPerWeek),
          if (s.plan!.newPages.isNotEmpty)
            t.finishDate(intl.DateFormat.yMMMd(ar ? 'ar' : 'en').format(s.schedule!.lastNewDay)),
        ],
        button: t.editHifz,
        mode: SetupMode.hifz,
      ),
      PlanWordsCard(
        plan: s.plan!,
        schedule: s.schedule!,
        footer: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54)),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HelpScreen())),
          icon: const Icon(Icons.help_outline),
          label: Text(t.howItWorks),
        ),
      ),
    ]);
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
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider.value(value: s, child: OnboardingScreen(initial: s.plan, mode: mode)),
              )),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(button),
            ),
          ]),
          const SizedBox(height: 4),
          for (final (i, l) in lines.indexed)
            Text(l, style: i == 0 ? const TextStyle(fontSize: 16, fontWeight: FontWeight.w500) : TextStyle(color: theme.hintColor)),
        ]),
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
            for (var i = 6; i >= 0; i--)
              Builder(builder: (_) {
                final date = addDays(s.now, -i);
                final dp = sched.dayFor(date);
                final st = dp.index < 0 ? DayStatus.upcoming : dp.status(s.days[dateKey(date)], s.now);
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
