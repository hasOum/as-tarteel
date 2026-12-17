import 'package:as_tarteel/dev/preview_main.dart' show MemoryRepo;
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:as_tarteel/l10n/gen/app_localizations.dart';
import 'package:as_tarteel/models/models.dart';
import 'package:as_tarteel/models/worship.dart';
import 'package:as_tarteel/screens/worship_screen.dart';
import 'package:as_tarteel/state/app_state.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  test('worship settings: defaults, toggle, own items, saved and loaded', () {
    var w = WorshipSettings.defaults;
    expect(w.tracked.map((i) => i.id).take(5), ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']);
    expect(w.tracked.any((i) => i.id == 'witr'), isFalse);
    w = w.toggle('witr', true).toggle('charity', false).add('Visit family');
    expect(w.tracked.any((i) => i.id == 'witr'), isTrue);
    expect(w.tracked.any((i) => i.id == 'charity'), isFalse);
    expect(w.tracked.last.name, 'Visit family');
    final back = WorshipSettings.fromMap(w.toMap());
    expect(back.on, w.on);
    expect(back.custom.single.name, 'Visit family');
    final id = back.custom.single.id;
    expect(back.rename(id, 'Call mum').custom.single.name, 'Call mum');
    expect(back.remove(id).tracked.any((i) => i.custom), isFalse);
    expect(WorshipSettings.fromMap(null).on, Worship.defaultOn);
  });

  test('worship log counts only tracked items', () {
    final log = const WorshipLog().set('fajr', true).set('dhuhr', true).set('old', true).set('dhuhr', false);
    expect(log.count(WorshipSettings.defaults.tracked), 1);
    expect(WorshipLog.fromMap(log.toMap()).done, {'fajr', 'old'});
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('Worship tab: tick a prayer and see the progress ($lang)', (tester) async {
      final repo = MemoryRepo();
      final s = AppState(uid: 'test', repo: repo);
      await tester.pumpWidget(ChangeNotifierProvider.value(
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
      ));
      await tester.pumpAndSettle();
      final t = lookupAppLocalizations(Locale(lang));
      expect(find.text(t.tasksDone(0, 10)), findsOneWidget);
      await tester.tap(find.text(t.wFajr));
      await tester.pumpAndSettle();
      expect(find.text(t.tasksDone(1, 10)), findsOneWidget);
      expect(s.worshipLog(dateKey(DateTime.now())).has('fajr'), isTrue);
      final quran = find.ancestor(of: find.text(t.wQuranReading), matching: find.byType(CheckboxListTile));
      await tester.scrollUntilVisible(quran, 200);
      await tester.ensureVisible(quran);
      await tester.pumpAndSettle();
      await tester.tap(quran, warnIfMissed: true);
      await tester.pumpAndSettle();
      expect(s.worshipLog(dateKey(DateTime.now())).has('quranReading'), isTrue);
      s.dispose();
    });
  }
}
