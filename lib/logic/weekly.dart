import '../models/models.dart';
import '../models/worship.dart';
import 'schedule.dart';

/// What was done on one day, for the weekly summary.
class DayStats {
  const DayStats(this.date, {this.hifz = 0, this.review = 0, this.worship = 0, this.worshipOf = 0, this.worshipScore, this.planDone = false});
  final DateTime date;
  final int hifz; // new pages memorized
  final int review; // pages reviewed (ticked reviews and suggested pages)
  final int worship; // worship items ticked
  final int worshipOf; // worship items tracked
  final double? worshipScore; // the Worship tab's completion for the day (0 to 1), null when nothing counts
  final bool planDone; // every task of the plan's day done

  double get worshipShare => worshipScore ?? 0;
}

DayStats dayStats(Schedule? schedule, DayLog log, WorshipLog worship, WorshipSettings settings, DateTime date, DateTime today) {
  final tracked = settings.tracked;
  final day = schedule?.dayFor(date);
  final newPages = day?.newPages.toSet() ?? const <int>{};
  var hifz = 0;
  final reviewed = <int>{};
  for (final e in log.items.entries) {
    if (!e.value.complete) continue;
    if (newPages.contains(e.key)) {
      if (day!.half != 1) hifz++; // the first half of a page isn't a memorized page yet
    } else {
      reviewed.add(e.key);
    }
  }
  if (day != null) {
    if (log.major) reviewed.addAll(day.major);
    if (log.minor) reviewed.addAll(day.minor);
    if (log.weekly) reviewed.addAll(day.weekPages);
    if (log.test) reviewed.addAll(day.testPages);
  }
  return DayStats(
    date,
    hifz: hifz,
    review: reviewed.length,
    worship: worship.count(tracked),
    worshipOf: tracked.length,
    worshipScore: settings.score(date, worship),
    planDone: day != null && day.index >= 0 && day.status(log, today) == DayStatus.done,
  );
}

/// Totals of several days.
class WeekStats {
  WeekStats(this.days);
  final List<DayStats> days;

  /// The first [n] days only: a week in progress is counted up to today.
  WeekStats first(int n) => WeekStats(days.take(n).toList());

  int get hifz => days.fold(0, (a, d) => a + d.hifz);
  int get review => days.fold(0, (a, d) => a + d.review);
  int get planDays => days.where((d) => d.planDone).length;
  int get worship => days.fold(0, (a, d) => a + d.worship);
  int get worshipOf => days.fold(0, (a, d) => a + d.worshipOf);
  /// Average of the Worship tab's daily completion over the days that count.
  int get worshipPercent {
    final s = [for (final d in days) if (d.worshipScore != null) d.worshipScore!];
    return s.isEmpty ? 0 : (s.reduce((a, b) => a + b) * 100 / s.length).round();
  }
}

/// The 7 days ending on [end] (oldest first).
WeekStats weekStats(Schedule? schedule, Map<String, DayLog> logs, Map<String, WorshipLog> worship, WorshipSettings settings,
        DateTime end, DateTime today) =>
    WeekStats([
      for (var i = 6; i >= 0; i--)
        dayStats(schedule, logs[dateKey(addDays(end, -i))] ?? DayLog.empty, worship[dateKey(addDays(end, -i))] ?? WorshipLog.empty,
            settings, addDays(end, -i), today),
    ]);
