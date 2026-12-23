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
    // Giving a page a colour is a review of it too.
    for (final d in [e.value.doneAt, e.value.colorAt]) {
      if (d != null) mark([e.key], dayOnly(d));
    }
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

/// How many days after its last review a page comes back: weak pages sooner, strong pages later.
int reviewAfter(PageColor c) => switch (c) {
      PageColor.red => 1,
      PageColor.yellow => 3,
      PageColor.none || PageColor.green => 7,
    };

/// Picks up to [count] pages whose turn has come (see [reviewAfter]): red first, then yellow, not yet coloured
/// and green, the longest waiting first. A page never reviewed is due. Pages in [skip] (already due today) are
/// left out; pages in [ticked] (reviewed today from this list) stay in it.
List<ReviewSuggestion> suggestReview({
  required Iterable<int> known,
  required Map<int, PageState> pages,
  required Map<int, DateTime> seen,
  required DateTime today,
  Set<int> skip = const {},
  Set<int> ticked = const {},
  int count = 3,
}) {
  if (count <= 0) return const [];
  final out = <ReviewSuggestion>[];
  for (final p in known.toSet()) {
    if (skip.contains(p)) continue;
    final color = pages[p]?.color ?? PageColor.none;
    final last = seen[p];
    final days = last == null ? null : daysBetween(last, today);
    if (!ticked.contains(p) && days != null && days < reviewAfter(color)) continue;
    final rank = switch (color) {
      PageColor.red => 3,
      PageColor.yellow => 2,
      PageColor.none => 1,
      PageColor.green => 0,
    };
    out.add(ReviewSuggestion(p, color, days == 0 ? null : days, rank * 1000.0 + (days ?? 45).clamp(0, 999)));
  }
  int byNeed(ReviewSuggestion a, ReviewSuggestion b) => b.score != a.score ? b.score.compareTo(a.score) : a.page.compareTo(b.page);
  out.sort(byNeed);
  final kept = [
    ...out.where((e) => ticked.contains(e.page)),
    ...out.where((e) => !ticked.contains(e.page)),
  ].take(count).toList();
  return kept..sort(byNeed);
}
