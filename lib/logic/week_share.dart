import '../models/models.dart';
import '../models/worship.dart';
import 'schedule.dart';
import 'weekly.dart';

/// What the shared weekly image can say.
enum ShareLine { hifz, review, quran, prayers, adhkar, fasting }

/// One week, reduced to counts. Only the built-in worship is counted, never the user's own items, notes, duas,
/// page colours or excuse days, and there is no "out of": a lower number says nothing about why.
Map<ShareLine, int> shareLines(
  Schedule? schedule,
  Map<String, DayLog> logs,
  Map<String, WorshipLog> worship,
  WorshipSettings settings,
  DateTime start,
  DateTime today,
) {
  final week = weekStats(schedule, logs, worship, settings, addDays(start, 6), today);
  final tracked = {for (final i in settings.tracked) if (!i.custom) i.id};
  int count(Set<String> ids) => [
        for (var i = 0; i < 7; i++) (worship[dateKey(addDays(start, i))] ?? WorshipLog.empty).done.where((d) => ids.contains(d) && tracked.contains(d)).length,
      ].fold(0, (a, b) => a + b);
  return {
    ShareLine.hifz: week.hifz,
    ShareLine.review: week.review,
    ShareLine.quran: count({'quranReading'}),
    ShareLine.prayers: count({...Worship.prayers}),
    ShareLine.adhkar: count({for (final i in Worship.builtIn) if (i.group == WorshipGroup.adhkar) i.id}),
    ShareLine.fasting: count({'fast'}),
  }..removeWhere((_, n) => n == 0);
}

/// The lines chosen at first. Fasting is left to the user, and so are the prayers in a week with an excuse.
Set<ShareLine> defaultShareLines(Map<ShareLine, int> lines, WorshipSettings settings, DateTime start) {
  final excuse = [for (var i = 0; i < 7; i++) settings.excused(dateKey(addDays(start, i)))].contains(true);
  return {
    for (final l in lines.keys)
      if (l != ShareLine.fasting && !(l == ShareLine.prayers && excuse)) l,
  };
}
