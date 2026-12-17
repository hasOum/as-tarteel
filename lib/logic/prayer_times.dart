import 'dart:math' as math;

import '../models/worship.dart';
import '../services/prayer_times.dart' as calc;

/// One day's five prayer times where the user prays (users/{uid}.worship.place, set in Settings or the Worship tab).
class PrayerTimes {
  const PrayerTimes(this.prayers);

  /// fajr, dhuhr, asr, maghrib, isha, in local time.
  final Map<String, DateTime> prayers;

  static PrayerTimes? at(PrayerPlace? place, DateTime day) => place == null ? null : PrayerTimes(calc.prayerTimes(place, day));

  /// The next prayer after [now] on this day, or null after Isha.
  MapEntry<String, DateTime>? next(DateTime now) {
    for (final e in prayers.entries) {
      if (e.value.isAfter(now)) return e;
    }
    return null;
  }
}

/// Cities to pick from without sharing your location.
class PrayerCity {
  /// Name in English, name in Arabic, latitude, longitude.
  static const all = <(String, String, double, double)>[
    ('Casablanca', 'الدار البيضاء', 33.5731, -7.5898),
    ('Rabat', 'الرباط', 34.0209, -6.8416),
    ('Fes', 'فاس', 34.0181, -5.0078),
    ('Marrakesh', 'مراكش', 31.6295, -7.9811),
    ('Tangier', 'طنجة', 35.7595, -5.8340),
    ('Agadir', 'أكادير', 30.4278, -9.5981),
    ('Meknes', 'مكناس', 33.8935, -5.5473),
    ('Oujda', 'وجدة', 34.6814, -1.9086),
    ('Tetouan', 'تطوان', 35.5785, -5.3684),
    ('Laayoune', 'العيون', 27.1253, -13.1625),
    ('Algiers', 'الجزائر', 36.7538, 3.0588),
    ('Oran', 'وهران', 35.6971, -0.6308),
    ('Tunis', 'تونس', 36.8065, 10.1815),
    ('Tripoli', 'طرابلس', 32.8872, 13.1913),
    ('Nouakchott', 'نواكشوط', 18.0735, -15.9582),
    ('Cairo', 'القاهرة', 30.0444, 31.2357),
    ('Alexandria', 'الإسكندرية', 31.2001, 29.9187),
    ('Khartoum', 'الخرطوم', 15.5007, 32.5599),
    ('Makkah', 'مكة المكرمة', 21.4225, 39.8262),
    ('Madinah', 'المدينة المنورة', 24.4672, 39.6111),
    ('Riyadh', 'الرياض', 24.7136, 46.6753),
    ('Jeddah', 'جدة', 21.4858, 39.1925),
    ('Dubai', 'دبي', 25.2048, 55.2708),
    ('Abu Dhabi', 'أبو ظبي', 24.4539, 54.3773),
    ('Doha', 'الدوحة', 25.2854, 51.5310),
    ('Kuwait City', 'الكويت', 29.3759, 47.9774),
    ('Manama', 'المنامة', 26.2285, 50.5860),
    ('Muscat', 'مسقط', 23.5880, 58.3829),
    ('Amman', 'عمّان', 31.9454, 35.9284),
    ('Jerusalem', 'القدس', 31.7683, 35.2137),
    ('Beirut', 'بيروت', 33.8938, 35.5018),
    ('Damascus', 'دمشق', 33.5138, 36.2765),
    ('Baghdad', 'بغداد', 33.3152, 44.3661),
    ('Istanbul', 'إسطنبول', 41.0082, 28.9784),
    ('Karachi', 'كراتشي', 24.8607, 67.0011),
    ('Kuala Lumpur', 'كوالالمبور', 3.1390, 101.6869),
    ('Jakarta', 'جاكرتا', -6.2088, 106.8456),
    ('Paris', 'باريس', 48.8566, 2.3522),
    ('Lyon', 'ليون', 45.7640, 4.8357),
    ('Marseille', 'مرسيليا', 43.2965, 5.3698),
    ('Brussels', 'بروكسل', 50.8503, 4.3517),
    ('Amsterdam', 'أمستردام', 52.3676, 4.9041),
    ('London', 'لندن', 51.5074, -0.1278),
    ('Madrid', 'مدريد', 40.4168, -3.7038),
    ('Barcelona', 'برشلونة', 41.3874, 2.1686),
    ('Milan', 'ميلانو', 45.4642, 9.1900),
    ('Berlin', 'برلين', 52.5200, 13.4050),
    ('Montreal', 'مونتريال', 45.5019, -73.5674),
    ('New York', 'نيويورك', 40.7128, -74.0060),
  ];

  /// The listed city within 40 km of a place, in the user's language, or null.
  static String? near(double lat, double lng, {required bool arabic}) {
    String? best;
    var bestKm = 40.0;
    for (final (en, ar, la, lo) in all) {
      final dLat = (la - lat) * 111;
      final dLng = (lo - lng) * 111 * math.cos(lat * math.pi / 180);
      final km = math.sqrt(dLat * dLat + dLng * dLng);
      if (km < bestKm) {
        bestKm = km;
        best = arabic ? ar : en;
      }
    }
    return best;
  }
}

/// The calculation (a key of prayerMethods) usually used where a place is, so most people need not choose.
String suggestedMethod(double lat, double lng) {
  if (lat > 27 && lat < 36 && lng > -13.5 && lng < -1) return 'morocco';
  if (lat > 19 && lat < 37.5 && lng >= -1 && lng < 8.6) return 'algerian';
  if (lat > 30 && lat < 37.6 && lng >= 8.6 && lng < 11.6) return 'tunisia';
  if (lat > 22 && lat < 31.7 && lng > 24.7 && lng < 36) return 'egyptian';
  if (lat > 29 && lat < 33.5 && lng >= 34.9 && lng < 39.3) return 'jordan';
  if (lat > 28.5 && lat < 30.2 && lng >= 46.5 && lng < 48.5) return 'kuwait';
  if (lat > 24.4 && lat < 26.3 && lng >= 50.7 && lng < 51.7) return 'qatar';
  if (lat > 22.5 && lat < 26.2 && lng >= 51.5 && lng < 56.5) return 'dubai';
  if (lat > 16 && lat < 32 && lng > 34.5 && lng < 50.5) return 'ummAlQura';
  if (lat > 35.8 && lat < 42.2 && lng > 25.6 && lng < 44.9) return 'turkiye';
  if (lat > 41 && lat < 51.2 && lng > -5 && lng < 9.6) return 'france';
  if (lat > 15 && lng < -50) return 'northAmerica';
  if (lat > 5 && lat < 37 && lng > 60 && lng < 93) return 'karachi';
  if (lat > -11 && lat < 7.5 && lng > 95 && lng < 120) return 'singapore';
  return 'mwl';
}
