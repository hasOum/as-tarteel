import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/quran.dart';
import '../logic/schedule.dart';
import '../models/models.dart';
import '../models/worship.dart';
import '../services/repo.dart';

/// The chosen language, kept on the device (works before sign-in too).
class LocaleState extends ChangeNotifier {
  Locale? _locale;
  Locale? get locale => _locale;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final c = p.getString('locale');
    if (c != null) _locale = Locale(c);
    notifyListeners();
  }

  Future<void> set(String code) async {
    _locale = Locale(code);
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString('locale', code);
  }
}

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
        notifyListeners();
      }, onError: _onError),
      this.repo.worshipDays().listen((d) {
        worshipDays = {...worshipDays, ...d};
        notifyListeners();
      }, onError: _onError),
    ];
    this.repo.saveProfile(name, email);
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
  Map<String, dynamic> _userData = {};
  bool _userLoaded = false;
  bool _pagesLoaded = false;
  String? error;

  bool get loaded => _userLoaded && _pagesLoaded;
  Plan? get plan => _plan;
  Schedule? get schedule => _schedule;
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
    final w = _userData['worship'];
    worship = WorshipSettings.fromMap(w is Map ? Map<String, dynamic>.from(w) : null);
    final r = _userData['reminders'];
    if (r is List && r.isNotEmpty) {
      reminders = r.map((e) => Reminder.fromMap(Map<String, dynamic>.from(e as Map))).toList();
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
  DayPlan? get today => _schedule?.dayFor(now);
  int get streak => _schedule?.streak(days, now) ?? 0;

  String reciterId(Riwayah r) => (_userData['reciter_${riwayahCode(r)}'] as String?) ?? '';

  // ---------- pages (per riwayah) ----------
  static String pageId(Riwayah r, int p) => r == Riwayah.warsh ? 'w$p' : '$p';
  PageState page(int p) => _pages[pageId(riwayah, p)] ?? PageState.empty;
  bool isNew(int p) => _plan?.newPages.contains(p) ?? false;
  bool isReview(int p) => _plan?.reviewPages.contains(p) ?? false;
  bool inPlan(int p) => isNew(p) || isReview(p);

  List<int> get weakPages => [
        for (var p = 1; p <= 604; p++)
          if (page(p).weak) p,
      ];

  // ---------- writes (optimistic: update locally, then save) ----------
  Future<void> setPlan(Plan p) async {
    _setPlanLocal(p);
    notifyListeners();
    await repo.savePlan(p);
  }

  Future<void> setPage(int p, PageState s) async {
    final id = pageId(riwayah, p);
    _pages = {..._pages, id: s};
    notifyListeners();
    await repo.savePage(id, s);
  }

  Future<void> setLog(String key, DayLog d) async {
    days = {...days, key: d};
    notifyListeners();
    await repo.saveDay(key, d);
  }

  Future<void> setCount(String key, int p, String step, int value) {
    final d = log(key);
    final item = (d.items[p] ?? const PageCount()).withCount(step, value);
    return setLog(key, d.copyWith(items: {...d.items, p: item}));
  }

  Future<void> setWitr(String key, int p, bool v) {
    final d = log(key);
    final item = (d.items[p] ?? const PageCount()).withWitr(v);
    return setLog(key, d.copyWith(items: {...d.items, p: item}));
  }

  /// Marks a page memorized (or not) for the day [key]; it then counts as done in the plan.
  Future<void> setPageDone(String key, int p, bool v) async {
    final d = log(key);
    final item = (d.items[p] ?? const PageCount()).withOk(v);
    await setLog(key, d.copyWith(items: {...d.items, p: item}));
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
  Future<void> restartFromToday() async {
    final p = _plan;
    final s = _schedule;
    if (p == null || s == null) return;
    final finished = <int>{
      for (final d in s.days)
        for (final pg in d.newPages)
          if (log(d.key).items[pg]?.complete ?? false) pg,
    };
    await setPlan(p.copyWith(
      start: dayOnly(now),
      reviewPages: ({...p.reviewPages, ...finished}.toList()..sort()),
      newPages: p.newPages.where((pg) => !finished.contains(pg)).toList(),
      testWeek: false,
    ));
  }

  Future<void> setReminders(List<Reminder> r) async {
    reminders = r;
    notifyListeners();
    await repo.saveReminders(r);
  }

  Future<void> setReciter(Riwayah r, String id) async {
    _userData = {..._userData, 'reciter_${riwayahCode(r)}': id};
    notifyListeners();
    await repo.saveReciter('reciter_${riwayahCode(r)}', id);
  }

  // ---------- worship ----------
  WorshipLog worshipLog(String key) => worshipDays[key] ?? WorshipLog.empty;

  Future<void> setWorshipTick(String key, String id, bool v) async {
    final d = worshipLog(key).set(id, v);
    worshipDays = {...worshipDays, key: d};
    notifyListeners();
    await repo.saveWorshipDay(key, d);
  }

  Future<void> setWorship(WorshipSettings w) async {
    worship = w;
    _userData = {..._userData, 'worship': w.toMap()};
    notifyListeners();
    await repo.saveWorship(w);
  }

  /// Days in a row (ending today, or yesterday if today isn't finished yet) with every tracked item ticked.
  int get worshipStreak {
    final items = worship.tracked;
    if (items.isEmpty) return 0;
    bool full(DateTime d) => worshipLog(dateKey(d)).count(items) == items.length;
    var d = full(now) ? now : addDays(now, -1);
    var n = 0;
    while (n < 90 && full(d)) {
      n++;
      d = addDays(d, -1);
    }
    return n;
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
