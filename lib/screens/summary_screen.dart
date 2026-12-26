import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../logic/weekly.dart';
import '../logic/worship_stats.dart';
import '../models/worship.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/gradients.dart';
import 'share_week_screen.dart';

/// The weekly summary: pages memorized, pages reviewed and worship in the plan's current week (weeks count from
/// the user's day one), compared with the same days of the week before, and the streaks.
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final ar = isArabic(context);
    final theme = Theme.of(context);
    final tracked = s.worship.tracked;
    final week = weekStats(s.schedule, s.days, s.worshipDays, s.worship, addDays(s.weekStart, 6), s.now);
    final pw = s.planWeek;
    final elapsed = pw?.elapsed ?? 7;
    final sofar = week.first(elapsed);
    final last = weekStats(s.schedule, s.days, s.worshipDays, s.worship, addDays(s.weekStart, -1), s.now).first(elapsed);
    final compare = pw == null || pw.number > 1; // the first week has no week before it
    final wd = intl.DateFormat.E(ar ? 'ar' : 'en');
    final range = intl.DateFormat.MMMd(ar ? 'ar' : 'en');

    Widget stat(String value, String label, int diff, {String unit = ''}) => Expanded(
          child: Column(children: [
            FittedBox(
              child: Text('$value$unit', style: TextStyle(color: context.palette.onMain, fontSize: 30, fontWeight: FontWeight.w700)),
            ),
            Text(label, textAlign: TextAlign.center, style: TextStyle(color: context.palette.onMainMuted, fontSize: 13)),
            const SizedBox(height: 2),
            if (compare) Text(
              diff == 0 ? t.sameAsLastWeek : (diff > 0 ? t.moreThanLastWeek('+$diff$unit') : t.lessThanLastWeek('$diff$unit')),
              textAlign: TextAlign.center,
              style: TextStyle(color: diff > 0 ? context.palette.onMain : context.palette.onMainMuted, fontSize: 12),
            ),
          ]),
        );

    return Scaffold(
      appBar: AppBar(flexibleSpace: const GradientBar(), title: Text(t.weeklySummary), actions: [
        IconButton(
          tooltip: t.shareWeek,
          icon: const Icon(Icons.ios_share),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(value: s, child: const ShareWeekScreen()),
          )),
        ),
      ]),
      body: GradientBody(child: ListView(padding: const EdgeInsets.all(16), children: [
        GradientCard(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${pw == null ? '' : '${t.weekN(pw.number)} · '}${range.format(week.days.first.date)} – ${range.format(week.days.last.date)}',
                  style: TextStyle(color: context.palette.onMain, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                stat('${sofar.hifz}', t.statMemorized, sofar.hifz - last.hifz),
                stat('${sofar.review}', t.statReviewed, sofar.review - last.review),
                if (tracked.isNotEmpty) stat('${sofar.worshipPercent}', t.statWorship, sofar.worshipPercent - last.worshipPercent, unit: '%'),
              ]),
            ]),
          ),
        ),
        _BarCard(
          title: t.statMemorized,
          values: [for (final d in week.days) d.hifz.toDouble()],
          labels: [for (final d in week.days) wd.format(d.date)],
          format: (v) => '${v.round()}',
          color: theme.colorScheme.primary,
        ),
        _BarCard(
          title: t.statReviewed,
          values: [for (final d in week.days) d.review.toDouble()],
          labels: [for (final d in week.days) wd.format(d.date)],
          format: (v) => '${v.round()}',
          color: theme.colorScheme.primary,
        ),
        if (tracked.isNotEmpty)
          _BarCard(
            title: t.statWorship,
            values: [for (final d in week.days) d.worshipShare * 100],
            labels: [for (final d in week.days) wd.format(d.date)],
            format: (v) => '${v.round()}%',
            max: 100,
            color: AppColors.gold,
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.streaksTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.local_fire_department, color: AppColors.gold),
                title: Text(t.planStreak),
                trailing: Text(t.daysN(s.streak), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
              if (tracked.isNotEmpty)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.mosque, color: AppColors.gold),
                  title: Text(t.worshipStreak),
                  trailing: Text(t.daysN(WorshipStats(s.worship, s.worshipDays, s.now).streak(WorshipCategory.prayers).$1), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.task_alt, color: AppColors.gold),
                title: Text(t.planDaysThisWeek),
                trailing: Text('${week.planDays} / 7', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ]),
          ),
        ),
      ])),
    );
  }
}

/// Seven thin bars, one per day, with the value above each bar that isn't zero.
class _BarCard extends StatelessWidget {
  const _BarCard({required this.title, required this.values, required this.labels, required this.format, required this.color, this.max});
  final String title;
  final List<double> values;
  final List<String> labels;
  final String Function(double) format;
  final Color color;
  final double? max;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final top = max ?? values.fold<double>(1, (a, v) => v > a ? v : a);
    const h = 110.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var i = 0; i < values.length; i++)
              Expanded(
                child: Semantics(
                  label: '${labels[i]}: ${format(values[i])}',
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    if (values[i] > 0)
                      FittedBox(child: Text(format(values[i]), style: TextStyle(fontSize: 11, color: theme.hintColor))),
                    const SizedBox(height: 2),
                    Container(
                      width: 14,
                      height: values[i] <= 0 ? 2 : (values[i] / top * h).clamp(4, h),
                      decoration: BoxDecoration(
                        color: values[i] <= 0 ? theme.dividerColor : null,
                        gradient: values[i] <= 0 ? null : AppGradients.shade(color),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(labels[i], maxLines: 1, overflow: TextOverflow.clip, style: TextStyle(fontSize: 11, color: theme.hintColor)),
                  ]),
                ),
              ),
          ]),
        ]),
      ),
    );
  }
}
