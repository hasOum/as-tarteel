import 'quran_meta.dart';

/// Helpers over the generated Madinah-mushaf metadata (604 pages, Hafs).
class Quran {
  static const int pageCount = 604;

  static int juzOfPage(int page) => kPages[page - 1][0];

  static int startPageOfSurah(int surah) => kSurahs[surah - 1][4] as int;
  static int endPageOfSurah(int surah) => kSurahs[surah - 1][5] as int;
  static int ayahCount(int surah) => kSurahs[surah - 1][3] as int;

  static String surahName(int surah, {required bool arabic}) =>
      (arabic ? kSurahs[surah - 1][1] : kSurahs[surah - 1][2]) as String;

  /// Surah numbers that appear on [page], in order.
  static List<int> surahsOnPage(int page) {
    final p = kPages[page - 1];
    return [for (var s = p[1]; s <= p[3]; s++) s];
  }

  static String pageLabel(int page, {required bool arabic}) =>
      surahsOnPage(page).map((s) => surahName(s, arabic: arabic)).join(arabic ? '، ' : ', ');

  /// All pages covered by the given surahs, sorted.
  static List<int> pagesOfSurahs(Iterable<int> surahs) {
    final set = <int>{};
    for (final s in surahs) {
      for (var p = startPageOfSurah(s); p <= endPageOfSurah(s); p++) {
        set.add(p);
      }
    }
    return set.toList()..sort();
  }

  /// First and last global ayah ids (1..6236) on a page.
  static (int, int) ayahIdsOnPage(int page) => (kPages[page - 1][5], kPages[page - 1][6]);
}
