import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Ayah {
  final int id; // 1..6236
  final int surah;
  final int number; // number in surah
  final String text;
  const Ayah(this.id, this.surah, this.number, this.text);
}

class Reciter {
  final String id;
  final String nameEn;
  final String nameAr;
  const Reciter(this.id, this.nameEn, this.nameAr);
}

/// Quran text (Tanzil Uthmani) from api.alquran.cloud, cached on the device,
/// and verse audio from cdn.islamic.network.
class QuranApi {
  static const reciters = [
    Reciter('ar.alafasy', 'Mishary Alafasy', 'مشاري العفاسي'),
    Reciter('ar.husary', 'Mahmoud Khalil Al-Husary', 'محمود خليل الحصري'),
    Reciter('ar.minshawi', 'Muhammad Siddiq Al-Minshawi', 'محمد صديق المنشاوي'),
  ];

  static const _basmala = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

  static String audioUrl(String reciter, int ayahId) =>
      'https://cdn.islamic.network/quran/audio/128/$reciter/$ayahId.mp3';

  static Future<List<Ayah>> page(int page) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'qpage_v1_$page';
    var body = prefs.getString(key);
    if (body == null) {
      final res = await http
          .get(Uri.parse('https://api.alquran.cloud/v1/page/$page/quran-uthmani'))
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      body = utf8.decode(res.bodyBytes);
      await prefs.setString(key, body);
    }
    final data = (jsonDecode(body) as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return [
      for (final a in data['ayahs'] as List)
        _ayah(Map<String, dynamic>.from(a as Map)),
    ];
  }

  static Ayah _ayah(Map<String, dynamic> a) {
    final surah = ((a['surah'] as Map)['number'] as num).toInt();
    final n = (a['numberInSurah'] as num).toInt();
    var text = a['text'] as String;
    // The first verse of each surah (but Al-Fatiha) carries the basmala: we show it as a header.
    if (n == 1 && surah != 1 && text.startsWith(_basmala)) {
      text = text.substring(_basmala.length).trim();
    }
    return Ayah((a['number'] as num).toInt(), surah, n, text);
  }

  static String get basmala => _basmala;
}
