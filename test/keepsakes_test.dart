// Bookmarks, review history, dictation, dua journal, the shared week and pinned cards.
import 'package:as_tarteel/data/quran.dart';
import 'package:as_tarteel/dev/preview_main.dart' show MemoryRepo;
import 'package:as_tarteel/l10n/gen/app_localizations.dart';
import 'package:as_tarteel/logic/history.dart';
import 'package:as_tarteel/logic/schedule.dart';
import 'package:as_tarteel/logic/week_share.dart';
import 'package:as_tarteel/models/journal.dart';
import 'package:as_tarteel/models/models.dart';
import 'package:as_tarteel/models/worship.dart';
import 'package:as_tarteel/screens/dua_screen.dart';
import 'package:as_tarteel/screens/history_screen.dart';
import 'package:as_tarteel/screens/mushaf_screen.dart';
import 'package:as_tarteel/screens/pages_screen.dart';
import 'package:as_tarteel/screens/share_week_screen.dart';
import 'package:as_tarteel/screens/today_screen.dart';
import 'package:as_tarteel/services/dictation.dart';
import 'package:as_tarteel/services/quran_text.dart';
import 'package:as_tarteel/state/app_state.dart';
import 'package:as_tarteel/state/prefs.dart';
import 'package:as_tarteel/theme.dart';
import 'package:as_tarteel/widgets/home_cards.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeDictation extends Dictation {
  FakeDictation({this.available = true});
  final bool available;
  final langs = <String>[];
  void Function(String)? say;
  void Function()? end;

  @override
  Future<bool> start({required String lang, required void Function(String) onText, required void Function() onDone}) async {
    langs.add(lang);
    say = onText;
    end = onDone;
    return available;
  }

  @override
  Future<void> stop() async => end?.call();
  @override
  Future<void> cancel() async {}
}

void main() {
  final today = dayOnly(DateTime.now());
  Plan plan({int ago = 3}) => Plan(
        start: addDays(today, -ago),
        reviewPages: [for (var p = 582; p <= 604; p++) p],
        newPages: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
        reviewPerDay: 5,
      );

  Future<Prefs> pump(WidgetTester tester, AppState s, Widget home, {String lang = 'en'}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = Prefs();
    await prefs.load();
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    await tester.pumpWidget(MultiProvider(
      providers: [ChangeNotifierProvider.value(value: prefs), ChangeNotifierProvider.value(value: s)],
      child: MaterialApp(
        locale: Locale(lang),
        theme: buildTheme(Brightness.light),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: home,
      ),
    ));
    await tester.pumpAndSettle();
    return prefs;
  }

  group('history', () {
    test('colours are kept one a day, survive saving, and undo takes them back', () {
      final d1 = addDays(today, -5);
      var p = const PageState(note: 'n').colored(PageColor.red, d1);
      p = p.colored(PageColor.yellow, today).colored(PageColor.green, today.add(const Duration(hours: 1)));
      expect(p.history.map((e) => e.$2), [PageColor.red, PageColor.green]);
      expect(p.colored(PageColor.none, null).history.length, 2, reason: 'clearing a colour keeps what was recorded');
      final back = PageState.fromMap(p.toMap());
      expect(back.history, p.history);
      // Pages saved before the history existed start with their latest colour.
      final old = PageState.fromMap({'c': 'y', 'cAt': d1.millisecondsSinceEpoch});
      expect(old.history, [(d1, PageColor.yellow)]);
    });

    test('ticks and colours appear by day; undo and unticking remove them', () async {
      final s = AppState(uid: 't', repo: MemoryRepo(plan: plan(), days: {dateKey(addDays(today, -3)): const DayLog(major: true)}));
      await pumpEventQueue();
      final major = s.schedule!.dayFor(addDays(today, -3)).major;
      expect(s.history().single.reviews, {ReviewKind.major: major});

      await s.setLog(s.todayKey, s.todayLog.copyWith(major: true));
      await s.setPageDone(s.todayKey, s.today!.newPages.first, true);
      final old = s.colorPages([600], PageColor.red);
      var h = s.history();
      expect(h.first.date, today);
      expect(h.first.reviews.keys, {ReviewKind.memorized, ReviewKind.major});
      expect(h.first.colors[PageColor.red], [600]);
      expect(s.history(page: 600).first.colors[PageColor.red], [600]);

      s.restoreColors(old);
      await s.setLog(s.todayKey, s.todayLog.copyWith(major: false));
      h = s.history();
      expect(h.first.colors.containsKey(PageColor.red), isFalse);
      expect(h.first.reviews.keys, {ReviewKind.memorized});
      s.dispose();
    });

    test('changing or restarting the plan does not rewrite what was reviewed', () async {
      final s = AppState(uid: 't', repo: MemoryRepo(plan: plan(), days: {dateKey(addDays(today, -3)): const DayLog(major: true)}));
      await pumpEventQueue();
      final yesterday = dateKey(addDays(today, -1));
      await s.setLog(yesterday, const DayLog(major: true));
      await s.setPageDone(yesterday, s.schedule!.dayFor(addDays(today, -1)).newPages.first, true);
      Map<ReviewKind, List<int>> then() => s.history().firstWhere((d) => dateKey(d.date) == yesterday).reviews;
      final before = then();
      expect(before.length, 2);
      await s.restartFromToday(edited: s.plan!.copyWith(reviewPerDay: 2, reviewPages: const [100, 101, 102]));
      expect(then(), before);
      expect(DayLog.fromMap(s.log(yesterday).toMap()).seen, s.log(yesterday).seen);
      s.dispose();
    });

    test('half a page is not a memorized page', () {
      final sched = Schedule.build(plan(ago: 0).copyWith(halfPage: true));
      final d = sched.days.first;
      expect(d.half, 1);
      final log = noteSeen(d, DayLog(items: {d.newPages.first: const PageCount(ok: true)}));
      expect(reviewsOn(sched, d.date, log), isEmpty);
    });
  });

  group('shared week', () {
    final start = addDays(today, -6);
    test('counts only built-in worship, and never reveals an excuse by default', () {
      final w = WorshipSettings.defaults.add('my secret');
      final own = w.custom.single.id;
      final logs = {dateKey(today): WorshipLog({'fajr', 'dhuhr', 'quranReading', 'fast', own})};
      final all = w.copyWith(on: {...w.on, 'fajr', 'dhuhr', 'quranReading', 'fast'});
      final lines = shareLines(null, const {}, logs, all, start, today);
      expect(lines, {ShareLine.quran: 1, ShareLine.prayers: 2, ShareLine.fasting: 1});
      expect(defaultShareLines(lines, all, start), {ShareLine.quran, ShareLine.prayers});
      final excused = all.copyWith(excuses: [ExcuseRange(dateKey(addDays(today, -2)), dateKey(addDays(today, -1)))]);
      expect(defaultShareLines(lines, excused, start), {ShareLine.quran});
    });
  });

  for (final lang in ['en', 'ar']) {
    final t = lookupAppLocalizations(Locale(lang));

    testWidgets('a verse is bookmarked by holding it, a page with its button ($lang)', (tester) async {
      await tester.runAsync(() => QuranText.page(Riwayah.warsh, 1));
      final repo = MemoryRepo(plan: plan(ago: 0).copyWith(riwayah: Riwayah.warsh));
      final s = AppState(uid: 't', repo: repo);
      await tester.runAsync(pumpEventQueue);
      await pump(tester, s, const Scaffold(body: MushafScreen()), lang: lang);
      final verses = await tester.runAsync(() => QuranText.page(Riwayah.warsh, 1));
      final text = find.byWidgetPredicate((w) => w is RichText && w.text.toPlainText().contains(verses!.first.text));
      await tester.longPressAt(tester.getTopRight(text.last) + const Offset(-40, 20));
      await tester.pumpAndSettle();
      expect(s.bookmarks.single.isVerse, isTrue);
      expect(s.bookmarks.single.surah, 1);
      await tester.tap(find.byTooltip(t.bookmarkPage));
      await tester.pumpAndSettle();
      expect(repo.savedBookmarks.length, 2);

      // Only this riwayah's bookmarks are listed, and one can be removed from the list.
      s.toggleBookmark(Bookmark(riwayah: Riwayah.hafs, page: 300, at: today));
      await tester.tap(find.byTooltip(t.bookmarks));
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNWidgets(2));
      await tester.tap(find.descendant(of: find.byType(ListTile), matching: find.byTooltip(t.removeBookmark)).first);
      await tester.pumpAndSettle();
      expect(s.bookmarks.length, 1);
      expect(tester.takeException(), isNull);
      s.dispose();
    });

    testWidgets('a page note is dictated and saved, with the page history below ($lang)', (tester) async {
      final fake = Dictation.instance = FakeDictation();
      final s = AppState(uid: 't', repo: MemoryRepo(plan: plan(), pages: {590: const PageState(note: 'one').colored(PageColor.red, addDays(today, -2))}));
      await tester.runAsync(pumpEventQueue);
      await pump(tester, s, Scaffold(body: Builder(builder: (c) => TextButton(onPressed: () => showPageSheet(c, 590), child: const Text('open')))), lang: lang);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(t.historyColored(t.red), findRichText: true), findsOneWidget);
      await tester.tap(find.byTooltip(t.dictate));
      await tester.pumpAndSettle();
      expect(fake.langs, [lang]);
      fake.say!('two');
      fake.say!('two three');
      await tester.pumpAndSettle();
      expect(find.text('one two three'), findsOneWidget);
      // Switching language starts again in the other one, and late words of the first are dropped.
      final late = fake.say!;
      await tester.tap(find.text(lang == 'ar' ? t.switchToEnglish : t.switchToArabic));
      await tester.pumpAndSettle();
      expect(fake.langs.last, lang == 'ar' ? 'en' : 'ar');
      late('noise');
      fake.say!('four');
      await tester.tap(find.byTooltip(t.stop));
      await tester.pumpAndSettle();
      expect(find.byTooltip(t.dictate), findsOneWidget);
      await tester.ensureVisible(find.text(t.save));
      await tester.tap(find.text(t.save));
      await tester.pumpAndSettle();
      expect(s.page(590).note, 'one two three four');
      expect(s.page(590).history.length, 1, reason: 'saving a note is not a new colour');
      expect(tester.takeException(), isNull);
      s.dispose();
    });

    testWidgets('the dua journal: write, mark answered, filter, delete and undo ($lang)', (tester) async {
      Dictation.instance = FakeDictation(available: false);
      final repo = MemoryRepo(plan: plan());
      final s = AppState(uid: 't', repo: repo);
      await tester.runAsync(pumpEventQueue);
      await pump(tester, s, const DuaScreen(), lang: lang);
      expect(find.text(t.duaEmpty), findsOneWidget);
      await tester.tap(find.text(t.duaWrite));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(t.dictate));
      await tester.pumpAndSettle();
      expect(find.text(t.dictationOffHint), findsOneWidget);
      await tester.tap(find.text(t.close));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'اللهم انفعني بالقرآن');
      await tester.tap(find.text(t.save));
      await tester.pumpAndSettle();
      expect(repo.savedDuas.length, 1);
      await tester.tap(find.text(t.duaMarkAnswered));
      await tester.pumpAndSettle();
      expect(s.duas.single.answered, isTrue);
      await tester.tap(find.text(t.duaAsking));
      await tester.pumpAndSettle();
      expect(find.text(t.duaNoneHere), findsOneWidget);
      await tester.tap(find.text(t.filterAll));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(t.delete));
      await tester.pumpAndSettle();
      expect(repo.savedDuas, isEmpty);
      await tester.tap(find.widgetWithText(SnackBarAction, t.undo));
      await tester.pumpAndSettle();
      expect(s.duas.single.text, 'اللهم انفعني بالقرآن');
      expect(tester.takeException(), isNull);
      s.dispose();
    });

    testWidgets('the shared image shows only the chosen lines ($lang)', (tester) async {
      final s = AppState(
        uid: 't',
        name: 'Sara',
        repo: MemoryRepo(
          plan: plan(),
          pages: {600: const PageState(note: 'secret note')},
          days: {dateKey(addDays(today, -1)): const DayLog(major: true)},
          worship: {dateKey(today): const WorshipLog({'fajr', 'dhuhr', 'quranReading', 'adhkarMorning', 'fast'})},
        ),
      );
      await tester.runAsync(pumpEventQueue);
      await s.setWorship(s.worship.copyWith(on: {'fajr', 'dhuhr', 'quranReading', 'adhkarMorning', 'fast'}));
      await pump(tester, s, const ShareWeekScreen(), lang: lang);
      Finder inImage(String x) => find.descendant(of: find.byType(WeekImage), matching: find.text(x));
      expect(inImage(t.statReviewed), findsOneWidget);
      expect(inImage(t.sharePrayers), findsOneWidget);
      expect(inImage(t.shareFasting), findsNothing);
      expect(inImage('Sara'), findsNothing);
      for (final label in [t.shareFasting, t.shareName, t.sharePrayers]) {
        final chip = find.widgetWithText(FilterChip, label);
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();
      }
      expect(inImage(t.shareFasting), findsOneWidget);
      expect(inImage('Sara'), findsOneWidget);
      expect(inImage(t.sharePrayers), findsNothing);
      expect(tester.takeException(), isNull);
      s.dispose();
    });

    testWidgets('pinned cards come first, in the order chosen ($lang)', (tester) async {
      final s = AppState(uid: 't', repo: MemoryRepo(plan: plan(), days: {dateKey(addDays(today, -3)): const DayLog(major: true)}));
      await tester.runAsync(pumpEventQueue);
      final prefs = await pump(
        tester,
        s,
        Scaffold(
          floatingActionButton: Builder(builder: (c) => FloatingActionButton(onPressed: () => showPinCards(c))),
          body: const TodayScreen(),
        ),
        lang: lang,
      );
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      Finder tile(HomeCard c) => find.byKey(ValueKey(c));
      await tester.tap(tile(HomeCard.week));
      await tester.pumpAndSettle();
      await tester.tap(tile(HomeCard.streak));
      await tester.pumpAndSettle();
      expect(prefs.pinnedCards, ['week', 'streak']);
      await tester.tap(find.byTooltip(t.moveUp));
      await tester.pumpAndSettle();
      expect(prefs.pinnedCards, ['streak', 'week']);
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      final streak = tester.getTopLeft(find.text(t.streakTitle)).dy;
      final tasks = tester.getTopLeft(find.text(t.newToday, findRichText: true).hitTestable().evaluate().isEmpty ? find.textContaining(t.newToday) : find.text(t.newToday)).dy;
      expect(streak, lessThan(tasks));
      expect(orderCards(['gone', 'week']).first, HomeCard.week, reason: 'a card that no longer exists is skipped');
      expect(orderCards(const []), HomeCard.values);
      expect(tester.takeException(), isNull);
      s.dispose();
    });

    testWidgets('the history page ($lang)', (tester) async {
      final s = AppState(uid: 't', repo: MemoryRepo(plan: plan(), days: {dateKey(addDays(today, -3)): const DayLog(major: true)}));
      await tester.runAsync(pumpEventQueue);
      await pump(tester, s, const HistoryScreen(), lang: lang);
      expect(find.textContaining(t.majorReview, findRichText: true), findsOneWidget);
      expect(tester.takeException(), isNull);
      s.dispose();
    });
  }
}
