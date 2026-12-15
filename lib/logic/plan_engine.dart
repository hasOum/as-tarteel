import '../models/models.dart';

enum Phase { before, test, yellow, red, uncoloured, newMemo, review }

class TodayPlan {
  final Phase phase;
  final int dayIndex; // days since the plan's start (negative before it)
  final int week; // 1-based, 0 before the start
  final bool weeklyReviewDay;
  final List<int> testPages; // week 1: pages to test today
  final int testColoured;
  final List<int> suggested; // pages for the 9-then-30 counter
  final List<int> minor;
  final List<int> major;
  final int cycleDay; // 1-based
  final int cycleLength;
  final int weeksLeft;

  const TodayPlan({
    required this.phase,
    required this.dayIndex,
    required this.week,
    required this.weeklyReviewDay,
    required this.testPages,
    required this.testColoured,
    required this.suggested,
    required this.minor,
    required this.major,
    required this.cycleDay,
    required this.cycleLength,
    required this.weeksLeft,
  });
}

/// Works out what to do today from the plan and the state of every page.
/// The phases follow the pages, not the calendar: yellow pages first, then red,
/// then new memorization, so the plan stretches or shrinks with real progress.
class PlanEngine {
  static const int minorSize = 20;
  static const int majorChunk = 40; // about two juz

  static TodayPlan compute(Plan plan, Map<int, PageState> pages, DateTime today) {
    PageState st(int p) => pages[p] ?? PageState.empty;
    final d = daysBetween(plan.start, today);
    final memorized = [...plan.memorized]..sort();
    final newPages = [...plan.newPages]..sort();

    final yellow = memorized.where((p) => st(p).color == PageColor.yellow && !st(p).done).toList();
    final red = memorized.where((p) => st(p).color == PageColor.red && !st(p).done).toList();
    final uncoloured = memorized.where((p) => st(p).color == PageColor.none && !st(p).done).toList();
    final newLeft = newPages.where((p) => !st(p).done).toList();

    int ceilDiv(int a, int b) => b <= 0 ? 0 : (a + b - 1) ~/ b;
    var weeksLeft = ceilDiv(yellow.length, plan.yellowPerDay * 6) +
        ceilDiv(red.length, plan.redPerDay * 6) +
        ceilDiv(newLeft.length, plan.newPerDay * 6);

    Phase phase;
    var suggested = <int>[];
    var testPages = <int>[];
    var testColoured = 0;

    if (d < 0) {
      phase = Phase.before;
      weeksLeft += 1;
    } else if (d < 7) {
      phase = Phase.test;
      weeksLeft += 1;
      final dow = d % 7;
      if (dow < 6 && memorized.isNotEmpty) {
        final size = ceilDiv(memorized.length, 6);
        final from = dow * size;
        if (from < memorized.length) {
          testPages = memorized.sublist(from, (from + size).clamp(0, memorized.length));
          testColoured = testPages.where((p) => st(p).color != PageColor.none).length;
        }
      }
    } else if (yellow.isNotEmpty) {
      phase = Phase.yellow;
      suggested = yellow.take(plan.yellowPerDay).toList();
    } else if (red.isNotEmpty) {
      phase = Phase.red;
      suggested = red.take(plan.redPerDay).toList();
    } else if (uncoloured.isNotEmpty) {
      phase = Phase.uncoloured;
    } else if (newLeft.isNotEmpty) {
      phase = Phase.newMemo;
      suggested = newLeft.take(plan.newPerDay).toList();
    } else {
      phase = Phase.review;
    }

    // Pages that count as known: memorized and green or recovered, plus finished new pages.
    final known = <int>{
      ...memorized.where((p) => st(p).color == PageColor.green || st(p).done),
      ...newPages.where((p) => st(p).done),
    }.toList()
      ..sort();

    // Minor review: the 20 known pages just before today's new page, or the last 20 finished.
    List<int> minor;
    if (phase == Phase.newMemo && suggested.isNotEmpty) {
      final before = known.where((p) => p < suggested.first).toList();
      minor = before.length > minorSize ? before.sublist(before.length - minorSize) : before;
    } else {
      final finished = [...memorized, ...newPages].where((p) => st(p).done && st(p).doneAt != null).toList()
        ..sort((a, b) => st(b).doneAt!.compareTo(st(a).doneAt!));
      minor = finished.take(minorSize).toList()..sort();
    }

    // Major review: everything else that is known, two juz a day in rotation.
    final pool = known.where((p) => !minor.contains(p)).toList();
    var major = <int>[];
    var cycleLength = 0;
    var cycleDay = 0;
    if (pool.isNotEmpty && phase != Phase.test && phase != Phase.before) {
      cycleLength = ceilDiv(pool.length, majorChunk);
      final i = d < 0 ? 0 : d % cycleLength;
      major = pool.sublist(i * majorChunk, ((i + 1) * majorChunk).clamp(0, pool.length));
      cycleDay = i + 1;
    }

    return TodayPlan(
      phase: phase,
      dayIndex: d,
      week: d < 0 ? 0 : d ~/ 7 + 1,
      weeklyReviewDay: d >= 0 && d % 7 == 6,
      testPages: testPages,
      testColoured: testColoured,
      suggested: suggested,
      minor: minor,
      major: major,
      cycleDay: cycleDay,
      cycleLength: cycleLength,
      weeksLeft: weeksLeft,
    );
  }

  /// Consecutive full days ending today (or yesterday if today isn't full yet).
  static int streak(Map<String, DayLog> days, DateTime today) {
    var x = dayOnly(today);
    if ((days[dateKey(x)]?.level ?? 0) < 2) x = DateTime(x.year, x.month, x.day - 1);
    var n = 0;
    while ((days[dateKey(x)]?.level ?? 0) == 2) {
      n++;
      x = DateTime(x.year, x.month, x.day - 1);
    }
    return n;
  }
}
