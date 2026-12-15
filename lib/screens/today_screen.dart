import 'dart:math' as math;

import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../logic/plan_engine.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'home_shell.dart';

String phaseName(AppLocalizations t, Phase p) => switch (p) {
      Phase.before => t.phaseBefore,
      Phase.test => t.phaseTest,
      Phase.yellow => t.phaseYellow,
      Phase.red => t.phaseRed,
      Phase.uncoloured => t.phaseTest,
      Phase.newMemo => t.phaseNew,
      Phase.review => t.phaseReview,
    };

String rangeText(AppLocalizations t, List<int> pages) =>
    pages.isEmpty ? '' : t.pagesRange(pages.first, pages.last, pages.length);

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});
  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  int? _active;
  final _pageInput = TextEditingController();

  @override
  void dispose() {
    _pageInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final tp = s.todayPlan!;
    final ar = Localizations.localeOf(context).languageCode == 'ar';

    final pages = <int>{...tp.suggested, ...s.today.items.keys}.toList();
    if (_active == null || !pages.contains(_active)) _active = pages.isEmpty ? null : pages.first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _taskCard(context, t, s, tp, ar),
        _counterCard(context, t, s, pages, ar),
        _reviewCard(context, t, s, tp),
        _streakCard(context, t, s, ar),
      ],
    );
  }

  Widget _taskCard(BuildContext context, AppLocalizations t, AppState s, TodayPlan tp, bool ar) {
    final plan = s.plan!;
    String body;
    String? extra;
    if (tp.phase == Phase.before) {
      body = t.taskBefore(intl.DateFormat.MMMMd(ar ? 'ar' : 'en').format(plan.start));
    } else if (tp.weeklyReviewDay) {
      body = tp.phase == Phase.test ? t.taskRetest : t.weeklyReview;
    } else {
      switch (tp.phase) {
        case Phase.test:
          if (tp.testPages.isEmpty) {
            body = t.taskRetest;
          } else {
            body = t.taskTest(tp.testPages.first, tp.testPages.last);
            extra = t.taskTestProgress(tp.testColoured, tp.testPages.length);
          }
        case Phase.yellow:
          body = t.taskYellow(plan.yellowPerDay);
        case Phase.red:
          body = t.taskRed(plan.redPerDay);
        case Phase.uncoloured:
          body = t.taskUncoloured;
        case Phase.newMemo:
          body = t.taskNew(plan.newPerDay);
        default:
          body = t.taskReviewOnly;
      }
    }
    return Card(
      color: AppColors.deep,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
            decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(99)),
            child: Text(
              tp.week > 0 ? '${t.weekN(tp.week)} · ${phaseName(t, tp.phase)}' : phaseName(t, tp.phase),
              style: const TextStyle(color: Color(0xFF14231D), fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          const SizedBox(height: 10),
          Text(body, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w500, height: 1.5)),
          if (extra != null)
            Padding(padding: const EdgeInsets.only(top: 6), child: Text(extra, style: const TextStyle(color: Colors.white70))),
        ]),
      ),
    );
  }

  Widget _counterCard(BuildContext context, AppLocalizations t, AppState s, List<int> pages, bool ar) {
    final theme = Theme.of(context);
    final p = _active;
    final item = p == null ? const PageCount() : (s.today.items[p] ?? const PageCount());
    final total = item.total;
    final steps = [
      ('l', t.listen, t.listenSub, 3),
      ('r', t.readMushaf, t.afterFajr, 3),
      ('c', t.reciteMemory, t.afterFajr, 3),
      ('dh', t.afterDhuhr, t.sevenTimes, 7),
      ('as', t.afterAsr, t.sevenTimes, 7),
      ('ma', t.afterMaghrib, t.sevenTimes, 7),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.counterTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            for (final pg in pages)
              ChoiceChip(
                label: Text('$pg${s.page(pg).done ? ' ✓' : ''}'),
                selected: pg == p,
                onSelected: (_) => setState(() => _active = pg),
              ),
            SizedBox(
              width: 120,
              child: TextField(
                controller: _pageInput,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(hintText: t.otherPage, isDense: true),
                onSubmitted: (v) {
                  final n = int.tryParse(v.trim());
                  if (n != null && n >= 1 && n <= 604) {
                    s.addPageToToday(n);
                    setState(() => _active = n);
                    _pageInput.clear();
                  }
                },
              ),
            ),
          ]),
          if (p == null)
            Padding(padding: const EdgeInsets.only(top: 14), child: Text(t.noPageToday, style: TextStyle(color: theme.hintColor)))
          else ...[
            const SizedBox(height: 14),
            Row(children: [
              SizedBox(width: 104, height: 104, child: CustomPaint(painter: _Ring(total / 30, theme.colorScheme.surfaceContainerHighest))),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text.rich(TextSpan(children: [
                    TextSpan(text: '$total ', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
                    TextSpan(text: t.ofThirty, style: TextStyle(color: theme.hintColor)),
                  ])),
                  Text(
                    total >= 30 ? t.complete : (total >= 9 ? t.remaining(30 - total) : t.firstNine(total)),
                    style: TextStyle(color: theme.hintColor),
                  ),
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: () => HomeShell.openMushaf(context, p),
                    child: Text(
                      '${t.pageN(p)} · ${Quran.pageLabel(p, arabic: ar)} · ${t.juzN(Quran.juzOfPage(p))}',
                      style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500),
                    ),
                  ),
                ]),
              ),
            ]),
            const SizedBox(height: 6),
            for (final (k, title, sub, max) in steps)
              _StepRow(
                title: title,
                sub: sub,
                max: max,
                value: item.of(k),
                onSet: (v) => s.setCount(p, k, v),
              ),
            const Divider(height: 1),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: item.witr,
              onChanged: (v) => s.setWitr(p, v ?? false),
              title: Text(t.inWitr),
              subtitle: Text(t.witrSub),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: const Color(0xFF14231D)),
                onPressed: () => s.toggleDone(p),
                icon: const Icon(Icons.check),
                label: Text(s.page(p).done ? t.finishedUndo : t.finishPage),
              ),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _reviewCard(BuildContext context, AppLocalizations t, AppState s, TodayPlan tp) {
    final d = s.today;
    final minorSub = tp.minor.isEmpty ? t.minorNone : rangeText(t, tp.minor);
    final majorSub = tp.phase == Phase.test || tp.phase == Phase.before
        ? t.majorTest
        : tp.major.isEmpty
            ? t.majorNone
            : '${rangeText(t, tp.major)}${tp.cycleLength > 1 ? ' · ${t.cycleDay(tp.cycleDay, tp.cycleLength)}' : ''}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.todaysReview, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: d.minor,
            onChanged: (v) => s.setDay(d.copyWith(minor: v ?? false)),
            title: Text(t.minorReview, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(minorSub),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: d.major,
            onChanged: (v) => s.setDay(d.copyWith(major: v ?? false)),
            title: Text(t.majorReview, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(majorSub),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ]),
      ),
    );
  }

  Widget _streakCard(BuildContext context, AppLocalizations t, AppState s, bool ar) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final wd = intl.DateFormat.E(ar ? 'ar' : 'en');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.streakTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text.rich(TextSpan(children: [
            TextSpan(text: '${s.streak} ', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
            TextSpan(text: t.daysInARow, style: TextStyle(color: theme.hintColor)),
          ])),
          const SizedBox(height: 10),
          Row(children: [
            for (var i = 6; i >= 0; i--)
              Builder(builder: (_) {
                final day = DateTime(now.year, now.month, now.day - i);
                final lvl = s.days[dateKey(day)]?.level ?? 0;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(children: [
                      Container(
                        height: 30,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: lvl == 2
                              ? AppColors.green
                              : lvl == 1
                                  ? AppColors.green.withValues(alpha: .4)
                                  : theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(wd.format(day), style: TextStyle(fontSize: 11, color: theme.hintColor), overflow: TextOverflow.clip, maxLines: 1),
                    ]),
                  ),
                );
              }),
          ]),
          const SizedBox(height: 8),
          Text(t.streakHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
        ]),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.title, required this.sub, required this.max, required this.value, required this.onSet});
  final String title;
  final String sub;
  final int max;
  final int value;
  final ValueChanged<int> onSet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: theme.dividerColor.withValues(alpha: .4)))),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text(sub, style: TextStyle(fontSize: 13, color: theme.hintColor)),
          ]),
        ),
        if (max == 3)
          for (var i = 1; i <= 3; i++)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6),
              child: InkResponse(
                onTap: () => onSet(value == i ? i - 1 : i),
                radius: 26,
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: value >= i ? primary : Colors.transparent,
                    border: Border.all(color: primary, width: 2),
                  ),
                  child: Text('$i',
                      style: TextStyle(fontWeight: FontWeight.w700, color: value >= i ? theme.colorScheme.onPrimary : primary)),
                ),
              ),
            )
        else ...[
          IconButton.filledTonal(onPressed: value > 0 ? () => onSet(value - 1) : null, icon: const Icon(Icons.remove)),
          SizedBox(
            width: 48,
            child: Text('$value/7',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: value >= 7 ? AppColors.green : null)),
          ),
          IconButton.filledTonal(onPressed: value < 7 ? () => onSet(value + 1) : null, icon: const Icon(Icons.add)),
        ],
      ]),
    );
  }
}

class _Ring extends CustomPainter {
  _Ring(this.progress, this.track);
  final double progress;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 11.0;
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final bg = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final fg = Paint()
      ..color = AppColors.green
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(r, 0, math.pi * 2, false, bg);
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * progress.clamp(0, 1), false, fg);
  }

  @override
  bool shouldRepaint(_Ring old) => old.progress != progress || old.track != track;
}
