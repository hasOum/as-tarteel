import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/worship.dart';
import '../services/prayer_times.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/worship_common.dart';

/// Names of the calculation methods (English, Arabic).
const _methodNames = <String, (String, String)>{
  'mwl': ('Muslim World League', 'رابطة العالم الإسلامي'),
  'morocco': ('Morocco (Habous)', 'المغرب (وزارة الأوقاف)'),
  'algerian': ('Algeria', 'الجزائر'),
  'tunisia': ('Tunisia', 'تونس'),
  'egyptian': ('Egypt', 'مصر'),
  'ummAlQura': ('Umm al-Qura, Makkah', 'أم القرى، مكة'),
  'dubai': ('UAE', 'الإمارات'),
  'kuwait': ('Kuwait', 'الكويت'),
  'qatar': ('Qatar', 'قطر'),
  'jordan': ('Jordan', 'الأردن'),
  'turkiye': ('Türkiye (Diyanet)', 'تركيا'),
  'karachi': ('Karachi', 'كراتشي'),
  'france': ('France (UOIF)', 'فرنسا'),
  'northAmerica': ('North America (ISNA)', 'أمريكا الشمالية'),
  'moonsighting': ('Moonsighting Committee (UK, North America)', 'لجنة رؤية الهلال'),
  'singapore': ('Singapore, Malaysia', 'سنغافورة وماليزيا'),
};

/// Choose which items to track, add or remove your own, and set prayer times.
class WorshipChooseScreen extends StatefulWidget {
  const WorshipChooseScreen({super.key});
  @override
  State<WorshipChooseScreen> createState() => _WorshipChooseScreenState();
}

class _WorshipChooseScreenState extends State<WorshipChooseScreen> {
  final _name = TextEditingController();
  bool _locating = false;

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

  Future<void> _locate(AppState s) async {
    final t = AppLocalizations.of(context);
    setState(() => _locating = true);
    final old = s.worship.place;
    final p = await locateMe(method: old?.method ?? 'mwl', hanafi: old?.hanafi ?? false);
    if (!mounted) return;
    setState(() => _locating = false);
    if (p == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.wLocationFailed)));
    } else {
      await s.setWorship(s.worship.copyWith(place: p));
    }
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
    final ar = isArabic(context);
    final groups = <WorshipGroup, List<WorshipItem>>{};
    for (final i in w.all) {
      (groups[i.group] ??= []).add(i);
    }
    Widget title(IconData icon, String text) => Row(
      children: [
        Icon(icon, color: AppColors.gold),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: Text(t.wChoose)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(t.wChooseHint, style: TextStyle(color: theme.hintColor)),
          const SizedBox(height: 8),

          // ---------- prayer times ----------
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title(Icons.schedule, t.wPrayerTimes),
                  const SizedBox(height: 4),
                  Text(t.wPrayerTimesHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
                  const SizedBox(height: 8),
                  if (w.place != null) ...[
                    DropdownButtonFormField<String>(
                      initialValue: _methodNames.containsKey(w.place!.method) ? w.place!.method : 'mwl',
                      isExpanded: true,
                      decoration: InputDecoration(labelText: t.wMethod),
                      items: [
                        for (final e in _methodNames.entries)
                          DropdownMenuItem(
                            value: e.key,
                            child: Text(ar ? e.value.$2 : e.value.$1, overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      onChanged: (v) => s.setWorship(w.copyWith(place: w.place!.copyWith(method: v))),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(t.wHanafiAsr),
                      value: w.place!.hanafi,
                      onChanged: (v) => s.setWorship(w.copyWith(place: w.place!.copyWith(hanafi: v))),
                    ),
                  ],
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _locating ? null : () => _locate(s),
                        icon: _locating
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.my_location, size: 18),
                        label: Text(w.place == null ? t.wShowTimes : t.wUpdateLocation),
                      ),
                      if (w.place != null)
                        TextButton(onPressed: () => s.setWorship(w.copyWith(clearPlace: true)), child: Text(t.wHideTimes)),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ---------- what to track ----------
          for (final MapEntry(key: g, value: list) in groups.entries)
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title(worshipCategoryIcon(categoryOf(g)), worshipGroupName(t, g)),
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

          // ---------- add your own ----------
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title(Icons.add_circle_outline, t.wAddOwn),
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
