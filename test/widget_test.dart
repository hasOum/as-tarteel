import 'package:as_tarteel/data/quran.dart';
import 'package:as_tarteel/logic/schedule.dart';
import 'package:as_tarteel/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const h = Riwayah.hafs;
  const w = Riwayah.warsh;

  test('page data for Hafs and Warsh', () {
    expect(Quran.startPage(h, 36), 440);
    expect(Quran.startPage(h, 48), 511);
    expect(Quran.endPage(h, 47), 510);
    expect(Quran.ayahCount(h, 2), 286);
    expect(Quran.ayahCount(w, 2), 285); // Madani count
    expect(Quran.juzOfPage(w, 582), 30);
    expect(Quran.surahsOnPage(h, 604), [112, 113, 114]);
  });

  test('memorization order: from the end of Juz Amma', () {
    final pages = Quran.orderedPages(h, [for (var s = 78; s <= 114; s++) s], fromEnd: true);
    expect(pages.first, 604);
    expect(pages.last, 582); // page 583 is shared with An-Nazi'at, so it comes earlier
    expect(pages.toSet().length, pages.length);
  });

  final review = Quran.pagesOfSurahs(h, [36, 37, 38, for (var s = 48; s <= 114; s++) s]);
  final fresh = Quran.orderedPages(h, [for (var s = 39; s <= 47; s++) s], fromEnd: false, exclude: review.toSet());
  final start = DateTime(2026, 12, 15);

  test('schedule with a test week, 1 page a day, 6 days a week', () {
    final plan = Plan(start: start, reviewPages: review, newPages: fresh, testWeek: true);
    final s = Schedule.build(plan);
    expect(s.days[0].kind, DayKind.test);
    expect(s.days[0].testPages.first, review.first);
    expect(s.days[6].kind, DayKind.retest);
    expect(s.days[7].kind, DayKind.hifz);
    expect(s.days[7].newPages, [fresh.first]);
    expect(s.days[7].minor, isEmpty);
    expect(s.days[7].major.length, 20);
    expect(s.days[13].kind, DayKind.weekly); // 7th day of the first hifz week
    expect(s.days[13].weekPages.length, 6);
    expect(s.days[14].kind, DayKind.hifz);
    expect(s.days[14].minor.length, 6);
    // Every new page is scheduled exactly once.
    final all = [for (final d in s.days) ...d.newPages];
    expect(all, fresh);
    // About 52 pages at 6 a week: ~9 weeks of hifz after the test week.
    expect(s.lastNewDay.isAfter(addDays(start, 7 + 7 * 8)), isTrue);
  });

  test('day status and streak', () {
    final plan = Plan(start: start, reviewPages: review, newPages: fresh, newPerDay: 2);
    final s = Schedule.build(plan);
    final d0 = s.days[0];
    final today = addDays(start, 2);
    expect(d0.status(null, today), DayStatus.unrecorded);
    final full = DayLog(items: {for (final p in d0.newPages) p: const PageCount(ok: true)}, major: true);
    expect(d0.minor, isEmpty);
    expect(d0.status(full, today), DayStatus.done);
    expect(d0.status(const DayLog(major: true), today), DayStatus.partial);
    expect(s.days[3].status(null, today), DayStatus.upcoming);
    final d1 = s.days[1];
    final logs = {
      d0.key: full,
      d1.key: DayLog(items: {for (final p in d1.newPages) p: const PageCount(ok: true)}, minor: true, major: true),
    };
    expect(s.streak(logs, today), 2);
  });

  test('review-only plan rotates through all pages', () {
    final plan = Plan(start: start, reviewPages: review, newPages: const [], reviewPerDay: 40);
    final s = Schedule.build(plan);
    expect(s.days.every((d) => d.kind == DayKind.review), isTrue);
    final seen = {for (final d in s.days.take(3)) ...d.major};
    expect(seen.length, review.length); // 113 pages in 3 days of 40
  });

  test('legacy plans still load', () {
    final p = Plan.fromMap({'start': '2026-12-15', 'memorized': [440, 441], 'newPages': [459]});
    expect(p.reviewPages, [440, 441]);
    expect(p.testWeek, isTrue);
    expect(p.riwayah, Riwayah.hafs);
  });

  test('juz and hizb portions', () {
    expect(Quran.pagesOfHizb(60).first, 591);
    expect(Quran.pagesOfHizb(60).last, 604);
    expect(Quran.pagesOfHizb(1), [for (var p = 1; p <= 10; p++) p]);
    expect(Quran.pagesOfJuz(h, 30).first, 582);
    final order = Quran.orderByGroups(h, Unit.juz, {...Quran.pagesOfJuz(h, 29), ...Quran.pagesOfJuz(h, 30)}, fromEnd: true);
    expect(order.first, 582); // juz 30 first, its pages in reading order
    expect(order.last, 581);
  });
}
