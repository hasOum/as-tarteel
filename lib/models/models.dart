// Plain data classes, stored in Firestore as maps.
import '../data/quran.dart';

enum PageColor { none, green, yellow, red }

PageColor colorFromCode(String? c) => switch (c) {
      'g' => PageColor.green,
      'y' => PageColor.yellow,
      'r' => PageColor.red,
      _ => PageColor.none,
    };

String colorCode(PageColor c) => switch (c) {
      PageColor.green => 'g',
      PageColor.yellow => 'y',
      PageColor.red => 'r',
      PageColor.none => '',
    };

class PageState {
  final PageColor color;
  final bool done;
  final String note;
  final DateTime? doneAt;

  const PageState({this.color = PageColor.none, this.done = false, this.note = '', this.doneAt});

  static const empty = PageState();

  bool get weak => !done && (color == PageColor.yellow || color == PageColor.red);

  PageState copyWith({PageColor? color, bool? done, String? note, DateTime? doneAt, bool clearDoneAt = false}) =>
      PageState(
        color: color ?? this.color,
        done: done ?? this.done,
        note: note ?? this.note,
        doneAt: clearDoneAt ? null : (doneAt ?? this.doneAt),
      );

  Map<String, dynamic> toMap() => {
        'c': colorCode(color),
        'done': done,
        'n': note,
        'doneAt': doneAt?.millisecondsSinceEpoch,
      };

  factory PageState.fromMap(Map<String, dynamic> m) => PageState(
        color: colorFromCode(m['c'] as String?),
        done: m['done'] == true,
        note: (m['n'] as String?) ?? '',
        doneAt: m['doneAt'] is int ? DateTime.fromMillisecondsSinceEpoch(m['doneAt'] as int) : null,
      );
}

/// The steps of the 9-then-30 method: key, how many taps it holds.
const kSteps = <(String, int)>[('l', 3), ('r', 3), ('c', 3), ('dh', 7), ('as', 7), ('ma', 7)];

class PageCount {
  final Map<String, int> counts;
  final bool witr;
  final bool ok; // marked done by hand
  const PageCount({this.counts = const {}, this.witr = false, this.ok = false});

  int of(String k) => counts[k] ?? 0;

  int get total {
    var t = 0;
    for (final (k, max) in kSteps) {
      final v = of(k);
      t += v > max ? max : v;
    }
    return t;
  }

  bool get complete => ok || total >= 30;

  PageCount withCount(String k, int v) => PageCount(counts: {...counts, k: v}, witr: witr, ok: ok);
  PageCount withWitr(bool w) => PageCount(counts: counts, witr: w, ok: ok);
  PageCount withOk(bool v) => PageCount(counts: counts, witr: witr, ok: v);

  Map<String, dynamic> toMap() => {...counts, 'w': witr, 'ok': ok};

  factory PageCount.fromMap(Map<String, dynamic> m) => PageCount(
        counts: {for (final (k, _) in kSteps) k: (m[k] as num?)?.toInt() ?? 0},
        witr: m['w'] == true,
        ok: m['ok'] == true,
      );
}

/// What was done on one calendar day.
class DayLog {
  final Map<int, PageCount> items; // new pages and pages being strengthened
  final bool minor;
  final bool major;
  final bool test; // test day: today's pages recited and coloured
  final bool weekly; // weekly review done
  const DayLog({this.items = const {}, this.minor = false, this.major = false, this.test = false, this.weekly = false});

  static const empty = DayLog();

  bool get any => minor || major || test || weekly || items.values.any((c) => c.total > 0 || c.ok);

  DayLog copyWith({Map<int, PageCount>? items, bool? minor, bool? major, bool? test, bool? weekly}) => DayLog(
        items: items ?? this.items,
        minor: minor ?? this.minor,
        major: major ?? this.major,
        test: test ?? this.test,
        weekly: weekly ?? this.weekly,
      );

  Map<String, dynamic> toMap() => {
        'items': {for (final e in items.entries) '${e.key}': e.value.toMap()},
        'minor': minor,
        'major': major,
        'test': test,
        'weekly': weekly,
      };

  factory DayLog.fromMap(Map<String, dynamic> m) {
    final raw = (m['items'] as Map?) ?? const {};
    return DayLog(
      items: {
        for (final e in raw.entries)
          int.parse('${e.key}'): PageCount.fromMap(Map<String, dynamic>.from(e.value as Map)),
      },
      minor: m['minor'] == true,
      major: m['major'] == true,
      test: m['test'] == true,
      weekly: m['weekly'] == true,
    );
  }
}

class Plan {
  final Riwayah riwayah;
  final DateTime start;
  final List<int> reviewPages; // already memorized: kept in the review cycle
  final List<int> newPages; // to memorize, in the order they will be memorized
  final int newPerDay; // pages per hifz day
  final int reviewPerDay; // pages of major review per day
  final int daysPerWeek; // hifz days per week; the other days are weekly review
  final bool testWeek; // start with a week of testing and colouring the review pages
  final Unit reviewUnit; // how the user chose the review portion (for display)
  final Unit newUnit; // how the user chose the memorization portion
  final bool fromEnd; // memorize from the end (last surah / juz / hizb first)

  const Plan({
    this.riwayah = Riwayah.hafs,
    required this.start,
    required this.reviewPages,
    required this.newPages,
    this.newPerDay = 1,
    this.reviewPerDay = 20,
    this.daysPerWeek = 6,
    this.testWeek = false,
    this.reviewUnit = Unit.surah,
    this.newUnit = Unit.surah,
    this.fromEnd = false,
  });

  Plan copyWith({
    Riwayah? riwayah,
    DateTime? start,
    List<int>? reviewPages,
    List<int>? newPages,
    int? newPerDay,
    int? reviewPerDay,
    int? daysPerWeek,
    bool? testWeek,
    Unit? reviewUnit,
    Unit? newUnit,
    bool? fromEnd,
  }) =>
      Plan(
        riwayah: riwayah ?? this.riwayah,
        start: start ?? this.start,
        reviewPages: reviewPages ?? this.reviewPages,
        newPages: newPages ?? this.newPages,
        newPerDay: newPerDay ?? this.newPerDay,
        reviewPerDay: reviewPerDay ?? this.reviewPerDay,
        daysPerWeek: daysPerWeek ?? this.daysPerWeek,
        testWeek: testWeek ?? this.testWeek,
        reviewUnit: reviewUnit ?? this.reviewUnit,
        newUnit: newUnit ?? this.newUnit,
        fromEnd: fromEnd ?? this.fromEnd,
      );

  Map<String, dynamic> toMap() => {
        'v': 2,
        'riwayah': riwayahCode(riwayah),
        'start': dateKey(start),
        'reviewPages': reviewPages,
        'newPages': newPages,
        'newPerDay': newPerDay,
        'reviewPerDay': reviewPerDay,
        'daysPerWeek': daysPerWeek,
        'testWeek': testWeek,
        'reviewUnit': reviewUnit.name,
        'newUnit': newUnit.name,
        'fromEnd': fromEnd,
      };

  static List<int> _ints(Object? v) => v is List ? v.map((e) => (e as num).toInt()).toList() : <int>[];

  factory Plan.fromMap(Map<String, dynamic> m) {
    final legacy = m['v'] == null; // first version: memorized + test week built in
    return Plan(
      riwayah: riwayahFromCode(m['riwayah'] as String?),
      start: parseDateKey(m['start'] as String),
      reviewPages: _ints(m['reviewPages'] ?? m['memorized']),
      newPages: _ints(m['newPages']),
      newPerDay: (m['newPerDay'] as num?)?.toInt() ?? 1,
      reviewPerDay: (m['reviewPerDay'] as num?)?.toInt() ?? 20,
      daysPerWeek: (m['daysPerWeek'] as num?)?.toInt() ?? 6,
      testWeek: (m['testWeek'] as bool?) ?? legacy,
      reviewUnit: unitFromCode(m['reviewUnit'] as String?),
      newUnit: unitFromCode(m['newUnit'] as String?),
      fromEnd: (m['fromEnd'] as bool?) ?? false,
    );
  }
}

class Reminder {
  final String id; // fajr, dhuhr, asr, maghrib, night
  final int hour;
  final int minute;
  final bool enabled;
  const Reminder(this.id, this.hour, this.minute, this.enabled);

  Reminder copyWith({int? hour, int? minute, bool? enabled}) =>
      Reminder(id, hour ?? this.hour, minute ?? this.minute, enabled ?? this.enabled);

  Map<String, dynamic> toMap() => {'id': id, 'h': hour, 'm': minute, 'on': enabled};
  factory Reminder.fromMap(Map<String, dynamic> m) =>
      Reminder(m['id'] as String, (m['h'] as num).toInt(), (m['m'] as num).toInt(), m['on'] == true);

  static const defaults = [
    Reminder('fajr', 6, 30, true),
    Reminder('dhuhr', 13, 45, true),
    Reminder('asr', 16, 45, true),
    Reminder('maghrib', 18, 40, true),
    Reminder('night', 22, 0, true),
    Reminder('adhkarMorning', 7, 0, false),
    Reminder('adhkarEvening', 17, 30, false),
    Reminder('wird', 21, 0, false),
  ];

  /// The hifz reminders, which can follow the prayer times.
  static const prayerIds = {'fajr', 'dhuhr', 'asr', 'maghrib'};

  /// The user's reminders, plus any reminder added to the app since they were saved (off).
  static List<Reminder> withDefaults(List<Reminder> saved) => [
        ...saved,
        for (final d in defaults)
          if (!saved.any((r) => r.id == d.id)) d.copyWith(enabled: d.enabled && saved.isEmpty),
      ];
}

// ---------- dates (local calendar days) ----------
String _two(int n) => n.toString().padLeft(2, '0');
String dateKey(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';
DateTime parseDateKey(String s) {
  final p = s.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
