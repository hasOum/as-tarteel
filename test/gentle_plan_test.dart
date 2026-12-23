import 'package:as_tarteel/data/quran.dart';
import 'package:as_tarteel/dev/preview_main.dart' show MemoryRepo;
import 'package:as_tarteel/l10n/gen/app_localizations.dart';
import 'package:as_tarteel/logic/schedule.dart';
import 'package:as_tarteel/logic/smart_review.dart';
import 'package:as_tarteel/models/models.dart';
import 'package:as_tarteel/screens/pages_screen.dart';
import 'package:as_tarteel/services/quran_text.dart';
import 'package:as_tarteel/state/app_state.dart';
import 'package:as_tarteel/theme.dart';
import 'package:as_tarteel/widgets/audio_report.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

String describe(DayPlan d) => '${d.key} ${d.kind} ${d.newPages} ${d.half} ${d.testPages} ${d.weekPages} ${d.minor} ${d.major}';

DayLog full(DayPlan d) => DayLog(
      items: {for (final p in d.newPages) p: const PageCount(ok: true)},
      minor: true,
      major: true,
      weekly: true,
      test: true,
    );

void main() {
  final today = dayOnly(DateTime.now());
  final fresh = [for (var p = 1; p <= 30; p++) p];
  const daily = [1, 2, 3, 4, 5, 6, 7];
  Plan plan(int daysAgo, {List<int> review = const [], bool half = false, bool testWeek = false}) => Plan(
      start: addDays(today, -daysAgo), reviewPages: review, newPages: fresh, hifzWeekdays: daily, halfPage: half, testWeek: testWeek, reviewPerDay: 5);

  Future<(AppState, MemoryRepo)> open(Plan p, Map<String, DayLog> days, {Map<int, PageState>? pages}) async {
    final repo = MemoryRepo(plan: p, days: days, pages: pages);
    final s = AppState(uid: 'test', repo: repo);
    await Future<void>.delayed(Duration.zero);
    return (s, repo);
  }

  group('skipped days', () {
    test('the pages of skipped days come back today, once each and in order', () async {
      final p = plan(5);
      final d = Schedule.build(p).days;
      final (s, repo) = await open(p, {d[0].key: full(d[0]), d[1].key: full(d[1])});
      expect(s.today!.newPages, [3]);
      expect([for (final x in s.schedule!.days.skip(5)) ...x.newPages], [for (var i = 3; i <= 30; i++) i]);
      expect(s.schedule!.days.take(5).map(describe), d.take(5).map(describe), reason: 'past days keep their tasks');
      expect(s.schedule!.days.take(5).map(s.statusOf).skip(2), everyElement(DayStatus.unrecorded));
      expect(s.today!.minor, [1, 2]);

      // Ticking today keeps today as it is, and saves what moved.
      await s.setPageDone(s.todayKey, 3, true);
      expect(s.today!.newPages, [3]);
      await Future<void>.delayed(Duration.zero);
      final saved = Plan.fromMap(Map<String, dynamic>.from((await repo.userDoc().first)!['plan'] as Map));
      expect(saved.carried.single.pages, [3, 4, 5]);
      expect(Schedule.build(saved).days.map(describe), s.schedule!.days.map(describe));
      s.dispose();
    });

    test('a page ticked late no longer comes back today', () async {
      final p = plan(2);
      final d = Schedule.build(p).days;
      final (s, _) = await open(p, {d[0].key: full(d[0])});
      expect(s.today!.newPages, [2]);
      await s.setPageDone(d[1].key, 2, true);
      expect(s.today!.newPages, [3]);
      await s.setPageDone(d[1].key, 2, false);
      expect(s.today!.newPages, [2]);
      s.dispose();
    });

    test('a known page reviewed today does not become new again', () async {
      final p = plan(3);
      final d = Schedule.build(p).days;
      final (s, _) = await open(p, {for (final x in d.take(3)) x.key: full(x)});
      expect(s.today!.newPages, [4]);
      await s.setReviewed(1, true);
      expect(s.today!.newPages, [4]);
      s.dispose();
    });

    test('used day after day with days off, every page is memorized exactly once', () {
      for (final half in [false, true]) {
        var p = plan(60, half: half, review: [for (var i = 500; i < 540; i++) i]);
        final logs = <String, DayLog>{};
        final learned = <int>[];
        final shown = <int, String>{}; // the days with something ticked
        for (var i = 0; i < 90; i++) {
          final day = addDays(p.start, i);
          final c = Schedule.build(p).unfinished(logs, day, (_) => false);
          final moved = p.copyWith(carried: [for (final e in p.carried) if (!e.isEmpty) e, c]);
          final now = Schedule.build(moved).days;
          for (final e in shown.entries) {
            expect(describe(now[e.key]), e.value, reason: 'day $i rewrote day ${e.key}');
          }
          final t = Schedule.build(moved).dayFor(day);
          if (i > 0 && i % 4 == 1) continue; // a day off: nothing ticked, nothing saved
          shown[i] = describe(t);
          if (i > 0) p = moved;
          if (i % 7 == 3) {
            logs[t.key] = const DayLog(minor: true); // reviewed only
            continue;
          }
          logs[t.key] = full(t);
          if (t.half != 1) learned.addAll(t.newPages);
        }
        expect(learned, half ? fresh.take(learned.length) : fresh, reason: 'half: $half');
        expect(learned.length, greaterThan(half ? 25 : 29));
      }
    });

    test('checking days not done come back; major review resumes where it stopped', () async {
      final known = [for (var i = 500; i < 560; i++) i];
      final p = plan(3, review: known, testWeek: true);
      final d = Schedule.build(p).days;
      final (s, _) = await open(p, {d[0].key: full(d[0])});
      expect(s.today!.testPages, d[1].testPages);
      expect(s.schedule!.days.skip(3).where((x) => x.kind == DayKind.test).length, 5);
      s.dispose();

      final q = plan(3, review: known);
      final e = Schedule.build(q).days;
      final (r, _) = await open(q, {e[0].key: full(e[0])});
      expect(r.today!.major, e[1].major);
      r.dispose();
    });

    test('after a long break past the end of the schedule, the last pages are still there', () async {
      final p = plan(80);
      final d = Schedule.build(p).days;
      final (s, _) = await open(p, {for (final x in d.take(28)) x.key: full(x)});
      expect(s.today!.newPages, [29]);
      expect(s.schedule!.lastNewDay, addDays(today, 1));
      s.dispose();
    });

    test('editing the plan the same day keeps what moved', () async {
      final p = plan(4);
      final d = Schedule.build(p).days;
      final (s, _) = await open(p, {d[0].key: full(d[0])});
      await s.setPlan(editPlan(s.plan!, s.plan!.copyWith(newPerDay: 2), DateTime.now()));
      expect(s.today!.newPages, [2, 3]);
      s.dispose();
    });
  });

  group('review timing', () {
    test('red after 1 day, yellow after 3, green after 7', () {
      for (final (c, n) in [(PageColor.red, 1), (PageColor.yellow, 3), (PageColor.green, 7)]) {
        List<int> due(int daysAgo) => suggestReview(
              known: [5],
              pages: {5: PageState(color: c)},
              seen: {5: addDays(today, -daysAgo)},
              today: today,
            ).map((e) => e.page).toList();
        expect(due(n - 1), isEmpty);
        expect(due(n), [5]);
      }
    });

    test('a page coloured today waits; one ticked today stays in the list', () async {
      final p = plan(1, review: [for (var i = 500; i < 560; i++) i]);
      final d = Schedule.build(p).days;
      final (s, _) = await open(p, {d[0].key: const DayLog(minor: true)});
      final first = s.suggestions(3).first.page;
      s.colorPages([first], PageColor.red);
      expect(s.suggestions(3).map((e) => e.page), isNot(contains(first)));
      final other = s.suggestions(3).first.page;
      await s.setReviewed(other, true);
      s.colorPages([other], PageColor.green);
      expect(s.suggestions(3).map((e) => e.page), contains(other));
      s.dispose();
    });
  });

  Future<void> pump(WidgetTester tester, AppState s, Widget body, String lang) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: s,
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
        home: Scaffold(body: body),
      ),
    ));
    await tester.pumpAndSettle();
  }

  for (final lang in ['en', 'ar']) {
    testWidgets('colouring by swipe, hold, selection and undo ($lang)', (tester) async {
      final t = lookupAppLocalizations(Locale(lang));
      final s = AppState(
        uid: 'test',
        repo: MemoryRepo(plan: plan(0), pages: {2: const PageState(note: 'verse 3', color: PageColor.yellow)}),
      );
      await pump(tester, s, const PagesScreen(), lang);
      Finder tile(int p) => find.byKey(ValueKey(p));

      await tester.drag(tile(1), const Offset(60, 0));
      await tester.pumpAndSettle();
      expect(s.page(1).color, PageColor.green);
      await tester.drag(tile(2), const Offset(-60, 0));
      await tester.pumpAndSettle();
      expect(s.page(2).color, PageColor.red);
      expect(s.page(2).note, 'verse 3');
      await tester.tap(find.widgetWithText(SnackBarAction, t.undo));
      await tester.pumpAndSettle();
      expect(s.page(2).color, PageColor.yellow);
      await tester.longPress(tile(3));
      await tester.pumpAndSettle();
      expect(s.page(3).color, PageColor.yellow);
      expect(find.text(t.markDone), findsNothing);

      // A small movement does nothing.
      await tester.timedDrag(tile(4), const Offset(20, 0), const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(s.page(4).color, PageColor.none);

      // Select 5, hold 10: 5 to 10.
      await tester.tap(find.text(t.selectPages));
      await tester.pumpAndSettle();
      await tester.tap(tile(5));
      await tester.longPress(tile(10));
      await tester.pumpAndSettle();
      expect(find.text(t.selectedN(6)), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, t.green));
      await tester.pumpAndSettle();
      expect([for (var p = 4; p <= 11; p++) s.page(p).color == PageColor.green], [false, true, true, true, true, true, true, false]);

      // A whole juz (1 to 21), then undo with the button.
      await tester.tap(find.byTooltip(t.selectJuz(1)));
      await tester.pumpAndSettle();
      final juz = Quran.pagesOfJuz(Riwayah.hafs, 1).length;
      expect(find.text(t.selectedN(juz)), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, t.red));
      await tester.pumpAndSettle();
      expect(s.page(juz).color, PageColor.red);
      await tester.tap(find.widgetWithText(TextButton, t.undo).first);
      await tester.pumpAndSettle();
      expect(s.page(juz).color, PageColor.none);
      expect(s.page(1).color, PageColor.green);
      expect(tester.takeException(), isNull);
      s.dispose();
    });

    testWidgets('an audio problem is reported with where it was heard ($lang)', (tester) async {
      final t = lookupAppLocalizations(Locale(lang));
      final repo = MemoryRepo(plan: plan(0).copyWith(riwayah: Riwayah.qalun));
      final s = AppState(uid: 'test', repo: repo);
      await pump(
        tester,
        s,
        Builder(
          builder: (c) => TextButton(
            onPressed: () => showAudioReport(c, reciter: QuranText.qalunReciters.first, page: 604, surahs: const [112, 113, 114]),
            child: const Text('open'),
          ),
        ),
        lang,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Quran.surahName(113, arabic: lang == 'ar')));
      await tester.tap(find.text(t.reportPlayback));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.reportSend));
      await tester.pumpAndSettle();
      expect(find.text(t.reportThanks), findsOneWidget);
      final r = repo.audioReports.single;
      expect((r['riwayah'], r['reciter'], r['surah'], r['page'], r['kind']), ('qalun', 'q.husary', 113, 604, 'playback'));
      s.dispose();
    });
  }
}
