import 'package:as_tarteel/logic/prayer_times.dart';
import 'package:as_tarteel/logic/schedule.dart';
import 'package:as_tarteel/logic/smart_review.dart';
import 'package:as_tarteel/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('prayer times', () {
    void near(DateTime got, String want) {
      final p = want.split(':').map(int.parse).toList();
      final w = DateTime(got.year, got.month, got.day, p[0], p[1]);
      expect(got.difference(w).inMinutes.abs(), lessThanOrEqualTo(2), reason: '$got vs $want');
    }

    final day = DateTime(2026, 12, 17);
    test('Casablanca, Muslim World League', () {
      final t = PrayerTimes.calculate(day, 33.5731, -7.5898, PrayerMethod.mwl, tzHours: 1);
      for (final (got, want) in [
        (t.fajr, '06:59'), (t.sunrise, '08:28'), (t.dhuhr, '13:27'), //
        (t.asr, '16:06'), (t.maghrib, '18:24'), (t.isha, '19:48'),
      ]) {
        near(got, want);
      }
    });
    test('Makkah, Umm al-Qura (Isha 90 minutes after Maghrib)', () {
      final t = PrayerTimes.calculate(day, 21.4225, 39.8262, PrayerMethod.makkah, tzHours: 3);
      near(t.fajr, '05:30');
      near(t.dhuhr, '12:17');
      near(t.asr, '15:21');
      near(t.maghrib, '17:42');
      near(t.isha, '19:12');
    });
    test('Paris and the next prayer', () {
      final t = PrayerTimes.calculate(day, 48.8566, 2.3522, PrayerMethod.mwl, tzHours: 1);
      near(t.fajr, '06:43');
      near(t.isha, '18:44');
      expect(t.next(DateTime(2026, 12, 17, 13))!.key, 'asr');
      expect(t.next(DateTime(2026, 12, 17, 23)), isNull);
    });
    test('far north in summer still gives times', () {
      final t = PrayerTimes.calculate(DateTime(2026, 6, 21), 59.33, 18.07, PrayerMethod.mwl, tzHours: 2);
      expect(t.fajr.isBefore(t.sunrise), isTrue);
      expect(t.isha.isAfter(t.maghrib), isTrue);
    });
    test('place is saved and read back', () {
      const p = PrayerPlace('Fes', 34.0181, -5.0078);
      final back = PrayerPlace.decode(p.encode())!;
      expect(back.name, 'Fes');
      expect(back.lat, 34.0181);
      expect(PrayerPlace.decode('nonsense'), isNull);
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
