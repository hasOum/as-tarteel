import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../logic/similar.dart';
import '../models/models.dart';
import '../services/quran_text.dart';
import '../state/app_state.dart';
import '../state/prefs.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/gradients.dart';
import '../widgets/more_cards.dart' show openWithState;
import 'home_shell.dart';
import 'similar_test_screen.dart';

enum _Show { mine, due, all }

/// The similar verses library: every group, those in the user's pages, or those of one mushaf [page].
class SimilarScreen extends StatefulWidget {
  const SimilarScreen({super.key, this.page});
  final int? page;
  @override
  State<SimilarScreen> createState() => _SimilarScreenState();
}

class _SimilarScreenState extends State<SimilarScreen> {
  late final Riwayah _r = context.read<AppState>().riwayah;
  late final _library = SimilarLibrary.load(_r);
  late _Show _show = context.read<AppState>().knownPages.isEmpty ? _Show.all : _Show.mine;
  int? _surah;

  void _test(AppState s, List<SimilarGroup> groups) {
    final picked = pickForTest(groups, s.similarStates, s.knownPages.toSet(), s.now, Random());
    if (picked.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).simNothingToTest)));
      return;
    }
    openWithState(context, SimilarTestScreen(groups: groups));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final ar = isArabic(context);
    final theme = Theme.of(context);
    final page = widget.page;
    return Scaffold(
      appBar: AppBar(flexibleSpace: const GradientBar(), title: Text(page == null ? t.simTitle : t.simPageTitle(page))),
      body: GradientBody(
        child: FutureBuilder(
          future: _library,
          builder: (context, snap) {
            if (snap.hasError) return Center(child: Text(t.errorGeneric));
            final lib = snap.data;
            if (lib == null) return const Center(child: CircularProgressIndicator());
            final states = s.similarStates;
            final known = s.knownPages.toSet();
            var list = page != null
                ? lib.onPage(page)
                : switch (_show) {
                    _Show.all => lib.groups,
                    _Show.mine => [for (final g in lib.groups) if (g.pages.any(known.contains)) g],
                    _Show.due => [for (final g in lib.groups) if (states[g.id]?.due(s.now) ?? false) g],
                  };
            if (_surah != null) list = [for (final g in list) if (g.passages.any((p) => p.surah == _surah)) g];
            final head = <Widget>[
              if (page == null) ...[
                GradientCard(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.simIntro(lib.groups.length), style: const TextStyle(color: AppColors.onBlue, height: 1.5)),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => _test(s, lib.groups),
                        icon: const Icon(Icons.quiz_outlined),
                        label: Text(t.simTest),
                      ),
                      const SizedBox(height: 4),
                      Text(t.simTestHint, style: const TextStyle(color: AppColors.onBlueMuted, fontSize: 13)),
                    ]),
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  for (final (v, label) in [(_Show.mine, t.simMine), (_Show.due, t.simDue), (_Show.all, t.simAll)])
                    ChoiceChip(label: Text(label), selected: _show == v, onSelected: (_) => setState(() => _show = v)),
                  DropdownButton<int?>(
                    value: _surah,
                    underline: const SizedBox(),
                    items: [
                      DropdownMenuItem(value: null, child: Text(t.simAnySurah)),
                      for (var n = 1; n <= 114; n++) DropdownMenuItem(value: n, child: Text('$n. ${Quran.surahName(n, arabic: ar)}')),
                    ],
                    onChanged: (v) => setState(() => _surah = v),
                  ),
                ]),
              ],
              if (_r.isNafi)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(t.simNafiNote, style: TextStyle(color: theme.hintColor, fontSize: 13)),
                ),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _surah != null ? t.simNoneFound : (_show == _Show.due ? t.simNoneDue : t.simNoneMine),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.hintColor),
                  ),
                ),
            ];
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              itemCount: head.length + list.length + 1,
              itemBuilder: (_, i) {
                if (i < head.length) return head[i];
                if (i == head.length + list.length) {
                  return Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(t.simSource, style: TextStyle(color: theme.hintColor, fontSize: 12)),
                  );
                }
                final g = list[i - head.length];
                return SimilarGroupCard(key: ValueKey(g.id), riwayah: _r, group: g);
              },
            );
          },
        ),
      ),
    );
  }
}

/// A group: each passage with its place, and how well the user tells them apart.
class SimilarGroupCard extends StatefulWidget {
  const SimilarGroupCard({super.key, required this.riwayah, required this.group, this.rate = true});
  final Riwayah riwayah;
  final SimilarGroup group;
  final bool rate;
  @override
  State<SimilarGroupCard> createState() => _SimilarGroupCardState();
}

class _SimilarGroupCardState extends State<SimilarGroupCard> {
  static const _few = 4;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final theme = Theme.of(context);
    final g = widget.group;
    final state = s.similarState(g.id);
    final shown = _all ? g.passages : g.passages.take(_few).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (i, p) in shown.indexed) ...[
            if (i > 0) const Divider(height: 18),
            PassageView(riwayah: widget.riwayah, passage: p),
          ],
          if (g.passages.length > shown.length)
            TextButton(onPressed: () => setState(() => _all = true), child: Text('${t.simAll} · ${t.simPlaces(g.passages.length)}')),
          if (g.books.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('${t.simCited} ${[for (final b in g.books) similarBooks[b]!].join(' · ')}',
                style: TextStyle(color: theme.hintColor, fontSize: 12)),
          ],
          if (widget.rate) ...[
            const Divider(height: 18),
            Text(t.simHow, style: TextStyle(color: theme.hintColor, fontSize: 13)),
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 4, children: [
              for (final (c, label) in [(PageColor.green, t.simKnow), (PageColor.yellow, t.simSome), (PageColor.red, t.simMix)])
                ChoiceChip(
                  label: Text(label, style: TextStyle(color: state.color == c ? AppColors.onColor(c, theme.brightness) : null)),
                  avatar: CircleAvatar(backgroundColor: AppColors.mark(c), radius: 6),
                  showCheckmark: false,
                  selectedColor: AppColors.of(c, theme.brightness),
                  selected: state.color == c,
                  onSelected: (v) => s.setSimilar(g.id, v ? SimilarState(c, s.now) : const SimilarState()),
                ),
            ]),
          ],
        ]),
      ),
    );
  }
}

/// A passage in the mushaf script, the words that differ on gold, and its place (tap it to open the Mushaf).
class PassageView extends StatelessWidget {
  const PassageView({super.key, required this.riwayah, required this.passage, this.place = true, this.blank = -1});
  final Riwayah riwayah;
  final SimilarPassage passage;
  final bool place; // say where it is
  final int blank; // a run to hide, in a question

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ar = isArabic(context);
    final numbers = {passage.ayahs.first.number, passage.ayahs.last.number}.join('–');
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (place)
        InkWell(
          onTap: () => HomeShell.openMushaf(context, passage.page),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              '${t.simVerse(Quran.surahName(passage.surah, arabic: ar), numbers)} · ${t.pageN(passage.page)} ›',
              style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500, fontSize: 13),
            ),
          ),
        ),
      Text.rich(
        TextSpan(children: [
          for (final (i, r) in passage.runs.indexed) ...[
            if (i > 0) const TextSpan(text: ' '),
            if (i == blank)
              TextSpan(text: ' ........ ', style: TextStyle(color: theme.colorScheme.primary))
            else
              TextSpan(
                text: r.text,
                // In a question, nothing gives the answer away.
                style: r.differs && place ? TextStyle(backgroundColor: AppColors.gold.withValues(alpha: .3)) : null,
              ),
          ],
        ]),
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: QuranText.fontFamily(riwayah),
          fontSize: context.watch<Prefs>().quranScale * 21,
          height: 1.9,
          color: theme.colorScheme.onSurface,
        ),
      ),
    ]);
  }
}
