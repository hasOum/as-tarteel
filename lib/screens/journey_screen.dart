import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../logic/journey.dart';
import '../models/models.dart';
import '../models/ramadan.dart';
import '../models/worship.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/gradients.dart';

/// The yearly Quran journey: twelve small months, each day a stronger shade the more it held.
class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key});
  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> {
  late int _year = context.read<AppState>().now.year;
  late Future<(Map<String, DayLog>, Map<String, WorshipLog>)> _logs = _load();

  Future<(Map<String, DayLog>, Map<String, WorshipLog>)> _load() => context.read<AppState>().repo.loadYear(_year);

  void _go(int year) => setState(() {
        _year = year;
        _logs = _load();
      });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(flexibleSpace: const GradientBar(), title: Text(t.jTitle)),
      body: GradientBody(
        child: FutureBuilder(
          future: _logs,
          builder: (context, snap) {
            final year = Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton(tooltip: t.jPrev, onPressed: _year > 2020 ? () => _go(_year - 1) : null, icon: const Icon(Icons.chevron_left)),
              Text('$_year', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              IconButton(tooltip: t.jNext, onPressed: _year < s.now.year ? () => _go(_year + 1) : null, icon: const Icon(Icons.chevron_right)),
            ]);
            if (snap.connectionState != ConnectionState.done || snap.hasError) {
              return ListView(padding: const EdgeInsets.all(16), children: [
                year,
                const SizedBox(height: 40),
                Center(child: snap.hasError ? Text(t.jLoadFailed, textAlign: TextAlign.center) : const CircularProgressIndicator()),
              ]);
            }
            final (days, worship) = snap.data!;
            final j = Journey.of(
              _year,
              pages: {for (var p = 1; p <= 604; p++) p: s.page(p)},
              logs: {...days, ...s.days},
              worship: {...worship, ...s.worshipDays},
              ramadans: {for (final d in [DateTime(_year), DateTime(_year, 12, 31)]) Ramadan.yearFor(d)}.map(s.ramadan),
            );
            return ListView(padding: const EdgeInsets.fromLTRB(16, 6, 16, 24), children: [
              year,
              GradientCard(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (final (n, label) in [(j.days.length, t.jDays(j.days.length)), (j.memorized, t.jPages), (j.reviewDays, t.jReviews)])
                      Expanded(
                        child: Column(children: [
                          Text('$n', style: TextStyle(color: context.palette.onMain, fontSize: 28, fontWeight: FontWeight.w700)),
                          Text(label, textAlign: TextAlign.center, style: TextStyle(color: context.palette.onMainMuted, fontSize: 13)),
                        ]),
                      ),
                  ]),
                ),
              ),
              LayoutBuilder(builder: (context, box) {
                final across = box.maxWidth >= 720 ? 4 : (box.maxWidth >= 330 ? 3 : 2);
                return Column(children: [
                  for (var m = 1; m <= 12; m += across)
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      for (var k = m; k < m + across; k++) Expanded(child: k <= 12 ? _month(context, t, j, k, s.now) : const SizedBox()),
                    ]),
                ]);
              }),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var l = 0; l <= 3; l++)
                  Container(width: 18, height: 18, margin: const EdgeInsets.all(2), decoration: BoxDecoration(color: _shade(context, l), borderRadius: BorderRadius.circular(4))),
              ]),
              const SizedBox(height: 6),
              Text(t.jLegend, textAlign: TextAlign.center, style: TextStyle(color: theme.hintColor, fontSize: 13)),
              Text(t.jRest, textAlign: TextAlign.center, style: TextStyle(color: theme.hintColor, fontSize: 13)),
            ]);
          },
        ),
      ),
    );
  }

  static Color _shade(BuildContext context, int level) {
    final scheme = Theme.of(context).colorScheme;
    return switch (level) {
      0 => scheme.surfaceContainerHighest.withValues(alpha: .6),
      1 => scheme.primary.withValues(alpha: .4),
      2 => scheme.primary.withValues(alpha: .7),
      _ => scheme.primary,
    };
  }

  /// The days of a month in weeks, blank before the 1st; [cell] draws a day.
  Widget _weeks(BuildContext context, int month, Widget Function(int day) cell) {
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex; // 0 = Sunday
    final lead = (DateTime(_year, month).weekday % 7 - first) % 7;
    final length = DateTime(_year, month + 1, 0).day;
    return Column(children: [
      for (var i = 0; i < lead + length; i += 7)
        Row(children: [
          for (var k = i; k < i + 7; k++)
            Expanded(child: AspectRatio(aspectRatio: 1, child: k >= lead && k < lead + length ? cell(k - lead + 1) : const SizedBox())),
        ]),
    ]);
  }

  Widget _month(BuildContext context, AppLocalizations t, Journey j, int m, DateTime now) {
    final name = intl.DateFormat.MMMM(isArabic(context) ? 'ar' : 'en').format(DateTime(_year, m));
    final ahead = DateTime(_year, m).isAfter(now);
    final held = j.ofMonth(m).length;
    return Semantics(
      button: true,
      label: '$name: ${t.daysN(held)}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: ahead ? null : () => _openMonth(context, t, j, m, name),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: ahead ? Theme.of(context).disabledColor : null)),
            const SizedBox(height: 4),
            _weeks(context, m, (d) {
              final date = DateTime(_year, m, d);
              return Container(
                margin: const EdgeInsets.all(1),
                decoration: BoxDecoration(
                  color: date.isAfter(now) ? null : _shade(context, j.days[dateKey(date)]?.level ?? 0),
                  border: date == dayOnly(now) ? Border.all(color: AppColors.gold, width: 1.5) : null,
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ]),
        ),
      ),
    );
  }

  void _openMonth(BuildContext context, AppLocalizations t, Journey j, int m, String name) {
    final lang = isArabic(context) ? 'ar' : 'en';
    final entries = [
      for (var d = 1; d <= 31; d++)
        if (DateTime(_year, m, d).month == m)
          if (j.days[dateKey(DateTime(_year, m, d))] case final day?) (DateTime(_year, m, d), day),
    ];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .8),
        child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
          Text('$name $_year', style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (entries.isEmpty) Text(t.jEmptyMonth, style: TextStyle(color: Theme.of(ctx).hintColor)),
          for (final (date, day) in entries)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: _shade(ctx, day.level), borderRadius: BorderRadius.circular(8)),
                child: Text('${date.day}', style: TextStyle(fontWeight: FontWeight.w700, color: day.level > 1 ? Theme.of(ctx).colorScheme.onPrimary : null)),
              ),
              title: Text(intl.DateFormat.EEEE(lang).format(date), style: const TextStyle(fontWeight: FontWeight.w500)),
              subtitle: Text([
                if (day.memorized.isNotEmpty) t.jMemorized(shortRange(t, day.memorized)),
                if (day.reviewed) t.jReviewed,
                if (day.read) t.jRead,
              ].join(' · ')),
            ),
        ]),
      ),
    );
  }
}
