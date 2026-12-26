import 'dart:io';
import 'dart:math' as math;

import 'package:as_tarteel/dev/preview_main.dart' show MemoryRepo;
import 'package:as_tarteel/l10n/gen/app_localizations.dart';
import 'package:as_tarteel/models/worship.dart';
import 'package:as_tarteel/services/adhan_player.dart';
import 'package:as_tarteel/services/prayer_times.dart';
import 'package:as_tarteel/services/reminder_sync.dart';
import 'package:as_tarteel/state/app_state.dart';
import 'package:as_tarteel/state/prefs.dart';
import 'package:as_tarteel/theme.dart';
import 'package:as_tarteel/widgets/display_prefs.dart';
import 'package:as_tarteel/widgets/gradients.dart';
import 'package:as_tarteel/widgets/prayer_prefs.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

double contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance() + .05, b.computeLuminance() + .05);
  return math.max(x, y) / math.min(x, y);
}

const rabat = PrayerPlace(34.0209, -6.8416, method: 'morocco');

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('text is readable in every palette, light and dark', () {
    final all = [
      for (final seed in Palette.presets.values) Palette(seed),
      for (var hue = 0; hue < 360; hue += 15)
        for (final strength in [0.0, .5, 1.0]) Palette.custom(hue.toDouble(), strength),
    ];
    for (final p in all) {
      final why = p.seed.toString();
      for (final c in p.gradient.colors) {
        expect(contrast(p.onMain, c), greaterThan(4.5), reason: 'text on cards $why');
      }
      expect(contrast(Colors.white, p.deep), greaterThan(4.5), reason: 'text on buttons $why');
      for (final b in Brightness.values) {
        final s = p.scheme(b);
        for (final under in [s.surface, s.surfaceContainerLow, p.card(b), ...p.page(b).colors]) {
          expect(contrast(s.primary, under), greaterThan(4.4), reason: 'coloured text, $b $why');
          expect(contrast(s.onSurface, under), greaterThan(7), reason: 'text, $b $why');
        }
        expect(contrast(s.onPrimary, s.primary), greaterThan(4.5), reason: 'on primary, $b $why');
        expect(contrast(s.onSecondaryContainer, s.secondaryContainer), greaterThan(4.5), reason: 'selected, $b $why');
      }
    }
  });

  test('the blue is exactly the original, and a chosen colour is kept', () async {
    expect(Palette.blue.main, const Color(0xFF7A94EB));
    expect(Palette.blue.deep, const Color(0xFF4D68BE));
    expect(Palette.blue.onMainMuted, const Color(0xD90F1B40));
    final prefs = Prefs();
    await prefs.load();
    expect(prefs.palette, Palette.blue);
    await prefs.setPalette(Palette.custom(20, .8));
    await prefs.setAdhan(true);
    await prefs.setAdhanPrayers({'fajr'});
    final again = Prefs();
    await again.load();
    expect(again.palette, prefs.palette);
    expect((again.adhan, again.adhanPrayers.single), (true, 'fajr'));
  });

  Future<Prefs> pump(WidgetTester tester, Widget child, {String lang = 'en', AppState? state}) async {
    final prefs = Prefs();
    await prefs.load();
    await tester.binding.setSurfaceSize(const Size(420, 1600));
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: prefs),
        ChangeNotifierProvider.value(value: state ?? AppState(uid: 'test', repo: MemoryRepo())),
      ],
      child: Builder(
        builder: (context) => MaterialApp(
          locale: Locale(lang),
          theme: buildTheme(Brightness.light, context.watch<Prefs>().palette),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    return prefs;
  }

  testWidgets('choosing a colour recolours what is already on screen', (tester) async {
    final prefs = await pump(tester, const Column(children: [GradientCard(child: SizedBox(height: 40, width: 40)), DisplayPrefs()]));
    Color card() => tester.widget<Card>(find.descendant(of: find.byType(GradientCard), matching: find.byType(Card)).first).color!;
    expect(card(), Palette.blue.main);
    await tester.tap(find.bySemanticsLabel('Rose'));
    await tester.pumpAndSettle();
    expect(card(), Palette(Palette.presets['rose']!).main);

    // A colour of your own, from the sliders.
    await tester.tap(find.bySemanticsLabel('Your own colour'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Slider).last, const Offset(-400, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use this colour'));
    await tester.pumpAndSettle();
    expect(prefs.palette.strength, lessThan(.1));
    expect(card(), prefs.palette.main);
    expect(find.text('Your own colour'), findsOneWidget);
  });

  testWidgets('each prayer gets the adhan, a plain alert or nothing', (tester) async {
    final prefs = await pump(tester, const SizedBox());
    final t = AppLocalizations.of(tester.element(find.byType(Scaffold)));
    final now = DateTime(2026, 12, 26);
    List<String?> sounds() => [for (final n in plannedNotes(t, const [], prefs, rabat, now).take(5)) n.adhan];
    expect(plannedNotes(t, const [], prefs, rabat, now), isEmpty);
    await prefs.setAdhan(true);
    expect(sounds(), ['adhan_fajr', 'adhan', 'adhan', 'adhan', 'adhan']);
    final notes = plannedNotes(t, const [], prefs, rabat, now);
    expect(notes.length, 5 * prayerDaysAhead);
    expect(notes.every((n) => n.exact), isTrue);
    expect({for (final n in notes) n.id}.length, notes.length);
    await prefs.setAdhanPrayers({'fajr', 'maghrib'});
    expect(plannedNotes(t, const [], prefs, rabat, now).length, 2 * prayerDaysAhead);
    await prefs.setPrayerAlerts(true); // the others get the usual sound
    expect(sounds(), ['adhan_fajr', null, null, 'adhan', null]);
  });

  test('on the web the adhan is due only just after its time', () {
    final asr = prayerTimes(rabat, DateTime(2026, 12, 26))['asr']!;
    const all = Prefs.allPrayers;
    expect(adhanDue(rabat, all, asr.subtract(const Duration(seconds: 1))), isNull);
    expect(adhanDue(rabat, all, asr), 'asr');
    expect(adhanDue(rabat, all, asr.add(const Duration(seconds: 90))), 'asr');
    expect(adhanDue(rabat, all, asr.add(const Duration(minutes: 2))), isNull);
    expect(adhanDue(rabat, {'fajr'}, asr), isNull);
    expect(adhanDue(null, all, asr), isNull);
  });

  test('Android has the same recordings as the app, and keeps them in release builds', () {
    const raw = 'android/app/src/main/res/raw';
    for (final prayer in Prefs.allPrayers) {
      final f = adhanFor(prayer);
      expect(File('$raw/$f.mp3').readAsBytesSync(), File('assets/adhan/$f.mp3').readAsBytesSync());
      expect(File('$raw/keep.xml').readAsStringSync(), matches(RegExp('@raw/$f[,"]')));
    }
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('adhan settings ($lang)', (tester) async {
      final s = AppState(uid: 'test', repo: MemoryRepo());
      final prefs = await pump(tester, const PrayerPrefs(), lang: lang, state: s);
      await s.setPrayerPlace(rabat);
      await tester.pumpAndSettle();
      final adhan = find.descendant(of: find.byType(AdhanPrefs), matching: find.byType(Switch));
      expect(find.byType(FilterChip), findsNothing);
      await prefs.setAdhan(true);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(adhan).value, isTrue);
      expect(find.byType(FilterChip), findsNWidgets(5));
      expect(find.byType(OutlinedButton), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  }
}
