import 'package:as_tarteel/app.dart' show applyTextPrefs;
import 'package:as_tarteel/data/quran.dart';
import 'package:as_tarteel/dev/preview_main.dart' show MemoryRepo;
import 'package:as_tarteel/l10n/gen/app_localizations.dart';
import 'package:as_tarteel/models/worship.dart';
import 'package:as_tarteel/models/models.dart';
import 'package:as_tarteel/screens/summary_screen.dart';
import 'package:as_tarteel/screens/today_screen.dart';
import 'package:as_tarteel/screens/welcome_screen.dart';
import 'package:as_tarteel/state/app_state.dart';
import 'package:as_tarteel/state/prefs.dart';
import 'package:as_tarteel/theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final now = DateTime.now();
  Plan plan() {
    final known = Quran.pagesOfSurahs(Riwayah.hafs, [for (var s = 67; s <= 114; s++) s]);
    return Plan(start: DateTime(now.year, now.month, now.day - 3), reviewPages: known, newPages: const [550, 551, 552, 553, 554]);
  }

  Future<(AppState, Prefs)> pump(WidgetTester tester, Widget home, {String lang = 'en', bool dark = false, bool withPlan = true}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = Prefs();
    await prefs.load();
    if (dark) await prefs.setThemeMode(ThemeMode.dark);
    await prefs.setTextScale(1.3);
    final s = AppState(
      uid: 'test',
      repo: MemoryRepo(
        plan: withPlan ? plan() : null,
        days: {dateKey(DateTime(now.year, now.month, now.day - 3)): const DayLog(major: true)}, // begun
        pages: {for (var p = 562; p <= 604; p += 6) p: const PageState(color: PageColor.red)},
      ),
    );
    await s.setPrayerPlace(const PrayerPlace(34.0209, -6.8416, method: 'morocco')); // Rabat
    await tester.binding.setSurfaceSize(const Size(420, 900));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: prefs),
          ChangeNotifierProvider.value(value: s),
        ],
        child: Builder(
          builder: (context) => MaterialApp(
            locale: Locale(lang),
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: context.watch<Prefs>().themeMode,
            builder: applyTextPrefs,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: home,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (s, prefs);
  }

  for (final (lang, dark) in [('en', false), ('ar', true)]) {
    testWidgets('home page: suggested review, worship, prayer times and the week ($lang, dark: $dark)', (tester) async {
      final (s, _) = await pump(
        tester,
        const Scaffold(body: TodayScreen()),
        lang: lang,
        dark: dark,
      );
      final t = lookupAppLocalizations(Locale(lang));
      expect(tester.takeException(), isNull);

      // Suggested review: the red page comes first and can be ticked.
      final suggested = find.text(t.suggestedTitle);
      await tester.scrollUntilVisible(suggested, 200);
      final first = s.suggestions(3).first;
      expect(first.color, PageColor.red);
      final box = find
          .descendant(
            of: find.ancestor(of: suggested, matching: find.byType(Card)),
            matching: find.byType(Checkbox),
          )
          .first;
      await tester.ensureVisible(box);
      await tester.pumpAndSettle();
      await tester.tap(box);
      await tester.pumpAndSettle();
      expect(s.reviewedToday(first.page), isTrue);
      expect(s.suggestions(3).first.page, first.page, reason: 'a ticked page stays in the list');

      // Worship chips tick today's prayers; prayer times are shown.
      final fajr = find.widgetWithText(FilterChip, t.wFajr);
      await tester.scrollUntilVisible(fajr, 200);
      expect(find.text(t.wIsha), findsWidgets);
      await tester.ensureVisible(fajr);
      await tester.pumpAndSettle();
      await tester.tap(fajr);
      await tester.pumpAndSettle();
      expect(s.worshipLog(s.todayKey).has('fajr'), isTrue);

      // The week card opens the weekly summary.
      final week = find.text(t.weekN(1)).last; // weeks count from day one
      await tester.scrollUntilVisible(week, 200);
      await tester.ensureVisible(week);
      await tester.pumpAndSettle();
      await tester.tap(week);
      await tester.pumpAndSettle();
      expect(find.byType(SummaryScreen), findsOneWidget);
      expect(find.text(t.streaksTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
      s.dispose();
    });
  }

  testWidgets('welcome: 3 steps, then the plan setup', (tester) async {
    final (s, prefs) = await pump(tester, const WelcomeScreen(), withPlan: false);
    final t = lookupAppLocalizations(const Locale('en'));
    expect(find.text(t.welcomeStep1), findsOneWidget);
    await tester.tap(find.text(t.themeDark));
    await tester.pumpAndSettle();
    expect(prefs.themeMode, ThemeMode.dark);
    await tester.tap(find.text(t.next));
    await tester.pumpAndSettle();
    expect(find.text(t.welcomeStep2), findsOneWidget);
    final had = s.worship.on.contains('fajr');
    await tester.tap(find.widgetWithText(FilterChip, t.wFajr));
    await tester.pumpAndSettle();
    expect(s.worship.on.contains('fajr'), !had);
    await tester.tap(find.text(t.next));
    await tester.pumpAndSettle();
    expect(find.text(t.prayerTimesTitle), findsWidgets);
    await tester.tap(find.text(t.welcomeNext));
    await tester.pumpAndSettle();
    expect(prefs.welcomed, isTrue);
    s.dispose();
  });
}
