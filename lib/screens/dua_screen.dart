import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/journal.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/dictation_field.dart';
import '../widgets/gradients.dart';

enum _Show { all, asking, answered }

/// The private dua journal: write a dua, find it again, and note when it was answered.
class DuaScreen extends StatefulWidget {
  const DuaScreen({super.key});

  static Future<void> open(BuildContext context) {
    final s = context.read<AppState>();
    return Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: s, child: const DuaScreen())));
  }

  @override
  State<DuaScreen> createState() => _DuaScreenState();
}

class _DuaScreenState extends State<DuaScreen> {
  _Show _show = _Show.all;

  Future<void> _write([Dua? old]) async {
    final s = context.read<AppState>();
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      isDismissible: false, // a tap outside must not lose what was written
      enableDrag: false,
      builder: (_) => _DuaSheet(text: old?.text),
    );
    if (text == null || text.trim().isEmpty) return;
    final now = DateTime.now();
    await s.saveDua(old?.withText(text.trim()) ?? Dua(id: '${now.microsecondsSinceEpoch}', text: text.trim(), at: now));
  }

  void _delete(Dua d) {
    final t = AppLocalizations.of(context);
    final s = context.read<AppState>();
    s.deleteDua(d.id);
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(t.duaDeleted),
        persist: false,
        action: SnackBarAction(label: t.undo, onPressed: () => s.saveDua(d)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final all = s.duas;
    final list = [
      for (final d in all)
        if (_show == _Show.all || d.answered == (_show == _Show.answered)) d,
    ];
    return Scaffold(
      appBar: AppBar(flexibleSpace: const GradientBar(), title: Text(t.duaJournal)),
      body: GradientBody(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          GradientCard(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.lock_outline, color: AppColors.onBlue, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t.duaPrivate, style: const TextStyle(color: AppColors.onBlue, height: 1.5))),
                ]),
                const SizedBox(height: 12),
                FilledButton.icon(onPressed: _write, icon: const Icon(Icons.edit_outlined), label: Text(t.duaWrite)),
              ]),
            ),
          ),
          if (all.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Wrap(spacing: 8, children: [
                for (final (v, label) in [(_Show.all, t.filterAll), (_Show.asking, t.duaAsking), (_Show.answered, t.duaAnswered)])
                  ChoiceChip(label: Text(label), selected: _show == v, onSelected: (_) => setState(() => _show = v)),
              ]),
            ),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.all(28),
              child: Text(all.isEmpty ? t.duaEmpty : t.duaNoneHere, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor)),
            ),
          for (final d in list) _card(t, s, d),
        ]),
      ),
    );
  }

  Widget _card(AppLocalizations t, AppState s, Dua d) {
    final theme = Theme.of(context);
    final date = intl.DateFormat.yMMMd(isArabic(context) ? 'ar' : 'en');
    // The dua keeps its own direction, whatever the app's language.
    final rtl = intl.Bidi.detectRtlDirectionality(d.text);
    return Card(
      key: ValueKey(d.id),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 6, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 10),
            child: Text(d.text, textDirection: rtl ? TextDirection.rtl : TextDirection.ltr, style: const TextStyle(fontSize: 16, height: 1.7)),
          ),
          const SizedBox(height: 4),
          Row(children: [
            Expanded(child: Text(date.format(d.at), style: TextStyle(color: theme.hintColor, fontSize: 13))),
            IconButton(tooltip: t.duaEdit, icon: const Icon(Icons.edit_outlined, size: 20), onPressed: () => _write(d)),
            IconButton(tooltip: t.delete, icon: const Icon(Icons.delete_outline, size: 20), onPressed: () => _delete(d)),
          ]),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilterChip(
              label: Text(d.answered ? t.duaAnsweredOn(date.format(d.answeredAt!)) : t.duaMarkAnswered),
              selected: d.answered,
              onSelected: (v) => s.saveDua(d.withAnswered(v ? DateTime.now() : null)),
            ),
          ),
        ]),
      ),
    );
  }
}

class _DuaSheet extends StatefulWidget {
  const _DuaSheet({this.text});
  final String? text;
  @override
  State<_DuaSheet> createState() => _DuaSheetState();
}

class _DuaSheetState extends State<_DuaSheet> {
  late final _text = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.viewInsetsOf(context).bottom + 18),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.text == null ? t.duaWrite : t.duaEdit, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        DictationField(controller: _text, hint: t.duaHint, minLines: 4, maxLines: 10, autofocus: true),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel))),
          const SizedBox(width: 10),
          Expanded(child: FilledButton(onPressed: () => Navigator.pop(context, _text.text), child: Text(t.save))),
        ]),
      ]),
    );
  }
}
