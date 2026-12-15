import 'quran_meta.dart';

enum Riwayah { hafs, warsh }

Riwayah riwayahFromCode(String? c) => c == 'warsh' ? Riwayah.warsh : Riwayah.hafs;
String riwayahCode(Riwayah r) => r == Riwayah.warsh ? 'warsh' : 'hafs';

/// Helpers over the generated Madinah-mushaf metadata (604 pages) for each riwayah.
class Quran {
  static const int pageCount = 604;

  static List<List<int>> _surahs(Riwayah r) => r == Riwayah.warsh ? kWarshSurahs : kHafsSurahs;
  static List<List<int>> _pages(Riwayah r) => r == Riwayah.warsh ? kWarshPages : kHafsPages;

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
