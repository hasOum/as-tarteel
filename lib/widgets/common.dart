import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../logic/schedule.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';

bool isArabic(BuildContext context) => Localizations.localeOf(context).languageCode == 'ar';

String kindName(AppLocalizations t, DayKind k) => switch (k) {
      DayKind.test => t.kindTest,
      DayKind.retest => t.kindRetest,
      DayKind.hifz => t.kindHifz,
      DayKind.weekly => t.kindWeekly,
      DayKind.review => t.kindReview,
    };

String statusName(AppLocalizations t, DayStatus s) => switch (s) {
      DayStatus.done => t.statusDone,
      DayStatus.partial => t.statusPartial,
      DayStatus.missed => t.statusMissed,
      DayStatus.today => t.statusToday,
      DayStatus.upcoming => t.statusUpcoming,
      DayStatus.unrecorded => t.wNotRecorded,
    };

Color statusColor(DayStatus s, ColorScheme cs) => switch (s) {
      DayStatus.done => AppColors.green,
      DayStatus.partial => AppColors.yellow,
      DayStatus.missed => AppColors.red,
      DayStatus.today => AppColors.gold,
      DayStatus.upcoming || DayStatus.unrecorded => cs.outline,
    };

IconData statusIcon(DayStatus s) => switch (s) {
      DayStatus.done => Icons.check_circle,
      DayStatus.partial => Icons.timelapse,
      DayStatus.missed => Icons.cancel_outlined,
      DayStatus.today => Icons.radio_button_checked,
      DayStatus.upcoming => Icons.radio_button_unchecked,
      DayStatus.unrecorded => Icons.remove_circle_outline,
    };

/// Runs of consecutive pages, sorted: [440, 441, 442, 511] -> [(440, 442), (511, 511)].
List<(int, int)> pageRuns(List<int> pages) {
  final sorted = {...pages}.toList()..sort();
  final runs = <(int, int)>[];
  for (final p in sorted) {
    if (runs.isNotEmpty && runs.last.$2 == p - 1) {
      runs[runs.length - 1] = (runs.last.$1, p);
    } else {
      runs.add((p, p));
    }
  }
  return runs;
}

String _runs(AppLocalizations t, List<int> pages, {int max = 3}) {
  final runs = pageRuns(pages);
  final parts = [
    for (final (a, b) in runs.take(max)) a == b ? t.pageShort(a) : t.pagesShort(a, b),
  ];
  return parts.join(t.localeName == 'ar' ? '، ' : ', ') + (runs.length > max ? '…' : '');
}

/// "p. 575–581, p. 590–600 (20)" for a list of pages.
String rangeText(AppLocalizations t, List<int> pages) {
  if (pages.isEmpty) return '';
  if (pages.length == 1) return t.pageN(pages.first);
  return '${_runs(t, pages)} (${pages.length})';
}

String shortRange(AppLocalizations t, List<int> pages) => pages.isEmpty ? '' : _runs(t, pages, max: 2);

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final DayStatus status;
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = statusColor(status, Theme.of(context).colorScheme);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: c.withValues(alpha: .15), borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(statusIcon(status), size: 15, color: c),
        const SizedBox(width: 4),
        Text(statusName(t, status), style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 13)),
      ]),
    );
  }
}

/// The short name of a memorization method: "9 then 30", "15 repetitions", or nothing when there is no counting.
String methodName(AppLocalizations t, RepMethod m) => m == RepMethod.classic
    ? t.counterTitle
    : m.goal == 0
        ? ''
        : t.repsN(m.goal);

/// The memorization counter for one page on one day: the steps of the method the page was started with.
class PageCounter extends StatelessWidget {
  const PageCounter({super.key, required this.dayKey, required this.page, this.showDone = true});
  final String dayKey;
  final int page;
  final bool showDone;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final theme = Theme.of(context);
    final item = s.pageCount(dayKey, page);
    final m = item.method;
    final firstHalf = s.isFirstHalf(dayKey, page);
    final total = item.total;
    final steps = [
      ('l', t.listen, t.listenSub, m.listen),
      ('r', t.readMushaf, t.afterFajr, m.read),
      ('c', t.reciteMemory, t.afterFajr, m.recite),
      ('dh', t.afterDhuhr, t.timesN(m.dhuhr), m.dhuhr),
      ('as', t.afterAsr, t.timesN(m.asr), m.asr),
      ('ma', t.afterMaghrib, t.timesN(m.maghrib), m.maghrib),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (m.goal > 0) Row(children: [
        SizedBox(width: 92, height: 92, child: CustomPaint(painter: _Ring(total / m.goal, theme.colorScheme.surfaceContainerHighest))),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(TextSpan(children: [
              TextSpan(text: '$total ', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
              TextSpan(text: t.ofN(m.goal), style: TextStyle(color: theme.hintColor)),
            ])),
            Text(
              total >= m.goal
                  ? t.goalComplete(m.goal)
                  : (total >= m.first ? t.remaining(m.goal - total) : t.firstReps(total, m.first)),
              style: TextStyle(color: theme.hintColor),
            ),
          ]),
        ),
      ]),
      const SizedBox(height: 4),
      for (final (k, title, sub, max) in steps)
        if (max > 0) _StepRow(title: title, sub: sub, max: max, value: item.of(k), onSet: (v) => s.setCount(dayKey, page, k, v)),
      if (m.goal > 0) const Divider(height: 1),
      if (m.witr) CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: item.witr,
        onChanged: (v) => s.setWitr(dayKey, page, v ?? false),
        title: Text(t.inWitr),
        subtitle: Text(t.witrSub),
        controlAffinity: ListTileControlAffinity.leading,
      ),
      if (showDone)
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: item.complete
                ? FilledButton.styleFrom(backgroundColor: AppColors.green)
                : FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: const Color(0xFF14231D)),
            onPressed: () => s.setPageDone(dayKey, page, !item.ok),
            icon: Icon(item.complete ? Icons.check_circle : Icons.check),
            label: Text(firstHalf
                ? (item.complete ? t.firstHalfDone : t.markFirstHalf)
                : (item.complete ? t.memorized : t.markMemorized)),
          ),
        ),
    ]);
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.title, required this.sub, required this.max, required this.value, required this.onSet});
  final String title;
  final String sub;
  final int max;
  final int value;
  final ValueChanged<int> onSet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: theme.dividerColor.withValues(alpha: .4)))),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text(sub, style: TextStyle(fontSize: 13, color: theme.hintColor)),
          ]),
        ),
        if (max <= 3)
          for (var i = 1; i <= max; i++)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6),
              child: InkResponse(
                onTap: () => onSet(value == i ? i - 1 : i),
                radius: 26,
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: value >= i ? primary : Colors.transparent,
                    border: Border.all(color: primary, width: 2),
                  ),
                  child: Text('$i',
                      style: TextStyle(fontWeight: FontWeight.w700, color: value >= i ? theme.colorScheme.onPrimary : primary)),
                ),
              ),
            )
        else ...[
          IconButton.filledTonal(onPressed: value > 0 ? () => onSet(value - 1) : null, icon: const Icon(Icons.remove)),
          SizedBox(
            width: 48,
            child: Text('$value/$max',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: value >= max ? AppColors.green : null)),
          ),
          IconButton.filledTonal(onPressed: value < max ? () => onSet(value + 1) : null, icon: const Icon(Icons.add)),
        ],
      ]),
    );
  }
}

class _Ring extends CustomPainter {
  _Ring(this.progress, this.track);
  final double progress;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final r = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(r, 0, math.pi * 2, false, Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke);
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * progress.clamp(0, 1), false, Paint()
      ..color = AppColors.green
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke);
  }

  @override
  bool shouldRepaint(_Ring old) => old.progress != progress || old.track != track;
}

/// A tickable task row (minor review, major review, test, weekly review).
class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.title, required this.subtitle, required this.value, required this.onChanged, this.trailing});
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: value,
        onChanged: (v) => onChanged(v ?? false),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        secondary: trailing,
        controlAffinity: ListTileControlAffinity.leading,
      );
}
