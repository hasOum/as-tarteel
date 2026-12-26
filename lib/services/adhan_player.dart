import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/worship.dart';
import 'prayer_times.dart';

/// Plays the adhan inside the app: to hear it in Settings, and on the web, where it can only sound while
/// the app is open. (On Android the notification plays it: see Notifications.)
class AdhanPlayer {
  static AudioPlayer? _player;

  /// The adhan being played, 'adhan' or 'adhan_fajr' (see [adhanFor]), or null.
  static final playing = ValueNotifier<String?>(null);

  /// Plays to the end. Returns false if it could not be played, for example when the browser wants a tap first.
  static Future<bool> play(String sound) async {
    await stop();
    // A new player each time: one that is still playing can start its old sound again when given another.
    final p = _player = AudioPlayer();
    playing.value = sound;
    try {
      await p.setAsset('assets/adhan/$sound.mp3');
      if (_player == p) await p.play(); // else stopped or replaced while loading
      return true;
    } catch (_) {
      return _player != p;
    } finally {
      if (_player == p) await stop();
    }
  }

  static Future<void> stop() async {
    final p = _player;
    _player = null;
    playing.value = null;
    await p?.dispose();
  }
}

/// The recording for a prayer. Fajr has its own, with "prayer is better than sleep".
String adhanFor(String prayer) => prayer == 'fajr' ? 'adhan_fajr' : 'adhan';

/// The prayer whose time began less than two minutes before [now], among [on], or null.
/// Two minutes, because browsers may wake a page in the background only once a minute.
String? adhanDue(PrayerPlace? place, Set<String> on, DateTime now) {
  if (place == null) return null;
  for (final e in prayerTimes(place, now).entries) {
    final since = now.difference(e.value);
    if (on.contains(e.key) && !since.isNegative && since < const Duration(minutes: 2)) return e.key;
  }
  return null;
}
