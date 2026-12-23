/// Daily worship tracking: prayers, adhkar, Quran, sunnah prayers, fasting and the user's own items.
library;

import 'package:hijri/hijri_calendar.dart';

import 'models.dart';

/// Sections of the Worship tab, in display order.
enum WorshipGroup { prayers, adhkar, quran, sunnah, daily, fasting, custom }

/// What counts towards the day's score. Daily worship and the user's own items share one weight.
enum WorshipCategory { prayers, adhkar, quran, sunnah, daily, fasting }

WorshipCategory categoryOf(WorshipGroup g) => switch (g) {
  WorshipGroup.prayers => WorshipCategory.prayers,
  WorshipGroup.adhkar => WorshipCategory.adhkar,
  WorshipGroup.quran => WorshipCategory.quran,
  WorshipGroup.sunnah => WorshipCategory.sunnah,
  WorshipGroup.daily || WorshipGroup.custom => WorshipCategory.daily,
  WorshipGroup.fasting => WorshipCategory.fasting,
};

/// One thing that can be ticked each day.
class WorshipItem {
  final String id;
  final WorshipGroup group;

  /// Only for the user's own items; built-in items take their name from the translations.
  final String? name;
  const WorshipItem(this.id, this.group, [this.name]);

  bool get custom => group == WorshipGroup.custom;

  /// Paused during an excuse (period): the prayers and every voluntary prayer, and fasting.
  bool get pausedByExcuse => group == WorshipGroup.prayers || group == WorshipGroup.sunnah || group == WorshipGroup.fasting || id == 'duha';
}

/// Why fasting is recommended on a day, if it is.
enum FastDay { ramadan, monday, thursday, whiteDay }

class Worship {
  static const prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

  /// Everything the app offers, in display order. Ids are stored in Firestore: never rename one.
  static const builtIn = [
    WorshipItem('fajr', WorshipGroup.prayers),
    WorshipItem('dhuhr', WorshipGroup.prayers),
    WorshipItem('asr', WorshipGroup.prayers),
    WorshipItem('maghrib', WorshipGroup.prayers),
    WorshipItem('isha', WorshipGroup.prayers),
    WorshipItem('adhkarMorning', WorshipGroup.adhkar),
    WorshipItem('adhkarEvening', WorshipGroup.adhkar),
    WorshipItem('adhkarSleep', WorshipGroup.adhkar),
    WorshipItem('adhkarAfterPrayer', WorshipGroup.adhkar),
    WorshipItem('quranReading', WorshipGroup.quran),
    WorshipItem('sunnahFajr', WorshipGroup.sunnah),
    WorshipItem('sunnahDhuhrBefore', WorshipGroup.sunnah),
    WorshipItem('sunnahDhuhrAfter', WorshipGroup.sunnah),
    WorshipItem('sunnahMaghrib', WorshipGroup.sunnah),
    WorshipItem('sunnahIsha', WorshipGroup.sunnah),
    WorshipItem('qiyam', WorshipGroup.sunnah),
    WorshipItem('witr', WorshipGroup.sunnah),
    WorshipItem('duha', WorshipGroup.daily),
    WorshipItem('charity', WorshipGroup.daily),
    WorshipItem('fast', WorshipGroup.fasting),
  ];

  /// Tracked until the user chooses otherwise.
  static const defaultOn = {
    'fajr', 'dhuhr', 'asr', 'maghrib', 'isha', //
    'adhkarMorning', 'adhkarEvening', 'adhkarSleep', 'quranReading',
    'sunnahFajr', 'sunnahDhuhrBefore', 'sunnahDhuhrAfter', 'sunnahMaghrib', 'sunnahIsha', 'qiyam', 'witr',
    'duha', 'fast',
  };

  /// Items added after the first version: switched on once for people who saved their choice before.
  static const _addedInV2 = {
    'adhkarSleep',
    'sunnahFajr',
    'sunnahDhuhrBefore',
    'sunnahDhuhrAfter',
    'sunnahMaghrib',
    'sunnahIsha',
    'qiyam',
    'witr',
    'duha',
  };

  static const defaultWeights = {
    WorshipCategory.prayers: 50,
    WorshipCategory.adhkar: 10,
    WorshipCategory.quran: 10,
    WorshipCategory.sunnah: 10,
    WorshipCategory.daily: 10,
    WorshipCategory.fasting: 10,
  };

  /// Ramadan, Monday, Thursday or the white days (13, 14, 15 of the Hijri month). The days of Eid and the
  /// three days after Eid al-Adha are never suggested.
  static FastDay? fastDay(DateTime d) {
    final h = HijriCalendar.fromDate(d);
    if (h.hMonth == 9) return FastDay.ramadan;
    if ((h.hMonth == 10 && h.hDay == 1) || (h.hMonth == 12 && h.hDay >= 10 && h.hDay <= 13)) return null;
    if (h.hDay >= 13 && h.hDay <= 15) return FastDay.whiteDay;
    if (d.weekday == DateTime.monday) return FastDay.monday;
    if (d.weekday == DateTime.thursday) return FastDay.thursday;
    return null;
  }
}

/// A stretch of days with an excuse (period): [to] is null while it lasts.
class ExcuseRange {
  final String from;
  final String? to;
  const ExcuseRange(this.from, [this.to]);
  bool covers(String key) => key.compareTo(from) >= 0 && (to == null || key.compareTo(to!) <= 0);
  Map<String, dynamic> toMap() => {'from': from, 'to': to};
}

/// Where the user is, for prayer times (rounded to about 1 km).
class PrayerPlace {
  final double lat;
  final double lng;
  final String method; // a key of prayerMethods in services/prayer_times.dart
  final bool hanafi;
  const PrayerPlace(this.lat, this.lng, {this.method = 'mwl', this.hanafi = false});
  PrayerPlace copyWith({String? method, bool? hanafi}) =>
      PrayerPlace(lat, lng, method: method ?? this.method, hanafi: hanafi ?? this.hanafi);
  Map<String, dynamic> toMap() => {'lat': lat, 'lng': lng, 'method': method, 'hanafi': hanafi};
  static PrayerPlace? fromMap(Object? m) {
    if (m is! Map || m['lat'] is! num || m['lng'] is! num) return null;
    return PrayerPlace(
      (m['lat'] as num).toDouble(),
      (m['lng'] as num).toDouble(),
      method: (m['method'] as String?) ?? 'mwl',
      hanafi: m['hanafi'] == true,
    );
  }
}

/// What the user chose (kept in users/{uid}.worship).
class WorshipSettings {
  final Set<String> on;
  final List<WorshipItem> custom;
  final Map<WorshipCategory, int> weights;
  final List<ExcuseRange> excuses;
  final PrayerPlace? place;
  const WorshipSettings({
    required this.on,
    this.custom = const [],
    this.weights = Worship.defaultWeights,
    this.excuses = const [],
    this.place,
  });

  static const defaults = WorshipSettings(on: Worship.defaultOn);

  WorshipSettings copyWith({
    Set<String>? on,
    List<WorshipItem>? custom,
    Map<WorshipCategory, int>? weights,
    List<ExcuseRange>? excuses,
    PrayerPlace? place,
    bool clearPlace = false,
  }) => WorshipSettings(
    on: on ?? this.on,
    custom: custom ?? this.custom,
    weights: weights ?? this.weights,
    excuses: excuses ?? this.excuses,
    place: clearPlace ? null : (place ?? this.place),
  );

  /// Built-in items then the user's own, all of them (on or off).
  List<WorshipItem> get all => [...Worship.builtIn, ...custom];

  /// The items shown each day, in display order.
  List<WorshipItem> get tracked => [
    for (final i in all)
      if (on.contains(i.id)) i,
  ];

  WorshipSettings toggle(String id, bool v) => copyWith(on: v ? {...on, id} : ({...on}..remove(id)));

  WorshipSettings add(String name) {
    final id = 'c${DateTime.now().microsecondsSinceEpoch}';
    return copyWith(on: {...on, id}, custom: [...custom, WorshipItem(id, WorshipGroup.custom, name)]);
  }

  WorshipSettings rename(String id, String name) =>
      copyWith(custom: [for (final c in custom) c.id == id ? WorshipItem(id, WorshipGroup.custom, name) : c]);

  WorshipSettings remove(String id) => copyWith(on: {...on}..remove(id), custom: custom.where((c) => c.id != id).toList());

  // ---------- excuse ----------
  bool excused(String key) => excuses.any((r) => r.covers(key));
  ExcuseRange? get openExcuse => excuses.where((r) => r.to == null).firstOrNull;

  /// Starts an excuse on [key], or ends the current one so that [key] is no longer excused.
  WorshipSettings setExcuse(String key, bool v) {
    if (v) {
      if (excused(key)) return this;
      return copyWith(excuses: [...excuses, ExcuseRange(key)]);
    }
    final dayBefore = dateKey(addDays(parseDateKey(key), -1));
    return copyWith(
      excuses: [
        for (final r in excuses)
          if (!r.covers(key)) r else if (r.from.compareTo(dayBefore) <= 0) ExcuseRange(r.from, dayBefore),
      ],
    );
  }

  // ---------- score ----------
  /// The day's completion from 0 to 1 using the weights, or null when nothing counts that day.
  double? score(DateTime date, WorshipLog log) {
    final key = dateKey(date);
    final ex = excused(key);
    final fastDay = Worship.fastDay(date) != null;
    final byCat = <WorshipCategory, List<WorshipItem>>{};
    for (final i in tracked) {
      if (ex && i.pausedByExcuse) continue;
      if (i.group == WorshipGroup.fasting && !fastDay && !log.has(i.id)) continue; // fasting counts on sunnah days, or as a bonus
      (byCat[categoryOf(i.group)] ??= []).add(i);
    }
    var sum = 0.0, total = 0;
    for (final MapEntry(key: c, value: items) in byCat.entries) {
      final w = weights[c] ?? 0;
      total += w;
      sum += w * log.count(items) / items.length;
    }
    return total == 0 ? null : sum / total;
  }

  Map<String, dynamic> toMap() => {
    'v': 2,
    'on': on.toList(),
    'custom': [
      for (final c in custom) {'id': c.id, 'name': c.name},
    ],
    'weights': {for (final e in weights.entries) e.key.name: e.value},
    'excuses': [for (final r in excuses) r.toMap()],
    'place': place?.toMap(),
  };

  factory WorshipSettings.fromMap(Map<String, dynamic>? m) {
    if (m == null) return defaults;
    final on = m['on'];
    final custom = m['custom'];
    final w = m['weights'];
    final ex = m['excuses'];
    return WorshipSettings(
      on: on is List ? {...on.whereType<String>(), if (m['v'] == null) ...Worship._addedInV2} : Worship.defaultOn,
      custom: custom is List
          ? [
              for (final c in custom.whereType<Map>())
                if (c['id'] is String && c['name'] is String) WorshipItem(c['id'] as String, WorshipGroup.custom, c['name'] as String),
            ]
          : const [],
      weights: w is Map
          ? {for (final c in WorshipCategory.values) c: (w[c.name] as num?)?.toInt() ?? Worship.defaultWeights[c]!}
          : Worship.defaultWeights,
      excuses: ex is List
          ? [
              for (final r in ex.whereType<Map>())
                if (r['from'] is String) ExcuseRange(r['from'] as String, r['to'] as String?),
            ]
          : const [],
      place: PrayerPlace.fromMap(m['place']),
    );
  }
}

/// What was ticked on one day (users/{uid}/worship/{yyyy-mm-dd}).
class WorshipLog {
  final Set<String> done;
  const WorshipLog([this.done = const {}]);
  static const empty = WorshipLog();

  bool has(String id) => done.contains(id);
  WorshipLog set(String id, bool v) => WorshipLog(v ? {...done, id} : ({...done}..remove(id)));

  /// How many of [items] are ticked.
  int count(List<WorshipItem> items) => items.where((i) => done.contains(i.id)).length;

  Map<String, dynamic> toMap() => {'done': done.toList()};
  factory WorshipLog.fromMap(Map<String, dynamic> m) {
    final d = m['done'];
    return WorshipLog(d is List ? d.whereType<String>().toSet() : const {});
  }
}
