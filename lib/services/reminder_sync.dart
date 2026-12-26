import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../logic/prayer_times.dart';
import '../models/models.dart';
import '../models/worship.dart';
import '../state/app_state.dart';
import '../state/prefs.dart';
import 'adhan_player.dart';
import 'notifications.dart';

Map<String, String> reminderTitles(AppLocalizations t) => {
      'fajr': t.remFajr,
      'dhuhr': t.remDhuhr,
      'asr': t.remAsr,
      'maghrib': t.remMaghrib,
      'night': t.remNight,
      'adhkarMorning': t.remAdhkarMorning,
      'adhkarEvening': t.remAdhkarEvening,
      'wird': t.remWird,
    };

Map<String, String> prayerNames(AppLocalizations t) =>
    {'fajr': t.wFajr, 'dhuhr': t.wDhuhr, 'asr': t.wAsr, 'maghrib': t.wMaghrib, 'isha': t.wIsha};

/// How many days of prayer-time alerts are scheduled ahead (they are renewed each time the app opens).
const prayerDaysAhead = 6;

/// Every notification to schedule: the reminders (at their own time, or after the prayer when they
/// follow the prayer times) and, if turned on, an alert or the adhan at each prayer time.
List<PlannedNote> plannedNotes(AppLocalizations t, List<Reminder> reminders, Prefs prefs, PrayerPlace? place, DateTime now) {
  final titles = reminderTitles(t);
  final names = prayerNames(t);
  final notes = <PlannedNote>[];
  final days = [
    for (var i = 0; i < prayerDaysAhead; i++) PrayerTimes.at(place, DateTime(now.year, now.month, now.day + i)),
  ].whereType<PrayerTimes>().toList();
  final follow = prefs.followPrayers && days.isNotEmpty;

  String body(String id) => switch (id) {
        'adhkarMorning' || 'adhkarEvening' => t.remBodyAdhkar,
        'wird' => t.remBodyWird,
        _ => t.remBody,
      };

  for (var i = 0; i < reminders.length; i++) {
    final r = reminders[i];
    if (!r.enabled) continue;
    final title = titles[r.id] ?? t.appTitle;
    if (follow && Reminder.prayerIds.contains(r.id)) {
      for (var d = 0; d < days.length; d++) {
        final at = days[d].prayers[r.id]!.add(Duration(minutes: prefs.followOffset));
        notes.add(PlannedNote.once(1000 + d * 20 + i, title, body(r.id), at));
      }
    } else {
      notes.add(PlannedNote.daily(100 + i, title, body(r.id), r.hour, r.minute));
    }
  }
  if (prefs.prayerAlerts || prefs.adhan) {
    for (var d = 0; d < days.length; d++) {
      var k = 0;
      for (final e in days[d].prayers.entries) {
        final id = 2000 + d * 20 + k++;
        final adhan = prefs.adhan && prefs.adhanPrayers.contains(e.key);
        if (!adhan && !prefs.prayerAlerts) continue;
        notes.add(PlannedNote.once(id, t.prayerAlertTitle(names[e.key]!), t.prayerAlertBody, e.value,
            exact: true, adhan: adhan ? adhanFor(e.key) : null));
      }
    }
  }
  return notes;
}

/// Schedules the user's reminders on this phone. Called when the app opens and whenever
/// reminders or prayer settings change. Returns false if notifications aren't allowed.
Future<bool> syncReminders(BuildContext context, {bool ask = false, List<Reminder>? reminders}) async {
  if (!Notifications.supported) return false;
  final t = AppLocalizations.of(context);
  final prefs = context.read<Prefs>();
  final s = context.read<AppState>();
  final r = reminders ?? s.reminders;
  var ok = true;
  if (ask && (r.any((e) => e.enabled) || prefs.prayerAlerts || prefs.adhan)) ok = await Notifications.requestPermission();
  await Notifications.schedule(plannedNotes(t, r, prefs, s.worship.place, DateTime.now()));
  return ok;
}
