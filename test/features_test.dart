import 'package:as_tarteel/logic/prayer_times.dart';
import 'package:as_tarteel/logic/schedule.dart';
import 'package:as_tarteel/logic/smart_review.dart';
import 'package:as_tarteel/models/models.dart';
import 'package:as_tarteel/models/worship.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('prayer times', () {
    test('the next prayer of the day', () {
      final t = PrayerTimes.at(const PrayerPlace(33.5731, -7.5898, method: 'morocco'), DateTime(2026, 12, 17))!;
      expect(t.prayers.keys, ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']);
      expect(t.next(t.prayers['fajr']!.subtract(const Duration(minutes: 1)))!.key, 'fajr');
      expect(t.next(t.prayers['dhuhr']!)!.key, 'asr');
      expect(t.next(DateTime(2026, 12, 17, 23, 59)), isNull);
      expect(PrayerTimes.at(null, DateTime(2026, 12, 17)), isNull);
    });
    test('the usual calculation for a place, and the nearest city name', () {
      expect(suggestedMethod(33.57, -7.59), 'morocco'); // Casablanca
      expect(suggestedMethod(21.42, 39.83), 'ummAlQura'); // Makkah
      expect(suggestedMethod(48.86, 2.35), 'france'); // Paris
      expect(suggestedMethod(51.51, -0.13), 'mwl'); // London
      expect(PrayerCity.near(34.03, -5.0, arabic: false), 'Fes');
      expect(PrayerCity.near(34.03, -5.0, arabic: true), 'فاس');
      expect(PrayerCity.near(0, 0, arabic: false), isNull);
    });
  });

  group('suggested review', () {
    final today = DateTime(2026, 12, 17);
    test('weak and long-unreviewed pages come first, today\'s pages are skipped', () {
      final pages = {
        1: const PageState(color: PageColor.green),
        2: const PageState(color: PageColor.red),
        3: const PageState(color: PageColor.yellow),
        4: const PageState(color: PageColor.green),
        5: const PageState(color: PageColor.red),
      };
      final seen = {
        1: addDays(today, -40),
        2: addDays(today, -1),
        3: addDays(today, -10),
        4: addDays(today, -2),
      };
      final s = suggestReview(known: [1, 2, 3, 4, 5], pages: pages, seen: seen, today: today, skip: {5}, count: 3);
      expect(s.map((e) => e.page), [2, 3, 1]); // red, yellow, then a strong page not seen for 40 days
      expect(s[1].daysSince, 10);
      expect(suggestReview(known: [1], pages: pages, seen: seen, today: today, count: 0), isEmpty);
    });

    test('last reviewed comes from the ticks in the daily logs', () {
      final plan = Plan(start: DateTime(2026, 12, 1), reviewPages: [for (var p = 582; p <= 604; p++) p], newPages: const []);
      final sched = Schedule.build(plan);
      final d2 = sched.dayFor(DateTime(2026, 12, 2));
      final logs = {
        '2026-12-02': const DayLog(major: true),
        '2026-12-05': const DayLog(items: {590: PageCount(ok: true)}),
      };
      final seen = lastReviewed(sched, logs, const {});
      for (final p in d2.major.where((p) => p != 590)) {
        expect(seen[p], DateTime(2026, 12, 2), reason: 'page $p');
      }
      expect(seen[590], DateTime(2026, 12, 5));
    });
  });

  test('new reminders are added (off) to a saved list', () {
    final saved = [const Reminder('fajr', 5, 0, true)];
    final all = Reminder.withDefaults(saved);
    expect(all.first.hour, 5);
    expect(all.map((r) => r.id), containsAll(['wird', 'adhkarMorning', 'night']));
    expect(all.firstWhere((r) => r.id == 'wird').enabled, isFalse);
    expect(Reminder.withDefaults(const []).where((r) => r.enabled).length, 5);
  });
}
