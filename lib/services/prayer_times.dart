import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:geolocator/geolocator.dart';

import '../models/worship.dart';

/// Calculation methods offered in the app (key -> parameters).
final prayerMethods = <String, adhan.CalculationParameters Function()>{
  'mwl': adhan.CalculationMethodParameters.muslimWorldLeague,
  'morocco': adhan.CalculationMethodParameters.morocco,
  'algerian': adhan.CalculationMethodParameters.algerian,
  'tunisia': adhan.CalculationMethodParameters.tunisia,
  'egyptian': adhan.CalculationMethodParameters.egyptian,
  'ummAlQura': adhan.CalculationMethodParameters.ummAlQura,
  'dubai': adhan.CalculationMethodParameters.dubai,
  'kuwait': adhan.CalculationMethodParameters.kuwait,
  'qatar': adhan.CalculationMethodParameters.qatar,
  'jordan': adhan.CalculationMethodParameters.jordan,
  'turkiye': adhan.CalculationMethodParameters.turkiye,
  'karachi': adhan.CalculationMethodParameters.karachi,
  'france': adhan.CalculationMethodParameters.france,
  'northAmerica': adhan.CalculationMethodParameters.northAmerica,
  'moonsighting': adhan.CalculationMethodParameters.moonsightingCommittee,
  'singapore': adhan.CalculationMethodParameters.singapore,
};

/// The five prayer times of [date] at [p], in local time (fajr, dhuhr, asr, maghrib, isha).
Map<String, DateTime> prayerTimes(PrayerPlace p, DateTime date) {
  final params = (prayerMethods[p.method] ?? adhan.CalculationMethodParameters.muslimWorldLeague)();
  params.madhab = p.hanafi ? adhan.Madhab.hanafi : adhan.Madhab.shafi;
  final t = adhan.PrayerTimes(
    coordinates: adhan.Coordinates(p.lat, p.lng),
    date: DateTime(date.year, date.month, date.day),
    calculationParameters: params,
  );
  return {
    'fajr': t.fajr.toLocal(),
    'dhuhr': t.dhuhr.toLocal(),
    'asr': t.asr.toLocal(),
    'maghrib': t.maghrib.toLocal(),
    'isha': t.isha.toLocal(),
  };
}

/// Asks for the device's location once. Null if location is off or refused.
Future<PrayerPlace?> locateMe({String method = 'mwl', bool hanafi = false}) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return null;
    final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.low));
    double r(double v) => (v * 100).roundToDouble() / 100; // about 1 km: enough for prayer times
    return PrayerPlace(r(pos.latitude), r(pos.longitude), method: method, hanafi: hanafi);
  } catch (_) {
    return null;
  }
}
