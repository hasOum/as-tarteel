import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/models.dart';
import '../models/worship.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

String worshipGroupName(AppLocalizations t, WorshipGroup g) => switch (g) {
  WorshipGroup.prayers => t.wGroupPrayers,
  WorshipGroup.sunnah => t.wGroupSunnah,
  WorshipGroup.fasting => t.wGroupFasting,
  WorshipGroup.adhkar => t.wGroupAdhkar,
  WorshipGroup.quran => t.wGroupQuran,
  WorshipGroup.charity => t.wGroupCharity,
  WorshipGroup.custom => t.wGroupCustom,
};

IconData worshipGroupIcon(WorshipGroup g) => switch (g) {
  WorshipGroup.prayers => Icons.mosque,
  WorshipGroup.sunnah => Icons.nights_stay_outlined,
  WorshipGroup.fasting => Icons.no_food_outlined,
  WorshipGroup.adhkar => Icons.auto_awesome_outlined,
  WorshipGroup.quran => Icons.menu_book_outlined,
  WorshipGroup.charity => Icons.volunteer_activism_outlined,
  WorshipGroup.custom => Icons.star_outline,
};

String worshipItemName(AppLocalizations t, WorshipItem i) => switch (i.id) {
  'fajr' => t.wFajr,
  'dhuhr' => t.wDhuhr,
  'asr' => t.wAsr,
  'maghrib' => t.wMaghrib,
  'isha' => t.wIsha,
  'rawatib' => t.wRawatib,
  'duha' => t.wDuha,
  'qiyam' => t.wQiyam,
  'witr' => t.wWitr,
  'fast' => t.wFast,
  'adhkarMorning' => t.wAdhkarMorning,
  'adhkarEvening' => t.wAdhkarEvening,
  'adhkarSleep' => t.wAdhkarSleep,
  'adhkarAfterPrayer' => t.wAdhkarAfterPrayer,
  'quranReading' => t.wQuranReading,
  'charity' => t.wCharity,
  _ => i.name ?? i.id,
};

/// The Worship tab: tick daily prayers, fasting, adhkar, Quran reading, charity and your own items.
class WorshipScreen extends StatefulWidget {
  const WorshipScreen({super.key});
  @override
  State<WorshipScreen> createState() => _WorshipScreenState();
}

class _WorshipScreenState extends State<WorshipScreen> {
  /// Days before today being shown (0 = today).
  int _back = 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final ar = isArabic(context);
    final theme = Theme.of(context);
    final date = addDays(s.now, -_back);
    final key = dateKey(date);
    final log = s.worshipLog(key);
    final items = s.worship.tracked;
    final done = log.count(items);
    final groups = <WorshipGroup, List<WorshipItem>>{};
    for (final i in items) {
      (groups[i.group] ??= []).add(i);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // ---------- header ----------
        Card(
          color: AppColors.deep,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: t.wPrevDay,
                      color: Colors.white,
                      onPressed: _back < 89 ? () => setState(() => _back++) : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            _back == 0 ? t.today : intl.DateFormat.EEEE(ar ? 'ar' : 'en').format(date),
                            style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            intl.DateFormat.yMMMMd(ar ? 'ar' : 'en').format(date),
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: t.wNextDay,
                      color: Colors.white,
                      disabledColor: Colors.white24,
                      onPressed: _back > 0 ? () => setState(() => _back--) : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                if (items.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: done / items.length,
                            minHeight: 8,
                            color: AppColors.gold,
                            backgroundColor: Colors.white24,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          done == items.length ? t.wAllDone : t.tasksDone(done, items.length),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                if (_back > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(t.wPastDay, style: const TextStyle(color: Colors.white70)),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(foregroundColor: AppColors.gold),
                          onPressed: () => setState(() => _back = 0),
                          child: Text(t.wBackToToday),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),

        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider.value(value: s, child: const WorshipChooseScreen()),
              ),
            ),
            icon: const Icon(Icons.tune, size: 18),
            label: Text(t.wChoose),
          ),
        ),

        if (items.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(t.wNothing, style: const TextStyle(fontSize: 16)),
            ),
          ),

        // ---------- one card per group (the five prayers as a row of ticks) ----------
        for (final MapEntry(key: g, value: list) in groups.entries)
          if (list.length == 1 && g != WorshipGroup.prayers)
            // A group with one item: one compact row.
            Card(
              child: CheckboxListTile(
                contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 12),
                value: log.has(list.single.id),
                onChanged: (v) => s.setWorshipTick(key, list.single.id, v ?? false),
                secondary: Icon(worshipGroupIcon(g), color: AppColors.gold),
                title: Text(worshipItemName(t, list.single), style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: worshipGroupName(t, g) == worshipItemName(t, list.single) ? null : Text(worshipGroupName(t, g)),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(worshipGroupIcon(g), color: AppColors.gold),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(worshipGroupName(t, g), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                        ),
                        if (list.length > 1)
                          Text(
                            '${log.count(list)}/${list.length}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: log.count(list) == list.length ? AppColors.green : theme.hintColor,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (g == WorshipGroup.prayers)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, bottom: 8),
                        child: Row(
                          children: [
                            for (final i in list)
                              Expanded(
                                child: _PrayerTick(
                                  label: worshipItemName(t, i),
                                  value: log.has(i.id),
                                  onTap: () => s.setWorshipTick(key, i.id, !log.has(i.id)),
                                ),
                              ),
                          ],
                        ),
                      )
                    else
                      for (final i in list)
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: log.has(i.id),
                          onChanged: (v) => s.setWorshipTick(key, i.id, v ?? false),
                          title: Text(worshipItemName(t, i), style: const TextStyle(fontWeight: FontWeight.w500)),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                  ],
                ),
              ),
            ),

        // ---------- streak and week ----------
        if (items.isNotEmpty) _week(context, t, s, ar),
      ],
    );
  }

  Widget _week(BuildContext context, AppLocalizations t, AppState s, bool ar) {
    final theme = Theme.of(context);
    final wd = intl.DateFormat.E(ar ? 'ar' : 'en');
    final items = s.worship.tracked;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.streakTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${s.worshipStreak} ',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: theme.colorScheme.primary),
                  ),
                  TextSpan(
                    text: t.daysInARow,
                    style: TextStyle(color: theme.hintColor),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 6; i >= 0; i--)
                  Builder(
                    builder: (_) {
                      final date = addDays(s.now, -i);
                      final n = s.worshipLog(dateKey(date)).count(items);
                      final frac = n / items.length;
                      final c = frac >= 1
                          ? AppColors.green
                          : frac > 0
                          ? AppColors.yellow
                          : (i == 0 ? AppColors.gold : theme.colorScheme.outline);
                      return Expanded(
                        child: InkResponse(
                          onTap: () => setState(() => _back = i),
                          child: Column(
                            children: [
                              SizedBox(
                                width: 30,
                                height: 30,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    CircularProgressIndicator(
                                      value: frac,
                                      strokeWidth: 4,
                                      color: c,
                                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                    ),
                                    if (frac >= 1) Icon(Icons.check, size: 16, color: c),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                wd.format(date),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: i == _back ? theme.colorScheme.primary : theme.hintColor,
                                  fontWeight: i == _back ? FontWeight.w700 : null,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.clip,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(t.wStreakHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

/// A big round tick with the prayer's name under it.
class _PrayerTick extends StatelessWidget {
  const _PrayerTick({required this.label, required this.value, required this.onTap});
  final String label;
  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Semantics(
      checked: value,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 30,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: value ? AppColors.green : Colors.transparent,
                border: Border.all(color: value ? AppColors.green : primary, width: 2),
              ),
              child: value ? const Icon(Icons.check, color: Colors.white) : null,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

/// Choose which items to track, and add, rename or delete your own.
class WorshipChooseScreen extends StatefulWidget {
  const WorshipChooseScreen({super.key});
  @override
  State<WorshipChooseScreen> createState() => _WorshipChooseScreenState();
}

class _WorshipChooseScreenState extends State<WorshipChooseScreen> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _add(AppState s) {
    final n = _name.text.trim();
    if (n.isEmpty) return;
    s.setWorship(s.worship.add(n));
    _name.clear();
  }

  Future<void> _rename(BuildContext context, AppState s, WorshipItem i) async {
    final t = AppLocalizations.of(context);
    final c = TextEditingController(text: i.name);
    final n = await showDialog<String>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(t.wRename),
        content: TextField(controller: c, autofocus: true, onSubmitted: (v) => Navigator.pop(dctx, v)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dctx), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(dctx, c.text), child: Text(t.save)),
        ],
      ),
    );
    c.dispose();
    if (n != null && n.trim().isNotEmpty) s.setWorship(s.worship.rename(i.id, n.trim()));
  }

  Future<void> _delete(BuildContext context, AppState s, WorshipItem i) async {
    final t = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        content: Text(t.wDeleteConfirm(i.name ?? '')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dctx, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(dctx, true), child: Text(t.delete)),
        ],
      ),
    );
    if (ok == true) s.setWorship(s.worship.remove(i.id));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final w = s.worship;
    final theme = Theme.of(context);
    final groups = <WorshipGroup, List<WorshipItem>>{};
    for (final i in w.all) {
      (groups[i.group] ??= []).add(i);
    }
    return Scaffold(
      appBar: AppBar(title: Text(t.wChoose)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(t.wChooseHint, style: TextStyle(color: theme.hintColor)),
          const SizedBox(height: 8),
          for (final MapEntry(key: g, value: list) in groups.entries)
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(worshipGroupIcon(g), color: AppColors.gold),
                        const SizedBox(width: 8),
                        Text(worshipGroupName(t, g), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    for (final i in list)
                      Row(
                        children: [
                          Expanded(
                            child: SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              value: w.on.contains(i.id),
                              onChanged: (v) => s.setWorship(w.toggle(i.id, v)),
                              title: Text(worshipItemName(t, i)),
                            ),
                          ),
                          if (i.custom) ...[
                            IconButton(tooltip: t.wRename, icon: const Icon(Icons.edit_outlined), onPressed: () => _rename(context, s, i)),
                            IconButton(tooltip: t.delete, icon: const Icon(Icons.delete_outline), onPressed: () => _delete(context, s, i)),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(worshipGroupIcon(WorshipGroup.custom), color: AppColors.gold),
                      const SizedBox(width: 8),
                      Text(t.wAddOwn, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _name,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(hintText: t.wOwnHint),
                          onSubmitted: (_) => _add(s),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(onPressed: () => _add(s), child: Text(t.add)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
