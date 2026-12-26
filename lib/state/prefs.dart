import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show Color, ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import '../palette.dart';

/// Preferences kept on this device (they work before sign-in too): language, light or dark, the app's colour,
/// text size, Quran text size, cards pinned on the home page, how many pages to suggest for strengthening, prayer alerts and the adhan.
/// (Where you pray is part of the account: users/{uid}.worship.place.)
class Prefs extends ChangeNotifier {
  Locale? _locale;
  ThemeMode themeMode = ThemeMode.system;
  Palette palette = Palette.blue;
  double textScale = 1.0;
  double quranScale = 1.0;
  bool boldText = false;
  bool welcomed = false;
  int suggestCount = 3;
  bool prayerAlerts = false;
  bool adhan = false;
  Set<String> adhanPrayers = allPrayers;
  bool followPrayers = false;
  int followOffset = 15;
  List<String> pinnedCards = const []; // HomeCard names, first on top

  Locale? get locale => _locale;

  static const allPrayers = {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'};
  static const textScales = [0.85, 1.0, 1.15, 1.3, 1.5];
  static const quranScales = [0.85, 1.0, 1.2, 1.4, 1.7];

  SharedPreferences? _p;

  Future<void> load() async {
    final p = _p = await SharedPreferences.getInstance();
    final c = p.getString('locale');
    if (c != null) _locale = Locale(c);
    themeMode = ThemeMode.values.asNameMap()[p.getString('theme')] ?? ThemeMode.system;
    final seed = p.getInt('palette');
    palette = seed == null ? Palette.blue : Palette(Color(seed));
    textScale = p.getDouble('textScale') ?? 1.0;
    quranScale = p.getDouble('quranScale') ?? 1.0;
    boldText = p.getBool('boldText') ?? false;
    welcomed = p.getBool('welcomed') ?? false;
    suggestCount = p.getInt('suggestCount') ?? 3;
    prayerAlerts = p.getBool('prayerAlerts') ?? false;
    adhan = p.getBool('adhan') ?? false;
    adhanPrayers = p.getStringList('adhanPrayers')?.toSet() ?? allPrayers;
    followPrayers = p.getBool('followPrayers') ?? false;
    followOffset = p.getInt('followOffset') ?? 15;
    pinnedCards = p.getStringList('pinnedCards') ?? const [];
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

  Future<void> setPalette(Palette v) async {
    palette = v;
    notifyListeners();
    await (await _prefs).setInt('palette', v.seed.toARGB32());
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

  Future<void> setPrayerAlerts(bool v) async {
    prayerAlerts = v;
    notifyListeners();
    await (await _prefs).setBool('prayerAlerts', v);
  }

  Future<void> setAdhan(bool v) async {
    adhan = v;
    notifyListeners();
    await (await _prefs).setBool('adhan', v);
  }

  Future<void> setAdhanPrayers(Set<String> v) async {
    adhanPrayers = v;
    notifyListeners();
    await (await _prefs).setStringList('adhanPrayers', v.toList());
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

  Future<void> setPinnedCards(List<String> v) async {
    pinnedCards = v;
    notifyListeners();
    await (await _prefs).setStringList('pinnedCards', v);
  }
}
