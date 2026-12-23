import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/ramadan.dart';
import '../screens/journey_screen.dart';
import '../screens/ramadan_screen.dart';
import '../screens/record_screen.dart';
import '../screens/similar_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'common.dart';

/// Opens [screen] with the user's data at hand.
Future<void> openWithState(BuildContext context, Widget screen) => Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider.value(value: context.read<AppState>(), child: screen),
    ));

/// On the home page: similar verses, recording and the yearly journey.
class MoreCard extends StatelessWidget {
  const MoreCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final theme = Theme.of(context);
    final due = s.similarStates.values.where((e) => e.due(s.now)).length;
    Widget row(IconData icon, String title, String sub, Widget Function() screen) => ListTile(
          leading: Icon(icon, color: AppColors.gold),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(sub),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => openWithState(context, screen()),
        );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
          child: Text(t.moreTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        ),
        row(Icons.compare_outlined, t.simTitle, due > 0 ? t.simDueN(due) : t.simHint, () => const SimilarScreen()),
        row(Icons.mic_none, t.recTitle, t.recHint, () => RecordScreen(page: s.today?.newPages.firstOrNull ?? s.knownPages.firstOrNull ?? 1)),
        row(Icons.route_outlined, t.jTitle, t.jHint, () => const JourneyScreen()),
        const SizedBox(height: 6),
      ]),
    );
  }
}

/// Whether Ramadan is near enough for the home page: from two months before until it ends.
bool showRamadanSoon(AppState s) {
  final r = s.currentRamadan;
  return r.dayOf(s.now) > -60 && r.dayOf(s.now) <= r.length;
}

/// Opens Ramadan mode; says how far away it is, or today's pages once it has begun.
class RamadanCard extends StatelessWidget {
  const RamadanCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final r = s.currentRamadan;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.nightlight_round, color: AppColors.gold),
        title: Text(t.ramadanYear(r.year), style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(ramadanLine(context, t, r, s.now)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => openWithState(context, const RamadanScreen()),
      ),
    );
  }
}

/// "In 47 days, in sha Allah · February 8", "Day 3 of 30 · Today: 21 pages", or the closing words.
/// [short] leaves out what follows the dot.
String ramadanLine(BuildContext context, AppLocalizations t, Ramadan r, DateTime now, {bool short = false}) {
  final day = r.dayOf(now);
  if (day < 1) {
    final first = intl.DateFormat.MMMMd(isArabic(context) ? 'ar' : 'en').format(r.start);
    return short ? t.rInDays(1 - day) : '${t.rInDays(1 - day)} · $first';
  }
  if (day > r.length) return t.rOver;
  final target = r.target(now);
  return [t.rDayOf(day, r.length), if (!short && target > 0) t.rToday(target)].join(' · ');
}
