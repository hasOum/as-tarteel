import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'notifications.dart';

Map<String, String> reminderTitles(AppLocalizations t) => {
      'fajr': t.remFajr,
      'dhuhr': t.remDhuhr,
      'asr': t.remAsr,
      'maghrib': t.remMaghrib,
      'night': t.remNight,
    };

/// Schedules the user's reminders on this phone. Called when the app opens and whenever
/// reminders change. Returns false if notifications aren't allowed.
Future<bool> syncReminders(BuildContext context, {bool ask = false, List<Reminder>? reminders}) async {
  if (!Notifications.supported) return false;
  final t = AppLocalizations.of(context);
  final r = reminders ?? context.read<AppState>().reminders;
  var ok = true;
  if (ask && r.any((e) => e.enabled)) ok = await Notifications.requestPermission();
  await Notifications.schedule(r, reminderTitles(t), t.remBody);
  return ok;
}
