import '../models/models.dart';

enum DayKind { test, retest, hifz, weekly, review }

/// [unrecorded]: a past day before the user's first tick, so not a missed one.
enum DayStatus { upcoming, today, done, partial, missed, unrecorded }

class Task {
  final String kind; // test, page, weekly, minor, major
  final int page;
  const Task._(this.kind, [this.page = 0]);
  static const test = Task._('test');
  static const weekly = Task._('weekly');
  static const minor = Task._('minor');
  static const major = Task._('major');
  factory Task.page(int p) => Task._('page', p);
}

/// What to do on one day of the plan.
class DayPlan {
  final int index; // days since the plan's start
  final DateTime date;
  final DayKind kind;
  final List<int> testPages; // test days: pages to recite and colour
  final List<int> newPages; // hifz days: pages to memorize
  final int half; // half-page pace: 1 = first half of the page, 2 = second half; 0 = whole pages
  final List<int> weekPages; // weekly review: pages memorized this week
  final List<int> minor; // the last pages memorized (as many as the plan says)
  final List<int> major; // rotation through everything memorized

  const DayPlan({
    required this.index,
    required this.date,
    required this.kind,
    this.testPages = const [],
    this.newPages = const [],
    this.half = 0,
    this.weekPages = const [],
    this.minor = const [],
    this.major = const [],
  });

  int get week => index ~/ 7 + 1;
  String get key => dateKey(date);

  /// Each task of the day and whether [log] shows it done.
  List<(Task, bool)> tasks(DayLog log) => [
        if (kind == DayKind.test || kind == DayKind.retest) (Task.test, log.test),
        for (final p in newPages) (Task.page(p), log.items[p]?.complete ?? false),
        if (kind == DayKind.weekly && weekPages.isNotEmpty) (Task.weekly, log.weekly),
        if (minor.isNotEmpty) (Task.minor, log.minor),
        if (major.isNotEmpty) (Task.major, log.major),
      ];

  DayStatus status(DayLog? log, DateTime today) {
    final t = tasks(log ?? DayLog.empty);
    final done = t.where((e) => e.$2).length;
    if (t.isNotEmpty && done == t.length) return DayStatus.done;
    final d = daysBetween(today, date);
    if (d > 0) return DayStatus.upcoming;
    if (d == 0) return DayStatus.today;
    return done > 0 || (log?.any ?? false) ? DayStatus.partial : DayStatus.missed;
  }
}

/// [edited] as an edit of [old] made on [today]. The new pages of past days stay on their days, in the
/// order they were given, and only the pages after them follow a new order or selection. The new pace
/// starts today (see [Plan.editedFrom]).
Plan editPlan(Plan old, Plan edited, DateTime today) {
  final plan = edited.editedFrom(old, today);
  if (daysBetween(old.start, plan.start) != 0 || daysBetween(plan.start, today) <= 0) return plan;
  final chosen = plan.newPages.toSet();
  final sameChoice = chosen.length == old.newPages.length &&
      old.newPages.every(chosen.contains) &&
      plan.newUnit == old.newUnit &&
      plan.fromEnd == old.fromEnd;
  if (sameChoice) return plan.copyWith(newPages: old.newPages);
  final past = <int>{
    for (final d in Schedule.build(old).days)
      if (daysBetween(d.date, today) > 0) ...d.newPages.where(chosen.contains),
  };
  return plan.copyWith(newPages: [...past, ...plan.newPages.where((p) => !past.contains(p))]);
}

/// Builds the day-by-day schedule from a plan. The schedule is fixed by the plan, so a day
/// always shows the same tasks; what was done is kept per date in [DayLog]s.
class Schedule {
  Schedule._(this.plan, this.days);
  final Plan plan;
  final List<DayPlan> days;

  factory Schedule.build(Plan plan) {
    final review = {...plan.reviewPages}.toList()..sort();
    final newPages = plan.newPages;
    final offset = plan.testWeek && review.isNotEmpty ? 7 : 0;

    final days = <DayPlan>[];
    final assigned = <int>[];
    var next = 0;
    var majorPtr = 0;
    final memorizedOn = <(int, int)>[]; // (day index, page)
    var halfDone = false; // the first half of the next page has been scheduled
    var lastHifz = offset - 1;

    for (var d = 0;; d++) {
      final date = addDays(plan.start, d);
      if (d < offset) {
        if (d < 6) {
          final size = (review.length + 5) ~/ 6;
          final from = d * size;
          final pages = from < review.length ? review.sublist(from, (from + size).clamp(0, review.length)) : <int>[];
          days.add(DayPlan(index: d, date: date, kind: DayKind.test, testPages: pages));
        } else {
          days.add(DayPlan(index: d, date: date, kind: DayKind.retest, testPages: review));
        }
        continue;
      }

      final pace = plan.paceOn(date);
      final perDay = pace.halfPage ? 1 : pace.newPerDay.clamp(1, 20);
      final reviewPerDay = pace.reviewPerDay.clamp(5, 604);
      final minorSize = pace.minorPages.clamp(1, 604);
      final hifzDay = pace.weekdays.contains(date.weekday);
      memorizedOn.removeWhere((e) => d - e.$1 >= 7);
      final thisWeek = [for (final (_, p) in memorizedOn) p];
      final hasNew = next < newPages.length;
      final DayKind kind;
      var todayNew = <int>[];
      var weekPages = <int>[];
      var half = 0;
      if (hasNew && hifzDay) {
        kind = DayKind.hifz;
        todayNew = newPages.sublist(next, (next + perDay).clamp(0, newPages.length));
        if (pace.halfPage) half = halfDone ? 2 : 1;
      } else if (!hifzDay && thisWeek.isNotEmpty) {
        kind = DayKind.weekly;
        weekPages = thisWeek;
      } else {
        kind = DayKind.review;
      }

      // Minor review: the last pages memorized before today.
      final minor = assigned.length > minorSize ? assigned.sublist(assigned.length - minorSize) : [...assigned];
      // Major review: everything else that is known, a fixed number of pages a day, in rotation.
      final minorSet = minor.toSet();
      final pool = {...review, ...assigned}.where((p) => !minorSet.contains(p)).toList()..sort();
      var major = <int>[];
      if (pool.isNotEmpty) {
        final n = reviewPerDay > pool.length ? pool.length : reviewPerDay;
        final from = majorPtr % pool.length;
        major = [for (var i = 0; i < n; i++) pool[(from + i) % pool.length]];
        majorPtr = from + n;
      }

      days.add(DayPlan(
        index: d,
        date: date,
        kind: kind,
        newPages: todayNew,
        half: half,
        weekPages: weekPages,
        minor: minor..sort(),
        major: major,
      ));

      if (kind == DayKind.hifz) {
        halfDone = half == 1;
        if (!halfDone) {
          assigned.addAll(todayNew);
          memorizedOn.addAll([for (final p in todayNew) (d, p)]);
          next += todayNew.length;
        }
        lastHifz = d;
      }
      // Stop a week after the last new page, or after four weeks for a review-only plan.
      final end = newPages.isEmpty ? offset + 27 : lastHifz + 7;
      if (next >= newPages.length && d >= end) break;
    }
    return Schedule._(plan, days);
  }

  DateTime get lastNewDay => days.lastWhere((d) => d.kind == DayKind.hifz, orElse: () => days.last).date;

  /// The day plan for [date]; after the end of the schedule, a review day in the same rotation.
  DayPlan dayFor(DateTime date) {
    final i = daysBetween(plan.start, date);
    if (i >= 0 && i < days.length) return days[i];
    if (i < 0) return DayPlan(index: i, date: dayOnly(date), kind: DayKind.review);
    final last = days.last;
    final pool = {...plan.reviewPages, ...plan.newPages}.toList()..sort();
    if (pool.isEmpty) return DayPlan(index: i, date: dayOnly(date), kind: DayKind.review);
    final n = plan.reviewPerDay > pool.length ? pool.length : plan.reviewPerDay;
    final from = ((i - last.index) * n) % pool.length;
    return DayPlan(
      index: i,
      date: dayOnly(date),
      kind: DayKind.review,
      major: [for (var k = 0; k < n; k++) pool[(from + k) % pool.length]],
    );
  }

  /// Consecutive completed days, ending today (or yesterday if today isn't finished yet).
  int streak(Map<String, DayLog> logs, DateTime today) {
    bool full(DateTime x) => dayFor(x).status(logs[dateKey(x)], today) == DayStatus.done;
    var d = dayOnly(today);
    if (!full(d)) d = addDays(d, -1);
    var n = 0;
    while (daysBetween(plan.start, d) >= 0 && full(d)) {
      n++;
      d = addDays(d, -1);
    }
    return n;
  }

  /// New pages whose day has passed without being completed.
  List<int> unfinishedNew(Map<String, DayLog> logs, DateTime today) => [
        for (final d in days)
          if (d.half != 1 && daysBetween(d.date, today) > 0)
            for (final p in d.newPages)
              if (!(logs[d.key]?.items[p]?.complete ?? false)) p,
      ];
}
