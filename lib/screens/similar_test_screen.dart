import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../logic/similar.dart';
import '../services/quran_text.dart';
import '../state/app_state.dart';
import '../state/prefs.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/gradients.dart';
import 'similar_screen.dart';

/// A short round of questions on the similar verses. No score to beat: what is mixed up simply comes back tomorrow.
class SimilarTestScreen extends StatefulWidget {
  const SimilarTestScreen({super.key, required this.groups, this.random});
  final List<SimilarGroup> groups;
  final Random? random;
  @override
  State<SimilarTestScreen> createState() => _SimilarTestScreenState();
}

class _SimilarTestScreenState extends State<SimilarTestScreen> {
  late final Random _random = widget.random ?? Random();
  late List<SimilarQuestion> _questions;
  int _at = 0;
  int? _picked; // the option tapped; for a recall question, -1 once the places are shown
  int _toReview = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    final s = context.read<AppState>();
    _questions = [
      for (final g in pickForTest(widget.groups, s.similarStates, s.knownPages.toSet(), s.now, _random)) ?similarQuestion(g, _random),
    ];
    _at = 0;
    _picked = null;
    _toReview = 0;
  }

  void _answer(bool knew) {
    final s = context.read<AppState>();
    final id = _questions[_at].group.id;
    if (!knew) _toReview++;
    s.setSimilar(id, s.similarState(id).after(knew: knew, now: s.now));
  }

  void _next() => setState(() {
        _at++;
        _picked = null;
      });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(flexibleSpace: const GradientBar(), title: Text(t.simTest)),
      body: GradientBody(child: _at < _questions.length ? _question(context, t, _questions[_at]) : _done(context, t)),
    );
  }

  Widget _question(BuildContext context, AppLocalizations t, SimilarQuestion q) {
    final r = context.read<AppState>().riwayah;
    final theme = Theme.of(context);
    final ar = isArabic(context);
    final answered = _picked != null;
    final right = _picked == q.answer;
    return ListView(key: ValueKey(_at), padding: const EdgeInsets.all(16), children: [
      Text(t.simQn(_at + 1, _questions.length), style: TextStyle(color: theme.hintColor, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text(
        switch (q.kind) {
          QuestionKind.complete => t.simQComplete,
          QuestionKind.surah => t.simQSurah,
          QuestionKind.recall => t.simQRecall,
        },
        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (q.kind == QuestionKind.complete)
              Text(t.simVerse(Quran.surahName(q.passage.surah, arabic: ar), {q.passage.ayahs.first.number, q.passage.ayahs.last.number}.join('–')),
                  style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w700)),
            PassageView(riwayah: r, passage: q.passage, place: false, blank: answered ? -1 : q.blank),
          ]),
        ),
      ),
      if (q.kind == QuestionKind.recall && !answered)
        FilledButton(onPressed: () => setState(() => _picked = -1), child: Text(t.simShow)),
      for (final (i, o) in q.options.indexed)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: answered && i == q.answer ? theme.colorScheme.secondaryContainer : theme.cardTheme.color,
              disabledForegroundColor: theme.colorScheme.onSurface,
              foregroundColor: theme.colorScheme.onSurface,
              side: answered && i == q.answer ? BorderSide(color: theme.colorScheme.primary, width: 2) : null,
            ),
            onPressed: answered
                ? null
                : () {
                    setState(() => _picked = i);
                    _answer(i == q.answer);
                  },
            child: Row(children: [
              Expanded(
                child: q.kind == QuestionKind.surah
                    ? Text(Quran.surahName(int.parse(o), arabic: ar), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))
                    : Text(o,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(fontFamily: QuranText.fontFamily(r), fontSize: context.watch<Prefs>().quranScale * 21, height: 1.8)),
              ),
              if (answered && i == q.answer) Icon(Icons.check_circle, color: theme.colorScheme.primary),
            ]),
          ),
        ),
      if (answered) ...[
        const SizedBox(height: 8),
        if (q.kind != QuestionKind.recall)
          Text(right ? t.simRight : t.simWrong, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        SimilarGroupCard(riwayah: r, group: q.group, rate: false),
        const SizedBox(height: 8),
        if (q.kind == QuestionKind.recall)
          Row(children: [
            for (final (knew, label) in [(false, t.simNotYet), (true, t.simKnew)]) ...[
              if (knew) const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: knew ? null : filledStyle(theme.colorScheme.secondaryContainer, foreground: theme.colorScheme.onSecondaryContainer),
                  onPressed: () {
                    _answer(knew);
                    _next();
                  },
                  child: Text(label),
                ),
              ),
            ],
          ])
        else
          FilledButton(onPressed: _next, child: Text(t.next)),
      ],
    ]);
  }

  Widget _done(BuildContext context, AppLocalizations t) => ListView(padding: const EdgeInsets.all(16), children: [
        GradientCard(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Icon(Icons.auto_awesome, color: context.palette.onMain, size: 40),
              const SizedBox(height: 10),
              Text(_questions.isEmpty ? t.simNothingToTest : t.simDoneTitle,
                  textAlign: TextAlign.center, style: TextStyle(color: context.palette.onMain, fontSize: 20, fontWeight: FontWeight.w700)),
              if (_questions.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(t.simDoneBody(_toReview), textAlign: TextAlign.center, style: TextStyle(color: context.palette.onMainMuted)),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 10),
        if (_questions.isNotEmpty) OutlinedButton(onPressed: () => setState(_start), child: Text(t.simAgain)),
        const SizedBox(height: 8),
        FilledButton(onPressed: () => Navigator.pop(context), child: Text(t.close)),
      ]);
}
