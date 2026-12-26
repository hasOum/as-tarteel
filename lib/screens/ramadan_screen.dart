import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/models.dart';
import '../models/ramadan.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/gradients.dart';
import '../widgets/more_cards.dart' show ramadanLine;
import 'home_shell.dart';

/// Ramadan mode: the khatmah plan, taraweeh and the fasting log.
class RamadanScreen extends StatelessWidget {
  const RamadanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final r = s.currentRamadan;
    final before = s.ramadan(r.year - 1);
    return Scaffold(
      appBar: AppBar(flexibleSpace: const GradientBar(), title: Text(t.ramadanYear(r.year))),
      body: GradientBody(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 24), children: [
          _header(context, t, s, r),
          _khatmah(context, t, s, r),
          if (r.nightOf(s.now) >= 1) _taraweeh(context, t, s, r),
          if (r.dayOf(s.now) >= 1) _fasting(context, t, s, r),
          if (r.dayOf(s.now) < 1 && _toMakeUp(s, before) > 0)
            _Section(icon: Icons.no_food_outlined, title: t.ramadanYear(before.year), children: [_makeUp(context, t, s, before)]),
        ]),
      ),
    );
  }

  Widget _header(BuildContext context, AppLocalizations t, AppState s, Ramadan r) {
    final f = intl.DateFormat.MMMMEEEEd(isArabic(context) ? 'ar' : 'en');
    final day = r.dayOf(s.now);
    Future<void> move(int by) => s.setRamadan(r, {'start': dateKey(addDays(r.start, by))});
    final calculated = Ramadan.calculatedStart(r.year);
    return GradientCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(ramadanLine(context, t, r, s.now, short: true), style: TextStyle(color: context.palette.onMain, fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(t.rFrom(f.format(r.start), f.format(r.end)), style: TextStyle(color: context.palette.onMainMuted)),
          if (r.isOn(s.now)) ...[const SizedBox(height: 12), GradientProgress(value: day / r.length)],
          Divider(color: context.palette.onMainLine, height: 24),
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${t.rAdjust}: ${intl.DateFormat.MMMd(isArabic(context) ? 'ar' : 'en').format(r.start)}',
                    style: TextStyle(color: context.palette.onMain, fontWeight: FontWeight.w700)),
                Text(t.rAdjustHint, style: TextStyle(color: context.palette.onMainMuted, fontSize: 12)),
              ]),
            ),
            // The announced day is never more than two days from the calculated one.
            IconButton(
              color: context.palette.onMain,
              tooltip: t.rEarlier,
              onPressed: daysBetween(r.start, calculated) >= 2 ? null : () => move(-1),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            IconButton(
              color: context.palette.onMain,
              tooltip: t.rLater,
              onPressed: daysBetween(calculated, r.start) >= 2 ? null : () => move(1),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ]),
          const SizedBox(height: 6),
          Wrap(spacing: 8, children: [
            for (final n in [29, 30])
              ChoiceChip(label: Text(t.rLength(n)), selected: r.length == n, onSelected: (_) => s.setRamadan(r, {'length': n})),
          ]),
        ]),
      ),
    );
  }

  // ---------- khatmah ----------
  Widget _khatmah(BuildContext context, AppLocalizations t, AppState s, Ramadan r) {
    final theme = Theme.of(context);
    final key = s.todayKey;
    final on = r.isOn(s.now);
    final read = r.read;
    final today = r.pages[key] ?? 0;
    final target = r.target(s.now);
    final perDay = (r.totalPages / r.length).ceil();
    final done = read >= r.totalPages;
    return _Section(icon: Icons.menu_book_outlined, title: t.rKhatmah, children: [
      Text(t.rKhatmahGoal, style: TextStyle(color: theme.hintColor)),
      Row(children: [
        IconButton.filledTonal(
          onPressed: r.khatmas > 1 ? () => s.setRamadan(r, {'khatmas': r.khatmas - 1}) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(width: 52, child: Text('${r.khatmas}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700))),
        IconButton.filledTonal(
          onPressed: r.khatmas < Ramadan.maxKhatmas ? () => s.setRamadan(r, {'khatmas': r.khatmas + 1}) : null,
          icon: const Icon(Icons.add),
        ),
        const SizedBox(width: 12),
        if (!on) Expanded(child: Text(t.rPerDay(perDay, (perDay / 5).ceil()))),
      ]),
      if (on || read > 0) ...[
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: (read / r.totalPages).clamp(0, 1), minHeight: 10),
        ),
        const SizedBox(height: 4),
        Text(t.rProgress(read, r.totalPages), style: TextStyle(color: theme.hintColor, fontSize: 13)),
      ],
      if (on && done)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(t.rKhatmahDone, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        ),
      if (on && !done) ...[
        const Divider(height: 24),
        Text(t.rToday(target), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
        Text(t.rPerDay(target, (target / 5).ceil()), style: TextStyle(color: theme.hintColor, fontSize: 13)),
      ],
      if (on) ...[
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: Text(t.rReadToday, style: const TextStyle(fontWeight: FontWeight.w500))),
          IconButton.filledTonal(onPressed: today > 0 ? () => s.setRamadanPages(r, key, today - 1) : null, icon: const Icon(Icons.remove)),
          SizedBox(width: 52, child: Text('$today', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
          IconButton.filledTonal(onPressed: done ? null : () => s.setRamadanPages(r, key, today + 1), icon: const Icon(Icons.add)),
        ]),
        if (today < target)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => s.setRamadanPages(r, key, target),
                icon: const Icon(Icons.check),
                label: Text(t.rAllToday),
              ),
            ),
          ),
        if (!done)
          TextButton.icon(
            onPressed: () => HomeShell.openMushaf(context, Ramadan.pageAfter(read)),
            icon: const Icon(Icons.menu_book_outlined, size: 18),
            label: Text(t.rFromPage(Ramadan.pageAfter(read))),
          ),
      ],
      const SizedBox(height: 4),
      Text(t.rFollows, style: TextStyle(color: theme.hintColor, fontSize: 13)),
    ]);
  }

  // ---------- taraweeh ----------
  Widget _taraweeh(BuildContext context, AppLocalizations t, AppState s, Ramadan r) {
    final theme = Theme.of(context);
    final prayed = [for (var n = 1; n <= r.length; n++) if ((r.taraweeh[dateKey(r.eveningOf(n))] ?? 0) > 0) n];
    return _Section(icon: Icons.nights_stay_outlined, title: t.rTaraweeh, count: t.rNights(prayed.length), children: [
      Text(t.rTaraweehHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
      const SizedBox(height: 10),
      _Days(
        length: r.length,
        builder: (n) {
          final rakaat = r.taraweeh[dateKey(r.eveningOf(n))] ?? 0;
          return _DayCircle(
            number: n,
            label: '${t.rNight(n)}${rakaat > 0 ? ', ${t.rRakaat(rakaat)}' : ''}',
            filled: rakaat > 0,
            below: rakaat > 0 ? '$rakaat' : null,
            current: n == r.nightOf(s.now),
            onTap: n > r.nightOf(s.now) ? null : () => _askRakaat(context, t, s, r, n),
          );
        },
      ),
    ]);
  }

  Future<void> _askRakaat(BuildContext context, AppLocalizations t, AppState s, Ramadan r, int night) async {
    final key = dateKey(r.eveningOf(night));
    final now = r.taraweeh[key] ?? 0;
    final n = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${t.rTaraweeh} · ${t.rNight(night)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
              for (var k = 2; k <= 20; k += 2) ChoiceChip(label: Text('$k'), selected: now == k, onSelected: (_) => Navigator.pop(ctx, k)),
            ]),
            if (now > 0) TextButton(onPressed: () => Navigator.pop(ctx, 0), child: Text(t.rClear)),
          ]),
        ),
      ),
    );
    if (n != null && n != now) await s.setTaraweeh(r, key, n);
  }

  // ---------- fasting ----------
  static int _toMakeUp(AppState s, Ramadan r) =>
      [for (var n = 1; n <= r.length; n++) if (s.fastOn(r, dateKey(r.dateOf(n))) == RamadanFast.later) n].length;

  Widget _fasting(BuildContext context, AppLocalizations t, AppState s, Ramadan r) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fasted = [for (var n = 1; n <= r.length; n++) if (s.fastOn(r, dateKey(r.dateOf(n))) == RamadanFast.fasted) n].length;
    Widget key(Widget mark, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
          mark,
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: theme.hintColor, fontSize: 13)),
        ]);
    Widget dot({Color? fill, required Color line}) => Container(
        width: 14, height: 14, decoration: BoxDecoration(shape: BoxShape.circle, color: fill, border: Border.all(color: line, width: 2)));
    return _Section(icon: Icons.no_food_outlined, title: t.rFasting, count: t.rFastedN(fasted), children: [
      Text(t.rFastingHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
      const SizedBox(height: 10),
      _Days(
        length: r.length,
        builder: (n) {
          final d = r.dateOf(n);
          final f = s.fastOn(r, dateKey(d));
          return _DayCircle(
            number: n,
            label: '${t.rDayOf(n, r.length)}, ${switch (f) { RamadanFast.fasted => t.rFasted, RamadanFast.later => t.rMakeUp, RamadanFast.none => t.rBlank }}',
            filled: f == RamadanFast.fasted,
            outlined: f == RamadanFast.later,
            current: n == r.dayOf(s.now),
            onTap: n > r.dayOf(s.now)
                ? null
                : () => s.setFast(r, dateKey(d), switch (f) {
                      RamadanFast.none => RamadanFast.fasted,
                      RamadanFast.fasted => RamadanFast.later,
                      RamadanFast.later => RamadanFast.none,
                    }),
          );
        },
      ),
      const SizedBox(height: 10),
      Wrap(spacing: 14, runSpacing: 6, children: [
        key(dot(fill: scheme.primary, line: scheme.primary), t.rFasted),
        key(dot(line: AppColors.gold), t.rMakeUp),
        key(dot(line: scheme.outlineVariant), t.rBlank),
      ]),
      if (_toMakeUp(s, r) > 0) ...[const Divider(height: 24), _makeUp(context, t, s, r)],
    ]);
  }

  Widget _makeUp(BuildContext context, AppLocalizations t, AppState s, Ramadan r) {
    final total = _toMakeUp(s, r);
    final made = r.madeUp.clamp(0, total);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t.rMakeUpLeft(total - made), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        if (made < total && r.dayOf(s.now) > r.length)
          FilledButton.icon(
            onPressed: () => s.setRamadan(r, {'madeUp': made + 1}),
            icon: const Icon(Icons.check),
            label: Text(t.rMadeUpOne),
          ),
        if (made > 0) TextButton(onPressed: () => s.setRamadan(r, {'madeUp': made - 1}), child: Text(t.rMadeUpUndo)),
      ]),
    ]);
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.title, required this.children, this.count});
  final IconData icon;
  final String title;
  final String? count;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700))),
            if (count != null)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Text(count!, textAlign: TextAlign.end, style: TextStyle(color: theme.hintColor, fontWeight: FontWeight.w500)),
              ),
          ]),
          const SizedBox(height: 6),
          ...children,
        ]),
      ),
    );
  }
}

/// Days or nights in rows of six.
class _Days extends StatelessWidget {
  const _Days({required this.length, required this.builder});
  final int length;
  final Widget Function(int n) builder;

  @override
  Widget build(BuildContext context) => Column(children: [
        for (var from = 1; from <= length; from += 6)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [for (var n = from; n < from + 6; n++) Expanded(child: n <= length ? Center(child: builder(n)) : const SizedBox())]),
          ),
      ]);
}

class _DayCircle extends StatelessWidget {
  const _DayCircle({
    required this.number,
    required this.label,
    required this.filled,
    required this.onTap,
    this.outlined = false,
    this.current = false,
    this.below,
  });
  final int number;
  final String label;
  final bool filled;
  final bool outlined; // in gold
  final bool current;
  final String? below;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = filled ? scheme.onPrimary : (onTap == null ? Theme.of(context).disabledColor : scheme.onSurface);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: SizedBox.square(
          dimension: 44,
          child: DecoratedBox(decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? scheme.primary : null,
            border: Border.all(
              color: outlined ? AppColors.gold : (current || filled ? scheme.primary : scheme.outlineVariant),
              width: outlined || current ? 2.5 : 1,
            ),
          ),
          child: MediaQuery.withNoTextScaling(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('$number', style: TextStyle(color: color, fontWeight: FontWeight.w700, height: 1.1)),
              if (below != null) Text(below!, style: TextStyle(color: color, fontSize: 10, height: 1.1)),
            ]),
          )),
        ),
      ),
    );
  }
}
