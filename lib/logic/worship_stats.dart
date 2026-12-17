import '../models/models.dart';
import '../models/worship.dart';

/// Numbers for the Statistics sub-tab, from the loaded logs (the last 90 days).
class WorshipStats {
  WorshipStats(this.settings, this.logs, DateTime now) : today = dayOnly(now);

  final WorshipSettings settings;
  final Map<String, WorshipLog> logs;
  final DateTime today;

  WorshipLog log(DateTime d) => logs[dateKey(d)] ?? WorshipLog.empty;
  bool recorded(DateTime d) => log(d).done.isNotEmpty;
  bool excused(DateTime d) => settings.excused(dateKey(d));

  /// The last [n] days, oldest first, ending today.
  List<DateTime> lastDays(int n) => [for (var i = n - 1; i >= 0; i--) addDays(today, -i)];

  double? score(DateTime d) => settings.score(d, log(d));

  /// Average score of the recorded days among [days] (days with nothing ticked don't count).
  double? average(List<DateTime> days) {
    final s = [
      for (final d in days)
        if (recorded(d)) score(d) ?? 0,
    ];
    return s.isEmpty ? null : s.reduce((a, b) => a + b) / s.length;
  }

  /// How many of the five prayers were ticked.
  int prayersDone(DateTime d) => Worship.prayers.where(log(d).has).length;

  List<WorshipItem> _section(WorshipCategory c) => [
    for (final i in settings.tracked)
      if (categoryOf(i.group) == c && i.group != WorshipGroup.custom) i,
  ];

  /// Whether every tracked item of [c] is ticked on [d]; null when the day doesn't count (excused, or nothing to track).
  bool? sectionDone(WorshipCategory c, DateTime d) {
    final items = _section(c).where((i) => !(excused(d) && i.pausedByExcuse)).toList();
    if (items.isEmpty) return null;
    return log(d).count(items) == items.length;
  }

  /// (current, best) runs of days with the section complete. Excused days don't break a run.
  /// Today only extends the current run once it is complete.
  (int, int) streak(WorshipCategory c) {
    var best = 0, run = 0;
    final days = lastDays(90);
    for (final d in days) {
      final ok = sectionDone(c, d);
      if (ok == null) continue;
      if (ok) {
        run++;
        if (run > best) best = run;
      } else if (d != today) {
        run = 0;
      }
    }
    return (run, best);
  }

  /// Share of the last [n] days on which [id] was ticked (excused days left out for paused items).
  double share(WorshipItem i, int n) {
    final days = lastDays(n).where((d) => !(excused(d) && i.pausedByExcuse)).toList();
    if (days.isEmpty) return 0;
    return days.where((d) => log(d).has(i.id)).length / days.length;
  }

  /// Share of the sunnah fasting days of the last [n] days (of [kind]) that were fasted.
  double? fastShare(FastDay kind, int n) {
    final days = lastDays(n).where((d) => Worship.fastDay(d) == kind && !excused(d)).toList();
    if (days.isEmpty) return null;
    return days.where((d) => log(d).has('fast')).length / days.length;
  }

  /// The weekday (1 = Monday) with the best average score over the last 4 weeks, and that average.
  (int, double)? bestWeekday() {
    (int, double)? best;
    for (var wd = 1; wd <= 7; wd++) {
      final avg = average(lastDays(28).where((d) => d.weekday == wd).toList());
      if (avg != null && (best == null || avg > best.$2)) best = (wd, avg);
    }
    return best;
  }

  /// This week's average minus last week's, in points (e.g. +0.12).
  double? weekChange() {
    final days = lastDays(14);
    final prev = average(days.sublist(0, 7));
    final cur = average(days.sublist(7));
    if (cur == null) return null;
    return cur - (prev ?? 0);
  }
}
