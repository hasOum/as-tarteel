import 'package:as_tarteel/data/quran.dart';
import 'package:as_tarteel/logic/plan_engine.dart';
import 'package:as_tarteel/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Yassmine's plan: Ya-Sin..Sad and Al-Fath..An-Nas known, Az-Zumar..Muhammad new.
  final known = Quran.pagesOfSurahs([36, 37, 38, for (var s = 48; s <= 114; s++) s]);
  final fresh = Quran.pagesOfSurahs([for (var s = 39; s <= 47; s++) s]).where((p) => !known.contains(p)).toList();
  final plan = Plan(start: DateTime(2026, 12, 15), memorized: known, newPages: fresh);

  test('surah data matches the Madinah mushaf', () {
    expect(Quran.startPageOfSurah(36), 440);
    expect(Quran.startPageOfSurah(48), 511);
    expect(Quran.startPageOfSurah(39), 458);
    expect(Quran.endPageOfSurah(47), 510);
    expect(Quran.juzOfPage(582), 30);
    expect(fresh.first, 459); // page 458 holds the end of Sad, already known
    expect(fresh.last, 510);
  });

  test('before the start', () {
    final tp = PlanEngine.compute(plan, {}, DateTime(2026, 12, 14));
    expect(tp.phase, Phase.before);
    expect(tp.week, 0);
  });

  test('week 1 splits the known pages into six test days', () {
    final tp = PlanEngine.compute(plan, {}, DateTime(2026, 12, 15));
    expect(tp.phase, Phase.test);
    expect(tp.testPages.first, known.first);
    final last = PlanEngine.compute(plan, {}, DateTime(2026, 12, 20));
    expect(last.testPages.last, 604);
    expect(PlanEngine.compute(plan, {}, DateTime(2026, 12, 21)).weeklyReviewDay, isTrue);
  });

  test('yellow before red, then new pages', () {
    final pages = {for (final p in known) p: const PageState(color: PageColor.green)};
    pages[520] = const PageState(color: PageColor.red);
    pages[530] = const PageState(color: PageColor.yellow);
    pages[531] = const PageState(color: PageColor.yellow);
    pages[532] = const PageState(color: PageColor.yellow);
    final day = DateTime(2026, 12, 23);
    var tp = PlanEngine.compute(plan, pages, day);
    expect(tp.phase, Phase.yellow);
    expect(tp.suggested, [530, 531]);

    for (final p in [530, 531, 532]) {
      pages[p] = PageState(color: PageColor.yellow, done: true, doneAt: DateTime(2026, 12, 22));
    }
    tp = PlanEngine.compute(plan, pages, day);
    expect(tp.phase, Phase.red);
    expect(tp.suggested, [520]);
    expect(tp.minor, [530, 531, 532]);

    pages[520] = PageState(color: PageColor.red, done: true, doneAt: DateTime(2026, 12, 23));
    tp = PlanEngine.compute(plan, pages, day);
    expect(tp.phase, Phase.newMemo);
    expect(tp.suggested, [459]);
    // Minor review: the 20 known pages right before 459 (Ya-Sin..Sad).
    expect(tp.minor.length, 19);
    expect(tp.minor.last, 458);
    expect(tp.major, isNotEmpty);
    expect(tp.major.every((p) => !tp.minor.contains(p)), isTrue);
  });

  test('streak counts full days in a row', () {
    const full = DayLog(items: {
      459: PageCount(counts: {'l': 3, 'r': 3, 'c': 3, 'dh': 7, 'as': 7, 'ma': 7}),
    }, minor: true);
    final days = {'2027-02-01': full, '2027-02-02': full, '2027-02-03': const DayLog(minor: true)};
    expect(PlanEngine.streak(days, DateTime(2027, 2, 3)), 2);
    expect(full.level, 2);
  });
}
