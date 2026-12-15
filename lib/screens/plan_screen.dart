import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../logic/plan_engine.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'onboarding_screen.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final plan = s.plan!;
    final tp = s.todayPlan!;
    final theme = Theme.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final fmt = intl.DateFormat.yMMMMd(ar ? 'ar' : 'en');

    int pending(PageColor c) => plan.memorized.where((p) => s.page(p).color == c && !s.page(p).done).length;
    final newLeft = plan.newPages.where((p) => !s.page(p).done).length;

    final steps = [
      (Phase.test, t.phaseTest, t.phase0Desc, null),
      (Phase.yellow, t.phaseYellow, t.phase1Desc, pending(PageColor.yellow)),
      (Phase.red, t.phaseRed, t.phase2Desc, pending(PageColor.red)),
      (Phase.newMemo, t.phaseNew, t.phase3Desc, newLeft),
    ];
    const colors = [Color(0xFF9FB6C9), AppColors.yellow, AppColors.red, AppColors.green];
    final order = [Phase.before, Phase.test, Phase.yellow, Phase.red, Phase.uncoloured, Phase.newMemo, Phase.review];
    final nowIdx = order.indexOf(tp.phase == Phase.uncoloured ? Phase.test : tp.phase);

    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      Card(
        color: AppColors.deep,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.planTitle, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('${t.startDate}: ${fmt.format(plan.start)}', style: const TextStyle(color: Colors.white70)),
            Text('${t.memorizedCount(plan.memorized.length)} · ${t.newCount(plan.newPages.length)}',
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 10),
            Text(t.estimate(tp.weeksLeft), style: const TextStyle(color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.phasesTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (var i = 0; i < steps.length; i++)
              Builder(builder: (_) {
                final (ph, title, desc, left) = steps[i];
                final idx = order.indexOf(ph);
                final current = idx == nowIdx;
                final past = idx < nowIdx;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: past ? AppColors.green : (current ? colors[i] : theme.colorScheme.surfaceContainerHighest),
                        shape: BoxShape.circle,
                        border: current ? Border.all(color: AppColors.gold, width: 3) : null,
                      ),
                      child: past
                          ? const Icon(Icons.check, color: Colors.white, size: 18)
                          : Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(title + (left != null && left > 0 ? ' · $left' : ''),
                            style: TextStyle(fontWeight: FontWeight.w700, color: current ? theme.colorScheme.primary : null)),
                        Text(desc, style: TextStyle(color: theme.hintColor)),
                      ]),
                    ),
                  ]),
                );
              }),
          ]),
        ),
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.methodTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(t.method9),
            const SizedBox(height: 6),
            Text(t.methodReview),
            const SizedBox(height: 6),
            Text(t.methodWeekly),
          ]),
        ),
      ),
      const SizedBox(height: 6),
      OutlinedButton.icon(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider.value(value: s, child: OnboardingScreen(initial: plan)),
        )),
        icon: const Icon(Icons.edit_outlined),
        label: Text(t.editPlan),
      ),
    ]);
  }
}
