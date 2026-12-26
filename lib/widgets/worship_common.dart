import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/worship.dart';
import '../theme.dart';
import 'gradients.dart';

String worshipGroupName(AppLocalizations t, WorshipGroup g) => switch (g) {
  WorshipGroup.prayers => t.wGroupPrayers,
  WorshipGroup.adhkar => t.wGroupAdhkar,
  WorshipGroup.quran => t.wGroupQuran,
  WorshipGroup.sunnah => t.wGroupSunnah,
  WorshipGroup.daily => t.wGroupDaily,
  WorshipGroup.fasting => t.wGroupFasting,
  WorshipGroup.custom => t.wGroupCustom,
};

String worshipCategoryName(AppLocalizations t, WorshipCategory c) => switch (c) {
  WorshipCategory.prayers => t.wGroupPrayers,
  WorshipCategory.adhkar => t.wGroupAdhkar,
  WorshipCategory.quran => t.wGroupQuran,
  WorshipCategory.sunnah => t.wGroupSunnah,
  WorshipCategory.daily => t.wGroupDaily,
  WorshipCategory.fasting => t.wGroupFasting,
};

IconData worshipCategoryIcon(WorshipCategory c) => switch (c) {
  WorshipCategory.prayers => Icons.mosque_outlined,
  WorshipCategory.adhkar => Icons.auto_awesome_outlined,
  WorshipCategory.quran => Icons.menu_book_outlined,
  WorshipCategory.sunnah => Icons.nights_stay_outlined,
  WorshipCategory.daily => Icons.light_mode_outlined,
  WorshipCategory.fasting => Icons.no_food_outlined,
};

String worshipItemName(AppLocalizations t, WorshipItem i) => switch (i.id) {
  'fajr' => t.wFajr,
  'dhuhr' => t.wDhuhr,
  'asr' => t.wAsr,
  'maghrib' => t.wMaghrib,
  'isha' => t.wIsha,
  'adhkarMorning' => t.wAdhkarMorning,
  'adhkarEvening' => t.wAdhkarEvening,
  'adhkarSleep' => t.wAdhkarSleep,
  'adhkarAfterPrayer' => t.wAdhkarAfterPrayer,
  'quranReading' => t.wQuranReading,
  'sunnahFajr' => t.wSunnahFajr,
  'sunnahDhuhrBefore' => t.wSunnahDhuhrBefore,
  'sunnahDhuhrAfter' => t.wSunnahDhuhrAfter,
  'sunnahMaghrib' => t.wSunnahMaghrib,
  'sunnahIsha' => t.wSunnahIsha,
  'qiyam' => t.wQiyam,
  'witr' => t.wWitr,
  'duha' => t.wDuha,
  'charity' => t.wCharity,
  'fast' => t.wFast,
  _ => i.name ?? i.id,
};

String? worshipItemSub(AppLocalizations t, WorshipItem i) => switch (i.id) {
  'quranReading' => t.wQuranReadingSub,
  'sunnahFajr' => t.wSunnahFajrSub,
  'sunnahDhuhrBefore' => t.wSunnahDhuhrBeforeSub,
  'sunnahDhuhrAfter' => t.wSunnahDhuhrAfterSub,
  'sunnahMaghrib' => t.wSunnahMaghribSub,
  'sunnahIsha' => t.wSunnahIshaSub,
  'qiyam' => t.wQiyamSub,
  'witr' => t.wWitrSub,
  'duha' => t.wDuhaSub,
  _ => null,
};

IconData worshipItemIcon(WorshipItem i) => switch (i.id) {
  'fajr' => Icons.wb_twilight,
  'dhuhr' => Icons.light_mode_outlined,
  'asr' => Icons.wb_cloudy_outlined,
  'maghrib' => Icons.brightness_4_outlined,
  'isha' => Icons.bedtime_outlined,
  'adhkarMorning' => Icons.wb_sunny_outlined,
  'adhkarEvening' => Icons.nightlight_outlined,
  'adhkarSleep' => Icons.bed_outlined,
  'adhkarAfterPrayer' => Icons.auto_awesome_outlined,
  'quranReading' => Icons.menu_book_outlined,
  'qiyam' => Icons.nights_stay_outlined,
  'witr' => Icons.star_outline,
  'duha' => Icons.light_mode_outlined,
  'charity' => Icons.volunteer_activism_outlined,
  'fast' => Icons.no_food_outlined,
  _ when i.group == WorshipGroup.sunnah => Icons.mosque_outlined,
  _ => Icons.star_border_rounded,
};

String fastDayName(AppLocalizations t, FastDay? d) => switch (d) {
  FastDay.ramadan => t.rFastRamadan,
  FastDay.monday => t.wFastMonday,
  FastDay.thursday => t.wFastThursday,
  FastDay.whiteDay => t.wFastWhite,
  null => t.wFastVoluntary,
};

/// "8 Rajab 1448".
String hijriText(AppLocalizations t, DateTime d) {
  final h = HijriCalendar.fromDate(d);
  final months = t.hijriMonths.split(',');
  return '${h.hDay} ${months[(h.hMonth - 1).clamp(0, 11)]} ${h.hYear}';
}

/// "Thu" or "خميس": Arabic short names without the article, so seven fit in a row.
String shortWeekday(DateTime d, String lang) {
  final s = intl.DateFormat.E(lang).format(d);
  return lang == 'ar' && s.startsWith('ال') ? s.substring(2) : s;
}

String pct(double v) => '${(v * 100).round()}%';

/// Blue when complete, lighter when started, outline when nothing yet.
Color scoreColor(double? v, ColorScheme cs) => v == null || v == 0
    ? cs.outlineVariant
    : v >= 1
    ? cs.primary
    : cs.primary.withValues(alpha: .55);

/// A round tick: filled with the app's colour and a check when done.
class TickCircle extends StatelessWidget {
  const TickCircle({super.key, required this.value, this.size = 34});
  final bool value;
  final double size;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = scheme.primary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: value ? AppGradients.shade(primary) : null,
        border: Border.all(color: value ? primary : primary.withValues(alpha: .6), width: 2),
      ),
      child: value ? Icon(Icons.check, color: scheme.onPrimary, size: size * .6) : null,
    );
  }
}

/// A ring that fills with [value] (0 to 1), with [child] in the middle.
class ScoreRing extends StatelessWidget {
  const ScoreRing({super.key, required this.value, required this.size, this.color, this.track, this.stroke = 5, this.child});
  final double value;
  final double size;
  final Color? color;
  final Color? track;
  final double stroke;
  final Widget? child;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: GradientRingPainter(
              value: value,
              from: color ?? AppColors.gold,
              to: color == null || color == AppColors.gold ? AppColors.goldLight : Color.lerp(color, Colors.white, .35)!,
              track: track ?? context.palette.onMainTrack,
              stroke: stroke,
            ),
          ),
        ),
        ?child,
      ],
    ),
  );
}

/// A section title with an optional count and extra widgets.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.count, this.extra = const []});
  final String title;
  final String? count;
  final List<Widget> extra;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 4),
      child: Row(
        children: [
          Expanded(
            child: Row(children: [
              Flexible(
                child: Text(title,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              ...extra,
            ]),
          ),
          if (count != null)
            Text(
              count!,
              style: TextStyle(color: theme.hintColor, fontWeight: FontWeight.w500),
            ),
        ],
      ),
    );
  }
}
