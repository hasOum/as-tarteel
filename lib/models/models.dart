// Plain data classes, stored in Firestore as maps.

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
  const PageCount({this.counts = const {}, this.witr = false});

  int of(String k) => counts[k] ?? 0;

  int get total {
    var t = 0;
    for (final (k, max) in kSteps) {
      final v = of(k);
      t += v > max ? max : v;
    }
    return t;
  }

  PageCount withCount(String k, int v) => PageCount(counts: {...counts, k: v}, witr: witr);
  PageCount withWitr(bool w) => PageCount(counts: counts, witr: w);

  Map<String, dynamic> toMap() => {...counts, 'w': witr};

  factory PageCount.fromMap(Map<String, dynamic> m) => PageCount(
        counts: {for (final (k, _) in kSteps) k: (m[k] as num?)?.toInt() ?? 0},
        witr: m['w'] == true,
      );
}

class DayLog {
  final Map<int, PageCount> items;
  final bool minor;
  final bool major;
  const DayLog({this.items = const {}, this.minor = false, this.major = false});

  static const empty = DayLog();

  /// 2 = full day (a page reached 30 and the minor review is done), 1 = some work, 0 = nothing.
  int get level {
    final best = items.values.fold<int>(0, (a, b) => b.total > a ? b.total : a);
    if (best >= 30 && minor) return 2;
    return (best > 0 || minor || major) ? 1 : 0;
  }

  DayLog copyWith({Map<int, PageCount>? items, bool? minor, bool? major}) =>
      DayLog(items: items ?? this.items, minor: minor ?? this.minor, major: major ?? this.major);

  Map<String, dynamic> toMap() => {
        'items': {for (final e in items.entries) '${e.key}': e.value.toMap()},
        'minor': minor,
        'major': major,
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
    );
  }
}

class Plan {
  final DateTime start;
  final List<int> memorized; // pages already memorized (to test and recover)
  final List<int> newPages; // pages to memorize, in mushaf order
  final int yellowPerDay;
  final int redPerDay;
  final int newPerDay;

  const Plan({
    required this.start,
    required this.memorized,
    required this.newPages,
    this.yellowPerDay = 2,
    this.redPerDay = 1,
    this.newPerDay = 1,
  });

  Plan copyWith({DateTime? start, List<int>? memorized, List<int>? newPages, int? yellowPerDay, int? redPerDay, int? newPerDay}) =>
      Plan(
        start: start ?? this.start,
        memorized: memorized ?? this.memorized,
        newPages: newPages ?? this.newPages,
        yellowPerDay: yellowPerDay ?? this.yellowPerDay,
        redPerDay: redPerDay ?? this.redPerDay,
        newPerDay: newPerDay ?? this.newPerDay,
      );

  Map<String, dynamic> toMap() => {
        'start': dateKey(start),
        'memorized': memorized,
        'newPages': newPages,
        'yellowPerDay': yellowPerDay,
        'redPerDay': redPerDay,
        'newPerDay': newPerDay,
      };

  factory Plan.fromMap(Map<String, dynamic> m) => Plan(
        start: parseDateKey(m['start'] as String),
        memorized: List<int>.from((m['memorized'] as List).map((e) => (e as num).toInt())),
        newPages: List<int>.from((m['newPages'] as List).map((e) => (e as num).toInt())),
        yellowPerDay: (m['yellowPerDay'] as num?)?.toInt() ?? 2,
        redPerDay: (m['redPerDay'] as num?)?.toInt() ?? 1,
        newPerDay: (m['newPerDay'] as num?)?.toInt() ?? 1,
      );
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
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
