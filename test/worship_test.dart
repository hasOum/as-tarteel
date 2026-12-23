import 'package:as_tarteel/dev/preview_main.dart' show MemoryRepo;
import 'package:as_tarteel/l10n/gen/app_localizations.dart';
import 'package:as_tarteel/logic/worship_stats.dart';
import 'package:as_tarteel/models/models.dart';
import 'package:as_tarteel/models/worship.dart';
import 'package:as_tarteel/screens/worship_screen.dart';
import 'package:as_tarteel/services/prayer_times.dart';
import 'package:as_tarteel/state/app_state.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  test('worship settings: defaults, toggle, own items, saved and loaded', () {
    var w = WorshipSettings.defaults;
    expect(w.tracked.map((i) => i.id).take(5), Worship.prayers);
    expect(w.tracked.any((i) => i.id == 'charity'), isFalse);
    w = w.toggle('charity', true).toggle('witr', false).add('Visit family');
    expect(w.tracked.any((i) => i.id == 'charity'), isTrue);
    expect(w.tracked.any((i) => i.id == 'witr'), isFalse);
    expect(w.tracked.last.name, 'Visit family');
    final back = WorshipSettings.fromMap(w.copyWith(place: const PrayerPlace(33.57, -7.59, method: 'morocco')).toMap());
    expect(back.on, w.on);
    expect(back.custom.single.name, 'Visit family');
    expect(back.place?.method, 'morocco');
    final id = back.custom.single.id;
    expect(back.rename(id, 'Call mum').custom.single.name, 'Call mum');
    expect(back.remove(id).tracked.any((i) => i.custom), isFalse);
    expect(WorshipSettings.fromMap(null).on, Worship.defaultOn);
    // A choice saved by the first version gets the new sunnah items.
    expect(
      WorshipSettings.fromMap({
        'on': ['fajr'],
      }).on,
      containsAll(['fajr', 'sunnahFajr', 'duha']),
    );
  });

  test('score uses the weights, fasting only on sunnah days, and the excuse', () {
    const w = WorshipSettings(on: {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha', 'quranReading', 'fast'});
    final tuesday = DateTime(2026, 12, 15); // 25 Jumada al-akhirah: not a sunnah fasting day
    final thursday = DateTime(2026, 12, 17);
    const prayers = WorshipLog({'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'});
    expect(Worship.fastDay(tuesday), isNull);
    expect(Worship.fastDay(thursday), FastDay.thursday);
    expect(w.score(tuesday, prayers), closeTo(50 / 60, 1e-9)); // prayers 50, Quran 10
    expect(w.score(thursday, prayers), closeTo(50 / 70, 1e-9)); // + fasting 10
    final ex = w.setExcuse('2026-12-15', true);
    expect(ex.excused('2026-12-20'), isTrue);
    expect(ex.score(tuesday, const WorshipLog({'quranReading'})), 1.0); // only Quran counts
    final ended = ex.setExcuse('2026-12-20', false);
    expect(ended.excused('2026-12-19'), isTrue);
    expect(ended.excused('2026-12-20'), isFalse);
    expect(ex.setExcuse('2026-12-15', false).excuses, isEmpty);
  });

  test('stats: prayer streaks skip excused days and today', () {
    final now = DateTime(2026, 12, 17, 9);
    const all = WorshipLog({'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'});
    final logs = {
      for (var i = 1; i <= 6; i++) dateKey(addDays(now, -i)): all,
      dateKey(addDays(now, -8)): all,
      dateKey(now): const WorshipLog({'fajr'}),
    };
    final w = WorshipSettings.defaults.setExcuse(dateKey(addDays(now, -7)), true).setExcuse(dateKey(addDays(now, -6)), false);
    final st = WorshipStats(w, logs, now);
    expect(st.streak(WorshipCategory.prayers), (7, 7)); // day -7 is excused and does not break the run
    expect(st.prayersDone(now), 1);
    expect(st.share(Worship.builtIn.first, 7), 1.0);
  });

  test('prayer times are in order', () {
    final t = prayerTimes(const PrayerPlace(33.57, -7.59, method: 'morocco'), DateTime(2026, 12, 17));
    final list = [for (final p in Worship.prayers) t[p]!];
    for (var i = 1; i < list.length; i++) {
      expect(list[i].isAfter(list[i - 1]), isTrue);
    }
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('Worship tab: tick a prayer and the Quran, open Statistics ($lang)', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final s = AppState(uid: 'test', repo: MemoryRepo());
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: s,
          child: MaterialApp(
            locale: Locale(lang),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const Scaffold(body: WorshipScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final t = lookupAppLocalizations(Locale(lang));
      final key = dateKey(DateTime.now());
      await tester.tap(find.text(t.wFajr));
      await tester.pumpAndSettle();
      expect(s.worshipLog(key).has('fajr'), isTrue);
      final quran = find.text(t.wQuranReading);
      await tester.scrollUntilVisible(
        quran,
        200,
        scrollable: find.descendant(of: find.byType(WorshipTracking), matching: find.byType(Scrollable)).first,
      );
      await tester.ensureVisible(quran);
      await tester.pumpAndSettle();
      await tester.tap(quran);
      await tester.pumpAndSettle();
      expect(s.worshipLog(key).has('quranReading'), isTrue);
      await tester.tap(find.text(t.wStats));
      await tester.pumpAndSettle();
      expect(find.text(t.wBestStreak), findsOneWidget);
      s.dispose();
    });
  }
}
