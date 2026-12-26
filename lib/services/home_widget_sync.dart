import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart' show Color, WidgetsFlutterBinding;

import '../firebase_options.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/models.dart';
import '../palette.dart';
import '../state/app_state.dart';
import 'reminder_sync.dart';

/// The Android home screen widget: today's progress and the five prayers, which can be ticked on the
/// widget itself. The app writes what the widget shows; a tick on the widget is saved by [widgetTick].
class HomeWidgetSync {
  static const provider = 'com.astarteel.as_tarteel.TodayWidgetProvider';
  static const prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static String _last = '';

  static String _hex(Color c) => '#${c.toARGB32().toRadixString(16).padLeft(8, '0')}';

  /// Registers the background handler for ticks on the widget (once, when the app opens).
  static Future<void> init() async {
    if (!supported) return;
    try {
      await HomeWidget.registerInteractivityCallback(widgetTick);
    } catch (_) {}
  }

  /// Writes today's progress for the widget. Cheap to call often: it does nothing when nothing changed.
  static Future<void> update(AppState s, AppLocalizations t, Palette p) async {
    if (!supported || s.plan == null) return;
    final day = s.today;
    final tasks = day?.tasks(s.todayLog) ?? const [];
    final done = tasks.where((e) => e.$2).length;
    final worship = s.worshipLog(s.todayKey);
    final tracked = s.worship.tracked;
    final names = prayerNames(t);
    final data = <String, Object>{
      'uid': s.uid,
      'date': s.todayKey,
      'title': t.widgetTitle,
      'tasks': tasks.isEmpty ? t.widgetNoTasks : (done == tasks.length ? t.allDone : t.tasksDone(done, tasks.length)),
      'worship': t.widgetWorship(worship.count(tracked), tracked.length),
      'stale': t.widgetOpenApp,
      'main': _hex(p.main),
      'onMain': _hex(p.onMain),
      for (final id in prayers) ...{
        'label_$id': names[id]!,
        'done_$id': worship.has(id),
      },
    };
    final sig = data.toString();
    if (sig == _last) return;
    _last = sig;
    try {
      for (final e in data.entries) {
        await HomeWidget.saveWidgetData(e.key, e.value);
      }
      await HomeWidget.updateWidget(qualifiedAndroidName: provider);
    } catch (_) {}
  }

  /// Asks the launcher to add the widget to the home screen (Android 8 and later, most launchers).
  static Future<bool> pin() async {
    if (!supported) return false;
    try {
      if (await HomeWidget.isRequestPinWidgetSupported() != true) return false;
      await HomeWidget.requestPinWidget(qualifiedAndroidName: provider);
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Runs in the background when a prayer is tapped on the widget (astarteel://tick?id=fajr):
/// flips it on the widget right away, then saves it to the user's worship log for today.
@pragma('vm:entry-point')
Future<void> widgetTick(Uri? uri) async {
  final id = uri?.queryParameters['id'];
  if (uri?.host != 'tick' || id == null || !HomeWidgetSync.prayers.contains(id)) return;
  WidgetsFlutterBinding.ensureInitialized();
  final today = dateKey(DateTime.now());
  final date = await HomeWidget.getWidgetData<String>('date');
  if (date != today) {
    // A new day since the app last wrote the widget: start with nothing ticked.
    for (final p in HomeWidgetSync.prayers) {
      await HomeWidget.saveWidgetData('done_$p', false);
    }
    await HomeWidget.saveWidgetData('date', today);
  }
  final was = await HomeWidget.getWidgetData<bool>('done_$id', defaultValue: false) ?? false;
  await HomeWidget.saveWidgetData('done_$id', !was);
  await HomeWidget.updateWidget(qualifiedAndroidName: HomeWidgetSync.provider);

  if (!DefaultFirebaseOptions.isConfigured) return;
  if (Firebase.apps.isEmpty) await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final uid = FirebaseAuth.instance.currentUser?.uid ?? await HomeWidget.getWidgetData<String>('uid');
  if (uid == null) return;
  await FirebaseFirestore.instance.collection('users').doc(uid).collection('worship').doc(today).set({
    'done': was ? FieldValue.arrayRemove([id]) : FieldValue.arrayUnion([id]),
  }, SetOptions(merge: true));
}
