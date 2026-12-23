import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../logic/history.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/gradients.dart';

String reviewKindName(AppLocalizations t, ReviewKind k) => switch (k) {
      ReviewKind.memorized => t.historyMemorized,
      ReviewKind.major => t.majorReview,
      ReviewKind.minor => t.minorReview,
      ReviewKind.weekly => t.kindWeekly,
      ReviewKind.test => t.kindTest,
      ReviewKind.extra => t.historyExtra,
    };

IconData _kindIcon(ReviewKind k) => switch (k) {
      ReviewKind.memorized => Icons.add_task,
      ReviewKind.major || ReviewKind.minor || ReviewKind.weekly => Icons.autorenew,
      ReviewKind.test => Icons.palette_outlined,
      ReviewKind.extra => Icons.auto_fix_high,
    };

String pageColorName(AppLocalizations t, PageColor c) => switch (c) {
      PageColor.green => t.green,
      PageColor.yellow => t.yellow,
      PageColor.red => t.red,
      PageColor.none => t.noColor,
    };

/// The review history, day by day, of the whole mushaf or of one [page].
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, this.page});
  final int? page;

  static Future<void> open(BuildContext context, {int? page}) {
    final s = context.read<AppState>();
    return Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider.value(value: s, child: HistoryScreen(page: page)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final days = context.watch<AppState>().history(page: page);
    final date = intl.DateFormat.yMMMEd(isArabic(context) ? 'ar' : 'en');
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GradientBar(),
        title: Text(page == null ? t.reviewHistory : '${t.reviewHistory} · ${t.pageN(page!)}'),
      ),
      body: GradientBody(
        child: days.isEmpty
            ? Center(child: Padding(padding: const EdgeInsets.all(28), child: Text(t.historyEmpty, textAlign: TextAlign.center)))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: days.length,
                itemBuilder: (_, i) => Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(date.format(days[i].date), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 4),
                      HistoryLines(days[i], showPages: page == null),
                    ]),
                  ),
                ),
              ),
      ),
    );
  }
}

/// What was done on one day: a line for each kind of review and each colour given.
class HistoryLines extends StatelessWidget {
  const HistoryLines(this.day, {super.key, this.showPages = true});
  final HistoryDay day;
  final bool showPages;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget line(Widget icon, String label, List<int> pages) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 20, height: 22, child: Center(child: icon)),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(TextSpan(children: [
                TextSpan(text: label, style: const TextStyle(fontWeight: FontWeight.w500)),
                if (showPages) TextSpan(text: '  ${rangeText(t, pages)}', style: TextStyle(color: theme.hintColor)),
              ])),
            ),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final k in ReviewKind.values)
        if (day.reviews[k] != null)
          line(Icon(_kindIcon(k), size: 18, color: theme.colorScheme.primary), reviewKindName(t, k), day.reviews[k]!),
      for (final c in const [PageColor.green, PageColor.yellow, PageColor.red])
        if (day.colors[c] != null)
          line(
            Container(width: 14, height: 14, decoration: BoxDecoration(color: AppColors.mark(c), shape: BoxShape.circle)),
            t.historyColored(pageColorName(t, c)),
            day.colors[c]!,
          ),
    ]);
  }
}
