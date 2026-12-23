import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;

import '../data/quran.dart';
import '../models/models.dart';
import '../services/quran_text.dart';
import 'smart_review.dart' show reviewAfter;

/// Similar verses (mutashabihat): passages whose wording is close enough to mix up. Which verses go together, and
/// which words differ, come from assets/quran/similar.json (built by tools/similar/build.py from published books);
/// the text is always the app's own mushaf text.

/// The books a group is cited from, as they are named in Arabic.
const similarBooks = {
  'durra': 'درة التنزيل، للخطيب الإسكافي',
  'burhan': 'البرهان في متشابه القرآن، للكرماني',
  'milak': 'ملاك التأويل، لابن الزبير الغرناطي',
  'kashf-al-maani': 'كشف المعاني، لابن جماعة',
};

/// The words of a verse without its number, split as tools/similar/build.py splits them.
List<String> ayahWords(String text) => text.substring(0, text.lastIndexOf('\u00a0')).trim().split(RegExp('[ \u00a0]+'));

/// A run of words of a passage: [differs] marks the wording that sets it apart from the similar ones.
typedef SimilarRun = ({String text, bool differs});

/// Where similar words appear: one verse, or two in a riwayah that divides them.
class SimilarPassage {
  SimilarPassage(this.ayahs, this._parts, {required this.oneSurah});
  final List<Ayah> ayahs;
  final List<(List<(int, int)>, List<(int, int)>)> _parts; // for each verse: the words shown, those that differ

  /// These words are in no other surah.
  final bool oneSurah;

  int get surah => ayahs.first.surah;
  int get page => ayahs.first.page;

  /// The passage in order, with "…" where words are left out.
  late final List<SimilarRun> runs = _build();

  List<SimilarRun> _build() {
    final out = <SimilarRun>[];
    void add(String w, bool d) {
      if (out.isNotEmpty && out.last.differs == d) {
        out.last = (text: '${out.last.text} $w', differs: d);
      } else {
        out.add((text: w, differs: d));
      }
    }

    bool within(List<(int, int)> rs, int i) => rs.any((r) => i >= r.$1 && i <= r.$2);
    for (final (n, a) in ayahs.indexed) {
      final words = ayahWords(a.text);
      final (show, diff) = _parts[n];
      for (var i = 0; i < words.length; i++) {
        if (within(show, i)) {
          add(words[i], within(diff, i));
        } else if (out.isEmpty || !out.last.text.endsWith('…')) {
          add('…', false);
        }
      }
    }
    return out;
  }

  String get text => runs.map((r) => r.text).join(' ');

  /// The wordings that differ, in order.
  List<String> get differing => [for (final r in runs) if (r.differs) r.text];
}

class SimilarGroup {
  const SimilarGroup(this.id, this.books, this.passages);
  final String id;
  final List<String> books;
  final List<SimilarPassage> passages;

  Set<int> get pages => {for (final p in passages) p.page};
}

class SimilarLibrary {
  SimilarLibrary(this.groups);
  final List<SimilarGroup> groups; // in mushaf order

  static final Map<Riwayah, Future<SimilarLibrary>> _loaded = {};

  static Future<SimilarLibrary> load(Riwayah r) => _loaded[r] ??= _load(r);

  static Future<SimilarLibrary> _load(Riwayah r) async {
    final byId = {for (final a in await QuranText.all(r)) a.id: a};
    final raw = jsonDecode(await rootBundle.loadString('assets/quran/similar.json')) as Map<String, dynamic>;
    List<(int, int)> ranges(Object? v) => [for (final x in v as List) ((x as List)[0] as int, x[1] as int)];
    final groups = [
      for (final g in (raw['groups'] as List).cast<Map<String, dynamic>>())
        SimilarGroup(g['id'] as String, (g['src'] as List).cast<String>(), [
          for (final m in g[riwayahCode(r)[0]] as List)
            SimilarPassage(
              [for (final p in (m as List)[0] as List) byId[(p as List)[0]]!],
              [for (final p in m[0] as List) (ranges((p as List)[1]), ranges(p[2]))],
              oneSurah: m[1] == 1,
            ),
        ]..sort((a, b) => a.ayahs.first.id.compareTo(b.ayahs.first.id))),
    ]..sort((a, b) => a.passages.first.ayahs.first.id.compareTo(b.passages.first.ayahs.first.id));
    return SimilarLibrary(groups);
  }

  /// Groups with a passage on [page].
  List<SimilarGroup> onPage(int page) => [for (final g in groups) if (g.pages.contains(page)) g];
}

/// How well a group is known, with the same colours as the pages, and when that was last said.
class SimilarState {
  const SimilarState([this.color = PageColor.none, this.at]);
  final PageColor color;
  final DateTime? at;

  factory SimilarState.fromMap(Object? m) => m is! Map
      ? const SimilarState()
      : SimilarState(colorFromCode(m['c'] as String?), m['at'] is int ? DateTime.fromMillisecondsSinceEpoch(m['at'] as int) : null);
  Map<String, dynamic> toMap() => {'c': colorCode(color), 'at': at?.millisecondsSinceEpoch};

  /// Comes back like a page of the same colour: red after 1 day, yellow after 3, green after 7.
  bool due(DateTime now) => color != PageColor.none && at != null && daysBetween(at!, now) >= reviewAfter(color);

  /// After an answer: knowing it moves it one step up, mixing it up brings it back tomorrow.
  SimilarState after({required bool knew, required DateTime now}) => SimilarState(
      !knew ? PageColor.red : (color == PageColor.red ? PageColor.yellow : PageColor.green), now);
}

enum QuestionKind {
  complete, // which words complete the verse
  surah, // which surah are these words in
  recall, // where are these words: think, then look
}

class SimilarQuestion {
  const SimilarQuestion(this.kind, this.group, this.passage, {this.options = const [], this.answer = 0, this.blank = -1});
  final QuestionKind kind;
  final SimilarGroup group;
  final SimilarPassage passage;
  final List<String> options; // wordings, or surah numbers
  final int answer; // index in [options]
  final int blank; // the index in passage.runs that is hidden
}

/// Letters only, to tell whether two wordings are the same whatever their pause marks.
String _letters(String s) => s.replaceAll(RegExp('[\u06d6-\u06dc\u06de\u06e9 \u00a0]'), '');

/// A question on [g], or null if it has fewer than two passages.
SimilarQuestion? similarQuestion(SimilarGroup g, Random random) {
  if (g.passages.length < 2) return null;
  final order = [...g.passages]..shuffle(random);
  final out = <SimilarQuestion>[];
  for (final p in order) {
    // Complete the verse: another passage offers its own words at the same place.
    final mine = p.differing;
    for (var k = 0; k < mine.length; k++) {
      final others = {
        for (final o in order)
          if (o != p && o.differing.length == mine.length && _letters(o.differing[k]) != _letters(mine[k]))
            _letters(o.differing[k]): o.differing[k],
      }.values.where((w) => w.split(' ').length <= 8).take(3);
      if (others.isEmpty || mine[k].split(' ').length > 8) continue;
      final options = [mine[k], ...others]..shuffle(random);
      var seen = -1;
      final blank = p.runs.indexWhere((r) => r.differs && ++seen == k);
      out.add(SimilarQuestion(QuestionKind.complete, g, p, options: options, answer: options.indexOf(mine[k]), blank: blank));
      break;
    }
    // Which surah: only for words found in a single surah.
    final surahs = {for (final o in order) o.surah}..remove(p.surah);
    if (p.oneSurah && surahs.isNotEmpty) {
      final options = ['${p.surah}', for (final s in surahs.take(3)) '$s']..shuffle(random);
      out.add(SimilarQuestion(QuestionKind.surah, g, p, options: options, answer: options.indexOf('${p.surah}')));
    }
    if (out.isNotEmpty) break;
  }
  if (out.isEmpty) return SimilarQuestion(QuestionKind.recall, g, order.first);
  return out[random.nextInt(out.length)];
}

/// The groups to test: those whose turn has come (weakest first), then new ones from [pages], or from everywhere
/// when nothing is memorized yet. Groups known well and not due are left out.
List<SimilarGroup> pickForTest(List<SimilarGroup> groups, Map<String, SimilarState> states, Set<int> pages, DateTime now, Random random,
    {int count = 10}) {
  SimilarState of(SimilarGroup g) => states[g.id] ?? const SimilarState();
  int rank(PageColor c) => switch (c) { PageColor.red => 0, PageColor.yellow => 1, _ => 2 };
  final due = [for (final g in groups) if (of(g).due(now)) g]
    ..sort((a, b) {
      final r = rank(of(a).color).compareTo(rank(of(b).color));
      return r != 0 ? r : of(a).at!.compareTo(of(b).at!);
    });
  final fresh = [for (final g in groups) if (of(g).color == PageColor.none) g]..shuffle(random);
  // First the groups the user has fully memorized, then those they have met once.
  final known = pages.isEmpty ? fresh : [
    for (final g in fresh) if (pages.containsAll(g.pages)) g,
    for (final g in fresh) if (!pages.containsAll(g.pages) && g.pages.any(pages.contains)) g,
  ];
  return [...due, ...known].take(count).toList();
}
