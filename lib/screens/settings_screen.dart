import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/models.dart';
import '../data/quran.dart';
import '../services/notifications.dart';
import '../services/reminder_sync.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/recordings.dart';
import '../state/app_state.dart';
import '../services/home_widget_sync.dart';
import '../state/prefs.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/display_prefs.dart';
import '../widgets/gradients.dart';
import '../widgets/language_switch.dart';
import '../widgets/prayer_prefs.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int? _scheduled;

  @override
  void initState() {
    super.initState();
    _refreshCount();
  }

  Future<void> _refreshCount() async {
    final n = await Notifications.pendingCount();
    if (mounted) setState(() => _scheduled = n);
  }

  Future<void> _apply(BuildContext context, AppState s, List<Reminder> r) async {
    final t = AppLocalizations.of(context);
    await s.setReminders(r);
    if (!context.mounted || !Notifications.supported) return;
    final ok = await syncReminders(context, ask: true, reminders: r);
    await _refreshCount();
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.notifPermission)));
    }
  }

  Future<void> _changeRiwayah(BuildContext context, AppState s) async {
    final t = AppLocalizations.of(context);
    final picked = await showDialog<Riwayah>(
      context: context,
      builder: (dctx) => SimpleDialog(
        title: Text(t.riwayah),
        children: [
          for (final r in Riwayah.values)
            ListTile(
              leading: Icon(r == s.riwayah ? Icons.radio_button_checked : Icons.radio_button_unchecked),
              title: Text(riwayahName(t, r)),
              onTap: () => Navigator.pop(dctx, r),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
            child: Text(t.riwayahChangeHint, style: TextStyle(color: Theme.of(dctx).hintColor, fontSize: 13)),
          ),
        ],
      ),
    );
    if (picked != null && picked != s.riwayah) await s.setPlan(s.plan!.copyWith(riwayah: picked));
  }

  Future<void> _deleteAccount(BuildContext context, AppState s) async {
    final t = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(t.deleteAccount),
        content: Text(t.deleteAccountConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dctx, false), child: Text(t.cancel)),
          FilledButton(
            style: filledStyle(Theme.of(dctx).colorScheme.error, foreground: Theme.of(dctx).colorScheme.onError),
            onPressed: () => Navigator.pop(dctx, true),
            child: Text(t.delete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await s.repo.deleteAll();
      await FirebaseAuth.instance.currentUser?.delete();
      await Recordings.deleteAll();
      nav.popUntil((r) => r.isFirst);
    } on FirebaseAuthException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.code == 'requires-recent-login' ? t.reauthNeeded : t.errorGeneric)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.errorGeneric)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final theme = Theme.of(context);
    final titles = reminderTitles(t);
    final prefs = context.watch<Prefs>();
    return Scaffold(
      appBar: AppBar(flexibleSpace: const GradientBar(), title: Text(t.settings)),
      body: GradientBody(child: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.translate),
              title: Text(t.language),
              trailing: const LanguageSwitch(),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(t.riwayah),
              subtitle: Text(riwayahName(t, s.riwayah)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _changeRiwayah(context, s),
            ),
          ]),
        ),
        const Card(child: Padding(padding: EdgeInsets.symmetric(vertical: 8), child: DisplayPrefs())),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ListTile(
                leading: const Icon(Icons.auto_fix_high),
                title: Text(t.suggestedTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(t.suggestedSetting),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Wrap(spacing: 8, children: [
                  for (final n in [0, 3, 5, 10])
                    ChoiceChip(
                      label: Text(n == 0 ? t.off : t.pagesN(n)),
                      selected: prefs.suggestCount == n,
                      onSelected: (_) => prefs.setSuggestCount(n),
                    ),
                ]),
              ),
            ]),
          ),
        ),
        const Card(child: Padding(padding: EdgeInsets.symmetric(vertical: 8), child: PrayerPrefs())),
        if (HomeWidgetSync.supported)
          Card(
            child: ListTile(
              leading: const Icon(Icons.widgets_outlined),
              title: Text(t.addWidget, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(t.addWidgetHint),
              onTap: () async {
                final ok = await HomeWidgetSync.pin();
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.addWidgetManual)));
                }
              },
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ListTile(
                title: Text(t.remindersTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(Notifications.supported ? t.remindersHint : t.remindersWeb),
              ),
              for (var i = 0; i < s.reminders.length; i++)
                Builder(builder: (_) {
                  final r = s.reminders[i];
                  final time = TimeOfDay(hour: r.hour, minute: r.minute);
                  return SwitchListTile(
                    value: r.enabled,
                    onChanged: (v) {
                      final list = [...s.reminders]..[i] = r.copyWith(enabled: v);
                      _apply(context, s, list);
                    },
                    title: Text(titles[r.id] ?? r.id),
                    subtitle: prefs.followPrayers && s.worship.place != null && Reminder.prayerIds.contains(r.id)
                        ? Text(t.afterPrayer(prefs.followOffset), style: TextStyle(color: theme.colorScheme.primary))
                        : InkWell(
                      onTap: () async {
                        final picked = await showTimePicker(context: context, initialTime: time);
                        if (picked == null || !context.mounted) return;
                        final list = [...s.reminders]..[i] = r.copyWith(hour: picked.hour, minute: picked.minute, enabled: true);
                        await _apply(context, s, list);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(time.format(context),
                            style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w700, fontSize: 16)),
                      ),
                    ),
                  );
                }),
              if (!Notifications.supported) ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.event_available_outlined),
                  title: Text(t.calendarTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(t.calendarHint),
                ),
                for (final r in s.reminders)
                  Builder(builder: (_) {
                    final m = (r.hour * 60 + r.minute + 2) ~/ 5 * 5 % (24 * 60);
                    final hhmm = '${(m ~/ 60).toString().padLeft(2, '0')}${(m % 60).toString().padLeft(2, '0')}';
                    final lang = Localizations.localeOf(context).languageCode == 'ar' ? 'ar' : 'en';
                    return ListTile(
                      leading: const Icon(Icons.add_alert_outlined),
                      title: Text(titles[r.id] ?? r.id),
                      subtitle: Text(TimeOfDay(hour: m ~/ 60, minute: m % 60).format(context)),
                      trailing: const Icon(Icons.open_in_new),
                      onTap: () => launchUrl(Uri.base.resolve('cal/$lang/${r.id}-$hhmm.ics'), webOnlyWindowName: '_self'),
                    );
                  }),
              ],
              if (Notifications.supported) ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: Text(t.remindersTest),
                  subtitle: Text(_scheduled == null ? '' : t.remindersScheduled(_scheduled!)),
                  onTap: () async {
                    final ok = await Notifications.requestPermission();
                    await Notifications.showNow(t.appTitle, t.remindersTestBody);
                    if (!context.mounted) return;
                    await syncReminders(context);
                    await _refreshCount();
                    if (!ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.notifPermission)));
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.battery_alert_outlined),
                  subtitle: Text(t.remindersBattery),
                ),
              ],
            ]),
          ),
        ),
        Card(
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(s.name?.isNotEmpty == true ? s.name! : t.account),
              subtitle: Text(s.email ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(t.signOut),
              onTap: () async {
                Navigator.of(context).popUntil((r) => r.isFirst);
                await FirebaseAuth.instance.signOut();
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_forever_outlined, color: theme.colorScheme.error),
              title: Text(t.deleteAccount, style: TextStyle(color: theme.colorScheme.error)),
              onTap: () => _deleteAccount(context, s),
            ),
          ]),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(t.aboutTitle),
            subtitle: Text('${t.sourceNote}\n${t.adhanNote}\n${t.fontsNote}'),
            isThreeLine: true,
          ),
        ),
      ])),
    );
  }
}
