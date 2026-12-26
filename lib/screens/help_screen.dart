import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme.dart';
import '../widgets/gradients.dart';

/// "How the app works": the whole app explained in plain words.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final sections = [
      (Icons.flag_outlined, t.help1Title, t.help1Body),
      (Icons.today, t.help2Title, t.help2Body),
      (Icons.repeat, t.help3Title, t.help3Body),
      (Icons.autorenew, t.help4Title, t.help4Body),
      (Icons.calendar_month, t.help5Title, t.help5Body),
      (Icons.grid_view, t.help6Title, t.help6Body),
      (Icons.menu_book, t.help7Title, t.help7Body),
      (Icons.notifications_outlined, t.help8Title, t.help8Body),
      (Icons.mosque, t.help9Title, t.help9Body),
      (Icons.tune, t.help10Title, t.help10Body),
      (Icons.compare_outlined, t.help11Title, t.help11Body),
    ];
    return Scaffold(
      appBar: AppBar(flexibleSpace: const GradientBar(), title: Text(t.howItWorks)),
      body: GradientBody(child: ListView(padding: const EdgeInsets.all(16), children: [
        GradientCard(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Text(t.helpIntro, style: TextStyle(color: context.palette.onMain, fontSize: 16, height: 1.6)),
          ),
        ),
        for (final (icon, title, body) in sections)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                GradientBadge(child: Icon(icon)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(body, style: const TextStyle(height: 1.6)),
                  ]),
                ),
              ]),
            ),
          ),
      ])),
    );
  }
}
