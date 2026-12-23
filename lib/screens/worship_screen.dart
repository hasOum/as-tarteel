import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/models.dart';
import '../models/worship.dart';
import '../services/prayer_times.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/gradients.dart';
import '../widgets/more_cards.dart';
import '../widgets/worship_common.dart';
import 'dua_screen.dart';
import 'worship_choose_screen.dart';
import 'worship_stats_screen.dart';

/// The Worship tab: Tracking (tick the day) and Statistics.
class WorshipScreen extends StatelessWidget {
  const WorshipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Material(
            color: theme.colorScheme.surface,
            child: TabBar(
              labelColor: theme.colorScheme.primary,
              indicatorColor: AppColors.gold,
              indicatorWeight: 3,
              labelStyle: const TextStyle(fontFamily: 'Plex', fontWeight: FontWeight.w700, fontSize: 16),
              tabs: [
                Tab(text: t.wTracking),
                Tab(text: t.wStats),
              ],
            ),
          ),
          const Expanded(child: TabBarView(children: [WorshipTracking(), WorshipStatsView()])),
        ],
      ),
    );
  }
}

class WorshipTracking extends StatefulWidget {
  const WorshipTracking({super.key});
  @override
  State<WorshipTracking> createState() => _WorshipTrackingState();
}

class _WorshipTrackingState extends State<WorshipTracking> with AutomaticKeepAliveClientMixin {
  /// Days before today being shown (0 = today).
  int _back = 0;

  @override
  bool get wantKeepAlive => true;

  void _openChoose(AppState s) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider.value(value: s, child: const WorshipChooseScreen()),
    ),
  );

  Future<void> _locate(AppState s) async {
    final t = AppLocalizations.of(context);
    final p = await locateMe();
    if (!mounted) return;
    if (p == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.wLocationFailed)));
    } else {
      await s.setWorship(s.worship.copyWith(place: p));
    }
  }

  Future<void> _addOwn(AppState s) async {
    final t = AppLocalizations.of(context);
    final c = TextEditingController();
    final n = await showDialog<String>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(t.wAddOwn),
        content: TextField(
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: t.wOwnHint),
          onSubmitted: (v) => Navigator.pop(dctx, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dctx), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(dctx, c.text), child: Text(t.add)),
        ],
      ),
    );
    c.dispose();
    if (n != null && n.trim().isNotEmpty) await s.setWorship(s.worship.add(n.trim()));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final w = s.worship;
    final date = addDays(s.now, -_back);
    final key = dateKey(date);
    final log = s.worshipLog(key);
    final excused = w.excused(key);
    final groups = <WorshipGroup, List<WorshipItem>>{};
    for (final i in w.tracked) {
      (groups[i.group] ??= []).add(i);
    }
    void tick(WorshipItem i) => s.setWorshipTick(key, i.id, !log.has(i.id));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        _header(context, t, s, date),
        if (_back > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(t.wPastDay, style: TextStyle(color: Theme.of(context).hintColor)),
                ),
                TextButton(onPressed: () => setState(() => _back = 0), child: Text(t.wBackToToday)),
              ],
            ),
          ),
        const RamadanCard(),
        if (w.tracked.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(t.wNothing, style: const TextStyle(fontSize: 16)),
            ),
          ),

        Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: const Icon(Icons.edit_note, color: AppColors.gold),
            title: Text(t.duaJournal, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(t.duaJournalSub),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => DuaScreen.open(context),
          ),
        ),
        for (final g in WorshipGroup.values)
          if (g == WorshipGroup.custom || groups[g] != null) ...[
            _groupHeader(context, t, s, g, groups[g] ?? const [], log, date, excused),
            if (g == WorshipGroup.prayers)
              _prayers(context, t, s, groups[g]!, log, date, excused, tick)
            else
              for (final i in groups[g] ?? const <WorshipItem>[])
                _ItemCard(
                  icon: worshipItemIcon(i),
                  title: worshipItemName(t, i),
                  subtitle: i.group == WorshipGroup.fasting ? fastDayName(t, Worship.fastDay(date)) : worshipItemSub(t, i),
                  value: log.has(i.id),
                  paused: excused && i.pausedByExcuse,
                  pausedLabel: t.wExcused,
                  onTap: () => tick(i),
                ),
          ],

        const SizedBox(height: 12),
        _weights(context, t, s),
        _excuse(context, t, s, key),
      ],
    );
  }

  // ---------- header: the day, its progress and the week ----------
  Widget _header(BuildContext context, AppLocalizations t, AppState s, DateTime date) {
    final ar = isArabic(context);
    final lang = ar ? 'ar' : 'en';
    final w = s.worship;
    final score = w.score(date, s.worshipLog(dateKey(date)));
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex; // 0 = Sunday
    final weekStart = addDays(date, -((date.weekday % 7 - first) % 7));
    final today = dayOnly(s.now);
    return GradientCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _back == 0 ? '${t.today} · ${intl.DateFormat.EEEE(lang).format(date)}' : intl.DateFormat.EEEE(lang).format(date),
                        style: const TextStyle(color: AppColors.onBlue, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        intl.DateFormat.yMMMMd(lang).format(date),
                        style: const TextStyle(color: AppColors.onBlue, fontSize: 20, fontWeight: FontWeight.w700),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.calendar_month_outlined, size: 15, color: AppColors.onBlueMuted),
                          const SizedBox(width: 4),
                          Text(hijriText(t, date), style: const TextStyle(color: AppColors.onBlueMuted)),
                        ],
                      ),
                    ],
                  ),
                ),
                ScoreRing(
                  value: score ?? 0,
                  size: 64,
                  stroke: 6,
                  child: Text(
                    score == null ? '–' : pct(score),
                    style: const TextStyle(color: AppColors.onBlue, fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ],
            ),
            const Divider(color: AppColors.onBlueLine, height: 22),
            Row(
              children: [
                _weekArrow(Icons.chevron_left, t.wPrevWeek, _back + 7 <= 89 ? () => setState(() => _back += 7) : null),
                for (var i = 0; i < 7; i++) Expanded(child: _weekDay(context, s, addDays(weekStart, i), today, date, lang)),
                _weekArrow(Icons.chevron_right, t.wNextWeek, _back > 0 ? () => setState(() => _back = (_back - 7).clamp(0, 89)) : null),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _weekArrow(IconData icon, String tip, VoidCallback? onTap) => SizedBox(
    width: 28,
    child: IconButton(
      padding: EdgeInsets.zero,
      tooltip: tip,
      color: AppColors.onBlue,
      disabledColor: AppColors.onBlueLine,
      onPressed: onTap,
      icon: Icon(icon),
    ),
  );

  Widget _weekDay(BuildContext context, AppState s, DateTime d, DateTime today, DateTime selected, String lang) {
    final future = d.isAfter(today);
    final key = dateKey(d);
    final sel = d == dayOnly(selected);
    final excused = s.worship.excused(key);
    final log = s.worshipLog(key);
    final score = log.done.isEmpty ? null : s.worship.score(d, log);
    final fast = Worship.fastDay(d) != null;
    final c = future ? AppColors.onBlueFaint : (sel ? AppColors.onBlue : AppColors.onBlueMuted);
    return InkResponse(
      onTap: future ? null : () => setState(() => _back = daysBetween(d, today)),
      child: Column(
        children: [
          Text(
            shortWeekday(d, lang),
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: TextStyle(color: c, fontSize: 12, fontWeight: sel ? FontWeight.w700 : null),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 26,
            width: 32,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                excused
                    ? const Icon(Icons.nightlight_round, color: AppColors.onBlueFaint, size: 20)
                    : ScoreRing(
                        value: score ?? 0,
                        size: 24,
                        stroke: 3,
                        color: AppColors.gold,
                        track: AppColors.onBlueTrack,
                        child: (score ?? 0) >= 1 ? const Icon(Icons.check, size: 13, color: AppColors.onBlue) : null,
                      ),
                if (fast)
                  PositionedDirectional(
                    top: -4,
                    end: -2,
                    child: Icon(Icons.brightness_3, size: 11, color: future ? AppColors.onBlueFaint : AppColors.onBlue),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${d.day}',
            style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(height: 2),
          Container(
            height: 3,
            width: 18,
            decoration: BoxDecoration(color: sel ? AppColors.onBlue : Colors.transparent, borderRadius: BorderRadius.circular(2)),
          ),
        ],
      ),
    );
  }

  // ---------- sections ----------
  Widget _groupHeader(
    BuildContext context,
    AppLocalizations t,
    AppState s,
    WorshipGroup g,
    List<WorshipItem> items,
    WorshipLog log,
    DateTime date,
    bool excused,
  ) {
    final counted = items.where((i) => !(excused && i.pausedByExcuse)).toList();
    final fast = Worship.fastDay(date);
    return SectionHeader(
      worshipGroupName(t, g),
      count: counted.length > 1 ? '${log.count(counted)}/${counted.length}' : null,
      extra: [
        if (g == WorshipGroup.fasting && fast != null && !excused)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: .18), borderRadius: BorderRadius.circular(99)),
            child: Text(
              fastDayName(t, fast),
              style: const TextStyle(color: Color(0xFF8A6D10), fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
        if (g == WorshipGroup.custom) ...[
          IconButton.filled(
            style: IconButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: const Color(0xFF141C2B)),
            tooltip: t.wAddOwn,
            onPressed: () => _addOwn(s),
            icon: const Icon(Icons.add),
          ),
          IconButton(tooltip: t.wChoose, onPressed: () => _openChoose(s), icon: const Icon(Icons.tune)),
        ],
      ],
    );
  }

  Widget _prayers(
    BuildContext context,
    AppLocalizations t,
    AppState s,
    List<WorshipItem> items,
    WorshipLog log,
    DateTime date,
    bool excused,
    void Function(WorshipItem) tick,
  ) {
    final place = s.worship.place;
    final times = place == null ? null : prayerTimes(place, date);
    final hm = intl.DateFormat.Hm(isArabic(context) ? 'ar' : 'en');
    return Column(
      children: [
        Row(
          children: [
            for (final (n, i) in items.indexed)
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(start: n == 0 ? 0 : 6),
                  child: _PrayerTile(
                    label: worshipItemName(t, i),
                    icon: worshipItemIcon(i),
                    time: times?[i.id] == null ? null : hm.format(times![i.id]!),
                    value: log.has(i.id),
                    paused: excused,
                    onTap: () => tick(i),
                  ),
                ),
              ),
          ],
        ),
        if (excused)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                const Icon(Icons.nightlight_round, size: 16, color: AppColors.gold),
                const SizedBox(width: 6),
                Text(t.wExcused, style: TextStyle(color: Theme.of(context).hintColor)),
              ],
            ),
          ),
        if (place == null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(onPressed: () => _locate(s), icon: const Icon(Icons.schedule, size: 18), label: Text(t.wShowTimes)),
          ),
      ],
    );
  }

  Widget _weights(BuildContext context, AppLocalizations t, AppState s) {
    final w = s.worship.weights;
    final total = w.values.fold(0, (a, b) => a + b);
    final theme = Theme.of(context);
    return Card(
      child: ExpansionTile(
        shape: const Border(),
        leading: const Icon(Icons.percent, color: AppColors.gold),
        title: Text(t.wHowCounted, style: const TextStyle(fontWeight: FontWeight.w700)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.wWeightsHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in WorshipCategory.values)
                Chip(
                  label: Text(
                    '${worshipCategoryName(t, c)}  ${total == 0 ? 0 : (w[c]! * 100 / total).round()}%',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: () => _editWeights(context, t, s),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(t.wEdit),
          ),
        ],
      ),
    );
  }

  Future<void> _editWeights(BuildContext context, AppLocalizations t, AppState s) async {
    var w = Map<WorshipCategory, int>.from(s.worship.weights);
    final saved = await showDialog<Map<WorshipCategory, int>>(
      context: context,
      builder: (dctx) => StatefulBuilder(
        builder: (dctx, set) {
          final total = w.values.fold(0, (a, b) => a + b);
          return AlertDialog(
            title: Text(t.wHowCounted),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final c in WorshipCategory.values) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(worshipCategoryName(t, c), style: const TextStyle(fontWeight: FontWeight.w500)),
                        ),
                        Text('${total == 0 ? 0 : (w[c]! * 100 / total).round()}%', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    Slider(value: w[c]!.toDouble(), min: 0, max: 100, divisions: 20, onChanged: (v) => set(() => w[c] = v.round())),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => set(() => w = Map.of(Worship.defaultWeights)), child: Text(t.wReset)),
              TextButton(onPressed: () => Navigator.pop(dctx), child: Text(t.cancel)),
              FilledButton(onPressed: () => Navigator.pop(dctx, w), child: Text(t.save)),
            ],
          );
        },
      ),
    );
    if (saved != null) await s.setWorship(s.worship.copyWith(weights: saved));
  }

  Widget _excuse(BuildContext context, AppLocalizations t, AppState s, String key) {
    final w = s.worship;
    final on = w.excused(key);
    final range = w.excuses.where((r) => r.covers(key)).firstOrNull;
    final lang = isArabic(context) ? 'ar' : 'en';
    return Card(
      child: SwitchListTile(
        secondary: const Icon(Icons.nightlight_round, color: AppColors.gold),
        title: Text(t.wExcuse, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
          on && range != null
              ? '${t.wExcuseSince(intl.DateFormat.MMMMd(lang).format(parseDateKey(range.from)))} · ${t.wExcuseSub}'
              : t.wExcuseSub,
        ),
        value: on,
        onChanged: (v) => s.setWorship(w.setExcuse(key, v)),
      ),
    );
  }
}

/// One prayer: name, icon and time; filled green once prayed.
class _PrayerTile extends StatelessWidget {
  const _PrayerTile({
    required this.label,
    required this.icon,
    required this.time,
    required this.value,
    required this.paused,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final String? time;
  final bool value;
  final bool paused;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final fg = value ? theme.colorScheme.onPrimary : (paused ? theme.disabledColor : theme.colorScheme.onSurface);
    return Semantics(
      button: true,
      checked: value,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: value ? theme.colorScheme.primary : (dark ? const Color(0xFF161C31) : Colors.white),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: value ? theme.colorScheme.primary : (dark ? const Color(0xFF2A3352) : const Color(0xFFDFE4F5))),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: paused ? null : onTap,
          child: Ink(
            decoration: BoxDecoration(gradient: value ? AppGradients.shade(theme.colorScheme.primary) : null),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Icon(
                  value ? Icons.check_circle : icon,
                  color: value ? theme.colorScheme.onPrimary : (paused ? theme.disabledColor : AppColors.gold),
                  size: 26,
                ),
                const SizedBox(height: 6),
                Text(
                  time ?? ' ',
                  style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One tickable item: icon, title, optional subtitle, and a round tick.
class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onTap,
    this.paused = false,
    this.pausedLabel,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final bool paused;
  final String? pausedLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        checked: value,
        child: InkWell(
          onTap: paused ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: paused ? theme.disabledColor : AppColors.gold, size: 26),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: paused ? theme.disabledColor : null),
                      ),
                      if (paused && pausedLabel != null)
                        Text(pausedLabel!, style: TextStyle(color: theme.hintColor, fontSize: 13))
                      else if (subtitle != null)
                        Text(subtitle!, style: TextStyle(color: theme.hintColor, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (!paused) TickCircle(value: value),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
