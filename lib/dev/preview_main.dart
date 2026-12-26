// Preview of the signed-in app with sample data and no Firebase.
// Run: flutter run -t lib/dev/preview_main.dart  (or build web with -t)
// On the web, the address can choose what to show: ?lang=en&theme=dark&color=rose&screen=ramadan (see [_screens]).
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
import '../screens/journey_screen.dart';
import '../screens/ramadan_screen.dart';
import '../screens/record_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/similar_screen.dart';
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

  final Map<String, Map<String, dynamic>> extraDocs = {};
  @override
  Stream<Map<String, Map<String, dynamic>>> extras() => Stream.value(extraDocs);
  @override
  Future<void> saveExtra(String id, Map<String, dynamic> part) async => extraDocs[id] = mergeMaps(extraDocs[id] ?? const {}, part);
  @override
  Future<(Map<String, DayLog>, Map<String, WorshipLog>)> loadYear(int year) async => (
        {for (final e in _days.entries) if (e.key.startsWith('$year')) e.key: e.value},
        {for (final e in _worship.entries) if (e.key.startsWith('$year')) e.key: e.value},
      );
  @override
  Future<void> deleteAll() async {}
}

/// Screens that open from others, by their name in the address.
final _screens = <String, Widget Function()>{
  'similar': () => const SimilarScreen(),
  'ramadan': () => const RamadanScreen(),
  'record': () => const RecordScreen(page: 604),
  'journey': () => const JourneyScreen(),
  'settings': () => const SettingsScreen(),
};

/// Sample ticks for the older days of the year, and a Ramadan that began ten days ago with ?ramadan=on.
class _PreviewRepo extends MemoryRepo {
  _PreviewRepo({super.plan, super.pages, super.days, super.worship});
  @override
  Future<(Map<String, DayLog>, Map<String, WorshipLog>)> loadYear(int year) async {
    final now = DateTime.now();
    final read = <String, WorshipLog>{}, days = <String, DayLog>{};
    for (var i = 14; i < 330; i++) {
      final d = addDays(now, -i);
      if (d.year != year) continue;
      if (i * 7 % 5 != 0) read[dateKey(d)] = const WorshipLog({'quranReading'});
      if (i * 11 % 7 < 3) days[dateKey(d)] = const DayLog(major: true);
    }
    return (days, read);
  }
}

void main() {
  final query = Uri.base.queryParameters;
  final lang = query['lang'] ?? const String.fromEnvironment('LANG_CODE', defaultValue: 'ar');
  const onboarding = bool.fromEnvironment('ONBOARDING');
  const notBegun = bool.fromEnvironment('NOT_BEGUN'); // a plan set up days ago with nothing ticked
  final now = DateTime.now();
  final riwayah = riwayahFromCode(query['riwayah'] ?? const String.fromEnvironment('RIWAYAH', defaultValue: 'hafs'));
  final known = Quran.pagesOfSurahs(riwayah, [for (var s = 78; s <= 114; s++) s]);
  final fresh = Quran.orderedPages(riwayah, [for (var s = 67; s <= 77; s++) s], fromEnd: true, exclude: known.toSet());
  final plan = Plan(riwayah: riwayah, start: DateTime(now.year, now.month, now.day - 9), reviewPages: known, newPages: fresh, reviewUnit: Unit.juz, newUnit: Unit.juz, fromEnd: true);
  final pages = <int, PageState>{for (final p in known) p: const PageState(color: PageColor.green)};
  // A year of memorizing, for the yearly journey.
  for (final (i, p) in known.indexed) {
    pages[p] = PageState(color: PageColor.green, done: true, doneAt: DateTime(now.year, 2, 3 + i * 8));
  }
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
  final repo = _PreviewRepo(plan: onboarding ? null : plan, pages: pages, days: notBegun ? {} : days, worship: worship);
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
  if (query['ramadan'] == 'on') {
    final r = state.currentRamadan;
    final start = addDays(now, -9);
    String day(int i) => dateKey(addDays(start, i));
    state.setRamadan(r, {
      'start': dateKey(start),
      'pages': {for (var i = 0; i < 9; i++) if (i != 5) day(i): 20 + i % 3, day(9): 8},
      'taraweeh': {for (var i = -1; i < 9; i++) if (i != 4) day(i): i.isEven ? 8 : 20},
      'fast': {for (var i = 0; i < 9; i++) if (i != 6) day(i): i == 3 ? 'q' : 'f'},
    });
  }
  runApp(ChangeNotifierProvider<Prefs>(
    create: (_) {
      final p = Prefs();
      p.load().then((_) async {
        await p.setLanguage(lang);
        final theme = query['theme'] ?? const String.fromEnvironment('THEME');
        if (theme.isNotEmpty) await p.setThemeMode(ThemeMode.values.byName(theme));
        final color = Palette.presets[query['color']];
        if (color != null) await p.setPalette(Palette(color));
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
          theme: buildTheme(Brightness.light, context.watch<Prefs>().palette),
          darkTheme: buildTheme(Brightness.dark, context.watch<Prefs>().palette),
          themeMode: context.watch<Prefs>().themeMode,
          builder: applyTextPrefs,
          locale: context.watch<Prefs>().locale ?? Locale(lang),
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
                    : (_screens[query['screen']]?.call() ?? const HomeShell()),
          ),
        );
      }),
    ),
  ));
  unawaited(Future<void>.value());
}
