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
import 'onboarding_screen.dart';

const _headerH = 44.0;
const _rowH = 78.0;

/// The whole plan, day by day, with what was done on each day.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});
  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final sched = s.schedule!;
    final plan = s.plan!;
    final ar = isArabic(context);
    final theme = Theme.of(context);
    final fmt = intl.DateFormat.MMMEd(ar ? 'ar' : 'en');

    final statuses = [for (final d in sched.days) d.status(s.days[d.key], s.now)];
    final past = [for (var i = 0; i < sched.days.length; i++) if (daysBetween(sched.days[i].date, s.now) >= 0) i];
    final doneCount = past.where((i) => statuses[i] == DayStatus.done).length;
    final missed = past.where((i) => statuses[i] == DayStatus.missed || statuses[i] == DayStatus.partial).length;

    // Flat list: week headers and day rows, so we can scroll to today.
    final items = <Object>[];
    for (final d in sched.days) {
      if (d.index % 7 == 0) items.add(d.week);
      items.add(d);
    }
    if (_scroll == null) {
      final todayIdx = daysBetween(plan.start, s.now).clamp(0, sched.days.length - 1);
      final before = items.takeWhile((e) => !(e is DayPlan && e.index == todayIdx));
      final offset = before.fold<double>(0, (a, e) => a + (e is int ? _headerH : _rowH));
      _scroll = ScrollController(initialScrollOffset: (offset - 120).clamp(0, double.infinity));
    }

    return CustomScrollView(controller: _scroll, slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        sliver: SliverToBoxAdapter(
          child: Card(
            color: AppColors.deep,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(plan.riwayah == Riwayah.warsh ? t.warsh : t.hafs, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(t.progressDays(doneCount, past.length),
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: sched.days.isEmpty ? 0 : doneCount / sched.days.length,
                    minHeight: 8,
                    color: AppColors.gold,
                    backgroundColor: Colors.white24,
                  ),
                ),
                const SizedBox(height: 8),
                Text('${t.startDate}: ${intl.DateFormat.yMMMd(ar ? 'ar' : 'en').format(plan.start)}',
                    style: const TextStyle(color: Colors.white70)),
                if (missed > 0) ...[
                  const SizedBox(height: 10),
                  Text(t.missedDays(missed), style: const TextStyle(color: Color(0xFFFFB4AB), fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: const Color(0xFF14231D)),
                    onPressed: () => _confirmRestart(context, s),
                    icon: const Icon(Icons.restart_alt),
                    label: Text(t.restart),
                  ),
                ],
                const SizedBox(height: 6),
                if (plan.newPages.isNotEmpty)
                  Text(
                    '${t.hifzInfo(plan.newPages.length, plan.newPerDay, plan.daysPerWeek)}\n'
                    '${t.finishDate(intl.DateFormat.yMMMd(ar ? 'ar' : 'en').format(sched.lastNewDay))}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                const SizedBox(height: 6),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.deep),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider.value(value: s, child: OnboardingScreen(initial: plan, mode: SetupMode.hifz)),
                  )),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(t.editHifz),
                ),
              ]),
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        sliver: SliverList.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final e = items[i];
            if (e is int) {
              return SizedBox(
                height: _headerH,
                child: Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: Text(t.weekN(e), style: TextStyle(color: theme.hintColor, fontWeight: FontWeight.w700)),
                ),
              );
            }
            final d = e as DayPlan;
            final st = statuses[d.index];
            final summary = [
              if (d.testPages.isNotEmpty) '${kindName(t, d.kind)} ${shortRange(t, d.testPages)}',
              if (d.newPages.isNotEmpty) '${t.newShort} ${shortRange(t, d.newPages)}',
              if (d.kind == DayKind.weekly) kindName(t, d.kind),
              if (d.minor.isNotEmpty) '${t.minorShort} ${shortRange(t, d.minor)}',
              if (d.major.isNotEmpty) '${t.majorShort} ${shortRange(t, d.major)}',
            ].join(' · ');
            final isToday = st == DayStatus.today || (daysBetween(d.date, s.now) == 0);
            return SizedBox(
              height: _rowH,
              child: Card(
                margin: const EdgeInsets.symmetric(vertical: 3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: isToday ? AppColors.gold : theme.dividerColor.withValues(alpha: .5), width: isToday ? 2 : 1),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => showDaySheet(context, d),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(children: [
                      Icon(statusIcon(st), color: statusColor(st, theme.colorScheme), size: 26),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${t.dayN(d.index + 1)} · ${fmt.format(d.date)} · ${kindName(t, d.kind)}',
                              style: const TextStyle(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(summary, style: TextStyle(color: theme.hintColor, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ]);
  }

  Future<void> _confirmRestart(BuildContext context, AppState s) async {
    final t = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(t.restart),
        content: Text(t.restartConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dctx, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(dctx, true), child: Text(t.restart)),
        ],
      ),
    );
    if (ok == true) {
      await s.restartFromToday();
      _scroll?.dispose();
      setState(() => _scroll = null);
    }
  }
}

/// One day's tasks, tickable for today and past days (to catch up), read-only for future days.
Future<void> showDaySheet(BuildContext context, DayPlan d) {
  final s = context.read<AppState>();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ChangeNotifierProvider.value(value: s, child: _DaySheet(day: d)),
  );
}

class _DaySheet extends StatefulWidget {
  const _DaySheet({required this.day});
  final DayPlan day;
  @override
  State<_DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends State<_DaySheet> {
  int? _open;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final d = widget.day;
    final log = s.log(d.key);
    final ar = isArabic(context);
    final editable = daysBetween(d.date, s.now) >= 0;
    final st = d.status(log, s.now);
    void set(DayLog l) => s.setLog(d.key, l);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .7,
      maxChildSize: .95,
      builder: (_, controller) => ListView(controller: controller, padding: const EdgeInsets.fromLTRB(18, 0, 18, 24), children: [
        Row(children: [
          Expanded(
            child: Text('${t.dayN(d.index + 1)} · ${kindName(t, d.kind)}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          ),
          StatusChip(st),
        ]),
        Text(intl.DateFormat.yMMMMEEEEd(ar ? 'ar' : 'en').format(d.date), style: TextStyle(color: Theme.of(context).hintColor)),
        const SizedBox(height: 8),
        if (d.kind == DayKind.test || d.kind == DayKind.retest)
          _tile(editable, d.kind == DayKind.test ? t.testTask : t.retestTask,
              rangeText(t, d.testPages), log.test, (v) => set(log.copyWith(test: v))),
        for (final p in d.newPages) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Checkbox(
              value: log.items[p]?.complete ?? false,
              onChanged: editable ? (v) => s.setPageDone(d.key, p, v ?? false) : null,
            ),
            title: Text('${t.newShort} · ${t.pageN(p)}', style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${Quran.pageLabel(s.riwayah, p, arabic: ar)} · ${t.juzN(Quran.juzOfPage(s.riwayah, p))}'),
            trailing: editable
                ? IconButton(
                    icon: Icon(_open == p ? Icons.expand_less : Icons.expand_more),
                    onPressed: () => setState(() => _open = _open == p ? null : p),
                  )
                : null,
          ),
          if (_open == p) PageCounter(dayKey: d.key, page: p, showDone: false),
        ],
        if (d.kind == DayKind.weekly)
          _tile(editable, t.weeklyTask, rangeText(t, d.weekPages), log.weekly, (v) => set(log.copyWith(weekly: v))),
        if (d.minor.isNotEmpty)
          _tile(editable, t.minorReview, rangeText(t, d.minor), log.minor, (v) => set(log.copyWith(minor: v))),
        if (d.major.isNotEmpty)
          _tile(editable, t.majorReview, rangeText(t, d.major), log.major, (v) => set(log.copyWith(major: v))),
        const SizedBox(height: 10),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(onPressed: () => Navigator.pop(context), child: Text(t.close)),
        ),
      ]),
    );
  }

  Widget _tile(bool editable, String title, String sub, bool value, ValueChanged<bool> on) => CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: value,
        onChanged: editable ? (v) => on(v ?? false) : null,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: sub.isEmpty ? null : Text(sub),
        controlAffinity: ListTileControlAffinity.leading,
      );
}
