import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/prayer_times.dart';

/// Preferences kept on this device (they work before sign-in too): language, light or dark,
/// text size, Quran text size, how many pages to suggest for strengthening, and where you pray.
class Prefs extends ChangeNotifier {
  Locale? _locale;
  ThemeMode themeMode = ThemeMode.system;
  double textScale = 1.0;
  double quranScale = 1.0;
  bool boldText = false;
  bool welcomed = false;
  int suggestCount = 3;
  PrayerPlace? place;
  PrayerMethod prayerMethod = PrayerMethod.mwl;
  bool hanafiAsr = false;
  bool prayerAlerts = false;
  bool followPrayers = false;
  int followOffset = 15;

  Locale? get locale => _locale;

  static const textScales = [0.85, 1.0, 1.15, 1.3, 1.5];
  static const quranScales = [0.85, 1.0, 1.2, 1.4, 1.7];

  SharedPreferences? _p;

  Future<void> load() async {
    final p = _p = await SharedPreferences.getInstance();
    final c = p.getString('locale');
    if (c != null) _locale = Locale(c);
    themeMode = ThemeMode.values.asNameMap()[p.getString('theme')] ?? ThemeMode.system;
    textScale = p.getDouble('textScale') ?? 1.0;
    quranScale = p.getDouble('quranScale') ?? 1.0;
    boldText = p.getBool('boldText') ?? false;
    welcomed = p.getBool('welcomed') ?? false;
    suggestCount = p.getInt('suggestCount') ?? 3;
    place = PrayerPlace.decode(p.getString('place'));
    prayerMethod = PrayerMethod.values.asNameMap()[p.getString('prayerMethod')] ?? PrayerMethod.mwl;
    hanafiAsr = p.getBool('hanafiAsr') ?? false;
    prayerAlerts = p.getBool('prayerAlerts') ?? false;
    followPrayers = p.getBool('followPrayers') ?? false;
    followOffset = p.getInt('followOffset') ?? 15;
    notifyListeners();
  }

  Future<SharedPreferences> get _prefs async => _p ??= await SharedPreferences.getInstance();

  Future<void> setLanguage(String code) async {
    _locale = Locale(code);
    notifyListeners();
    await (await _prefs).setString('locale', code);
  }

  Future<void> setThemeMode(ThemeMode m) async {
    themeMode = m;
    notifyListeners();
    await (await _prefs).setString('theme', m.name);
  }

  Future<void> setTextScale(double v) async {
    textScale = v;
    notifyListeners();
    await (await _prefs).setDouble('textScale', v);
  }

  Future<void> setQuranScale(double v) async {
    quranScale = v;
    notifyListeners();
    await (await _prefs).setDouble('quranScale', v);
  }

  Future<void> setBoldText(bool v) async {
    boldText = v;
    notifyListeners();
    await (await _prefs).setBool('boldText', v);
  }

  Future<void> setWelcomed() async {
    welcomed = true;
    notifyListeners();
    await (await _prefs).setBool('welcomed', true);
  }

  Future<void> setSuggestCount(int v) async {
    suggestCount = v;
    notifyListeners();
    await (await _prefs).setInt('suggestCount', v);
  }

  Future<void> setPlace(PrayerPlace? v) async {
    place = v;
    notifyListeners();
    final p = await _prefs;
    if (v == null) {
      await p.remove('place');
    } else {
      await p.setString('place', v.encode());
    }
  }

  Future<void> setPrayerMethod(PrayerMethod m) async {
    prayerMethod = m;
    notifyListeners();
    await (await _prefs).setString('prayerMethod', m.name);
  }

  Future<void> setHanafiAsr(bool v) async {
    hanafiAsr = v;
    notifyListeners();
    await (await _prefs).setBool('hanafiAsr', v);
  }

  Future<void> setPrayerAlerts(bool v) async {
    prayerAlerts = v;
    notifyListeners();
    await (await _prefs).setBool('prayerAlerts', v);
  }

  Future<void> setFollowPrayers(bool v) async {
    followPrayers = v;
    notifyListeners();
    await (await _prefs).setBool('followPrayers', v);
  }

  Future<void> setFollowOffset(int v) async {
    followOffset = v;
    notifyListeners();
    await (await _prefs).setInt('followOffset', v);
  }

  /// Today's prayer times where the user prays, or null if no place is set.
  PrayerTimes? prayerTimes(DateTime day) {
    final pl = place;
    if (pl == null) return null;
    return PrayerTimes.calculate(day, pl.lat, pl.lng, prayerMethod, hanafiAsr: hanafiAsr);
  }
}
