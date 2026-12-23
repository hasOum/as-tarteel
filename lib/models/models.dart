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
  final DateTime? colorAt; // when the page was last given a colour: the review timing counts from it
  final List<(DateTime, PageColor)> history; // the colours given, oldest first, at most one a day

  const PageState({
    this.color = PageColor.none,
    this.done = false,
    this.note = '',
    this.doneAt,
    this.colorAt,
    this.history = const [],
  });

  static const empty = PageState();

  bool get weak => !done && (color == PageColor.yellow || color == PageColor.red);

  PageState copyWith({PageColor? color, bool? done, String? note, DateTime? doneAt, bool clearDoneAt = false}) =>
      PageState(
        color: color ?? this.color,
        done: done ?? this.done,
        note: note ?? this.note,
        doneAt: clearDoneAt ? null : (doneAt ?? this.doneAt),
        colorAt: colorAt,
        history: history,
      );

  static const maxHistory = 40;

  /// This page with the colour [c] given at [at]. Clearing the colour keeps the history.
  PageState colored(PageColor c, DateTime? at) {
    var h = history;
    if (at != null && c != PageColor.none && (at != colorAt || c != color)) {
      h = [
        for (final e in history)
          if (dateKey(e.$1) != dateKey(at)) e,
        (at, c),
      ];
      if (h.length > maxHistory) h = h.sublist(h.length - maxHistory);
    }
    return PageState(color: c, done: done, note: note, doneAt: doneAt, colorAt: at, history: h);
  }

  /// This page with the colour and colour history of [o].
  PageState withColorsOf(PageState o) =>
      PageState(color: o.color, done: done, note: note, doneAt: doneAt, colorAt: o.colorAt, history: o.history);

  Map<String, dynamic> toMap() => {
        'c': colorCode(color),
        'done': done,
        'n': note,
        'doneAt': doneAt?.millisecondsSinceEpoch,
        'cAt': colorAt?.millisecondsSinceEpoch,
        'h': [for (final (at, c) in history) {'t': at.millisecondsSinceEpoch, 'c': colorCode(c)}],
      };

  factory PageState.fromMap(Map<String, dynamic> m) {
    final color = colorFromCode(m['c'] as String?);
    final colorAt = m['cAt'] is int ? DateTime.fromMillisecondsSinceEpoch(m['cAt'] as int) : null;
    return PageState(
      color: color,
      done: m['done'] == true,
      note: (m['n'] as String?) ?? '',
      doneAt: m['doneAt'] is int ? DateTime.fromMillisecondsSinceEpoch(m['doneAt'] as int) : null,
      colorAt: colorAt,
      history: m['h'] is List
          ? [
              for (final e in (m['h'] as List).whereType<Map>())
                if (e['t'] is int) (DateTime.fromMillisecondsSinceEpoch(e['t'] as int), colorFromCode(e['c'] as String?)),
            ]
          // Saved before the history was kept: it starts with the latest colour.
          : [if (colorAt != null && color != PageColor.none) (colorAt, color)],
    );
  }
}

/// How a new page is memorized: how many times each step is repeated. 0 leaves a step out.
class RepMethod {
  final int listen;
  final int read;
  final int recite;
  final int dhuhr;
  final int asr;
  final int maghrib;
  final bool witr; // recite the page once in Witr
  const RepMethod({
    this.listen = 3,
    this.read = 3,
    this.recite = 3,
    this.dhuhr = 7,
    this.asr = 7,
    this.maghrib = 7,
    this.witr = true,
  });

  /// 9 then 30, the default.
  static const classic = RepMethod();

  /// The first memorization only, without the repetitions after the prayers.
  static const short = RepMethod(dhuhr: 0, asr: 0, maghrib: 0, witr: false);

  /// No counting: the page is just marked as memorized.
  static const none = RepMethod(listen: 0, read: 0, recite: 0, dhuhr: 0, asr: 0, maghrib: 0, witr: false);

  static const maxReps = 40;

  /// Each step: its key in the daily log, and how many taps it holds.
  List<(String, int)> get steps =>
      [('l', listen), ('r', read), ('c', recite), ('dh', dhuhr), ('as', asr), ('ma', maghrib)];

  int get first => listen + read + recite;
  int get goal => first + dhuhr + asr + maghrib;

  RepMethod withStep(String key, int n) => RepMethod(
        listen: key == 'l' ? n : listen,
        read: key == 'r' ? n : read,
        recite: key == 'c' ? n : recite,
        dhuhr: key == 'dh' ? n : dhuhr,
        asr: key == 'as' ? n : asr,
        maghrib: key == 'ma' ? n : maghrib,
        witr: witr,
      );
  RepMethod withWitr(bool v) =>
      RepMethod(listen: listen, read: read, recite: recite, dhuhr: dhuhr, asr: asr, maghrib: maghrib, witr: v);

  List<int> toList() => [for (final (_, n) in steps) n, witr ? 1 : 0];

  /// Anything saved before the method could be chosen is 9 then 30.
  factory RepMethod.fromList(Object? v) {
    if (v is! List || v.length < 7) return classic;
    final n = [for (final e in v) (e as num).toInt().clamp(0, maxReps)];
    return RepMethod(listen: n[0], read: n[1], recite: n[2], dhuhr: n[3], asr: n[4], maghrib: n[5], witr: n[6] > 0);
  }

  @override
  bool operator ==(Object other) => other is RepMethod && other.toList().join(',') == toList().join(',');
  @override
  int get hashCode => Object.hashAll(toList());
}

class PageCount {
  final Map<String, int> counts;
  final bool witr;
  final bool ok; // marked done by hand
  final RepMethod method; // the method the page was started with, so changing the plan never rewrites past days
  const PageCount({this.counts = const {}, this.witr = false, this.ok = false, this.method = RepMethod.classic});

  int of(String k) => counts[k] ?? 0;

  int get total {
    var t = 0;
    for (final (k, max) in method.steps) {
      final v = of(k);
      t += v > max ? max : v;
    }
    return t;
  }

  bool get started => ok || witr || total > 0;
  bool get complete => ok || (method.goal > 0 && total >= method.goal);

  PageCount withCount(String k, int v) => PageCount(counts: {...counts, k: v}, witr: witr, ok: ok, method: method);
  PageCount withWitr(bool w) => PageCount(counts: counts, witr: w, ok: ok, method: method);
  PageCount withOk(bool v) => PageCount(counts: counts, witr: witr, ok: v, method: method);

  Map<String, dynamic> toMap() => {...counts, 'w': witr, 'ok': ok, if (method != RepMethod.classic) 'method': method.toList()};

  factory PageCount.fromMap(Map<String, dynamic> m) => PageCount(
        counts: {for (final (k, _) in RepMethod.classic.steps) k: (m[k] as num?)?.toInt() ?? 0},
        witr: m['w'] == true,
        ok: m['ok'] == true,
        method: RepMethod.fromList(m['method']),
      );
}

/// What was done on one calendar day.
class DayLog {
  final Map<int, PageCount> items; // new pages and pages being strengthened
  final bool minor;
  final bool major;
  final bool test; // test day: today's pages recited and coloured
  final bool weekly; // weekly review done
  final Map<String, List<int>> seen; // the pages behind each tick, for the history (see noteSeen)
  const DayLog({
    this.items = const {},
    this.minor = false,
    this.major = false,
    this.test = false,
    this.weekly = false,
    this.seen = const {},
  });

  static const empty = DayLog();

  bool get any => minor || major || test || weekly || items.values.any((c) => c.total > 0 || c.ok);

  DayLog copyWith({
    Map<int, PageCount>? items,
    bool? minor,
    bool? major,
    bool? test,
    bool? weekly,
    Map<String, List<int>>? seen,
  }) =>
      DayLog(
        items: items ?? this.items,
        minor: minor ?? this.minor,
        major: major ?? this.major,
        test: test ?? this.test,
        weekly: weekly ?? this.weekly,
        seen: seen ?? this.seen,
      );

  Map<String, dynamic> toMap() => {
        'items': {for (final e in items.entries) '${e.key}': e.value.toMap()},
        'minor': minor,
        'major': major,
        'test': test,
        'weekly': weekly,
        'seen': seen,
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
      seen: {
        for (final e in ((m['seen'] as Map?) ?? const {}).entries) '${e.key}': Plan._ints(e.value),
      },
    );
  }
}

/// The daily amounts of a plan. When they change, the ones before stay with the plan (see [Plan.earlier]).
class Pace {
  final int newPerDay; // pages per memorization day
  final bool halfPage; // half a page per memorization day: each page takes two of them
  final int reviewPerDay; // pages of major review per day
  final int minorPages; // minor review: how many of the last pages memorized
  final List<int> weekdays; // memorization days, 1 = Monday to 7 = Sunday; the others are weekly review
  const Pace({
    required this.newPerDay,
    required this.halfPage,
    required this.reviewPerDay,
    required this.minorPages,
    required this.weekdays,
  });

  Map<String, dynamic> toMap() => {
        'newPerDay': newPerDay,
        'halfPage': halfPage,
        'reviewPerDay': reviewPerDay,
        'minorPages': minorPages,
        'weekdays': weekdays,
      };

  factory Pace.fromMap(Map<String, dynamic> m) => Pace(
        newPerDay: (m['newPerDay'] as num).toInt(),
        halfPage: m['halfPage'] == true,
        reviewPerDay: (m['reviewPerDay'] as num).toInt(),
        minorPages: (m['minorPages'] as num).toInt(),
        weekdays: Plan._ints(m['weekdays']),
      );

  @override
  bool operator ==(Object other) => other is Pace && '${other.toMap()}' == '${toMap()}';
  @override
  int get hashCode => '${toMap()}'.hashCode;
}

/// What was left unfinished before the day [on] and comes back from that day, so a skipped day moves the
/// plan forward instead of being missed. The days before [on] keep the tasks they had.
class CarryOver {
  final DateTime on;
  final List<int> pages; // new pages given before [on] and not memorized: first in line again
  final List<int> halves; // pages whose first half is memorized and second half isn't
  final List<int> tests; // checking days (0 to 6) not done
  final int? major; // the major review resumes at this page
  const CarryOver({required this.on, this.pages = const [], this.halves = const [], this.tests = const [], this.major});

  bool get isEmpty => pages.isEmpty && halves.isEmpty && tests.isEmpty && major == null;

  Map<String, dynamic> toMap() => {'on': dateKey(on), 'pages': pages, 'halves': halves, 'tests': tests, 'major': major};

  factory CarryOver.fromMap(Map<String, dynamic> m) => CarryOver(
        on: parseDateKey(m['on'] as String),
        pages: Plan._ints(m['pages']),
        halves: Plan._ints(m['halves']),
        tests: Plan._ints(m['tests']),
        major: (m['major'] as num?)?.toInt(),
      );

  @override
  bool operator ==(Object other) => other is CarryOver && '${other.toMap()}' == '${toMap()}';
  @override
  int get hashCode => '${toMap()}'.hashCode;
}

class Plan {
  final Riwayah riwayah;
  final DateTime start;
  final List<int> reviewPages; // already memorized: kept in the review cycle
  final List<int> newPages; // to memorize, in the order they will be memorized
  final int newPerDay; // pages per hifz day
  final int reviewPerDay; // pages of major review per day
  final int daysPerWeek; // hifz days per week, from the start day on, when [hifzWeekdays] isn't chosen
  final List<int>? hifzWeekdays; // the chosen hifz days (1 = Monday to 7 = Sunday); the others are weekly review
  final bool halfPage; // half a page per hifz day (then [newPerDay] is 1)
  final int minorPages; // minor review: how many of the last pages memorized
  final RepMethod method; // how each new page is repeated
  final List<(DateTime, Pace)> earlier; // paces used before, each until its date (not included)
  final List<CarryOver> carried; // what moved forward, by day (see AppState._moveForward)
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
    this.hifzWeekdays,
    this.halfPage = false,
    this.minorPages = 20,
    this.method = RepMethod.classic,
    this.earlier = const [],
    this.carried = const [],
    this.testWeek = false,
    this.reviewUnit = Unit.surah,
    this.newUnit = Unit.surah,
    this.fromEnd = false,
  });

  /// The hifz days, sorted. Plans made before the days could be chosen use the first [daysPerWeek]
  /// days of each week counted from the start.
  List<int> get weekdays {
    final w = hifzWeekdays;
    if (w != null && w.isNotEmpty) return {...w}.toList()..sort();
    return [for (var i = 0; i < daysPerWeek.clamp(1, 7); i++) (start.weekday - 1 + i) % 7 + 1]..sort();
  }

  Pace get pace => Pace(
        newPerDay: newPerDay,
        halfPage: halfPage,
        reviewPerDay: reviewPerDay,
        minorPages: minorPages,
        weekdays: weekdays,
      );

  Pace paceOn(DateTime date) {
    for (final (until, p) in earlier) {
      if (date.isBefore(until)) return p;
    }
    return pace;
  }

  /// This plan as an edit of [old] made on [today]: the days already past keep the pace they had,
  /// so what was done stays done, and the new pace starts today.
  Plan editedFrom(Plan old, DateTime today) {
    final day = dayOnly(today);
    if (daysBetween(old.start, start) != 0 || daysBetween(start, day) <= 0) return copyWith(earlier: const [], carried: const []);
    if (pace == old.pace || old.earlier.any((e) => !e.$1.isBefore(day))) return copyWith(earlier: old.earlier, carried: old.carried);
    return copyWith(earlier: [...old.earlier, (day, old.pace)], carried: old.carried);
  }

  Plan copyWith({
    Riwayah? riwayah,
    DateTime? start,
    List<int>? reviewPages,
    List<int>? newPages,
    int? newPerDay,
    int? reviewPerDay,
    int? daysPerWeek,
    List<int>? hifzWeekdays,
    bool? halfPage,
    int? minorPages,
    RepMethod? method,
    List<(DateTime, Pace)>? earlier,
    List<CarryOver>? carried,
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
        hifzWeekdays: hifzWeekdays ?? this.hifzWeekdays,
        halfPage: halfPage ?? this.halfPage,
        minorPages: minorPages ?? this.minorPages,
        method: method ?? this.method,
        earlier: earlier ?? this.earlier,
        carried: carried ?? this.carried,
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
        'hifzWeekdays': hifzWeekdays,
        'halfPage': halfPage,
        'minorPages': minorPages,
        'method': method.toList(),
        'earlier': [for (final (until, p) in earlier) {'until': dateKey(until), ...p.toMap()}],
        'carried': [for (final c in carried) c.toMap()],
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
      hifzWeekdays: m['hifzWeekdays'] is List ? _ints(m['hifzWeekdays']) : null,
      halfPage: m['halfPage'] == true,
      minorPages: (m['minorPages'] as num?)?.toInt() ?? 20,
      method: RepMethod.fromList(m['method']),
      earlier: [
        for (final e in (m['earlier'] as List?) ?? const [])
          (parseDateKey((e as Map)['until'] as String), Pace.fromMap(Map<String, dynamic>.from(e))),
      ],
      carried: [for (final c in (m['carried'] as List?) ?? const []) CarryOver.fromMap(Map<String, dynamic>.from(c as Map))],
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

/// [b] on top of [a], going into nested maps, as Firestore merges.
Map<String, dynamic> mergeMaps(Map<dynamic, dynamic> a, Map<dynamic, dynamic> b) => {
      for (final e in a.entries) '${e.key}': e.value,
      for (final e in b.entries)
        '${e.key}': e.value is Map && a[e.key] is Map ? mergeMaps(a[e.key] as Map, e.value as Map) : e.value,
    };
