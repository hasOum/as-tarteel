import 'quran_meta.dart';

enum Riwayah {
  hafs,
  warsh,
  qalun;

  /// Warsh and Qalun both transmit from Nafi' of Madinah: the King Fahd Complex mushafs share
  /// the same verse count and page layout, and their audio is by whole surah.
  bool get isNafi => this != hafs;
}

/// How a portion of the Quran is chosen and described.
enum Unit { surah, juz, hizb, pages }

Unit unitFromCode(String? c) => Unit.values.firstWhere((u) => u.name == c, orElse: () => Unit.surah);

Riwayah riwayahFromCode(String? c) => Riwayah.values.firstWhere((r) => r.name == c, orElse: () => Riwayah.hafs);
String riwayahCode(Riwayah r) => r.name;

/// Helpers over the generated Madinah-mushaf metadata (604 pages) for each riwayah.
class Quran {
  static const int pageCount = 604;

  static List<List<int>> _surahs(Riwayah r) => r.isNafi ? kNafiSurahs : kHafsSurahs;
  static List<List<int>> _pages(Riwayah r) => r.isNafi ? kNafiPages : kHafsPages;

  static int juzOfPage(Riwayah r, int page) => _pages(r)[page - 1][0];
  static int ayahCount(Riwayah r, int surah) => _surahs(r)[surah - 1][0];
  static int startPage(Riwayah r, int surah) => _surahs(r)[surah - 1][1];
  static int endPage(Riwayah r, int surah) => _surahs(r)[surah - 1][2];

  static String surahName(int surah, {required bool arabic}) => kSurahNames[surah - 1][arabic ? 0 : 1];

  /// Surah numbers that appear on [page], in order.
  static List<int> surahsOnPage(Riwayah r, int page) {
    final p = _pages(r)[page - 1];
    return [for (var s = p[1]; s <= p[2]; s++) s];
  }

  static String pageLabel(Riwayah r, int page, {required bool arabic}) =>
      surahsOnPage(r, page).map((s) => surahName(s, arabic: arabic)).join(arabic ? '، ' : ', ');

  /// All pages covered by the given surahs, sorted.
  static List<int> pagesOfSurahs(Riwayah r, Iterable<int> surahs) {
    final set = <int>{};
    for (final s in surahs) {
      for (var p = startPage(r, s); p <= endPage(r, s); p++) {
        set.add(p);
      }
    }
    return set.toList()..sort();
  }

  static List<int> pagesOfJuz(Riwayah r, int juz) => [
        for (var p = 1; p <= pageCount; p++)
          if (juzOfPage(r, p) == juz) p,
      ];

  static List<int> pagesOfHizb(int hizb) {
    final from = kHizbStartPages[hizb - 1];
    final to = hizb == 60 ? pageCount : kHizbStartPages[hizb] - 1;
    return [for (var p = from; p <= (to < from ? from : to); p++) p];
  }

  /// The groups (surahs, juz, hizb or single pages) of a unit, in mushaf order: (number, pages).
  static List<(int, List<int>)> groups(Riwayah r, Unit u) => switch (u) {
        Unit.surah => [for (var s = 1; s <= 114; s++) (s, pagesOfSurahs(r, [s]))],
        Unit.juz => [for (var j = 1; j <= 30; j++) (j, pagesOfJuz(r, j))],
        Unit.hizb => [for (var h = 1; h <= 60; h++) (h, pagesOfHizb(h))],
        Unit.pages => [for (var p = 1; p <= pageCount; p++) (p, [p])],
      };

  /// Selected [pages] in memorization order, by groups of [u]: mushaf order, or the last group first
  /// (pages in reading order within each group).
  static List<int> orderByGroups(Riwayah r, Unit u, Set<int> pages, {required bool fromEnd}) {
    final gs = groups(r, u).where((g) => g.$2.any(pages.contains)).toList();
    final ordered = fromEnd ? gs.reversed : gs;
    final seen = <int>{};
    return [
      for (final g in ordered)
        for (final p in g.$2)
          if (pages.contains(p) && seen.add(p)) p,
    ];
  }

  /// Pages of [surahs] in memorization order: mushaf order, or starting from the last surah
  /// (the usual way to memorize Juz 'Amma), pages in reading order within each surah.
  static List<int> orderedPages(Riwayah r, Iterable<int> surahs, {required bool fromEnd, Set<int> exclude = const {}}) {
    final list = surahs.toList()..sort();
    final ordered = fromEnd ? list.reversed : list;
    final seen = <int>{...exclude};
    final out = <int>[];
    for (final s in ordered) {
      for (var p = startPage(r, s); p <= endPage(r, s); p++) {
        if (seen.add(p)) out.add(p);
      }
    }
    return out;
  }
}
