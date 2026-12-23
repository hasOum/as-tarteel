// Preview of the signed-in app with sample data and no Firebase.
// Run: flutter run -t lib/dev/preview_main.dart  (or build web with -t)
import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../logic/schedule.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/journal.dart';
import '../models/models.dart';
import '../models/worship.dart';
import '../screens/home_shell.dart';
import '../app.dart' show applyTextPrefs;
import '../screens/onboarding_screen.dart';
import '../screens/welcome_screen.dart';
import '../services/repo.dart';
import '../state/app_state.dart';
import '../state/prefs.dart';
import '../theme.dart';

class MemoryRepo implements DataRepo {
  MemoryRepo({Plan? plan, Map<int, PageState>? pages, Map<String, DayLog>? days, Map<String, WorshipLog>? worship})
      : _user = plan == null ? null : {'plan': plan.toMap()},
        _pages = pages ?? {},
        _days = days ?? {},
        _worship = worship ?? {};
  Map<String, dynamic>? _user;
  final Map<int, PageState> _pages;
  final Map<String, DayLog> _days;
  final Map<String, WorshipLog> _worship;

  @override
  Stream<Map<String, dynamic>?> userDoc() => Stream.value(_user);
  @override
  Stream<Map<String, PageState>> pages() => Stream.value({for (final e in _pages.entries) '${e.key}': e.value});
  @override
  Stream<Map<String, DayLog>> days() => Stream.value(_days);
  @override
  Future<void> savePlan(Plan plan) async => _user = {...?_user, 'plan': plan.toMap()};
  @override
  Future<void> saveCarried(List<CarryOver> carried) async => _user = {
        ...?_user,
        'plan': {...?_user?['plan'] as Map?, 'carried': [for (final c in carried) c.toMap()]},
      };
  @override
  Future<void> saveReminders(List<Reminder> r) async {}
  @override
  Future<void> saveReciter(String key, String id) async {}
  @override
  Future<void> saveProfile(String? name, String? email) async {}
  @override
  Future<void> savePages(Map<String, PageState> pages) async {
    for (final e in pages.entries) {
      _pages[int.tryParse(e.key) ?? 0] = e.value;
    }
  }

  final audioReports = <Map<String, dynamic>>[];
  @override
  Future<void> saveAudioReport(Map<String, dynamic> report) async => audioReports.add(report);
  @override
  Future<void> saveDay(String key, DayLog d) async => _days[key] = d;
  @override
  Stream<Map<String, WorshipLog>> worshipDays() => Stream.value(_worship);
  @override
  Future<void> saveWorship(WorshipSettings w) async => _user = {...?_user, 'worship': w.toMap()};
  @override
  Future<void> saveWorshipDay(String key, WorshipLog d) async => _worship[key] = d;
  final savedBookmarks = <String, Bookmark>{};
  final savedDuas = <String, Dua>{};
  @override
  Stream<Map<String, Bookmark>> bookmarks() => Stream.value({...savedBookmarks});
  @override
  Future<void> saveBookmark(String id, Bookmark? b) async => b == null ? savedBookmarks.remove(id) : savedBookmarks[id] = b;
  @override
  Stream<Map<String, Dua>> duas() => Stream.value({...savedDuas});
  @override
  Future<void> saveDua(String id, Dua? d) async => d == null ? savedDuas.remove(id) : savedDuas[id] = d;
  @override
  Future<void> deleteAll() async {}
}

void main() {
  const lang = String.fromEnvironment('LANG_CODE', defaultValue: 'ar');
  const onboarding = bool.fromEnvironment('ONBOARDING');
  const notBegun = bool.fromEnvironment('NOT_BEGUN'); // a plan set up days ago with nothing ticked
  final now = DateTime.now();
  final riwayah = riwayahFromCode(const String.fromEnvironment('RIWAYAH', defaultValue: 'hafs'));
  final known = Quran.pagesOfSurahs(riwayah, [for (var s = 78; s <= 114; s++) s]);
  final fresh = Quran.orderedPages(riwayah, [for (var s = 67; s <= 77; s++) s], fromEnd: true, exclude: known.toSet());
  final plan = Plan(riwayah: riwayah, start: DateTime(now.year, now.month, now.day - 9), reviewPages: known, newPages: fresh, reviewUnit: Unit.juz, newUnit: Unit.juz, fromEnd: true);
  final pages = <int, PageState>{for (final p in known) p: const PageState(color: PageColor.green)};
  for (final p in [590, 591]) {
    pages[p] = const PageState(color: PageColor.yellow);
  }
  pages[596] = const PageState(color: PageColor.red, note: 'الآية 12');
  final sched = Schedule.build(plan);
  final days = <String, DayLog>{};
  for (var i = 0; i < 9; i++) {
    if (i == 4) continue; // a day off: the plan moves forward
    final d = sched.days[i];
    days[d.key] = DayLog(items: {for (final p in d.newPages) p: const PageCount(ok: true)}, minor: true, major: i != 6);
  }
  final t = sched.days[9];
  days[t.key] = DayLog(items: {for (final p in t.newPages) p: const PageCount(counts: {'l': 3, 'r': 3, 'c': 2, 'dh': 4})}, minor: true);
  // Sample worship ticks for the last two weeks.
  const prayers = {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'};
  final worship = <String, WorshipLog>{
    for (var i = 1; i <= 13; i++)
      if (i != 9)
        dateKey(addDays(now, -i)): WorshipLog({
          ...prayers.skip(i % 4 == 0 ? 2 : 0),
          'adhkarMorning',
          if (i.isEven) 'adhkarEvening',
          if (i != 3) 'quranReading',
          if (i % 3 == 0) ...{'sunnahFajr', 'witr'},
          if (Worship.fastDay(addDays(now, -i)) != null && i < 8) 'fast',
        }),
    dateKey(now): const WorshipLog({'fajr', 'dhuhr', 'adhkarMorning', 'sunnahFajr'}),
  };
  final repo = MemoryRepo(plan: onboarding ? null : plan, pages: pages, days: notBegun ? {} : days, worship: worship);
  if (!notBegun) {
    // Colours given on several days, bookmarks and duas.
    for (final (p, ago, c) in [(590, 6, PageColor.red), (590, 2, PageColor.yellow), (591, 2, PageColor.yellow), (596, 4, PageColor.red)]) {
      pages[p] = pages[p]!.colored(c, addDays(now, -ago));
    }
    for (final b in [
      Bookmark(riwayah: riwayah, page: 582, at: now),
      Bookmark(riwayah: riwayah, page: 577, surah: 75, ayah: 5, at: now),
    ]) {
      repo.savedBookmarks[b.id] = b;
    }
    for (final (i, text) in ['اللهم اجعل القرآن ربيع قلبي', 'O Allah, bless my parents and keep them in good health.'].indexed) {
      repo.savedDuas['$i'] = Dua(id: '$i', text: text, at: addDays(now, -i * 5), answeredAt: i == 1 ? now : null);
    }
  }
  final state = AppState(uid: 'preview', name: 'Yassmine', email: 'preview@example.com', repo: repo);
  runApp(ChangeNotifierProvider<Prefs>(
    create: (_) {
      final p = Prefs();
      p.load().then((_) async {
        await p.setLanguage(lang);
        const theme = String.fromEnvironment('THEME');
        if (theme.isNotEmpty) await p.setThemeMode(ThemeMode.values.byName(theme));
        const scale = String.fromEnvironment('TEXT_SCALE');
        if (scale.isNotEmpty) await p.setTextScale(double.parse(scale));
        if (!onboarding) await p.setWelcomed();
        if (!onboarding) await state.setPrayerPlace(const PrayerPlace(33.5731, -7.5898, method: 'morocco')); // Casablanca
      });
      return p;
    },
    child: ChangeNotifierProvider.value(
      value: state,
      child: Builder(builder: (context) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: context.watch<Prefs>().themeMode,
          builder: applyTextPrefs,
          locale: context.watch<Prefs>().locale ?? const Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Consumer<AppState>(
            builder: (_, s, _) => !s.loaded
                ? const Scaffold(body: Center(child: CircularProgressIndicator()))
                : s.plan == null
                    ? (context.watch<Prefs>().welcomed ? const OnboardingScreen() : const WelcomeScreen())
                    : const HomeShell(),
          ),
        );
      }),
    ),
  ));
  unawaited(Future<void>.value());
}
