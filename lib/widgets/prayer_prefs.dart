import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../logic/prayer_times.dart';
import '../models/worship.dart';
import '../services/prayer_times.dart';
import '../state/app_state.dart';
import '../services/adhan_player.dart';
import '../services/notifications.dart';
import '../services/reminder_sync.dart';
import '../state/prefs.dart';
import '../theme.dart';
import 'common.dart';

String hhmm(BuildContext context, DateTime d) => TimeOfDay.fromDateTime(d).format(context);

/// A short name for where the user prays: the nearest listed city, or "My location".
String placeName(AppLocalizations t, PrayerPlace p, {required bool arabic}) =>
    PrayerCity.near(p.lat, p.lng, arabic: arabic) ?? t.myLocation;

/// Chooses where you pray: a city from the list, or this phone's location. Saved with the account
/// (the same setting as in the Worship tab).
Future<void> pickPrayerPlace(BuildContext context) async {
  final t = AppLocalizations.of(context);
  final s = context.read<AppState>();
  final ar = isArabic(context);
  final picked = await showModalBottomSheet<PrayerPlace>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => _PlaceSheet(ar: ar),
  );
  if (picked == null) return;
  final old = s.worship.place;
  await s.setPrayerPlace(PrayerPlace(picked.lat, picked.lng,
      method: old?.method ?? suggestedMethod(picked.lat, picked.lng), hanafi: old?.hanafi ?? false));
  if (context.mounted) {
    await syncReminders(context);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.placeSaved(placeName(t, picked, arabic: ar)))));
    }
  }
}

class _PlaceSheet extends StatefulWidget {
  const _PlaceSheet({required this.ar});
  final bool ar;
  @override
  State<_PlaceSheet> createState() => _PlaceSheetState();
}

class _PlaceSheetState extends State<_PlaceSheet> {
  String _q = '';
  bool _locating = false;
  String? _error;

  Future<void> _locate() async {
    final t = AppLocalizations.of(context);
    setState(() {
      _locating = true;
      _error = null;
    });
    final p = await locateMe();
    if (!mounted) return;
    setState(() => _locating = false);
    if (p == null) {
      setState(() => _error = t.locationFailed);
    } else {
      Navigator.pop(context, p);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final q = _q.trim().toLowerCase();
    final cities = [
      for (final (en, ar, lat, lng) in PrayerCity.all)
        if (q.isEmpty || en.toLowerCase().contains(q) || ar.contains(q)) (widget.ar ? ar : en, PrayerPlace(lat, lng)),
    ];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .8,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(t.prayerPlace, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: FilledButton.icon(
            onPressed: _locating ? null : _locate,
            icon: _locating
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.my_location),
            label: Text(t.useMyLocation),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: t.searchCity, isDense: true),
            onChanged: (v) => setState(() => _q = v),
          ),
        ),
        Expanded(
          child: ListView(children: [
            for (final (name, place) in cities)
              ListTile(
                leading: const Icon(Icons.location_city_outlined),
                title: Text(name),
                onTap: () => Navigator.pop(context, place),
              ),
          ]),
        ),
      ]),
    );
  }
}

/// Today's five prayer times in a row, with the next one marked.
class PrayerTimesRow extends StatelessWidget {
  const PrayerTimesRow({super.key, required this.times, required this.now, this.onDark = false});
  final PrayerTimes times;
  final DateTime now;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final names = prayerNames(t);
    final next = times.next(now)?.key;
    final fg = onDark ? context.palette.onMain : Theme.of(context).colorScheme.onSurface;
    return Row(children: [
      for (final e in times.prayers.entries)
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: e.key == next ? AppColors.gold.withValues(alpha: onDark ? .25 : .18) : null,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(children: [
              Text(names[e.key]!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: e.key == next ? AppColors.gold : fg.withValues(alpha: .75))),
              FittedBox(
                child: Text(hhmm(context, e.value), style: TextStyle(fontWeight: FontWeight.w700, color: fg)),
              ),
            ]),
          ),
        ),
    ]);
  }
}

String _methodName(String key, bool ar) {
  final n = prayerMethodNames[key] ?? prayerMethodNames['mwl']!;
  return ar ? n.$2 : n.$1;
}

/// The "Prayer times" settings: place, calculation, Asr, alerts at prayer time, reminders after the prayer.
class PrayerPrefs extends StatelessWidget {
  const PrayerPrefs({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = context.watch<Prefs>();
    final s = context.watch<AppState>();
    final place = s.worship.place;
    final ar = isArabic(context);
    final theme = Theme.of(context);
    final times = s.prayerTimesOn(DateTime.now());
    Future<void> resync() => syncReminders(context, ask: true);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ListTile(
        title: Text(t.prayerTimesTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(t.prayerTimesHint),
      ),
      ListTile(
        leading: const Icon(Icons.place_outlined),
        title: Text(t.prayerPlace),
        subtitle: Text(place == null ? t.notSet : placeName(t, place, arabic: ar)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => pickPrayerPlace(context),
      ),
      if (times != null) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: PrayerTimesRow(times: times, now: DateTime.now()),
        ),
        ListTile(
          leading: const Icon(Icons.calculate_outlined),
          title: Text(t.prayerMethod),
          subtitle: Text(_methodName(place!.method, ar)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final m = await showDialog<String>(
              context: context,
              builder: (dctx) => SimpleDialog(title: Text(t.prayerMethod), children: [
                for (final e in prayerMethodNames.entries)
                  ListTile(
                    leading: Icon(e.key == place.method ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                    title: Text(ar ? e.value.$2 : e.value.$1),
                    onTap: () => Navigator.pop(dctx, e.key),
                  ),
              ]),
            );
            if (m != null) {
              await s.setPrayerPlace(place.copyWith(method: m));
              if (context.mounted) await resync();
            }
          },
        ),
        SwitchListTile(
          secondary: const Icon(Icons.wb_twilight),
          value: place.hanafi,
          onChanged: (v) async {
            await s.setPrayerPlace(place.copyWith(hanafi: v));
            if (context.mounted) await resync();
          },
          title: Text(t.hanafiAsr),
        ),
        if (Notifications.supported) ...[
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_outlined),
            value: p.prayerAlerts,
            onChanged: (v) async {
              await p.setPrayerAlerts(v);
              if (context.mounted) await resync();
            },
            title: Text(t.prayerAlerts),
            subtitle: Text(t.prayerAlertsHint),
          ),
          const AdhanPrefs(),
          SwitchListTile(
            secondary: const Icon(Icons.schedule),
            value: p.followPrayers,
            onChanged: (v) async {
              await p.setFollowPrayers(v);
              if (context.mounted) await resync();
            },
            title: Text(t.followPrayers),
            subtitle: Text(t.followPrayersHint(p.followOffset)),
          ),
          if (p.followPrayers)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Wrap(spacing: 8, children: [
                for (final m in [5, 10, 15, 20, 30])
                  ChoiceChip(
                    label: Text(t.minutesN(m)),
                    selected: p.followOffset == m,
                    onSelected: (_) async {
                      await p.setFollowOffset(m);
                      if (context.mounted) await resync();
                    },
                  ),
              ]),
            ),
        ] else ...[
          const AdhanPrefs(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(t.prayerAlertsWeb, style: TextStyle(color: theme.hintColor, fontSize: 13)),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(t.prayerTimesNote, style: TextStyle(color: theme.hintColor, fontSize: 12)),
        ),
      ],
    ]);
  }
}

/// The adhan at prayer time: on or off, for which prayers, and buttons to hear it.
class AdhanPrefs extends StatefulWidget {
  const AdhanPrefs({super.key});
  @override
  State<AdhanPrefs> createState() => _AdhanPrefsState();
}

class _AdhanPrefsState extends State<AdhanPrefs> {
  @override
  void dispose() {
    // Leaving the page stops the sample, after this frame because others may be listening.
    if (_sampling) WidgetsBinding.instance.addPostFrameCallback((_) => AdhanPlayer.stop());
    super.dispose();
  }

  bool _sampling = false;

  Future<void> _listen(String sound) async {
    _sampling = true;
    final ok = await AdhanPlayer.play(sound);
    _sampling = AdhanPlayer.playing.value != null;
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = context.watch<Prefs>();
    final names = prayerNames(t);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SwitchListTile(
        secondary: const Icon(Icons.volume_up_outlined),
        value: p.adhan,
        onChanged: (v) async {
          await p.setAdhan(v);
          if (v) await Notifications.requestExactTime();
          if (context.mounted) await syncReminders(context, ask: true);
        },
        title: Text(t.adhan),
        subtitle: Text(Notifications.supported ? t.adhanHint : t.adhanHintWeb),
      ),
      if (p.adhan)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final id in Prefs.allPrayers)
              FilterChip(
                label: Text(names[id]!),
                selected: p.adhanPrayers.contains(id),
                onSelected: (v) async {
                  await p.setAdhanPrayers({...p.adhanPrayers.where((e) => e != id), if (v) id});
                  if (context.mounted) await syncReminders(context);
                },
              ),
          ]),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: ValueListenableBuilder<String?>(
          valueListenable: AdhanPlayer.playing,
          builder: (context, playing, _) => Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (sound, label) in [('adhan', t.adhanListen), ('adhan_fajr', t.adhanListenFajr)])
              OutlinedButton.icon(
                onPressed: () => playing == sound ? AdhanPlayer.stop() : _listen(sound),
                icon: Icon(playing == sound ? Icons.stop : Icons.play_arrow),
                label: Text(playing == sound ? t.adhanStop : label),
              ),
          ]),
        ),
      ),
    ]);
  }
}
