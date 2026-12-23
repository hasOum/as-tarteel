import 'package:speech_to_text/speech_to_text.dart';

/// Turns speech into text with the phone's or browser's own speech recognition. The app gets the words
/// only: no sound is recorded or kept. Tests replace [instance].
class Dictation {
  static Dictation instance = Dictation();

  final _speech = SpeechToText();
  void Function()? _onDone;

  void _finish() {
    final f = _onDone;
    _onDone = null;
    f?.call();
  }

  /// Starts listening in [lang] ('ar' or 'en'). [onText] gets everything heard so far, again and again as it
  /// gets clearer; [onDone] is called once, when listening ends. Returns false when dictation isn't available
  /// here or the microphone isn't allowed.
  Future<bool> start({required String lang, required void Function(String) onText, required void Function() onDone}) async {
    try {
      if (_onDone != null) await cancel();
      final ready = await _speech.initialize(
        onStatus: (s) {
          if (s == SpeechToText.doneStatus) _finish();
        },
        onError: (e) {
          if (e.permanent) _finish();
        },
      );
      if (!ready) return false;
      final locale = await _locale(lang);
      _onDone = onDone;
      await _speech.listen(
        onResult: (r) => onText(r.recognizedWords),
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          cancelOnError: true,
          localeId: locale,
          listenFor: const Duration(minutes: 2),
          pauseFor: const Duration(seconds: 6),
        ),
      );
      return true;
    } catch (_) {
      _onDone = null;
      return false;
    }
  }

  /// Stops listening. The last words still arrive.
  Future<void> stop() => _speech.stop();

  /// Stops listening and drops what is still to come.
  Future<void> cancel() async {
    _onDone = null;
    await _speech.cancel();
  }

  /// The device's own name for [lang]: notes are in standard Arabic, so Saudi Arabic is preferred to dialects.
  Future<String> _locale(String lang) async {
    final wanted = lang == 'ar' ? 'ar-SA' : 'en-US';
    final ids = [for (final l in await _speech.locales()) l.localeId];
    String norm(String id) => id.replaceAll('_', '-').toLowerCase();
    for (final id in ids) {
      if (norm(id) == wanted.toLowerCase()) return id;
    }
    for (final id in ids) {
      if (norm(id).split('-').first == lang) return id;
    }
    return wanted;
  }
}
