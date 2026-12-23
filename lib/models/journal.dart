// The user's own keepsakes: mushaf bookmarks and duas, stored in Firestore as maps.
import '../data/quran.dart';

/// A page of the mushaf, or one verse of it, the user wants to come back to.
class Bookmark {
  final Riwayah riwayah;
  final int page;
  final int? surah; // null when the whole page is bookmarked
  final int? ayah;
  final DateTime at;
  const Bookmark({required this.riwayah, required this.page, this.surah, this.ayah, required this.at});

  bool get isVerse => surah != null && ayah != null;

  /// The same page or verse always has the same id, so it is never bookmarked twice, even from two devices.
  String get id => isVerse ? verseId(riwayah, surah!, ayah!) : pageId(riwayah, page);
  static String pageId(Riwayah r, int page) => '${riwayahCode(r)}-p$page';
  static String verseId(Riwayah r, int surah, int ayah) => '${riwayahCode(r)}-$surah-$ayah';

  Map<String, dynamic> toMap() =>
      {'r': riwayahCode(riwayah), 'p': page, 's': surah, 'a': ayah, 'at': at.millisecondsSinceEpoch};

  factory Bookmark.fromMap(Map<String, dynamic> m) => Bookmark(
        riwayah: riwayahFromCode(m['r'] as String?),
        page: ((m['p'] as num?)?.toInt() ?? 1).clamp(1, Quran.pageCount),
        surah: (m['s'] as num?)?.toInt(),
        ayah: (m['a'] as num?)?.toInt(),
        at: DateTime.fromMillisecondsSinceEpoch((m['at'] as num?)?.toInt() ?? 0),
      );
}

/// A dua in the user's private journal.
class Dua {
  final String id;
  final String text;
  final DateTime at;
  final DateTime? answeredAt;
  const Dua({required this.id, required this.text, required this.at, this.answeredAt});

  bool get answered => answeredAt != null;

  Dua withText(String v) => Dua(id: id, text: v, at: at, answeredAt: answeredAt);
  Dua withAnswered(DateTime? v) => Dua(id: id, text: text, at: at, answeredAt: v);

  Map<String, dynamic> toMap() =>
      {'text': text, 'at': at.millisecondsSinceEpoch, 'answeredAt': answeredAt?.millisecondsSinceEpoch};

  factory Dua.fromMap(String id, Map<String, dynamic> m) => Dua(
        id: id,
        text: (m['text'] as String?) ?? '',
        at: DateTime.fromMillisecondsSinceEpoch((m['at'] as num?)?.toInt() ?? 0),
        answeredAt: m['answeredAt'] is num ? DateTime.fromMillisecondsSinceEpoch((m['answeredAt'] as num).toInt()) : null,
      );
}
