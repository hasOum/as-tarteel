import '../models/models.dart';
import '../models/ramadan.dart';
import '../models/worship.dart';

/// What one day of the year held. Nothing is said about a day with nothing written.
class JourneyDay {
  const JourneyDay({this.memorized = const [], this.reviewed = false, this.read = false});
  final List<int> memorized; // pages marked memorized that day
  final bool reviewed;
  final bool read; // Quran reading, or pages of the Ramadan khatmah

  /// 0 (nothing written) to 3.
  int get level => (memorized.isEmpty ? 0 : 1) + (reviewed ? 1 : 0) + (read ? 1 : 0);
}

/// A year with the Quran, by day.
class Journey {
  Journey(this.year, this.days);
  final int year;
  final Map<String, JourneyDay> days; // only the days that hold something

  factory Journey.of(int year, {
    required Map<int, PageState> pages,
    required Map<String, DayLog> logs,
    required Map<String, WorshipLog> worship,
    required Iterable<Ramadan> ramadans,
  }) {
    final memorized = <String, List<int>>{};
    for (final e in pages.entries) {
      final at = e.value.doneAt;
      if (e.value.done && at != null && at.year == year) (memorized[dateKey(at)] ??= []).add(e.key);
    }
    bool reviewed(DayLog? d, List<int> fresh) =>
        d != null && (d.minor || d.major || d.weekly || d.test || d.items.entries.any((i) => i.value.ok && !fresh.contains(i.key)));
    final read = {for (final r in ramadans) for (final e in r.pages.entries) if (e.value > 0) e.key};
    final out = <String, JourneyDay>{};
    for (var d = DateTime(year); d.year == year; d = addDays(d, 1)) {
      final key = dateKey(d);
      final fresh = memorized[key] ?? const <int>[];
      final day = JourneyDay(
        memorized: [...fresh]..sort(),
        reviewed: reviewed(logs[key], fresh),
        read: read.contains(key) || (worship[key]?.has('quranReading') ?? false),
      );
      if (day.level > 0) out[key] = day;
    }
    return Journey(year, out);
  }

  Iterable<JourneyDay> ofMonth(int m) {
    final p = '$year-${m.toString().padLeft(2, '0')}-';
    return [for (final e in days.entries) if (e.key.startsWith(p)) e.value];
  }

  int get memorized => days.values.fold(0, (a, d) => a + d.memorized.length);
  int get reviewDays => days.values.where((d) => d.reviewed).length;
}
