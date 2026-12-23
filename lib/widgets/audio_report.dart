import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/quran_text.dart';
import '../state/app_state.dart';
import 'common.dart';

/// Lets the user say what is wrong with the audio. [playing] is the surah being played, if any, and
/// [seconds] how far into it the user is.
Future<void> showAudioReport(
  BuildContext context, {
  required Reciter reciter,
  required int page,
  required List<int> surahs,
  int? playing,
  int? seconds,
}) async {
  final s = context.read<AppState>();
  final t = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final report = await showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ReportSheet(reciter: reciter, surahs: playing == null ? surahs : [playing]),
  );
  if (report == null) return;
  await s.reportAudio({
    ...report,
    'riwayah': riwayahCode(s.riwayah),
    'reciter': reciter.id,
    'page': page,
    'seconds': seconds,
  });
  messenger.showSnackBar(SnackBar(content: Text(t.reportThanks)));
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.reciter, required this.surahs});
  final Reciter reciter;
  final List<int> surahs;
  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  late int _surah = widget.surahs.first;
  String? _kind;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final ar = isArabic(context);
    final theme = Theme.of(context);
    final kinds = [
      ('riwayah', t.reportRiwayah),
      ('surah', t.reportSurah),
      ('recitation', t.reportRecitation),
      ('playback', t.reportPlayback),
      ('other', t.reportOther),
    ];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(18, 0, 18, MediaQuery.viewInsetsOf(context).bottom + 18),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t.reportAudio, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        Text(
          [ar ? widget.reciter.nameAr : widget.reciter.nameEn, if (widget.surahs.length == 1) Quran.surahName(_surah, arabic: ar)].join(' · '),
          style: TextStyle(color: theme.hintColor),
        ),
        const SizedBox(height: 10),
        if (widget.surahs.length > 1) ...[
          Wrap(spacing: 8, children: [
            for (final n in widget.surahs)
              ChoiceChip(label: Text(Quran.surahName(n, arabic: ar)), selected: n == _surah, onSelected: (_) => setState(() => _surah = n)),
          ]),
          const Divider(),
        ],
        Wrap(spacing: 8, children: [
          for (final (id, label) in kinds)
            ChoiceChip(label: Text(label), selected: id == _kind, onSelected: (_) => setState(() => _kind = id)),
        ]),
        const SizedBox(height: 10),
        TextField(
          controller: _note,
          minLines: 1,
          maxLines: 4,
          maxLength: 500,
          decoration: InputDecoration(labelText: t.reportNote, hintText: t.reportNoteHint),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _kind == null
                ? null
                : () => Navigator.pop(context, <String, dynamic>{'surah': _surah, 'kind': _kind, 'note': _note.text.trim()}),
            child: Text(t.reportSend),
          ),
        ),
      ]),
    );
  }
}
