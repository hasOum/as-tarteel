import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../logic/prayer_times.dart';
import '../services/notifications.dart';
import '../services/reminder_sync.dart';
import '../state/prefs.dart';
import '../theme.dart';
import 'common.dart';

String prayerMethodName(AppLocalizations t, PrayerMethod m) => switch (m) {
      PrayerMethod.mwl => t.methodMwl,
      PrayerMethod.morocco => t.methodMorocco,
      PrayerMethod.egypt => t.methodEgypt,
      PrayerMethod.makkah => t.methodMakkah,
      PrayerMethod.karachi => t.methodKarachi,
      PrayerMethod.isna => t.methodIsna,
      PrayerMethod.france => t.methodFrance,
      PrayerMethod.gulf => t.methodGulf,
      PrayerMethod.algeria => t.methodAlgeria,
      PrayerMethod.tunisia => t.methodTunisia,
    };

/// The calculation usually used in a city's country (by its position), so most people need not choose.
PrayerMethod suggestedMethod(double lat, double lng) {
  if (lat > 27 && lat < 36 && lng > -13.5 && lng < -1) return PrayerMethod.morocco;
  if (lat > 19 && lat < 37.5 && lng >= -1 && lng < 8.6) return PrayerMethod.algeria;
  if (lat > 30 && lat < 37.6 && lng >= 8.6 && lng < 11.6) return PrayerMethod.tunisia;
  if (lat > 22 && lat < 31.7 && lng > 24.7 && lng < 36) return PrayerMethod.egypt;
  if (lat > 16 && lat < 32 && lng > 34.5 && lng < 50.5) return PrayerMethod.makkah;
  if (lat > 22 && lat < 30.5 && lng >= 50.5 && lng < 60) return PrayerMethod.gulf;
  if (lat > 41 && lat < 51.2 && lng > -5 && lng < 9.6) return PrayerMethod.france;
  if (lat > 15 && lng < -50) return PrayerMethod.isna;
  if (lat > 5 && lat < 37 && lng > 60 && lng < 93) return PrayerMethod.karachi;
  return PrayerMethod.mwl;
}

String hhmm(BuildContext context, DateTime d) => TimeOfDay.fromDateTime(d).format(context);

/// Chooses where you pray: a city from the list, or this phone's location.
Future<void> pickPrayerPlace(BuildContext context) async {
  final t = AppLocalizations.of(context);
  final prefs = context.read<Prefs>();
  final ar = isArabic(context);
  final picked = await showModalBottomSheet<PrayerPlace>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => _PlaceSheet(ar: ar),
  );
  if (picked == null) return;
  await prefs.setPlace(picked);
  await prefs.setPrayerMethod(suggestedMethod(picked.lat, picked.lng));
  if (context.mounted) {
    await syncReminders(context);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.placeSaved(picked.name))));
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
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        throw Exception('denied');
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 20)),
      );
      if (!mounted) return;
      Navigator.pop(context, PrayerPlace(t.myLocation, double.parse(pos.latitude.toStringAsFixed(3)), double.parse(pos.longitude.toStringAsFixed(3))));
    } catch (_) {
      if (mounted) setState(() => _error = t.locationFailed);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final q = _q.trim().toLowerCase();
    final cities = [
      for (final (en, ar, lat, lng) in PrayerPlace.cities)
        if (q.isEmpty || en.toLowerCase().contains(q) || ar.contains(q)) PrayerPlace(widget.ar ? ar : en, lat, lng),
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
            for (final c in cities)
              ListTile(
                leading: const Icon(Icons.location_city_outlined),
                title: Text(c.name),
                onTap: () => Navigator.pop(context, c),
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
    final fg = onDark ? Colors.white : Theme.of(context).colorScheme.onSurface;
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

/// The "Prayer times" settings: place, calculation, Asr, alerts at prayer time, reminders after the prayer.
class PrayerPrefs extends StatelessWidget {
  const PrayerPrefs({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = context.watch<Prefs>();
    final theme = Theme.of(context);
    final times = p.prayerTimes(DateTime.now());
    Future<void> resync() => syncReminders(context, ask: true);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ListTile(
        title: Text(t.prayerTimesTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(t.prayerTimesHint),
      ),
      ListTile(
        leading: const Icon(Icons.place_outlined),
        title: Text(t.prayerPlace),
        subtitle: Text(p.place?.name ?? t.notSet),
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
          subtitle: Text(prayerMethodName(t, p.prayerMethod)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final m = await showDialog<PrayerMethod>(
              context: context,
              builder: (dctx) => SimpleDialog(title: Text(t.prayerMethod), children: [
                for (final m in PrayerMethod.values)
                  ListTile(
                    leading: Icon(m == p.prayerMethod ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                    title: Text(prayerMethodName(t, m)),
                    onTap: () => Navigator.pop(dctx, m),
                  ),
              ]),
            );
            if (m != null) {
              await p.setPrayerMethod(m);
              if (context.mounted) await resync();
            }
          },
        ),
        SwitchListTile(
          secondary: const Icon(Icons.wb_twilight),
          value: p.hanafiAsr,
          onChanged: (v) async {
            await p.setHanafiAsr(v);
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
        ] else
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(t.prayerAlertsWeb, style: TextStyle(color: theme.hintColor, fontSize: 13)),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(t.prayerTimesNote, style: TextStyle(color: theme.hintColor, fontSize: 12)),
        ),
      ],
    ]);
  }
}
