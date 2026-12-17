/// Daily worship tracking: prayers, fasting, adhkar, Quran reading, charity and the user's own items.
library;

enum WorshipGroup { prayers, sunnah, fasting, adhkar, quran, charity, custom }

/// One thing that can be ticked each day.
class WorshipItem {
  final String id;
  final WorshipGroup group;

  /// Only for the user's own items; built-in items take their name from the translations.
  final String? name;
  const WorshipItem(this.id, this.group, [this.name]);

  bool get custom => group == WorshipGroup.custom;
}

/// Everything the app offers, in display order. Ids are stored in Firestore: never rename one.
class Worship {
  static const builtIn = [
    WorshipItem('fajr', WorshipGroup.prayers),
    WorshipItem('dhuhr', WorshipGroup.prayers),
    WorshipItem('asr', WorshipGroup.prayers),
    WorshipItem('maghrib', WorshipGroup.prayers),
    WorshipItem('isha', WorshipGroup.prayers),
    WorshipItem('rawatib', WorshipGroup.sunnah),
    WorshipItem('duha', WorshipGroup.sunnah),
    WorshipItem('qiyam', WorshipGroup.sunnah),
    WorshipItem('witr', WorshipGroup.sunnah),
    WorshipItem('fast', WorshipGroup.fasting),
    WorshipItem('adhkarMorning', WorshipGroup.adhkar),
    WorshipItem('adhkarEvening', WorshipGroup.adhkar),
    WorshipItem('adhkarSleep', WorshipGroup.adhkar),
    WorshipItem('adhkarAfterPrayer', WorshipGroup.adhkar),
    WorshipItem('quranReading', WorshipGroup.quran),
    WorshipItem('charity', WorshipGroup.charity),
  ];

  /// Tracked until the user chooses otherwise.
  static const defaultOn = {
    'fajr', 'dhuhr', 'asr', 'maghrib', 'isha', //
    'fast', 'adhkarMorning', 'adhkarEvening', 'quranReading', 'charity',
  };
}

/// What the user chose to track (kept in users/{uid}.worship).
class WorshipSettings {
  final Set<String> on;
  final List<WorshipItem> custom;
  const WorshipSettings({required this.on, this.custom = const []});

  static const defaults = WorshipSettings(on: Worship.defaultOn);

  /// Built-in items then the user's own, all of them (on or off).
  List<WorshipItem> get all => [...Worship.builtIn, ...custom];

  /// The items shown each day, in display order.
  List<WorshipItem> get tracked => [for (final i in all) if (on.contains(i.id)) i];

  WorshipSettings toggle(String id, bool v) => WorshipSettings(on: v ? {...on, id} : ({...on}..remove(id)), custom: custom);

  WorshipSettings add(String name) {
    final id = 'c${DateTime.now().microsecondsSinceEpoch}';
    return WorshipSettings(on: {...on, id}, custom: [...custom, WorshipItem(id, WorshipGroup.custom, name)]);
  }

  WorshipSettings rename(String id, String name) => WorshipSettings(
        on: on,
        custom: [for (final c in custom) c.id == id ? WorshipItem(id, WorshipGroup.custom, name) : c],
      );

  WorshipSettings remove(String id) =>
      WorshipSettings(on: {...on}..remove(id), custom: custom.where((c) => c.id != id).toList());

  Map<String, dynamic> toMap() => {
        'on': on.toList(),
        'custom': [for (final c in custom) {'id': c.id, 'name': c.name}],
      };

  factory WorshipSettings.fromMap(Map<String, dynamic>? m) {
    if (m == null) return defaults;
    final on = m['on'];
    final custom = m['custom'];
    return WorshipSettings(
      on: on is List ? on.whereType<String>().toSet() : Worship.defaultOn,
      custom: custom is List
          ? [
              for (final c in custom.whereType<Map>())
                if (c['id'] is String && c['name'] is String) WorshipItem(c['id'] as String, WorshipGroup.custom, c['name'] as String),
            ]
          : const [],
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
