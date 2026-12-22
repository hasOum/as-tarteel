import 'package:as_tarteel/dev/preview_main.dart' show MemoryRepo;
import 'package:as_tarteel/l10n/gen/app_localizations.dart';
import 'package:as_tarteel/logic/schedule.dart';
import 'package:as_tarteel/models/models.dart';
import 'package:as_tarteel/screens/onboarding_screen.dart';
import 'package:as_tarteel/state/app_state.dart';
import 'package:as_tarteel/theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

String describe(DayPlan d) => '${d.key} ${d.kind} ${d.newPages} ${d.half} ${d.weekPages} ${d.minor} ${d.major}';

void main() {
  final start = DateTime(2026, 12, 14); // a Monday
  final fresh = [for (var p = 1; p <= 30; p++) p];

  test('chosen memorization days are the only days with new pages', () {
    final s = Schedule.build(Plan(start: start, reviewPages: const [], newPages: fresh, hifzWeekdays: const [1, 3, 5]));
    for (final d in s.days.where((d) => d.newPages.isNotEmpty)) {
      expect([1, 3, 5], contains(d.date.weekday));
    }
    expect([for (final d in s.days) ...d.newPages], fresh);
    // Sunday: the pages of Monday, Wednesday and Friday are recited.
    expect(s.days[6].kind, DayKind.weekly);
    expect(s.days[6].weekPages, [1, 2, 3]);
  });

  test('half a page a day: each page takes two days and joins the review after the second', () {
    final s = Schedule.build(Plan(start: start, reviewPages: const [], newPages: const [10, 11], halfPage: true, hifzWeekdays: const [1, 2, 3, 4, 5, 6, 7]));
    expect([for (final d in s.days.take(4)) (d.newPages.single, d.half)], [(10, 1), (10, 2), (11, 1), (11, 2)]);
    expect(s.days[1].minor, isEmpty);
    expect(s.days[2].minor, [10]);
    expect(s.lastNewDay, addDays(start, 3));
  });

  test('the minor review follows the chosen size', () {
    final s = Schedule.build(Plan(start: start, reviewPages: const [], newPages: fresh, minorPages: 5, daysPerWeek: 7));
    expect(s.days[10].minor, [6, 7, 8, 9, 10]);
    expect(s.days[10].major.toSet(), {1, 2, 3, 4, 5}); // in rotation
  });

  test('a new pace starts today: past days keep their tasks, and no page is lost or repeated', () {
    final old = Plan(start: start, reviewPages: [for (var p = 500; p <= 560; p++) p], newPages: fresh, daysPerWeek: 5);
    final today = addDays(start, 9);
    final edited = old
        .copyWith(newPerDay: 3, reviewPerDay: 40, minorPages: 10, hifzWeekdays: const [2, 4, 6])
        .editedFrom(old, today);
    final a = Schedule.build(old), b = Schedule.build(edited);
    expect(b.days.take(9).map(describe), a.days.take(9).map(describe));
    expect(b.days[9].major.length, 40);
    expect([for (final d in b.days) ...d.newPages], fresh);

    // Saved and loaded, it is the same plan.
    final loaded = Plan.fromMap(edited.toMap());
    expect(Schedule.build(loaded).days.map(describe), b.days.map(describe));

    // A second change the same day, then one later.
    final again = edited.copyWith(newPerDay: 2).editedFrom(edited, today);
    expect(again.earlier.length, 1);
    final later = again.copyWith(newPerDay: 1).editedFrom(again, addDays(today, 5));
    expect(later.earlier.length, 2);
    expect(Schedule.build(later).days.take(14).map(describe), Schedule.build(again).days.take(14).map(describe));

    // A new start date is a new schedule.
    expect(later.copyWith(start: today).editedFrom(later, today).earlier, isEmpty);
  });

  test('changing the order or the pages mid-plan keeps the pages of past days', () {
    final old = Plan(start: start, reviewPages: const [600], newPages: fresh, daysPerWeek: 7);
    final today = addDays(start, 5);
    final reversed = editPlan(old, old.copyWith(newPages: fresh.reversed.toList(), fromEnd: true), today);
    expect(reversed.newPages, [1, 2, 3, 4, 5, for (var p = 30; p > 5; p--) p]);
    expect(Schedule.build(reversed).days.take(5).map(describe), Schedule.build(old).days.take(5).map(describe));
    final more = editPlan(old, old.copyWith(newPages: [40, 41, ...fresh]), today);
    expect(more.newPages, [1, 2, 3, 4, 5, 40, 41, for (var p = 6; p <= 30; p++) p]);
    // The same pages, only a new pace: the order doesn't move.
    expect(editPlan(old, old.copyWith(newPages: fresh.reversed.toList(), newPerDay: 2), today).newPages, fresh);
  });

  test('changing the method never changes pages already started', () {
    final saved = PageCount.fromMap(const {'l': 3, 'r': 3, 'c': 3, 'w': false, 'ok': false}); // before methods existed
    expect(saved.method, RepMethod.classic);
    expect(saved.complete, isFalse);
    const short = PageCount(counts: {'l': 3, 'r': 3, 'c': 3}, method: RepMethod.short);
    expect(short.complete, isTrue);
    expect(PageCount.fromMap(short.toMap()).complete, isTrue);
    expect(const PageCount(method: RepMethod.none).complete, isFalse);
    expect(const PageCount(method: RepMethod.none, ok: true).complete, isTrue);
  });

  Future<AppState> state(Plan plan) async {
    final s = AppState(uid: 'test', repo: MemoryRepo(plan: plan));
    await Future<void>.delayed(Duration.zero);
    return s;
  }

  test('the first half of a page does not count as a memorized page', () async {
    final today = dayOnly(DateTime.now());
    final s = await state(Plan(start: addDays(today, -1), reviewPages: const [], newPages: const [10, 11], halfPage: true, daysPerWeek: 7));
    await s.setPageDone(dateKey(addDays(today, -1)), 10, true);
    expect(s.page(10).done, isFalse);
    await s.restartFromToday();
    expect(s.plan!.newPages, [10, 11]);
    expect(s.today!.half, 1);
    s.dispose();
  });

  test('restart keeps pages marked memorized long ago out of the new schedule', () async {
    final today = dayOnly(DateTime.now());
    final s = await state(Plan(start: addDays(today, -200), reviewPages: const [], newPages: fresh));
    await s.setPage(1, const PageState(done: true));
    await s.restartFromToday();
    expect(s.plan!.reviewPages, [1]);
    expect(s.plan!.newPages.first, 2);
    s.dispose();
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('editing the pace: half a page, own numbers, days ($lang)', (tester) async {
      final today = dayOnly(DateTime.now());
      final plan = Plan(start: addDays(today, -10), reviewPages: const [604], newPages: fresh);
      final s = AppState(uid: 'test', repo: MemoryRepo(plan: plan));
      await tester.binding.setSurfaceSize(const Size(390, 2400));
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
          home: OnboardingScreen(initial: plan, mode: SetupMode.hifz),
        ),
      ));
      await tester.pumpAndSettle();
      final t = lookupAppLocalizations(Locale(lang));
      await tester.tap(find.textContaining(t.next).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.halfPage));
      await tester.tap(find.text(t.methodOwn));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('${t.afterDhuhr} −1'));
      final days = find.byType(FilterChip);
      expect(days, findsNWidgets(7));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(t.save));
      await tester.pumpAndSettle();
      expect(s.plan!.halfPage, isTrue);
      expect(s.plan!.method.dhuhr, 6);
      expect(s.plan!.weekdays, plan.weekdays);
      expect(s.plan!.earlier.single.$1, today);
      s.dispose();
    });
  }
}
