import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/quran.dart';
import '../logic/history.dart';
import '../logic/prayer_times.dart';
import '../logic/schedule.dart';
import '../logic/similar.dart';
import '../logic/smart_review.dart';
import '../models/journal.dart';
import '../models/models.dart';
import '../models/ramadan.dart';
import '../models/worship.dart';
import '../services/repo.dart';

/// Everything about the signed-in user's progress, kept in sync with Firestore.
class AppState extends ChangeNotifier {
  AppState({required this.uid, this.name, this.email, DataRepo? repo}) : repo = repo ?? Repo(uid) {
    _subs = [
      this.repo.userDoc().listen(_onUser, onError: _onError),
      this.repo.pages().listen((p) {
        _pages = p;
        _pagesLoaded = true;
        notifyListeners();
      }, onError: _onError),
      this.repo.days().listen((d) {
        days = {...days, ...d};
        _daysLoaded = true;
        notifyListeners();
      }, onError: _onError),
      this.repo.worshipDays().listen((d) {
        worshipDays = {...worshipDays, ...d};
        notifyListeners();
      }, onError: _onError),
      this.repo.bookmarks().listen((b) {
        _bookmarks = b;
        notifyListeners();
      }, onError: _onError),
      this.repo.duas().listen((d) {
        _duas = d;
        notifyListeners();
      }, onError: _onError),
      this.repo.extras().listen((d) {
        extras = {...extras, ...d};
        notifyListeners();
      }, onError: _onError),
    ];
    _save(() => this.repo.saveProfile(name, email));
  }

  final String uid;
  final String? name;
  final String? email;
  final DataRepo repo;
  late final List<StreamSubscription> _subs;

  Plan? _plan;
  Schedule? _schedule;
  Map<String, PageState> _pages = {};
  Map<String, DayLog> days = {};
  List<Reminder> reminders = Reminder.defaults;
  WorshipSettings worship = WorshipSettings.defaults;
  Map<String, WorshipLog> worshipDays = {};
  Map<String, Bookmark> _bookmarks = {};
  Map<String, Dua> _duas = {};
  Map<String, Map<String, dynamic>> extras = {}; // see DataRepo.extras
  Map<String, dynamic> _userData = {};
  bool _userLoaded = false;
  bool _pagesLoaded = false;
  bool _daysLoaded = false;
  String? error;

  bool get loaded => _userLoaded && _pagesLoaded && (_daysLoaded || error != null);

  /// Changes saved on this device that the server hasn't confirmed after a few seconds (for example while offline).
  int _slowWrites = 0;
  bool get syncing => _slowWrites > 0;

  /// Saves in the background: the change is already shown, and Firestore keeps it on the device
  /// until it reaches the server, so the app never waits for the network.
  Future<void> _save(Future<void> Function() write) {
    var slow = false;
    final timer = Timer(const Duration(seconds: 3), () {
      if (_disposed) return;
      slow = true;
      _slowWrites++;
      notifyListeners();
    });
    Future<void>(write).catchError((Object e) {
      error = '$e';
    }).whenComplete(() {
      timer.cancel();
      if (slow && !_disposed) {
        _slowWrites--;
        notifyListeners();
      }
    });
    return Future.value();
  }

  /// The first day of the plan with something ticked, among the days loaded, or null.
  DateTime? get firstTick {
    final p = _plan;
    if (p == null) return null;
    final from = dateKey(p.start);
    String? first;
    for (final e in days.entries) {
      if (e.value.any && e.key.compareTo(from) >= 0 && (first == null || e.key.compareTo(first) < 0)) first = e.key;
    }
    return first == null ? null : parseDateKey(first);
  }

  /// Whether the user has ticked anything in this plan. Only the last [loggedDays] days of ticks are loaded,
  /// so an older plan counts as begun.
  bool get begun {
    final p = _plan;
    if (p == null || !_daysLoaded) return true;
    return daysBetween(p.start, now) >= loggedDays || firstTick != null;
  }

  /// Until the first tick, day one is always today: a plan set up and not begun has nothing behind it.
  /// The start date is saved with the first tick (see [setLog]).
  void _slideStart() {
    final p = _plan;
    if (p == null || daysBetween(p.start, now) <= 0 || begun) return;
    _setPlanLocal(p.copyWith(start: dayOnly(now), earlier: const [], carried: const []));
  }

  /// Carries what was left before today over to today, so the plan moves forward by itself.
  /// Worked out again whenever the ticks change (a page ticked late no longer comes back today), and saved
  /// with today's ticks (see [setLog]): from then on, the day keeps the tasks it had.
  void _moveForward() {
    final p = _plan;
    final sched = _schedule;
    if (p == null || sched == null || !_daysLoaded || !_pagesLoaded) return;
    final key = todayKey;
    if (key == _movedOn && identical(p, _movedPlan) && identical(days, _movedDays) && identical(_pages, _movedPages)) return;
    final today = dayOnly(now);
    if (daysBetween(p.start, today) > 0 && begun) {
      final c = sched.unfinished(days, today, (pg) {
        final s = page(pg);
        return s.done && (s.doneAt == null || s.doneAt!.isBefore(today));
      });
      if (!p.carried.contains(c)) {
        _setPlanLocal(p.copyWith(carried: [
          for (final e in p.carried)
            if (e.on.isBefore(today) && !e.isEmpty) e,
          c,
        ]));
      }
    }
    _movedOn = key;
    _movedPlan = _plan;
    _movedDays = days;
    _movedPages = _pages;
  }

  String? _movedOn;
  Plan? _movedPlan;
  Map<String, DayLog>? _movedDays;
  Map<String, PageState>? _movedPages;

  Plan? get plan {
    _slideStart();
    _moveForward();
    return _plan;
  }

  Schedule? get schedule {
    _slideStart();
    _moveForward();
    return _schedule;
  }

  /// The week of the plan today is in: its number, its first day, and how many of its days have come.
  /// Weeks count from the user's own day one. Before the plan starts, there is no week yet (null).
  ({int number, DateTime start, int elapsed})? get planWeek {
    final p = plan;
    if (p == null) return null;
    final i = daysBetween(p.start, now);
    if (i < 0) return null;
    return (number: i ~/ 7 + 1, start: addDays(p.start, i ~/ 7 * 7), elapsed: i % 7 + 1);
  }

  /// The first day of the week to show: the plan's week, or the last 7 days before the plan starts.
  DateTime get weekStart => planWeek?.start ?? addDays(dayOnly(now), -6);

  DayStatus statusOf(DayPlan d) => d.status(days[d.key], now);

  Riwayah get riwayah => _plan?.riwayah ?? Riwayah.hafs;

  void _onError(Object e) {
    error = '$e';
    _userLoaded = true;
    _pagesLoaded = true;
    notifyListeners();
  }

  void _onUser(Map<String, dynamic>? data) {
    _userLoaded = true;
    _userData = data ?? {};
    final p = _userData['plan'];
    _setPlanLocal(p is Map ? Plan.fromMap(Map<String, dynamic>.from(p)) : null);
    _savedCarried = _plan?.carried ?? const [];
    final w = _userData['worship'];
    worship = WorshipSettings.fromMap(w is Map ? Map<String, dynamic>.from(w) : null);
    final r = _userData['reminders'];
    if (r is List && r.isNotEmpty) {
      final saved = r.map((e) => Reminder.fromMap(Map<String, dynamic>.from(e as Map))).toList();
      reminders = Reminder.withDefaults(saved);
    }
    notifyListeners();
  }

  void _setPlanLocal(Plan? p) {
    _plan = p;
    _schedule = p == null ? null : Schedule.build(p);
  }

  DateTime get now => DateTime.now();
  String get todayKey => dateKey(now);
  DayLog log(String key) => days[key] ?? DayLog.empty;
  DayLog get todayLog => log(todayKey);
  DayPlan? get today => schedule?.dayFor(now);
  int get streak => schedule?.streak(days, now) ?? 0;

  String reciterId(Riwayah r) => (_userData['reciter_${riwayahCode(r)}'] as String?) ?? '';

  // ---------- pages (per riwayah) ----------
  static String pageId(Riwayah r, int p) => switch (r) {
        Riwayah.hafs => '$p',
        Riwayah.warsh => 'w$p',
        Riwayah.qalun => 'q$p',
      };
  PageState page(int p) => _pages[pageId(riwayah, p)] ?? PageState.empty;
  bool isNew(int p) => _plan?.newPages.contains(p) ?? false;
  bool isReview(int p) => _plan?.reviewPages.contains(p) ?? false;
  bool inPlan(int p) => isNew(p) || isReview(p);

  List<int> get weakPages => [
        for (var p = 1; p <= 604; p++)
          if (page(p).weak) p,
      ];

  /// Pages already memorized: the review portion and the new pages marked done.
  List<int> get knownPages => [
        ...?_plan?.reviewPages,
        for (final p in _plan?.newPages ?? const <int>[])
          if (page(p).done) p,
      ];

  /// Pages the app suggests strengthening today (see [suggestReview]), chosen from the days before today
  /// so that ticking one keeps it in the list.
  List<ReviewSuggestion> suggestions(int count) {
    final sched = _schedule;
    final day = today;
    if (sched == null || day == null || count <= 0) return const [];
    final states = {for (var p = 1; p <= 604; p++) p: page(p)};
    final before = {...days}..remove(todayKey);
    final seen = lastReviewed(sched, before, states);
    return suggestReview(
      known: knownPages,
      pages: states,
      seen: seen,
      today: now,
      ticked: {for (final e in todayLog.items.entries) if (e.value.ok) e.key},
      skip: {...day.newPages, ...day.minor, ...day.major, ...day.weekPages},
      count: count,
    );
  }

  /// Ticks a suggested page as reviewed today (or unticks it).
  Future<void> setReviewed(int p, bool v) {
    final d = todayLog;
    final items = {...d.items};
    if (v) {
      items[p] = (items[p] ?? const PageCount()).withOk(true);
    } else {
      final c = items[p];
      if (c != null && c.total == 0) {
        items.remove(p);
      } else if (c != null) {
        items[p] = c.withOk(false);
      }
    }
    return setLog(todayKey, d.copyWith(items: items));
  }

  /// The counter of page [p] on the day [key]. A page not started yet follows the plan's current method.
  PageCount pageCount(String key, int p) {
    final item = log(key).items[p];
    if (item != null && item.started) return item;
    return PageCount(method: _plan?.method ?? RepMethod.classic);
  }

  /// Whether the day [key] is for the first half of page [p] only.
  bool isFirstHalf(String key, int p) {
    final d = _schedule?.dayFor(parseDateKey(key));
    return d != null && d.half == 1 && d.newPages.contains(p);
  }

  bool reviewedToday(int p) => todayLog.items[p]?.ok ?? false;

  // ---------- writes (optimistic: update locally, then save) ----------
  List<CarryOver> _savedCarried = const [];

  Future<void> setPlan(Plan p) async {
    _setPlanLocal(p);
    _savedCarried = p.carried;
    notifyListeners();
    await _save(() => repo.savePlan(p));
  }

  Future<void> setPage(int p, PageState s) {
    final old = page(p);
    return _savePages({pageId(riwayah, p): s.withColorsOf(old).colored(s.color, s.color == old.color ? old.colorAt : DateTime.now())});
  }

  Future<void> _savePages(Map<String, PageState> changed) async {
    if (changed.isEmpty) return;
    _pages = {..._pages, ...changed};
    notifyListeners();
    await _save(() => repo.savePages(changed));
  }

  /// Gives every page of [ps] the colour [c]. Returns the pages as they were, for [restoreColors].
  Map<String, PageState> colorPages(Iterable<int> ps, PageColor c) {
    final at = c == PageColor.none ? null : DateTime.now();
    final old = {for (final p in ps) pageId(riwayah, p): page(p)};
    _savePages({for (final e in old.entries) e.key: e.value.colored(c, at)});
    return old;
  }

  /// Undoes [colorPages]. Notes and ticks written since are kept.
  Future<void> restoreColors(Map<String, PageState> old) =>
      _savePages({for (final e in old.entries) e.key: (_pages[e.key] ?? PageState.empty).withColorsOf(e.value)});

  /// What was reviewed and how pages were coloured, day by day, newest first (see [reviewHistory]).
  List<HistoryDay> history({int? page}) =>
      reviewHistory(schedule, days, {for (var p = 1; p <= Quran.pageCount; p++) p: this.page(p)}, page: page);

  /// Sends a problem heard in the audio.
  Future<void> reportAudio(Map<String, dynamic> report) => _save(() => repo.saveAudioReport(report));

  Future<void> setLog(String key, DayLog d) async {
    final p = plan;
    final first = p != null && !begun && d.any;
    final day = _schedule?.dayFor(parseDateKey(key));
    if (day != null) d = noteSeen(day, d);
    days = {...days, key: d};
    notifyListeners();
    final moved = plan;
    if (first) {
      await _save(() => repo.savePlan(p)); // day one is now fixed
    } else if (moved != null && todayLog.any && moved.carried.isNotEmpty && !listEquals(moved.carried, _savedCarried)) {
      _savedCarried = moved.carried;
      await _save(() => repo.saveCarried(moved.carried)); // today's tasks are now fixed
    }
    await _save(() => repo.saveDay(key, d));
  }

  Future<void> setCount(String key, int p, String step, int value) {
    final d = log(key);
    final item = pageCount(key, p).withCount(step, value);
    return setLog(key, d.copyWith(items: {...d.items, p: item}));
  }

  Future<void> setWitr(String key, int p, bool v) {
    final d = log(key);
    final item = pageCount(key, p).withWitr(v);
    return setLog(key, d.copyWith(items: {...d.items, p: item}));
  }

  /// Marks a page memorized (or not) for the day [key]; it then counts as done in the plan.
  Future<void> setPageDone(String key, int p, bool v) async {
    final d = log(key);
    final item = pageCount(key, p).withOk(v);
    await setLog(key, d.copyWith(items: {...d.items, p: item}));
    if (isFirstHalf(key, p)) return;
    final s = page(p);
    if (v && !s.done) {
      await setPage(p, s.copyWith(done: true, doneAt: DateTime.now(), color: s.color == PageColor.none ? PageColor.green : null));
    } else if (!v && s.done && isNew(p)) {
      await setPage(p, s.copyWith(done: false, clearDoneAt: true));
    }
  }

  Future<void> addPageToDay(String key, int p) {
    final d = log(key);
    if (d.items.containsKey(p)) return Future.value();
    return setLog(key, d.copyWith(items: {...d.items, p: const PageCount()}));
  }

  /// Starts a fresh schedule today with what is left: finished new pages join the review.
  /// [edited] is the plan to restart with (the current one by default); with [testWeek] it begins by
  /// checking and colouring the pages already memorized.
  Future<void> restartFromToday({Plan? edited, bool testWeek = false}) async {
    final p = edited ?? plan;
    final s = schedule;
    if (p == null || s == null) return;
    final finished = <int>{
      for (final d in s.days)
        for (final pg in d.newPages)
          if (d.half != 1 && (log(d.key).items[pg]?.complete ?? false)) pg,
      // Only the last days are loaded: pages marked memorized before that are finished too.
      for (final pg in p.newPages)
        if (page(pg).done) pg,
    };
    await setPlan(p.copyWith(
      start: dayOnly(now),
      reviewPages: ({...p.reviewPages, ...finished}.toList()..sort()),
      newPages: p.newPages.where((pg) => !finished.contains(pg)).toList(),
      testWeek: testWeek,
      earlier: const [],
      carried: const [],
    ));
  }

  Future<void> setReminders(List<Reminder> r) async {
    reminders = r;
    notifyListeners();
    await _save(() => repo.saveReminders(r));
  }

  Future<void> setReciter(Riwayah r, String id) async {
    _userData = {..._userData, 'reciter_${riwayahCode(r)}': id};
    notifyListeners();
    await _save(() => repo.saveReciter('reciter_${riwayahCode(r)}', id));
  }

  // ---------- bookmarks (per riwayah) ----------
  /// This riwayah's bookmarks, in mushaf order.
  List<Bookmark> get bookmarks => [
        for (final b in _bookmarks.values)
          if (b.riwayah == riwayah) b,
      ]..sort((a, b) {
          if (a.page != b.page) return a.page.compareTo(b.page);
          if (a.surah != b.surah) return (a.surah ?? 0).compareTo(b.surah ?? 0);
          return (a.ayah ?? 0).compareTo(b.ayah ?? 0);
        });

  bool isBookmarked(String id) => _bookmarks.containsKey(id);

  /// Adds the bookmark, or removes it if it is there. Returns whether it is there now.
  bool toggleBookmark(Bookmark b) {
    final add = !_bookmarks.containsKey(b.id);
    _bookmarks = {..._bookmarks};
    add ? _bookmarks[b.id] = b : _bookmarks.remove(b.id);
    notifyListeners();
    _save(() => repo.saveBookmark(b.id, add ? b : null));
    return add;
  }

  // ---------- dua journal ----------
  /// Newest first.
  List<Dua> get duas => _duas.values.toList()..sort((a, b) => b.at.compareTo(a.at));

  Future<void> saveDua(Dua d) {
    _duas = {..._duas, d.id: d};
    notifyListeners();
    return _save(() => repo.saveDua(d.id, d));
  }

  Future<void> deleteDua(String id) {
    _duas = {..._duas}..remove(id);
    notifyListeners();
    return _save(() => repo.saveDua(id, null));
  }

  // ---------- worship ----------
  WorshipLog worshipLog(String key) => worshipDays[key] ?? WorshipLog.empty;

  Future<void> setWorshipTick(String key, String id, bool v) async {
    final d = worshipLog(key).set(id, v);
    worshipDays = {...worshipDays, key: d};
    notifyListeners();
    await _save(() => repo.saveWorshipDay(key, d));
  }

  Future<void> setWorship(WorshipSettings w) async {
    worship = w;
    _userData = {..._userData, 'worship': w.toMap()};
    notifyListeners();
    await _save(() => repo.saveWorship(w));
  }

  // ---------- similar verses, Ramadan ----------
  Future<void> _saveExtra(String id, Map<String, dynamic> part) async {
    extras = {...extras, id: mergeMaps(extras[id] ?? const {}, part)};
    notifyListeners();
    await _save(() => repo.saveExtra(id, part));
  }

  Map<String, SimilarState> get similarStates =>
      {for (final e in (extras['similar'] ?? const <String, dynamic>{}).entries) e.key: SimilarState.fromMap(e.value)};
  SimilarState similarState(String id) => SimilarState.fromMap(extras['similar']?[id]);
  Future<void> setSimilar(String id, SimilarState v) => _saveExtra('similar', {id: v.toMap()});

  /// The Ramadan of the Hijri year [year], as the user set it.
  Ramadan ramadan(int year) => Ramadan.fromMap(year, extras['ramadan-$year']);

  /// The Ramadan to show: this year's until the end of Shawwal, then the next one.
  Ramadan get currentRamadan => ramadan(Ramadan.yearFor(now));

  Future<void> setRamadan(Ramadan r, Map<String, dynamic> part) => _saveExtra('ramadan-${r.year}', part);

  /// Pages of the khatmah read on [key]. The day's Quran reading is ticked with it in the Worship tab.
  Future<void> setRamadanPages(Ramadan r, String key, int n) async {
    await setRamadan(r, {'pages': {key: n}});
    if (worshipLog(key).has('quranReading') != n > 0) await setWorshipTick(key, 'quranReading', n > 0);
  }

  /// Taraweeh prayed on the evening [key]: how many rak'ahs, 0 for none written. Ticks the night prayer too.
  Future<void> setTaraweeh(Ramadan r, String key, int rakaat) async {
    await setRamadan(r, {'taraweeh': {key: rakaat}});
    if (worshipLog(key).has('qiyam') != rakaat > 0) await setWorshipTick(key, 'qiyam', rakaat > 0);
  }

  Future<void> setFast(Ramadan r, String key, RamadanFast f) async {
    await setRamadan(r, {'fast': {key: f.code}});
    final fasted = f == RamadanFast.fasted;
    if (worshipLog(key).has('fast') != fasted) await setWorshipTick(key, 'fast', fasted);
  }

  /// What was written for the day [key]. A fast ticked in the Worship tab counts; a day of excuse is one to make up.
  RamadanFast fastOn(Ramadan r, String key) {
    final f = r.fast[key];
    if (f != null && f != RamadanFast.none) return f;
    if (worshipLog(key).has('fast')) return RamadanFast.fasted;
    return worship.excused(key) && parseDateKey(key).isBefore(now) ? RamadanFast.later : RamadanFast.none;
  }

  /// The day's prayer times where the user prays, or null if no place is set.
  PrayerTimes? prayerTimesOn(DateTime day) => PrayerTimes.at(worship.place, day);

  Future<void> setPrayerPlace(PrayerPlace p) => setWorship(worship.copyWith(place: p));

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
