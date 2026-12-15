import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/models.dart';
import '../services/notifications.dart';
import '../state/app_state.dart';
import '../widgets/language_switch.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Map<String, String> _titles(AppLocalizations t) => {
        'fajr': t.remFajr,
        'dhuhr': t.remDhuhr,
        'asr': t.remAsr,
        'maghrib': t.remMaghrib,
        'night': t.remNight,
      };

  Future<void> _apply(BuildContext context, AppState s, List<Reminder> r) async {
    final t = AppLocalizations.of(context);
    await s.setReminders(r);
    if (!Notifications.supported) return;
    final ok = await Notifications.requestPermission();
    await Notifications.schedule(r, _titles(t), t.remBody);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.notifPermission)));
    }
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
            style: FilledButton.styleFrom(backgroundColor: Theme.of(dctx).colorScheme.error),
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
    final titles = _titles(t);
    return Scaffold(
      appBar: AppBar(title: Text(t.settings)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.translate),
            title: Text(t.language),
            trailing: const LanguageSwitch(),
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
                    onChanged: Notifications.supported
                        ? (v) {
                            final list = [...s.reminders]..[i] = r.copyWith(enabled: v);
                            _apply(context, s, list);
                          }
                        : null,
                    title: Text(titles[r.id] ?? r.id),
                    subtitle: InkWell(
                      onTap: Notifications.supported
                          ? () async {
                              final picked = await showTimePicker(context: context, initialTime: time);
                              if (picked == null || !context.mounted) return;
                              final list = [...s.reminders]..[i] = r.copyWith(hour: picked.hour, minute: picked.minute, enabled: true);
                              await _apply(context, s, list);
                            }
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(time.format(context),
                            style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w700, fontSize: 16)),
                      ),
                    ),
                  );
                }),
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
            subtitle: Text('${t.sourceNote}\n${t.fontsNote}'),
            isThreeLine: true,
          ),
        ),
      ]),
    );
  }
}
