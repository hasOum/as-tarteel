import '../models/models.dart';
import '../models/worship.dart';
import 'schedule.dart';

/// What was done on one day, for the weekly summary.
class DayStats {
  const DayStats(this.date, {this.hifz = 0, this.review = 0, this.worship = 0, this.worshipOf = 0, this.planDone = false});
  final DateTime date;
  final int hifz; // new pages memorized
  final int review; // pages reviewed (ticked reviews and suggested pages)
  final int worship; // worship items ticked
  final int worshipOf; // worship items tracked
  final bool planDone; // every task of the plan's day done

  double get worshipShare => worshipOf == 0 ? 0 : worship / worshipOf;
}

DayStats dayStats(Schedule? schedule, DayLog log, WorshipLog worship, List<WorshipItem> tracked, DateTime date, DateTime today) {
  final day = schedule?.dayFor(date);
  final newPages = day?.newPages.toSet() ?? const <int>{};
  var hifz = 0;
  final reviewed = <int>{};
  for (final e in log.items.entries) {
    if (!e.value.complete) continue;
    if (newPages.contains(e.key)) {
      hifz++;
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
    planDone: day != null && day.index >= 0 && day.status(log, today) == DayStatus.done,
  );
}

/// Totals of several days.
class WeekStats {
  WeekStats(this.days);
  final List<DayStats> days;
  int get hifz => days.fold(0, (a, d) => a + d.hifz);
  int get review => days.fold(0, (a, d) => a + d.review);
  int get planDays => days.where((d) => d.planDone).length;
  int get worship => days.fold(0, (a, d) => a + d.worship);
  int get worshipOf => days.fold(0, (a, d) => a + d.worshipOf);
  int get worshipPercent => worshipOf == 0 ? 0 : (worship * 100 / worshipOf).round();
}

/// The 7 days ending on [end] (oldest first).
WeekStats weekStats(Schedule? schedule, Map<String, DayLog> logs, Map<String, WorshipLog> worship, List<WorshipItem> tracked,
        DateTime end, DateTime today) =>
    WeekStats([
      for (var i = 6; i >= 0; i--)
        dayStats(schedule, logs[dateKey(addDays(end, -i))] ?? DayLog.empty, worship[dateKey(addDays(end, -i))] ?? WorshipLog.empty,
            tracked, addDays(end, -i), today),
    ]);
