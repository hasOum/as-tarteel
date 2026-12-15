// Preview of the signed-in app with sample data and no Firebase.
// Run: flutter run -t lib/dev/preview_main.dart  (or build web with -t)
import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/models.dart';
import '../screens/home_shell.dart';
import '../screens/onboarding_screen.dart';
import '../services/repo.dart';
import '../state/app_state.dart';
import '../theme.dart';

class MemoryRepo implements DataRepo {
  MemoryRepo({Plan? plan, Map<int, PageState>? pages, Map<String, DayLog>? days})
      : _user = plan == null ? null : {'plan': plan.toMap()},
        _pages = pages ?? {},
        _days = days ?? {};
  Map<String, dynamic>? _user;
  final Map<int, PageState> _pages;
  final Map<String, DayLog> _days;

  @override
  Stream<Map<String, dynamic>?> userDoc() => Stream.value(_user);
  @override
  Stream<Map<int, PageState>> pages() => Stream.value(_pages);
  @override
  Stream<Map<String, DayLog>> days() => Stream.value(_days);
  @override
  Future<void> savePlan(Plan plan) async => _user = {...?_user, 'plan': plan.toMap()};
  @override
  Future<void> saveReminders(List<Reminder> r) async {}
  @override
  Future<void> saveReciter(String id) async {}
  @override
  Future<void> saveProfile(String? name, String? email) async {}
  @override
  Future<void> savePage(int page, PageState s) async => _pages[page] = s;
  @override
  Future<void> saveDay(String key, DayLog d) async => _days[key] = d;
  @override
  Future<void> deleteAll() async {}
}

void main() {
  const lang = String.fromEnvironment('LANG_CODE', defaultValue: 'ar');
  const onboarding = bool.fromEnvironment('ONBOARDING');
  final now = DateTime.now();
  final known = Quran.pagesOfSurahs([36, 37, 38, for (var s = 48; s <= 114; s++) s]);
  final fresh = Quran.pagesOfSurahs([for (var s = 39; s <= 47; s++) s]).where((p) => !known.contains(p)).toList();
  final plan = Plan(start: DateTime(now.year, now.month, now.day - 9), memorized: known, newPages: fresh);
  final pages = <int, PageState>{for (final p in known) p: const PageState(color: PageColor.green)};
  for (final p in [512, 513, 514, 515, 516, 517, 520, 521]) {
    pages[p] = const PageState(color: PageColor.yellow);
  }
  for (final p in [540, 541, 543, 546, 547]) {
    pages[p] = const PageState(color: PageColor.red, note: 'الآية 12');
  }
  pages[511] = PageState(color: PageColor.yellow, done: true, doneAt: now);
  final days = <String, DayLog>{
    for (var i = 1; i <= 4; i++)
      dateKey(DateTime(now.year, now.month, now.day - i)): const DayLog(
        items: {511: PageCount(counts: {'l': 3, 'r': 3, 'c': 3, 'dh': 7, 'as': 7, 'ma': 7})},
        minor: true,
      ),
    dateKey(now): const DayLog(items: {512: PageCount(counts: {'l': 3, 'r': 3, 'c': 2, 'dh': 4})}, minor: true),
  };
  final state = AppState(
    uid: 'preview',
    name: 'Yassmine',
    email: 'preview@example.com',
    repo: MemoryRepo(plan: onboarding ? null : plan, pages: pages, days: days),
  );
  runApp(ChangeNotifierProvider<LocaleState>(
    create: (_) => LocaleState()..set(lang),
    child: ChangeNotifierProvider.value(
      value: state,
      child: Builder(builder: (context) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          locale: context.watch<LocaleState>().locale ?? const Locale(lang),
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
                    ? const OnboardingScreen()
                    : const HomeShell(),
          ),
        );
      }),
    ),
  ));
  unawaited(Future<void>.value());
}
