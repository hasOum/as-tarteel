import 'package:intl/intl.dart' as intl;

import '../l10n/gen/app_localizations.dart';
import '../logic/schedule.dart';
import '../models/models.dart';
import 'portion.dart';

/// How each new page is memorized, in one sentence.
String methodInWords(AppLocalizations t, RepMethod m) {
  if (m == RepMethod.classic) return t.words930;
  if (m.goal == 0) return t.wordsNoCount;
  final parts = [
    if (m.listen > 0) t.repListen(m.listen),
    if (m.read > 0) t.repRead(m.read),
    if (m.recite > 0) t.repRecite(m.recite),
    if (m.dhuhr > 0) t.repAfter(m.dhuhr, t.afterDhuhr.toLowerCaseFirst),
    if (m.asr > 0) t.repAfter(m.asr, t.afterAsr.toLowerCaseFirst),
    if (m.maghrib > 0) t.repAfter(m.maghrib, t.afterMaghrib.toLowerCaseFirst),
  ];
  return t.wordsReps(parts.join(t.localeName == 'ar' ? '، ' : ', '), m.goal);
}

extension on String {
  String get toLowerCaseFirst => isEmpty ? this : this[0].toLowerCase() + substring(1);
}

/// The plan explained in plain sentences, for the home page and the end of the setup.
List<String> planInWords(AppLocalizations t, Plan plan, Schedule sched, {required bool arabic}) {
  final fmt = intl.DateFormat.yMMMMd(arabic ? 'ar' : 'en');
  final review = plan.reviewPages.length;
  final cycle = review == 0 ? 0 : (review + plan.reviewPerDay - 1) ~/ plan.reviewPerDay;
  final portion = describePortion(t, plan.riwayah, plan.newUnit, plan.newPages, arabic: arabic);
  final order = plan.fromEnd ? t.orderEndShort : t.orderStartShort;
  return [
    if (plan.testWeek && review > 0) t.wordsTestWeek,
    if (plan.newPages.isNotEmpty)
      plan.halfPage ? t.wordsHifzHalf(portion, order) : t.wordsHifz(plan.newPerDay, portion, order),
    if (plan.newPages.isNotEmpty) methodInWords(t, plan.method),
    if (plan.newPages.isNotEmpty) t.wordsMinor(plan.minorPages),
    if (review > 0)
      t.wordsMajor(plan.reviewPerDay, describePortion(t, plan.riwayah, plan.reviewUnit, plan.reviewPages, arabic: arabic), cycle),
    if (plan.newPages.isNotEmpty && plan.weekdays.length < 7) t.wordsWeekly(7 - plan.weekdays.length),
    if (plan.newPages.isNotEmpty) t.wordsFinish(fmt.format(sched.lastNewDay)),
    t.wordsTrack,
  ];
}
