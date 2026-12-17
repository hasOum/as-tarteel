import '../models/models.dart';
import 'schedule.dart';

/// A page the app suggests reviewing today, and why.
class ReviewSuggestion {
  const ReviewSuggestion(this.page, this.color, this.daysSince, this.score);
  final int page;
  final PageColor color;

  /// Days since the page was last reviewed, or null if the app has no record of it.
  final int? daysSince;
  final double score;
}

/// When each page was last reviewed or recited, from the daily logs and the pages' own records.
Map<int, DateTime> lastReviewed(Schedule schedule, Map<String, DayLog> logs, Map<int, PageState> pages) {
  final seen = <int, DateTime>{};
  void mark(Iterable<int> ps, DateTime d) {
    for (final p in ps) {
      final old = seen[p];
      if (old == null || d.isAfter(old)) seen[p] = d;
    }
  }

  for (final e in pages.entries) {
    final d = e.value.doneAt;
    if (d != null) mark([e.key], dayOnly(d));
  }
  for (final e in logs.entries) {
    final date = parseDateKey(e.key);
    final log = e.value;
    final day = schedule.dayFor(date);
    if (log.major) mark(day.major, date);
    if (log.minor) mark(day.minor, date);
    if (log.weekly) mark(day.weekPages, date);
    if (log.test) mark(day.testPages, date);
    mark([for (final i in log.items.entries) if (i.value.ok || i.value.total > 0) i.key], date);
  }
  return seen;
}

/// Picks the [count] pages that most need review: weak colours first (red, then yellow, then not yet
/// coloured), then the pages not reviewed for the longest time. Pages in [skip] (already due today) are left out.
List<ReviewSuggestion> suggestReview({
  required Iterable<int> known,
  required Map<int, PageState> pages,
  required Map<int, DateTime> seen,
  required DateTime today,
  Set<int> skip = const {},
  int count = 3,
}) {
  if (count <= 0) return const [];
  final out = <ReviewSuggestion>[];
  for (final p in known.toSet()) {
    if (skip.contains(p)) continue;
    final color = pages[p]?.color ?? PageColor.none;
    final last = seen[p];
    final days = last == null ? null : daysBetween(last, today);
    if (days == 0) continue; // reviewed today already
    final weight = switch (color) {
      PageColor.red => 40.0,
      PageColor.yellow => 25.0,
      PageColor.none => 10.0,
      PageColor.green => 0.0,
    };
    // A strong page needs review less often: its days count for less.
    final age = (days ?? 45).clamp(0, 60).toDouble();
    final score = weight + (color == PageColor.green ? age / 2 : age);
    out.add(ReviewSuggestion(p, color, days, score));
  }
  out.sort((a, b) => b.score != a.score ? b.score.compareTo(a.score) : a.page.compareTo(b.page));
  return out.take(count).toList();
}
