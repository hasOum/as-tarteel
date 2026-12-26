import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../logic/worship_stats.dart';
import '../models/worship.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/gradients.dart';
import '../widgets/worship_common.dart';

/// Statistics: streaks, averages, a 14-day chart, shares of the last 7 days and the last two weeks of prayers.
class WorshipStatsView extends StatelessWidget {
  const WorshipStatsView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final st = WorshipStats(s.worship, s.worshipDays, s.now);
    final theme = Theme.of(context);
    final lang = isArabic(context) ? 'ar' : 'en';
    final avg = st.average(st.lastDays(30));
    final prayerStreak = st.streak(WorshipCategory.prayers);
    final best = st.bestWeekday();
    final change = st.weekChange();
    final tracked = s.worship.tracked;
    List<WorshipItem> of(bool Function(WorshipItem) f) => tracked.where(f).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text(t.wStatsNote, style: TextStyle(color: theme.hintColor, fontSize: 13)),
        const SizedBox(height: 6),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Tile(
                  icon: Icons.insights,
                  color: theme.colorScheme.primary,
                  value: avg == null ? '–' : pct(avg),
                  title: t.wAverage,
                  sub: t.wAverageSub,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Tile(
                  icon: Icons.emoji_events,
                  color: AppColors.gold,
                  value: '${prayerStreak.$2}',
                  title: t.wBestStreak,
                  sub: t.wBestStreakSub,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Tile(
                  icon: Icons.local_fire_department,
                  color: AppColors.gold,
                  value: '${prayerStreak.$1}',
                  title: t.wCurrentStreak,
                  sub: t.wCurrentStreakSub,
                ),
              ),
            ],
          ),
        ),

        // ---------- streaks by section ----------
        _Box(
          title: t.wSectionStreaks,
          sub: t.wSectionStreaksSub,
          child: Column(
            children: [
              Row(
                children: [
                  const Spacer(),
                  SizedBox(
                    width: 70,
                    child: Text(
                      t.wCurrent,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: theme.hintColor, fontWeight: FontWeight.w700),
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    child: Text(
                      t.wBest,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: theme.hintColor, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              for (final c in [WorshipCategory.prayers, WorshipCategory.adhkar, WorshipCategory.quran, WorshipCategory.sunnah])
                if (tracked.any((i) => categoryOf(i.group) == c && !i.custom))
                  Builder(
                    builder: (_) {
                      final (cur, bst) = st.streak(c);
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: theme.dividerColor.withValues(alpha: .4))),
                        ),
                        child: Row(
                          children: [
                            Icon(worshipCategoryIcon(c), color: AppColors.gold, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(worshipCategoryName(t, c), style: const TextStyle(fontWeight: FontWeight.w500)),
                            ),
                            SizedBox(
                              width: 70,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.local_fire_department, size: 16, color: cur > 0 ? AppColors.gold : theme.disabledColor),
                                  Text(' $cur', style: const TextStyle(fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 80,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.emoji_events, size: 16, color: bst > 0 ? AppColors.gold : theme.disabledColor),
                                  Flexible(child: Text(' ${t.wDays(bst)}', overflow: TextOverflow.ellipsis)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
            ],
          ),
        ),

        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Tile(
                  icon: Icons.star,
                  color: AppColors.gold,
                  value: best == null ? '–' : intl.DateFormat.EEEE(lang).format(_aDay(best.$1)),
                  title: t.wBestDay,
                  sub: best == null ? t.wNoData : t.wBestDaySub((best.$2 * 100).round()),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Tile(
                  icon: change == null || change >= 0 ? Icons.north_east : Icons.south_east,
                  color: change == null || change >= 0 ? theme.colorScheme.primary : theme.colorScheme.outline,
                  value: change == null ? '–' : '${change >= 0 ? '+' : '−'}${(change.abs() * 100).round()}%',
                  title: t.wVsLastWeek,
                ),
              ),
            ],
          ),
        ),

        // ---------- 14-day chart ----------
        _Box(
          title: t.wDailyTrend,
          sub: t.wDailyTrendSub,
          child: SizedBox(
            height: 180,
            child: _LineChart(
              days: st.lastDays(14),
              values: [for (final d in st.lastDays(14)) st.recorded(d) ? st.score(d) : null],
              lang: lang,
            ),
          ),
        ),

        // ---------- shares of the last 7 days ----------
        if (of((i) => i.group == WorshipGroup.prayers).isNotEmpty)
          _Box(title: t.wEachPrayer, sub: t.wLast7, child: _bars(t, st, of((i) => i.group == WorshipGroup.prayers))),
        if (of((i) => i.group == WorshipGroup.adhkar).isNotEmpty)
          _Box(title: t.wGroupAdhkar, sub: t.wLast7, child: _bars(t, st, of((i) => i.group == WorshipGroup.adhkar))),
        if (of((i) => i.group == WorshipGroup.quran || i.group == WorshipGroup.sunnah || i.group == WorshipGroup.daily || i.custom)
            .isNotEmpty)
          _Box(
            title: '${t.wGroupQuran} · ${t.wGroupSunnah}',
            sub: t.wLast7,
            child: _bars(
              t,
              st,
              of((i) => i.group == WorshipGroup.quran || i.group == WorshipGroup.sunnah || i.group == WorshipGroup.daily || i.custom),
            ),
          ),
        if (s.worship.on.contains('fast'))
          _Box(
            title: t.wGroupFasting,
            sub: t.wFastShareSub,
            child: Column(
              children: [for (final k in FastDay.values) if (k != FastDay.ramadan || st.fastShare(k, 30) != null) _Bar(label: fastDayName(t, k), value: st.fastShare(k, 30))],
            ),
          ),

        // ---------- prayers, last two weeks ----------
        _Box(title: t.wPrayerGrid, sub: t.wPrayerGridSub, child: _grid(context, t, st, lang)),
      ],
    );
  }

  /// A date that falls on [weekday] (1 = Monday), to format its name.
  static DateTime _aDay(int weekday) => DateTime(2024, 1, weekday); // 1 January 2024 was a Monday

  Widget _bars(AppLocalizations t, WorshipStats st, List<WorshipItem> items) => Column(
    children: [for (final i in items) _Bar(label: worshipItemName(t, i), value: st.share(i, 7))],
  );

  Widget _grid(BuildContext context, AppLocalizations t, WorshipStats st, String lang) {
    final theme = Theme.of(context);
    final days = st.lastDays(14);
    Color colorOf(int n) => switch (n) {
      // One colour, stronger with each prayer.
      0 => theme.colorScheme.primary.withValues(alpha: .1),
      1 || 2 => theme.colorScheme.primary.withValues(alpha: .25),
      3 || 4 => theme.colorScheme.primary.withValues(alpha: .5),
      _ => theme.colorScheme.primary,
    };
    Widget dot(DateTime d) {
      final today = d == st.today;
      final Widget inner;
      if (st.excused(d)) {
        inner = const Icon(Icons.nightlight_round, color: AppColors.gold, size: 18);
      } else if (!st.recorded(d)) {
        inner = const SizedBox();
      } else {
        inner = Text(
          '${st.prayersDone(d)}',
          style: TextStyle(color: st.prayersDone(d) >= 5 ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface, fontWeight: FontWeight.w700),
        );
      }
      final recorded = st.recorded(d) && !st.excused(d);
      return Tooltip(
        message: intl.DateFormat.MMMEd(lang).format(d),
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: recorded ? colorOf(st.prayersDone(d)) : theme.colorScheme.surfaceContainerHighest,
            border: today ? Border.all(color: theme.colorScheme.primary, width: 2.5) : null,
          ),
          child: inner,
        ),
      );
    }

    Widget legend(Widget mark, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
    Widget circle(Color c) => Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );

    return Column(
      children: [
        Row(
          children: [
            for (final d in days.sublist(7))
              Expanded(
                child: Text(
                  intl.DateFormat.E(lang).format(d),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: TextStyle(color: theme.hintColor, fontSize: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (final week in [days.sublist(0, 7), days.sublist(7)])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [for (final d in week) Expanded(child: Center(child: dot(d)))],
            ),
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            legend(circle(theme.colorScheme.primary), '5'),
            legend(circle(colorOf(3)), '3–4'),
            legend(circle(colorOf(1)), '1–2'),
            legend(circle(colorOf(0)), '0'),
            legend(const Icon(Icons.nightlight_round, color: AppColors.gold, size: 14), t.wExcused),
            legend(circle(theme.colorScheme.surfaceContainerHighest), t.wNotRecorded),
          ],
        ),
      ],
    );
  }
}

/// A small card with an icon, a big value, a title and a hint.
class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.color, required this.value, required this.title, this.sub});
  final IconData icon;
  final Color color;
  final String value;
  final String title;
  final String? sub;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
            FittedBox(
              child: Text(value,
                  textDirection: value.endsWith('%') ? TextDirection.ltr : null, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            if (sub != null) ...[
              const SizedBox(height: 2),
              Text(
                sub!,
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.hintColor, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A card with a title, a hint and content.
class _Box extends StatelessWidget {
  const _Box({required this.title, required this.sub, required this.child});
  final String title;
  final String sub;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            Text(sub, style: TextStyle(color: theme.hintColor, fontSize: 13)),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// A labelled bar from 0 to 100%.
class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.value});
  final String label;
  final double? value;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = value ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(width: 130, child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
          Expanded(
            child: GradientProgress(
              value: v,
              minHeight: 12,
              gradient: AppGradients.shade(v >= 1 ? theme.colorScheme.primary : theme.colorScheme.primary),
              track: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          SizedBox(
            width: 48,
            child: Text(
              value == null ? '–' : pct(v),
              textAlign: TextAlign.end,
              style: TextStyle(color: theme.hintColor, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

/// Daily completion as a line (gaps for days with nothing recorded count as 0).
class _LineChart extends StatelessWidget {
  const _LineChart({required this.days, required this.values, required this.lang});
  final List<DateTime> days;
  final List<double?> values;
  final String lang;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CustomPaint(
      size: Size.infinite,
      painter: _LinePainter(
        values: values,
        labels: [for (final d in days) '${d.day}'],
        grid: theme.dividerColor.withValues(alpha: .5),
        text: theme.hintColor,
        line: AppColors.gold,
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({required this.values, required this.labels, required this.grid, required this.text, required this.line, required this.rtl});
  final List<double?> values;
  final List<String> labels;
  final Color grid;
  final Color text;
  final Color line;
  final bool rtl;

  void _text(Canvas c, String s, Offset at, {bool center = false, bool right = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(color: text, fontSize: 11, fontFamily: 'Plex', fontFamilyFallback: const ['MihrabLatin']),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = center ? tp.width / 2 : (right ? tp.width : 0.0);
    tp.paint(c, at - Offset(dx, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const left = 38.0, bottom = 20.0, top = 8.0;
    final w = size.width - left - 6;
    final h = size.height - bottom - top;
    final gp = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final f in [0.0, .25, .5, .75, 1.0]) {
      final y = top + h * (1 - f);
      canvas.drawLine(Offset(left, y), Offset(left + w, y), gp);
      _text(canvas, '${(f * 100).round()}%', Offset(left - 6, y), right: true);
    }
    final n = values.length;
    double x(int i) {
      final p = n == 1 ? 0.0 : i / (n - 1);
      return left + w * (rtl ? 1 - p : p);
    }

    for (var i = 0; i < n; i += 2) {
      _text(canvas, labels[i], Offset(x(i), top + h + 12), center: true);
    }
    final pts = [for (var i = 0; i < n; i++) Offset(x(i), top + h * (1 - (values[i] ?? 0).clamp(0.0, 1.0)))];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1], b = pts[i];
      final mx = (a.dx + b.dx) / 2;
      path.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
    }
    final fill = Path.from(path)
      ..lineTo(pts.last.dx, top + h)
      ..lineTo(pts.first.dx, top + h)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [line.withValues(alpha: .35), line.withValues(alpha: 0)],
        ).createShader(Rect.fromLTWH(0, top, size.width, h)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    for (var i = 0; i < n; i++) {
      if (values[i] != null) canvas.drawCircle(pts[i], 3, Paint()..color = line);
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.values != values || old.rtl != rtl || old.grid != grid;
}
