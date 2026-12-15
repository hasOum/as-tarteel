import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/plan_engine.dart';
import '../models/models.dart';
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
        pages = p;
        _pagesLoaded = true;
        notifyListeners();
      }, onError: _onError),
      this.repo.days().listen((d) {
        days = {...days, ...d};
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

  Plan? plan;
  Map<int, PageState> pages = {};
  Map<String, DayLog> days = {};
  List<Reminder> reminders = Reminder.defaults;
  String reciter = 'ar.alafasy';
  bool _userLoaded = false;
  bool _pagesLoaded = false;
  String? error;

  bool get loaded => _userLoaded && _pagesLoaded;

  void _onError(Object e) {
    error = '$e';
    _userLoaded = true;
    _pagesLoaded = true;
    notifyListeners();
  }

  void _onUser(Map<String, dynamic>? data) {
    _userLoaded = true;
    if (data != null) {
      final p = data['plan'];
      plan = p is Map ? Plan.fromMap(Map<String, dynamic>.from(p)) : null;
      final r = data['reminders'];
      if (r is List && r.isNotEmpty) {
        reminders = r.map((e) => Reminder.fromMap(Map<String, dynamic>.from(e as Map))).toList();
      }
      reciter = (data['reciter'] as String?) ?? reciter;
    }
    notifyListeners();
  }

  DateTime get now => DateTime.now();
  String get todayKey => dateKey(now);
  DayLog get today => days[todayKey] ?? DayLog.empty;

  TodayPlan? get todayPlan => plan == null ? null : PlanEngine.compute(plan!, pages, now);
  int get streak => PlanEngine.streak(days, now);

  PageState page(int p) => pages[p] ?? PageState.empty;

  bool isNew(int p) => plan?.newPages.contains(p) ?? false;
  bool inPlan(int p) => (plan?.memorized.contains(p) ?? false) || isNew(p);

  // ---------- writes (optimistic: update locally, then save) ----------
  Future<void> setPlan(Plan p) async {
    plan = p;
    notifyListeners();
    await repo.savePlan(p);
  }

  Future<void> setPage(int p, PageState s) async {
    pages = {...pages, p: s};
    notifyListeners();
    await repo.savePage(p, s);
  }

  Future<void> toggleDone(int p) {
    final s = page(p);
    final done = !s.done;
    var next = s.copyWith(done: done, doneAt: done ? DateTime.now() : null, clearDoneAt: !done);
    if (done && s.color == PageColor.none && isNew(p)) next = next.copyWith(color: PageColor.green);
    return setPage(p, next);
  }

  Future<void> setDay(DayLog d) async {
    days = {...days, todayKey: d};
    notifyListeners();
    await repo.saveDay(todayKey, d);
  }

  Future<void> setCount(int p, String key, int value) {
    final d = today;
    final item = (d.items[p] ?? const PageCount()).withCount(key, value);
    return setDay(d.copyWith(items: {...d.items, p: item}));
  }

  Future<void> setWitr(int p, bool v) {
    final d = today;
    final item = (d.items[p] ?? const PageCount()).withWitr(v);
    return setDay(d.copyWith(items: {...d.items, p: item}));
  }

  Future<void> addPageToToday(int p) {
    final d = today;
    if (d.items.containsKey(p)) return Future.value();
    return setDay(d.copyWith(items: {...d.items, p: const PageCount()}));
  }

  Future<void> setReminders(List<Reminder> r) async {
    reminders = r;
    notifyListeners();
    await repo.saveReminders(r);
  }

  Future<void> setReciter(String id) async {
    reciter = id;
    notifyListeners();
    await repo.saveReciter(id);
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
