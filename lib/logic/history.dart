import '../models/models.dart';
import 'schedule.dart';

/// How a page was gone over on a day. [extra] is a page reviewed on top of the plan (a suggested page).
enum ReviewKind { memorized, major, minor, weekly, test, extra }

/// The pages gone over on [date], by kind. The pages noted in the log when it was ticked come first (see
/// [DayLog.seen]), so changing the plan later doesn't rewrite them; older logs follow the schedule.
Map<ReviewKind, List<int>> reviewsOn(Schedule? schedule, DateTime date, DayLog log) {
  final day = schedule?.dayFor(date);
  final fresh = {...?log.seen['new']};
  final halves = <int>{};
  if (day != null) {
    for (final p in day.newPages) {
      if (day.half == 1) {
        halves.add(p); // half a page isn't a memorized page yet
      } else if (log.items[p]?.complete ?? false) {
        fresh.add(p);
      }
    }
  }
  final out = {
    ReviewKind.memorized: fresh.toList(),
    if (log.major) ReviewKind.major: log.seen['major'] ?? day?.major ?? const <int>[],
    if (log.minor) ReviewKind.minor: log.seen['minor'] ?? day?.minor ?? const <int>[],
    if (log.weekly) ReviewKind.weekly: log.seen['weekly'] ?? day?.weekPages ?? const <int>[],
    if (log.test) ReviewKind.test: log.seen['test'] ?? day?.testPages ?? const <int>[],
    ReviewKind.extra: [
      for (final e in log.items.entries)
        if (e.value.complete && !fresh.contains(e.key) && !halves.contains(e.key)) e.key,
    ],
  };
  return out..removeWhere((_, pages) => pages.isEmpty);
}

/// [log] with the pages of [day] noted next to what is ticked. What was noted before stays.
DayLog noteSeen(DayPlan day, DayLog log) => log.copyWith(seen: {
      if (log.major) 'major': log.seen['major'] ?? day.major,
      if (log.minor) 'minor': log.seen['minor'] ?? day.minor,
      if (log.weekly) 'weekly': log.seen['weekly'] ?? day.weekPages,
      if (log.test) 'test': log.seen['test'] ?? day.testPages,
      'new': [
        for (final p in {...?log.seen['new'], if (day.half != 1) ...day.newPages})
          if (log.items[p]?.complete ?? false) p,
      ],
    }..removeWhere((_, pages) => pages.isEmpty));

/// One day of the review history: the pages gone over, and the colours given.
class HistoryDay {
  const HistoryDay(this.date, this.reviews, this.colors);
  final DateTime date;
  final Map<ReviewKind, List<int>> reviews;
  final Map<PageColor, List<int>> colors;
}

/// The days with something recorded, newest first. With [page], only what concerns that page.
/// Days with nothing are left out: a history shows what was done, never what wasn't.
List<HistoryDay> reviewHistory(Schedule? schedule, Map<String, DayLog> logs, Map<int, PageState> pages, {int? page}) {
  final reviews = <String, Map<ReviewKind, List<int>>>{};
  final colors = <String, Map<PageColor, List<int>>>{};
  for (final e in logs.entries) {
    final r = reviewsOn(schedule, parseDateKey(e.key), e.value)..removeWhere((_, ps) => page != null && !ps.contains(page));
    if (r.isNotEmpty) reviews[e.key] = page == null ? r : r.map((k, _) => MapEntry(k, [page]));
  }
  for (final e in pages.entries) {
    if (page != null && e.key != page) continue;
    for (final (at, c) in e.value.history) {
      ((colors[dateKey(at)] ??= {})[c] ??= []).add(e.key);
    }
  }
  final keys = {...reviews.keys, ...colors.keys}.toList()..sort((a, b) => b.compareTo(a));
  return [for (final k in keys) HistoryDay(parseDateKey(k), reviews[k] ?? const {}, colors[k] ?? const {})];
}
