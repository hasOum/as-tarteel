import 'dart:convert';
import 'dart:io';

import 'package:as_tarteel/data/quran.dart';
import 'package:as_tarteel/models/models.dart';
import 'package:as_tarteel/services/quran_text.dart';
import 'package:as_tarteel/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const q = Riwayah.qalun;

  for (final r in Riwayah.values) {
    test('bundled ${r.name} text matches the page and verse tables', () {
      final rows = (jsonDecode(File('assets/quran/${riwayahCode(r)}.json').readAsStringSync()) as List).cast<List>();
      final count = <int, int>{};
      final first = <int, int>{};
      final pages = <int>{};
      for (final a in rows) {
        final surah = a[0] as int;
        count[surah] = (count[surah] ?? 0) + 1;
        expect(a[1], count[surah], reason: 'verse order in surah $surah');
        first.putIfAbsent(surah, () => a[2] as int);
        pages.add(a[2] as int);
        expect(Quran.surahsOnPage(r, a[2] as int), contains(surah));
      }
      for (var s = 1; s <= 114; s++) {
        expect(count[s], Quran.ayahCount(r, s), reason: 'verse count of surah $s');
        expect(first[s], Quran.startPage(r, s), reason: 'start page of surah $s');
      }
      expect(pages.length, Quran.pageCount);
    });
  }

  test('a Qalun plan is saved and loaded as Qalun; unknown codes fall back to Hafs', () {
    final plan = Plan(riwayah: q, start: DateTime(2026, 12, 22), reviewPages: const [604], newPages: const [1]);
    expect(Plan.fromMap(plan.toMap()).riwayah, q);
    expect(riwayahFromCode('warsh'), Riwayah.warsh);
    expect(riwayahFromCode('other'), Riwayah.hafs);
    expect(riwayahFromCode(null), Riwayah.hafs);
  });

  test('page colours and notes are kept apart for each riwayah', () {
    expect([for (final r in Riwayah.values) AppState.pageId(r, 5)], ['5', 'w5', 'q5']);
  });

  test('each riwayah has its own reciters and font', () {
    final ids = [for (final r in Riwayah.values) ...QuranText.reciters(r).map((x) => x.id)];
    expect(ids.toSet().length, ids.length);
    expect(Riwayah.values.map(QuranText.fontFamily).toSet().length, Riwayah.values.length);
    expect(QuranText.surahUrl(QuranText.reciter(q, null), 2), 'https://cdn.mp3quran.net/audio/mahmoud-husary/r5/002.mp3');
  });
}
