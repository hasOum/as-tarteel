import 'dart:convert';
import 'dart:math' as math;

/// How the times of Fajr and Isha are found: the sun's angle below the horizon, or minutes after Maghrib.
enum PrayerMethod {
  mwl(18, 17), // Muslim World League
  morocco(19, 17), // Ministry of Habous and Islamic Affairs, Morocco
  egypt(19.5, 17.5), // Egyptian General Authority of Survey
  makkah(18.5, 0, ishaMinutes: 90), // Umm al-Qura, Makkah
  karachi(18, 18), // University of Islamic Sciences, Karachi
  isna(15, 15), // Islamic Society of North America
  france(12, 12), // Muslims of France (UOIF)
  gulf(19.5, 0, ishaMinutes: 90), // Gulf region
  algeria(18, 17), // Ministry of Religious Affairs, Algeria
  tunisia(18, 18); // Tunisia

  const PrayerMethod(this.fajrAngle, this.ishaAngle, {this.ishaMinutes = 0});
  final double fajrAngle;
  final double ishaAngle;
  final int ishaMinutes;
}

/// A place to calculate prayer times for.
class PrayerPlace {
  const PrayerPlace(this.name, this.lat, this.lng);
  final String name;
  final double lat;
  final double lng;

  String encode() => jsonEncode({'n': name, 'lat': lat, 'lng': lng});

  static PrayerPlace? decode(String? s) {
    if (s == null) return null;
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      return PrayerPlace(m['n'] as String, (m['lat'] as num).toDouble(), (m['lng'] as num).toDouble());
    } catch (_) {
      return null;
    }
  }

  /// Cities to pick from without sharing your location. Names: English, Arabic.
  static const cities = <(String, String, double, double)>[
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
}

/// The five prayers and sunrise of one day, in the device's local time.
class PrayerTimes {
  const PrayerTimes(this.fajr, this.sunrise, this.dhuhr, this.asr, this.maghrib, this.isha);
  final DateTime fajr, sunrise, dhuhr, asr, maghrib, isha;

  /// The prayers in order, keyed like the reminders and worship items.
  Map<String, DateTime> get prayers => {'fajr': fajr, 'dhuhr': dhuhr, 'asr': asr, 'maghrib': maghrib, 'isha': isha};

  /// The next prayer after [now] on this day, or null after Isha.
  MapEntry<String, DateTime>? next(DateTime now) {
    for (final e in prayers.entries) {
      if (e.value.isAfter(now)) return e;
    }
    return null;
  }

  /// Calculates the times (the method of praytimes.org). [tzHours] defaults to the device's offset on that day.
  static PrayerTimes calculate(DateTime day, double lat, double lng, PrayerMethod method,
      {bool hanafiAsr = false, double? tzHours}) {
    final tz = tzHours ?? DateTime(day.year, day.month, day.day, 12).timeZoneOffset.inMinutes / 60;
    final jd = _julian(day.year, day.month, day.day) - lng / (15 * 24);

    double midDay(double t) => _fixHour(12 - _sun(jd + t).$2);
    double angleTime(double angle, double t, bool before) {
      final decl = _sun(jd + t).$1;
      final noon = midDay(t);
      final x = (-_sin(angle) - _sin(decl) * _sin(lat)) / (_cos(decl) * _cos(lat));
      final h = _acos(x) / 15;
      return noon + (before ? -h : h);
    }

    double asrTime(double factor, double t) {
      final decl = _sun(jd + t).$1;
      final angle = -_acot(factor + _tan((lat - decl).abs()));
      return angleTime(angle, t, false);
    }

    var fajr = angleTime(method.fajrAngle, 5 / 24, true);
    final sunrise = angleTime(0.833, 6 / 24, true);
    final dhuhr = midDay(12 / 24);
    final asr = asrTime(hanafiAsr ? 2 : 1, 13 / 24);
    final sunset = angleTime(0.833, 18 / 24, false);
    var isha = method.ishaMinutes > 0 ? sunset + method.ishaMinutes / 60 : angleTime(method.ishaAngle, 18 / 24, false);

    // Far north or south, the sun may not go deep enough: use a part of the night (angle / 60).
    final night = 24 - (sunset - sunrise);
    if (fajr.isNaN || sunrise - fajr > night * method.fajrAngle / 60) fajr = sunrise - night * method.fajrAngle / 60;
    if (method.ishaMinutes == 0 && (isha.isNaN || isha - sunset > night * method.ishaAngle / 60)) {
      isha = sunset + night * method.ishaAngle / 60;
    }

    final shift = tz - lng / 15;
    DateTime at(double hours) {
      final minutes = ((hours + shift) * 60).round();
      return DateTime(day.year, day.month, day.day).add(Duration(minutes: minutes));
    }

    return PrayerTimes(at(fajr), at(sunrise), at(dhuhr), at(asr), at(sunset), at(isha));
  }

  static double _julian(int y, int m, int d) {
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() + (30.6001 * (m + 1)).floor() + d + b - 1524.5;
  }

  /// The sun's declination and the equation of time at julian date [jd].
  static (double, double) _sun(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(q + 1.915 * _sin(g) + 0.020 * _sin(2 * g));
    final e = 23.439 - 0.00000036 * d;
    final ra = _atan2(_cos(e) * _sin(l), _cos(l)) / 15;
    final eqt = q / 15 - _fixHour(ra);
    final decl = _asin(_sin(e) * _sin(l));
    return (decl, eqt);
  }

  static const _r = math.pi / 180;
  static double _sin(double d) => math.sin(d * _r);
  static double _cos(double d) => math.cos(d * _r);
  static double _tan(double d) => math.tan(d * _r);
  static double _asin(double x) => math.asin(x) / _r;
  static double _acos(double x) => math.acos(x) / _r;
  static double _atan2(double y, double x) => math.atan2(y, x) / _r;
  static double _acot(double x) => math.atan(1 / x) / _r;
  static double _fix(double a, double b) {
    final r = a - b * (a / b).floor();
    return r < 0 ? r + b : r;
  }

  static double _fixAngle(double a) => _fix(a, 360);
  static double _fixHour(double a) => _fix(a, 24);
}
