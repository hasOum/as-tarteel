import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/worship.dart';
import '../services/notifications.dart';
import '../state/app_state.dart';
import '../state/prefs.dart';
import '../theme.dart';
import '../widgets/display_prefs.dart';
import '../widgets/gradients.dart';
import '../widgets/language_switch.dart';
import '../widgets/prayer_prefs.dart';
import '../widgets/worship_common.dart' show worshipCategoryIcon, worshipGroupName, worshipItemName;

/// The first time: 3 quick steps (language and reading comfort, what to track, prayer times),
/// then the plan setup (riwayah, review, hifz, pace).
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final titles = [t.welcomeStep1, t.welcomeStep2, t.welcomeStep3];
    final hints = [t.welcomeStep1Hint, t.welcomeStep2Hint, t.welcomeStep3Hint];
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GradientBar(),
        title: Text(t.welcomeTitle),
        actions: const [Padding(padding: EdgeInsetsDirectional.only(end: 12), child: LanguageSwitch(onDark: true))],
      ),
      body: GradientBody(child: Column(children: [
        GradientProgress(value: (_i + 1) / 3, minHeight: 4, radius: 0, track: theme.colorScheme.surfaceContainerHighest),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Row(children: [
            GradientBadge(
              radius: 16,
              child: Text('${_i + 1}', style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(titles[_i], style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                Text(hints[_i], style: TextStyle(color: theme.hintColor)),
              ]),
            ),
          ]),
        ),
        Expanded(
          child: switch (_i) {
            0 => ListView(padding: const EdgeInsets.all(16), children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.translate),
                    title: Text(t.language),
                    trailing: const LanguageSwitch(),
                  ),
                ),
                const Card(child: Padding(padding: EdgeInsets.symmetric(vertical: 8), child: DisplayPrefs())),
              ]),
            1 => _track(context, t),
            _ => ListView(padding: const EdgeInsets.all(16), children: [
                const Card(child: Padding(padding: EdgeInsets.symmetric(vertical: 8), child: PrayerPrefs())),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(Notifications.supported ? t.welcomeRemindersPhone : t.welcomeRemindersWeb,
                      style: TextStyle(color: theme.hintColor)),
                ),
              ]),
          },
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(children: [
              if (_i > 0) ...[
                Expanded(child: OutlinedButton(onPressed: () => setState(() => _i--), child: Text(t.back))),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: () => _i < 2 ? setState(() => _i++) : context.read<Prefs>().setWelcomed(),
                  child: Text(_i < 2 ? t.next : t.welcomeNext),
                ),
              ),
            ]),
          ),
        ),
      ])),
    );
  }

  Widget _track(BuildContext context, AppLocalizations t) {
    final s = context.watch<AppState>();
    final groups = <WorshipGroup, List<WorshipItem>>{};
    for (final i in Worship.builtIn) {
      (groups[i.group] ??= []).add(i);
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final g in groups.entries)
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(worshipCategoryIcon(categoryOf(g.key)), color: AppColors.gold, size: 20),
                const SizedBox(width: 8),
                Text(worshipGroupName(t, g.key), style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final i in g.value)
                  FilterChip(
                    label: Text(worshipItemName(t, i)),
                    selected: s.worship.on.contains(i.id),
                    onSelected: (v) => s.setWorship(s.worship.toggle(i.id, v)),
                  ),
              ]),
            ]),
          ),
        ),
      Padding(
        padding: const EdgeInsets.all(8),
        child: Text(t.welcomeTrackLater, style: TextStyle(color: Theme.of(context).hintColor)),
      ),
    ]);
  }
}
