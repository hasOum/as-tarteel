import 'package:intl/intl.dart' as intl;

import '../l10n/gen/app_localizations.dart';
import '../logic/schedule.dart';
import '../models/models.dart';
import 'portion.dart';

/// The plan explained in plain sentences, for the home page and the end of the setup.
List<String> planInWords(AppLocalizations t, Plan plan, Schedule sched, {required bool arabic}) {
  final fmt = intl.DateFormat.yMMMMd(arabic ? 'ar' : 'en');
  final review = plan.reviewPages.length;
  final cycle = review == 0 ? 0 : (review + plan.reviewPerDay - 1) ~/ plan.reviewPerDay;
  return [
    if (plan.testWeek && review > 0) t.wordsTestWeek,
    if (plan.newPages.isNotEmpty)
      t.wordsHifz(
        plan.newPerDay,
        describePortion(t, plan.riwayah, plan.newUnit, plan.newPages, arabic: arabic),
        plan.fromEnd ? t.orderEndShort : t.orderStartShort,
      ),
    if (plan.newPages.isNotEmpty) t.words930,
    if (plan.newPages.isNotEmpty) t.wordsMinor,
    if (review > 0)
      t.wordsMajor(plan.reviewPerDay, describePortion(t, plan.riwayah, plan.reviewUnit, plan.reviewPages, arabic: arabic), cycle),
    if (plan.newPages.isNotEmpty && plan.daysPerWeek < 7) t.wordsWeekly(7 - plan.daysPerWeek),
    if (plan.newPages.isNotEmpty) t.wordsFinish(fmt.format(sched.lastNewDay)),
    t.wordsTrack,
  ];
}
