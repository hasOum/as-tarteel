import 'dart:math';

import 'package:as_tarteel/data/quran.dart';
import 'package:as_tarteel/dev/preview_main.dart' show MemoryRepo;
import 'package:as_tarteel/l10n/gen/app_localizations.dart';
import 'package:as_tarteel/logic/journey.dart';
import 'package:as_tarteel/logic/similar.dart';
import 'package:as_tarteel/models/models.dart';
import 'package:as_tarteel/models/ramadan.dart';
import 'package:as_tarteel/models/worship.dart';
import 'package:as_tarteel/screens/journey_screen.dart';
import 'package:as_tarteel/screens/ramadan_screen.dart';
import 'package:as_tarteel/screens/record_screen.dart';
import 'package:as_tarteel/screens/similar_screen.dart';
import 'package:as_tarteel/screens/similar_test_screen.dart';
import 'package:as_tarteel/services/quran_text.dart';
import 'package:as_tarteel/services/recordings.dart';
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
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime.now();

  group('similar verses', () {
    for (final r in Riwayah.values) {
      test('${r.name}: every passage is words of the app\'s own text, and every question has one right answer', () async {
        final lib = await SimilarLibrary.load(r);
        expect(lib.groups.length, greaterThan(580));
        expect(lib.groups.map((g) => g.id).toSet().length, lib.groups.length);
        final random = Random(1);
        final kinds = <QuestionKind, int>{};
        for (final g in lib.groups) {
          expect(g.passages.length, greaterThan(1), reason: g.id);
          expect(g.books.every(similarBooks.containsKey), isTrue);
          for (final p in g.passages) {
            final verse = p.ayahs.map((a) => ayahWords(a.text).join(' ')).join(' ');
            for (final part in p.text.split('…')) {
              expect(verse, contains(part.trim()), reason: g.id);
            }
          }
          for (var i = 0; i < 4; i++) {
            final q = similarQuestion(g, random)!;
            kinds[q.kind] = (kinds[q.kind] ?? 0) + 1;
            if (q.kind == QuestionKind.recall) continue;
            expect(q.options.length, greaterThan(1));
            expect(q.options.toSet().length, q.options.length, reason: g.id);
            if (q.kind == QuestionKind.complete) expect(q.passage.runs[q.blank].text, q.options[q.answer]);
            if (q.kind == QuestionKind.surah) expect(q.options[q.answer], '${q.passage.surah}');
          }
        }
        expect(kinds.keys.toSet(), QuestionKind.values.toSet());
      });
    }

    test('Mary and John: "wa-salamun" and "was-salamu" (19:15 and 19:33) differ in their first word', () async {
      final lib = await SimilarLibrary.load(Riwayah.hafs);
      final g = lib.groups.firstWhere((g) => g.id == 'burhan-maryam-peace-definiteness');
      expect([for (final p in g.passages) (p.surah, p.ayahs.first.number)], [(19, 15), (19, 33)]);
      expect(g.passages.map((p) => p.differing.length), [1, 1]);
      expect(lib.onPage(g.passages.first.page), contains(g));
    });

    test('a group comes back after 1, 3 or 7 days, and the test starts with what is due', () async {
      SimilarState at(PageColor c, int days) => SimilarState(c, addDays(now, -days));
      expect(at(PageColor.red, 0).due(now), isFalse);
      expect(at(PageColor.red, 1).due(now), isTrue);
      expect(at(PageColor.yellow, 2).due(now), isFalse);
      expect(at(PageColor.yellow, 3).due(now), isTrue);
      expect(at(PageColor.green, 7).due(now), isTrue);
      expect(at(PageColor.red, 1).after(knew: true, now: now).color, PageColor.yellow);
      expect(at(PageColor.yellow, 1).after(knew: true, now: now).color, PageColor.green);
      expect(at(PageColor.green, 9).after(knew: false, now: now).color, PageColor.red);
      final groups = (await SimilarLibrary.load(Riwayah.hafs)).groups;
      final states = {groups[5].id: at(PageColor.green, 8), groups[9].id: at(PageColor.red, 1), groups[2].id: at(PageColor.green, 1)};
      final all = pickForTest(groups, states, {}, now, Random(1));
      expect(all.length, 10);
      expect(all.take(2), [groups[9], groups[5]]);
      expect(all, isNot(contains(groups[2])));
      final mine = pickForTest(groups, {}, {for (var p = 582; p <= 604; p++) p}, now, Random(1));
      expect(mine, isNotEmpty);
      expect(mine.every((g) => g.pages.any((p) => p >= 582)), isTrue);
    });
  });

  group('Ramadan', () {
    test('dates: this year until the end of Shawwal, then the next', () {
      expect(Ramadan.yearFor(DateTime(2026, 12, 23)), 1448); // 13 Rajab 1448
      expect(Ramadan.calculatedStart(1448), DateTime(2027, 2, 8));
      final r = Ramadan.fromMap(1448, null);
      expect(Ramadan.yearFor(r.end), 1448);
      expect(Ramadan.yearFor(addDays(r.end, 15)), 1448);
      expect(Ramadan.yearFor(addDays(r.end, 40)), 1449);
      expect(r.dayOf(r.start), 1);
      expect(r.eveningOf(1), addDays(r.start, -1)); // the first taraweeh is before the first fast
      expect(r.nightOf(r.eveningOf(27)), 27);
    });

    test('khatmah: the daily pages follow what was read', () {
      final start = DateTime(2027, 2, 8);
      Ramadan r(Map<String, int> pages, {int khatmas = 1}) => Ramadan(year: 1448, start: start, length: 30, khatmas: khatmas, pages: pages);
      expect(r({}).target(start), 21); // 604 / 30
      expect(r({}, khatmas: 2).target(start), 41);
      expect(r({dateKey(start): 21}).target(start), 21, reason: "today's target stays while today is being read");
      expect(r({}).target(addDays(start, 15)), 41); // half the month left
      expect(r({dateKey(start): 604}).target(addDays(start, 1)), 0);
      final all = <String, int>{};
      for (var i = 0; i < 30; i++) {
        final d = addDays(start, i);
        if (i == 4 || i == 11) continue; // two days without reading
        all[dateKey(d)] = r(all).target(d);
      }
      expect(r(all).read, greaterThanOrEqualTo(604));
      expect(Ramadan.pageAfter(0), 1);
      expect(Ramadan.pageAfter(604), 1);
    });

    test('Ramadan days are Ramadan fasts, and Eid is never suggested for fasting', () {
      expect(Worship.fastDay(DateTime(2027, 2, 15)), FastDay.ramadan); // a Monday
      expect(Worship.fastDay(addDays(Ramadan.fromMap(1448, null).end, 1)), isNull);
      final arafah = DateTime(2027, 5, 15);
      for (var i = 1; i <= 4; i++) {
        expect(Worship.fastDay(addDays(arafah, i)), isNull);
      }
    });

    test('state: fasting, taraweeh and pages are merged and tick the worship day', () async {
      final repo = MemoryRepo();
      final s = AppState(uid: 't', repo: repo);
      await Future<void>.delayed(Duration.zero);
      await s.setRamadan(s.currentRamadan, {'start': dateKey(addDays(now, -3))});
      final yesterday = dateKey(addDays(now, -1));
      await s.setFast(s.currentRamadan, yesterday, RamadanFast.fasted);
      await s.setFast(s.currentRamadan, dateKey(addDays(now, -2)), RamadanFast.later);
      await s.setTaraweeh(s.currentRamadan, yesterday, 8);
      await s.setRamadanPages(s.currentRamadan, yesterday, 12);
      expect(s.worshipLog(yesterday).done, {'fast', 'qiyam', 'quranReading'});
      expect(s.fastOn(s.currentRamadan, dateKey(addDays(now, -3))), RamadanFast.none);
      // A fast ticked in the Worship tab shows here; an excuse makes the day one to make up.
      await s.setWorshipTick(dateKey(addDays(now, -3)), 'fast', true);
      expect(s.fastOn(s.currentRamadan, dateKey(addDays(now, -3))), RamadanFast.fasted);
      await s.setFast(s.currentRamadan, yesterday, RamadanFast.none);
      expect(s.fastOn(s.currentRamadan, yesterday), RamadanFast.none);
      await s.setWorship(s.worship.setExcuse(yesterday, true));
      expect(s.fastOn(s.currentRamadan, yesterday), RamadanFast.later);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final saved = Ramadan.fromMap(s.currentRamadan.year, repo.extraDocs['ramadan-${s.currentRamadan.year}']);
      expect(saved.fast[dateKey(addDays(now, -2))], RamadanFast.later);
      expect(saved.taraweeh[yesterday], 8);
      expect(saved.read, 12);
      s.dispose();
    });
  });

  test('journey: what each day held', () {
    final j = Journey.of(
      2026,
      pages: {
        5: PageState(done: true, doneAt: DateTime(2026, 3, 4, 10)),
        6: PageState(done: true, doneAt: DateTime(2025, 3, 4)),
      },
      logs: {
        '2026-03-04': const DayLog(minor: true),
        '2026-03-05': const DayLog(items: {9: PageCount(ok: true)}),
        '2026-03-06': DayLog.empty,
      },
      worship: {'2026-03-04': const WorshipLog({'quranReading'}), '2026-03-07': const WorshipLog({'fajr'})},
      ramadans: [Ramadan(year: 1447, start: DateTime(2026, 2, 18), length: 30, pages: const {'2026-02-20': 21})],
    );
    expect(j.days.keys, ['2026-02-20', '2026-03-04', '2026-03-05']);
    expect(j.days['2026-03-04']!.level, 3);
    expect((j.memorized, j.reviewDays, j.ofMonth(3).length), (1, 2, 2));
  });

  test('a recording is described by its file name', () {
    final at = DateTime(2026, 12, 23, 3);
    final r = Recording.parse('/data/${Recording.fileName(Riwayah.warsh, 50, 293, 295, at)}')!;
    expect((r.riwayah, r.page, r.from, r.to, r.at), (Riwayah.warsh, 50, 293, 295, at));
    expect(Recording.parse('/data/other.m4a'), isNull);
  });

  Future<AppState> pump(WidgetTester tester, Widget home, String lang, {double width = 380, Riwayah riwayah = Riwayah.hafs}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = Prefs();
    await prefs.load();
    await prefs.setTextScale(1.3);
    final known = Quran.pagesOfSurahs(riwayah, [for (var s = 50; s <= 114; s++) s]);
    final s = AppState(uid: 't', repo: MemoryRepo(plan: Plan(riwayah: riwayah, start: addDays(now, -2), reviewPages: known, newPages: const [1])));
    // Real files are read outside the test's fake clock.
    await tester.runAsync(() async {
      await QuranText.all(riwayah);
      await SimilarLibrary.load(riwayah);
    });
    await tester.binding.setSurfaceSize(Size(width, 900));
    await tester.pumpWidget(MultiProvider(
      providers: [ChangeNotifierProvider.value(value: prefs), ChangeNotifierProvider.value(value: s)],
      child: MaterialApp(
        locale: Locale(lang),
        theme: buildTheme(lang == 'ar' ? Brightness.dark : Brightness.light),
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
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    return s;
  }

  for (final lang in ['en', 'ar']) {
    final t = lookupAppLocalizations(Locale(lang));

    testWidgets('similar verses: browse, rate, and a full test round ($lang)', (tester) async {
      final s = await pump(tester, const SimilarScreen(), lang);
      expect(find.text(t.simTest), findsOneWidget);
      final mix = find.widgetWithText(ChoiceChip, t.simMix);
      await tester.scrollUntilVisible(mix, 200, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(mix.first);
      await tester.pumpAndSettle();
      await tester.tap(mix.first);
      await tester.pumpAndSettle();
      expect(s.similarStates.values.single.color, PageColor.red);

      final lib = await tester.runAsync(() => SimilarLibrary.load(Riwayah.hafs));
      await tester.pumpWidget(const SizedBox());
      final s2 = await pump(tester, SimilarTestScreen(groups: lib!.groups, random: Random(3)), lang);
      for (var i = 1; i <= 10; i++) {
        expect(find.text(t.simQn(i, 10)), findsOneWidget);
        final show = find.text(t.simShow);
        final recall = show.evaluate().isNotEmpty;
        await tester.scrollUntilVisible(recall ? show : find.byType(OutlinedButton).first, 100);
        await tester.tap(recall ? show : find.byType(OutlinedButton).first);
        await tester.pumpAndSettle();
        final next = find.text(recall ? t.simKnew : t.next);
        await tester.scrollUntilVisible(next, 200, scrollable: find.byType(Scrollable).first);
        await tester.ensureVisible(next);
        await tester.pumpAndSettle();
        await tester.tap(next);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      expect(find.text(t.simDoneTitle), findsOneWidget);
      expect(s2.similarStates.length, 10);
    });

    testWidgets('Ramadan: before it, then on day 4 ($lang)', (tester) async {
      final s = await pump(tester, const RamadanScreen(), lang, width: 340);
      expect(find.text(t.rKhatmah), findsOneWidget);
      await s.setRamadan(s.currentRamadan, {'start': dateKey(addDays(now, -3)), 'length': 30});
      await tester.pumpAndSettle();
      expect(s.currentRamadan.target(now), (604 / 27).ceil());
      final read = find.text(t.rAllToday);
      await tester.ensureVisible(read);
      await tester.pumpAndSettle();
      await tester.tap(read);
      await tester.pumpAndSettle();
      expect(s.currentRamadan.read, 23);
      final fasting = find.text(t.rFasting);
      await tester.scrollUntilVisible(fasting, 200, scrollable: find.byType(Scrollable).first);
      final day2 = find.bySemanticsLabel(RegExp('^${RegExp.escape(t.rDayOf(2, 30))}'));
      await tester.scrollUntilVisible(day2, 100, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(day2);
      await tester.pumpAndSettle();
      await tester.tap(day2);
      await tester.pumpAndSettle();
      expect(s.fastOn(s.currentRamadan, dateKey(addDays(now, -2))), RamadanFast.fasted);
      expect(tester.takeException(), isNull);
    });

    testWidgets('yearly journey opens a month ($lang)', (tester) async {
      final s = await pump(tester, const JourneyScreen(), lang);
      await s.setWorshipTick(s.todayKey, 'quranReading', true);
      await tester.pumpAndSettle();
      expect(find.text('${now.year}'), findsOneWidget);
      final today = find.byWidgetPredicate((w) => w is Container && w.decoration is BoxDecoration && (w.decoration! as BoxDecoration).border != null).first;
      await tester.ensureVisible(today);
      await tester.pumpAndSettle();
      await tester.tap(today);
      await tester.pumpAndSettle();
      expect(find.text(t.jRead), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final r in [Riwayah.hafs, Riwayah.warsh]) {
      testWidgets('recording screen: verses and buttons (${r.name}, $lang)', (tester) async {
        await pump(tester, const RecordScreen(page: 604), lang, riwayah: r);
        expect(find.text(t.recStart), findsOneWidget);
        await tester.tap(find.byType(Switch).first);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.text(t.recNone), 200, scrollable: find.byType(Scrollable).first);
        expect(find.text(t.recCompare), r == Riwayah.hafs ? findsOneWidget : findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
