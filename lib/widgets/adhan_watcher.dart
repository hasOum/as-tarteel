import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/models.dart';
import '../services/adhan_player.dart';
import '../services/reminder_sync.dart';
import '../state/app_state.dart';
import '../state/prefs.dart';

/// On the web, plays the adhan when a prayer time begins while the app is open, with a button to stop it.
/// Does nothing on phones, where a notification plays it.
class AdhanWatcher extends StatefulWidget {
  const AdhanWatcher({super.key, required this.child});
  final Widget child;
  @override
  State<AdhanWatcher> createState() => _AdhanWatcherState();
}

class _AdhanWatcherState extends State<AdhanWatcher> {
  Timer? _timer;
  String? _last;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) _timer = Timer.periodic(const Duration(seconds: 10), (_) => _check());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    final prefs = context.read<Prefs>();
    if (!prefs.adhan) return;
    final now = DateTime.now();
    final prayer = adhanDue(context.read<AppState>().worship.place, prefs.adhanPrayers, now);
    if (prayer == null || _last == '${dateKey(now)} $prayer') return;
    _last = '${dateKey(now)} $prayer';
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final shown = messenger.showSnackBar(SnackBar(
      content: Text(t.prayerAlertTitle(prayerNames(t)[prayer]!)),
      duration: const Duration(minutes: 5),
      action: SnackBarAction(label: t.adhanStop, onPressed: AdhanPlayer.stop),
    ));
    // If the browser didn't let it play, the message stays long enough to be read.
    if (!await AdhanPlayer.play(adhanFor(prayer))) await Future<void>.delayed(const Duration(seconds: 20));
    try {
      shown.close();
    } catch (_) {} // already closed
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
