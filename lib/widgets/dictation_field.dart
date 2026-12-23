import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../services/dictation.dart';
import 'common.dart';

/// A text field that can also be filled by speaking: what is heard is added after the text already there.
class DictationField extends StatefulWidget {
  const DictationField({super.key, required this.controller, this.label, this.hint, this.minLines = 2, this.maxLines = 5, this.autofocus = false});
  final TextEditingController controller;
  final String? label;
  final String? hint;
  final int minLines;
  final int maxLines;
  final bool autofocus;

  @override
  State<DictationField> createState() => _DictationFieldState();
}

class _DictationFieldState extends State<DictationField> {
  bool _listening = false;
  bool _starting = false;
  String? _lang; // follows the app's language until the user switches
  int _session = 0; // words heard for an earlier session are ignored

  @override
  void dispose() {
    _session++;
    if (_listening || _starting) Dictation.instance.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    if (_starting) return;
    final id = ++_session;
    final before = widget.controller.text.trimRight();
    setState(() => _starting = true);
    var last = widget.controller.text;
    final ok = await Dictation.instance.start(
      lang: _lang ??= isArabic(context) ? 'ar' : 'en',
      onText: (heard) {
        // Typing while listening wins: the field is the user's.
        if (!mounted || id != _session || heard.trim().isEmpty || widget.controller.text != last) return;
        last = before.isEmpty ? heard : '$before $heard';
        widget.controller.value = TextEditingValue(text: last, selection: TextSelection.collapsed(offset: last.length));
      },
      onDone: () {
        if (mounted && id == _session) setState(() => _listening = false);
      },
    );
    if (!mounted) {
      if (ok) Dictation.instance.cancel();
      return;
    }
    setState(() {
      _starting = false;
      _listening = ok;
    });
    if (!ok) _unavailable();
  }

  /// A dialog, because a snack bar would be hidden behind the sheet the field is in.
  void _unavailable() {
    final t = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(t.dictationOff),
        content: Text(t.dictationOffHint),
        actions: [FilledButton(onPressed: () => Navigator.pop(dctx), child: Text(t.close))],
      ),
    );
  }

  void _stop() {
    setState(() => _listening = false);
    Dictation.instance.stop();
  }

  Future<void> _switchLang() async {
    _session++;
    setState(() {
      _listening = false;
      _lang = _lang == 'ar' ? 'en' : 'ar';
    });
    await Dictation.instance.cancel();
    if (mounted) await _start();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(
        controller: widget.controller,
        minLines: widget.minLines,
        maxLines: widget.maxLines,
        autofocus: widget.autofocus,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          suffixIcon: IconButton(
            tooltip: _listening ? t.stop : t.dictate,
            icon: Icon(_listening ? Icons.stop_circle : Icons.mic_none, color: theme.colorScheme.primary),
            onPressed: _starting ? null : (_listening ? _stop : _start),
          ),
        ),
      ),
      if (_listening)
        Row(children: [
          Icon(Icons.graphic_eq, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Expanded(child: Text(_lang == 'ar' ? t.listeningArabic : t.listeningEnglish, style: TextStyle(color: theme.hintColor))),
          TextButton(onPressed: _switchLang, child: Text(_lang == 'ar' ? t.switchToEnglish : t.switchToArabic)),
        ]),
    ]);
  }
}
