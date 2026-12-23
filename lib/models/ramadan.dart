import 'package:hijri/hijri_calendar.dart';

import '../data/quran.dart';
import 'models.dart';

/// What is written about fasting one day of Ramadan. A day left blank is just not written.
enum RamadanFast {
  none(''),
  fasted('f'),
  later('q'); // to make up after Ramadan

  const RamadanFast(this.code);
  final String code;
  static RamadanFast of(Object? c) => values.firstWhere((v) => v.code == c, orElse: () => none);
}

/// One Ramadan: when it falls, the khatmah plan, taraweeh and fasting (users/{uid}/extras/ramadan-{year}).
class Ramadan {
  const Ramadan({
    required this.year,
    required this.start,
    required this.length,
    this.khatmas = 1,
    this.pages = const {},
    this.taraweeh = const {},
    this.fast = const {},
    this.madeUp = 0,
  });

  final int year; // Hijri
  final DateTime start; // the first day of fasting
  final int length; // 29 or 30
  final int khatmas; // how many times to complete the Quran
  final Map<String, int> pages; // pages read, by day
  final Map<String, int> taraweeh; // rak'ahs, by evening
  final Map<String, RamadanFast> fast;
  final int madeUp; // days made up since

  static const maxKhatmas = 10;

  /// The calculated (Umm al-Qura) first day; the user can move it to match their country's announcement.
  static DateTime calculatedStart(int year) => dayOnly(HijriCalendar().hijriToGregorian(year, 9, 1));

  /// The Hijri year of the Ramadan to show on [now]: this year's until the end of Shawwal, then the next.
  static int yearFor(DateTime now) {
    final h = HijriCalendar.fromDate(now);
    return h.hMonth <= 10 ? h.hYear : h.hYear + 1;
  }

  factory Ramadan.fromMap(int year, Map<String, dynamic>? m) {
    Map<String, int> ints(Object? v) => {
          if (v is Map)
            for (final e in v.entries)
              if (e.value is num) '${e.key}': (e.value as num).toInt(),
        };
    final start = m?['start'], fast = m?['fast'];
    return Ramadan(
      year: year,
      start: start is String ? parseDateKey(start) : calculatedStart(year),
      length: (m?['length'] as num?)?.toInt() ?? HijriCalendar().getDaysInMonth(year, 9),
      khatmas: ((m?['khatmas'] as num?)?.toInt() ?? 1).clamp(1, maxKhatmas),
      pages: ints(m?['pages']),
      taraweeh: ints(m?['taraweeh']),
      fast: {if (fast is Map) for (final e in fast.entries) '${e.key}': RamadanFast.of(e.value)},
      madeUp: (m?['madeUp'] as num?)?.toInt() ?? 0,
    );
  }

  DateTime get end => addDays(start, length - 1);

  /// The day of Ramadan on [d]: 1 to [length], or outside that range before and after.
  int dayOf(DateTime d) => daysBetween(start, d) + 1;
  bool isOn(DateTime d) => dayOf(d) >= 1 && dayOf(d) <= length;
  DateTime dateOf(int day) => addDays(start, day - 1);

  /// The evening of the night [n] (1 to [length]): taraweeh begins the evening before the first fast.
  DateTime eveningOf(int n) => addDays(start, n - 2);
  int nightOf(DateTime evening) => daysBetween(start, evening) + 2;

  // ---------- khatmah ----------
  int get totalPages => khatmas * Quran.pageCount;

  /// Pages read on the days of this Ramadan before [d].
  int readBefore(DateTime d) {
    var n = 0;
    for (var i = 1; i <= length && dateOf(i).isBefore(dayOnly(d)); i++) {
      n += pages[dateKey(dateOf(i))] ?? 0;
    }
    return n;
  }

  int get read => readBefore(addDays(end, 1));

  /// The pages for [d]: what is left, shared equally between the days left. It follows what was really read, so
  /// there is never anything to catch up on.
  int target(DateTime d) {
    final day = dayOf(d).clamp(1, length);
    final left = totalPages - readBefore(d);
    return left <= 0 ? 0 : (left / (length - day + 1)).ceil();
  }

  /// The mushaf page after [n] pages of reading, starting over after each khatmah.
  static int pageAfter(int n) => n % Quran.pageCount + 1;
}
