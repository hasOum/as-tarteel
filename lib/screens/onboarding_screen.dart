import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../logic/schedule.dart';
import '../models/models.dart';
import '../services/quran_text.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/gradients.dart';
import '../widgets/language_switch.dart';
import '../widgets/plan_words.dart';
import '../widgets/portion.dart';

enum SetupMode { all, review, hifz }

enum _Step { intro, riwayah, review, hifz, begin, pace }

/// The setup: intro, riwayah, what you review, what you memorize, how you begin, your pace.
/// Also edits an existing plan ([initial]): all of it, only the review part, or only the hifz part.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.initial, this.mode = SetupMode.all});
  final Plan? initial;
  final SetupMode mode;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _i = 0;
  List<_Step> get _steps => switch (widget.mode) {
    SetupMode.all => [if (widget.initial == null) _Step.intro, _Step.riwayah, _Step.review, _Step.hifz, if (_review.isNotEmpty) _Step.begin, _Step.pace],
    SetupMode.review => [_Step.review, if (_review.isNotEmpty) _Step.begin, _Step.pace],
    SetupMode.hifz => [_Step.hifz, _Step.pace],
  };
  bool get _showReview => widget.mode != SetupMode.hifz;
  bool get _showHifz => widget.mode != SetupMode.review;

  Riwayah _riwayah = Riwayah.hafs;
  Set<int> _review = {};
  Set<int> _new = {};
  Unit _reviewUnit = Unit.surah;
  Unit _newUnit = Unit.surah;
  bool _fromEnd = false;
  late DateTime _start;
  int _newPerDay = 1;
  int _reviewPerDay = 20;
  int _daysPerWeek = 6;
  List<int>? _weekdays; // null until chosen: the first days of the week from the start date
  bool _halfPage = false;
  int _minorPages = 20;
  RepMethod _method = RepMethod.classic;
  bool _ownMethod = false; // the steps are set one by one
  bool _testWeek = false;

  static const _methods = [RepMethod.classic, RepMethod.short, RepMethod.none];

  static final _presets = <(String, Unit, List<int>)>[
    ('presetJuz30', Unit.juz, [30]),
    ('presetJuz29', Unit.juz, [29]),
    ('presetJuz28', Unit.juz, [28]),
    ('presetBaqarah', Unit.surah, [2]),
    ('presetAll', Unit.juz, [for (var j = 1; j <= 30; j++) j]),
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _start = DateTime(now.year, now.month, now.day);
    final p = widget.initial;
    if (p != null) {
      _riwayah = p.riwayah;
      _review = p.reviewPages.toSet();
      _new = p.newPages.toSet();
      _reviewUnit = p.reviewUnit;
      _newUnit = p.newUnit;
      _fromEnd = p.fromEnd || (p.newPages.length > 1 && p.newPages.first > p.newPages.last);
      _start = p.start;
      _newPerDay = p.newPerDay;
      _reviewPerDay = p.reviewPerDay;
      _daysPerWeek = p.daysPerWeek;
      _weekdays = p.weekdays;
      _halfPage = p.halfPage;
      _minorPages = p.minorPages;
      _method = p.method;
      _ownMethod = !_methods.contains(p.method);
      _testWeek = p.testWeek;
    }
  }

  String _presetLabel(AppLocalizations t, String key) => switch (key) {
        'presetJuz30' => t.presetJuz30,
        'presetJuz29' => t.presetJuz29,
        'presetJuz28' => t.presetJuz28,
        'presetBaqarah' => t.presetBaqarah,
        _ => t.presetAll,
      };

  List<int> _presetPages(Unit u, List<int> ids) => {
        for (final (n, ps) in Quran.groups(_riwayah, u))
          if (ids.contains(n)) ...ps,
      }.toList();

  List<int> get _reviewPages => _review.toList()..sort();
  List<int> get _newPages => Quran.orderByGroups(_riwayah, _newUnit, _new.difference(_review), fromEnd: _fromEnd);

  List<(int, String)> _reviewChoices(AppLocalizations t) => switch (_reviewUnit) {
        Unit.juz => [(5, t.quarterJuz), (10, t.halfJuz), (20, t.oneJuz), (40, t.twoJuz), (60, t.threeJuz), (100, t.fiveJuz)],
        Unit.hizb => [(5, t.halfHizb), (10, t.oneHizb), (20, t.twoHizb), (40, t.fourHizb)],
        _ => [for (final n in [5, 10, 20, 40, 60, 100]) (n, t.pagesN(n))],
      };

  /// A plan starts today or later; a plan already running can keep its own start date.
  DateTime get _firstStart {
    final today = dayOnly(DateTime.now());
    final s = widget.initial?.start;
    return s != null && s.isBefore(today) ? s : today;
  }

  bool get _begun => widget.initial != null && context.read<AppState>().begun;

  /// Choosing another way to begin, once the plan has begun, starts a new schedule today.
  bool get _restarts => _begun && _review.isNotEmpty && _testWeek != widget.initial!.testWeek;

  Plan get _plan {
    final old = widget.initial;
    return old == null ? _edited : editPlan(old, _edited, DateTime.now());
  }

  Plan get _edited => Plan(
        riwayah: _riwayah,
        start: _restarts ? dayOnly(DateTime.now()) : _start,
        reviewPages: _reviewPages,
        newPages: _newPages,
        newPerDay: _newPerDay,
        reviewPerDay: _reviewPerDay,
        daysPerWeek: _weekdays?.length ?? _daysPerWeek,
        hifzWeekdays: _weekdays,
        halfPage: _halfPage,
        minorPages: _minorPages,
        method: _method,
        testWeek: _testWeek && _review.isNotEmpty,
        reviewUnit: _reviewUnit,
        newUnit: _newUnit,
        fromEnd: _fromEnd,
      );

  Future<void> _finish() async {
    final nav = Navigator.of(context);
    final s = context.read<AppState>();
    if (_restarts) {
      await s.restartFromToday(edited: _plan, testWeek: _testWeek);
    } else {
      await s.setPlan(_plan);
    }
    if (widget.initial != null && nav.canPop()) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final ar = isArabic(context);
    final step = _steps[_i];
    final last = _i == _steps.length - 1;
    final canFinish = _review.isNotEmpty || _new.isNotEmpty;
    final (title, hint) = switch (step) {
      _Step.intro => (t.introTitle, ''),
      _Step.riwayah => (t.stepRiwayah, ''),
      _Step.review => (t.stepReview, t.stepReviewHint),
      _Step.hifz => (t.stepNew, t.stepNewHint),
      _Step.begin => (t.stepBegin, _begun ? t.beginEditHint : t.stepBeginHint),
      _Step.pace => (t.stepPace, ''),
    };
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GradientBar(),
        title: Text(switch (widget.mode) {
          SetupMode.review => t.editReview,
          SetupMode.hifz => t.editHifz,
          _ => t.setupTitle,
        }),
        actions: const [Padding(padding: EdgeInsetsDirectional.only(end: 12), child: LanguageSwitch(onDark: true))],
      ),
      body: GradientBody(child: Column(children: [
        GradientProgress(value: (_i + 1) / _steps.length, minHeight: 4, radius: 0, track: Theme.of(context).colorScheme.surfaceContainerHighest),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            if (hint.isNotEmpty) Text(hint, style: TextStyle(color: Theme.of(context).hintColor)),
          ]),
        ),
        Expanded(
          child: switch (step) {
            _Step.intro => _intro(t),
            _Step.riwayah => _riwayahStep(t),
            _Step.review => Column(children: [
                _presetRow(t, (u, ps) => setState(() {
                      _reviewUnit = u;
                      _review = {..._review, ...ps};
                      _new = _new.difference(_review);
                    }), () => setState(() => _review = {})),
                Expanded(
                  child: PortionPicker(
                    riwayah: _riwayah,
                    unit: _reviewUnit,
                    pages: _review,
                    onChanged: (u, ps) => setState(() {
                      _reviewUnit = u;
                      _review = ps;
                      _new = _new.difference(ps);
                    }),
                  ),
                ),
              ]),
            _Step.hifz => Column(children: [
                _presetRow(t, (u, ps) => setState(() {
                      _newUnit = u;
                      _new = {..._new, ...ps}.difference(_review);
                    }), () => setState(() => _new = {})),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(value: false, label: Text(t.orderStart)),
                        ButtonSegment(value: true, label: Text(t.orderEnd)),
                      ],
                      selected: {_fromEnd},
                      onSelectionChanged: (v) => setState(() => _fromEnd = v.first),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: PortionPicker(
                    riwayah: _riwayah,
                    unit: _newUnit,
                    pages: _new,
                    disabled: _review,
                    onChanged: (u, ps) => setState(() {
                      _newUnit = u;
                      _new = ps;
                    }),
                  ),
                ),
              ]),
            _Step.begin => ListView(padding: const EdgeInsets.all(16), children: [
                BeginChoice(testWeek: _testWeek, hasNew: _new.isNotEmpty, onChanged: (v) => setState(() => _testWeek = v)),
              ]),
            _Step.pace => _paceStep(t, ar),
          },
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(children: [
              if (_i > 0) ...[
                Expanded(child: OutlinedButton(onPressed: () => setState(() => _i--), child: Text(t.back))),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: !last ? _next : (canFinish ? _finish : null),
                  child: Text(switch (step) {
                    _ when last => widget.initial == null ? t.startPlan : t.save,
                    _Step.intro => t.letsStart,
                    _Step.review => '${t.next} · ${t.selectedPages(_review.length)}',
                    _Step.hifz => '${t.next} · ${t.selectedPages(_newPages.length)}',
                    _ => t.next,
                  }),
                ),
              ),
            ]),
          ),
        ),
      ])),
    );
  }

  void _next() {
    final t = AppLocalizations.of(context);
    setState(() {
      _i++;
      // Keep the daily review amount among the choices of the chosen unit.
      final choices = _reviewChoices(t);
      if (!choices.any((c) => c.$1 == _reviewPerDay)) _reviewPerDay = 20;
    });
  }

  Widget _intro(AppLocalizations t) {
    final items = [
      (Icons.autorenew, t.introReview),
      (Icons.add_task, t.introHifz),
      (Icons.today, t.introToday),
      (Icons.calendar_month, t.introSchedule),
      (Icons.grid_view, t.introPages),
      (Icons.menu_book, t.introMushaf),
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(t.introBody, style: const TextStyle(fontSize: 16)),
      const SizedBox(height: 12),
      for (final (icon, text) in items)
        Card(
          child: ListTile(
            leading: GradientBadge(child: Icon(icon)),
            title: Text(text),
          ),
        ),
    ]);
  }

  Widget _riwayahStep(AppLocalizations t) {
    Widget card(Riwayah r, String hint, String sample) {
      final on = _riwayah == r;
      return Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: on ? AppColors.gold : Theme.of(context).dividerColor, width: on ? 2.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => setState(() => _riwayah = r),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              Icon(on ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: AppColors.gold),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(riwayahName(t, r), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text(hint, style: TextStyle(color: Theme.of(context).hintColor)),
                  const SizedBox(height: 8),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(sample,
                        style: TextStyle(fontFamily: QuranText.fontFamily(r), fontSize: 22, height: 1.9)),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );
    }

    return ListView(padding: const EdgeInsets.all(16), children: [
      card(Riwayah.hafs, t.hafsHint, 'مَٰلِكِ يَوۡمِ ٱلدِّينِ'),
      card(Riwayah.warsh, t.warshHint, 'مَلِكِ يَوْمِ اِ۬لدِّينِۖ'),
      card(Riwayah.qalun, t.qalunHint, 'مَلِكِ يَوْمِ اِ۬لدِّينِۖ'),
    ]);
  }

  Widget _presetRow(AppLocalizations t, void Function(Unit, List<int>) add, VoidCallback clear) => SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          children: [
            for (final (key, unit, ids) in _presets)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ActionChip(label: Text(_presetLabel(t, key)), onPressed: () => add(unit, _presetPages(unit, ids))),
              ),
            ActionChip(avatar: const Icon(Icons.clear, size: 18), label: Text(t.clearAll), onPressed: clear),
          ],
        ),
      );

  Widget _section(String label, String hint, List<Widget> children) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(hint, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13)),
          const SizedBox(height: 6),
          ...children,
        ]),
      );

  /// The days of the week for new pages, starting from the first day of the week where the user lives.
  Widget _weekdayChoice(AppLocalizations t, List<int> on, bool ar) {
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex; // 0 = Sunday
    final names = intl.DateFormat.E(ar ? 'ar' : 'en');
    return _section(t.hifzDays, t.daysPerWeekHint, [
      Wrap(spacing: 8, runSpacing: 6, children: [
        for (var i = 0; i < 7; i++)
          Builder(builder: (_) {
            final day = (first + i + 6) % 7 + 1; // 1 = Monday
            return FilterChip(
              label: Text(names.format(DateTime(2024, 1, day))), // 1 January 2024 was a Monday
              selected: on.contains(day),
              // At least one day stays chosen.
              onSelected: (v) {
                final days = v ? ([...on, day]..sort()) : on.where((d) => d != day).toList();
                if (days.isNotEmpty) setState(() => _weekdays = days);
              },
            );
          }),
      ]),
    ]);
  }

  /// How each new page is repeated: a ready method, no counting, or the user's own numbers.
  Widget _methodChoice(AppLocalizations t) {
    final labels = [t.counterTitle, t.methodShort, t.methodNone];
    final steps = [t.listen, t.readMushaf, t.reciteMemory, t.afterDhuhr, t.afterAsr, t.afterMaghrib];
    return _section(t.methodChoice, widget.initial == null ? t.methodChoiceHint : t.methodEditHint, [
      Wrap(spacing: 8, runSpacing: 6, children: [
        for (final (i, m) in _methods.indexed)
          ChoiceChip(
            label: Text(labels[i]),
            selected: !_ownMethod && _method == m,
            onSelected: (_) => setState(() {
              _method = m;
              _ownMethod = false;
            }),
          ),
        ChoiceChip(label: Text(t.methodOwn), selected: _ownMethod, onSelected: (_) => setState(() => _ownMethod = true)),
      ]),
      if (_ownMethod) ...[
        for (final (i, (k, n)) in _method.steps.indexed)
          _RepsRow(label: steps[i], value: n, onSet: (v) => setState(() => _method = _method.withStep(k, v))),
        Row(children: [
          Expanded(child: Text(t.inWitr)),
          Switch(value: _method.witr, onChanged: (v) => setState(() => _method = _method.withWitr(v))),
        ]),
      ],
    ]);
  }

  Widget _paceStep(AppLocalizations t, bool ar) {
    final fmt = intl.DateFormat.yMMMMEEEEd(ar ? 'ar' : 'en');
    final canBuild = _review.isNotEmpty || _new.isNotEmpty;
    final plan = _plan;
    final sched = canBuild ? Schedule.build(plan) : null;
    Widget choice<T>(String label, String? hint, List<(T, String)> values, T value, ValueChanged<T> on) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (hint != null) Text(hint, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 6, children: [
              for (final (v, l) in values) ChoiceChip(label: Text(l), selected: v == value, onSelected: (_) => on(v)),
            ]),
          ]),
        );
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (_showHifz)
        Card(
          child: ListTile(
            leading: const Icon(Icons.event),
            title: Text(t.startDate),
            subtitle: Text(fmt.format(_start)),
            onTap: () async {
              final d = await showDatePicker(context: context, initialDate: _start, firstDate: _firstStart, lastDate: DateTime(2035));
              if (d != null) setState(() => _start = d);
            },
          ),
        ),
      Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (_showHifz && _newPages.isNotEmpty) ...[
              choice<int>(t.newPerDay, _halfPage ? t.halfPageHint : null,
                  [(0, t.halfPage), for (final n in [1, 2, 3, 4, 5, 10]) (n, t.pagesN(n))], _halfPage ? 0 : _newPerDay,
                  (v) => setState(() {
                        _halfPage = v == 0;
                        _newPerDay = v == 0 ? 1 : v;
                      })),
              _weekdayChoice(t, plan.weekdays, ar),
              _methodChoice(t),
              choice<int>(t.minorReview, t.minorChoiceHint, [for (final n in [5, 10, 20, 40]) (n, t.pagesN(n))], _minorPages,
                  (v) => setState(() => _minorPages = v)),
            ],
            if (_showReview && _review.isNotEmpty)
              choice<int>(t.reviewPerDay, t.reviewPerDayHint, _reviewChoices(t), _reviewPerDay, (v) => setState(() => _reviewPerDay = v)),
          ]),
        ),
      ),
      if (sched != null)
        PlanWordsCard(plan: plan, schedule: sched)
      else
        Padding(padding: const EdgeInsets.all(8), child: Text(t.needSomething, style: TextStyle(color: Theme.of(context).colorScheme.error))),
    ]);
  }
}

/// The two ways to begin: check and colour the pages already memorized, or go straight to the plan.
class BeginChoice extends StatelessWidget {
  const BeginChoice({super.key, required this.testWeek, required this.hasNew, required this.onChanged});
  final bool testWeek;
  final bool hasNew; // there are new pages to memorize, not only a review
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget option(bool v, IconData icon, String title, String hint) {
      final on = testWeek == v;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Material(
          color: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: on ? AppColors.gold : theme.dividerColor, width: on ? 2.5 : 1),
          ),
          child: Semantics(
            selected: on,
            child: ListTile(
              leading: Icon(icon, color: AppColors.gold),
              title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(hint),
              trailing: Icon(on ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: AppColors.gold),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              onTap: on ? null : () => onChanged(v),
            ),
          ),
        ),
      );
    }

    return Column(children: [
      option(false, Icons.play_circle_outline, hasNew ? t.beginNow : t.beginNowReview, hasNew ? t.beginNowHint : t.beginNowReviewHint),
      option(true, Icons.palette_outlined, t.beginCheck, t.beginCheckHint),
    ]);
  }
}

/// The repetitions of one step, from 0 to [RepMethod.maxReps].
class _RepsRow extends StatelessWidget {
  const _RepsRow({required this.label, required this.value, required this.onSet});
  final String label;
  final int value;
  final ValueChanged<int> onSet;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(label)),
        IconButton(
          tooltip: '$label −1',
          onPressed: value > 0 ? () => onSet(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(width: 32, child: Text('$value', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
        IconButton(
          tooltip: '$label +1',
          onPressed: value < RepMethod.maxReps ? () => onSet(value + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ]);
}

/// "Your plan in words": the plan as plain sentences on a deep green card.
class PlanWordsCard extends StatelessWidget {
  const PlanWordsCard({super.key, required this.plan, required this.schedule, this.footer});
  final Plan plan;
  final Schedule schedule;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return GradientCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.planInWords, style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 6),
          for (final line in planInWords(t, plan, schedule, arabic: isArabic(context)))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('•  ', style: TextStyle(color: AppColors.goldLight)),
                Expanded(child: Text(line, style: const TextStyle(color: Colors.white, height: 1.5))),
              ]),
            ),
          if (footer != null) ...[const SizedBox(height: 6), footer!],
        ]),
      ),
    );
  }
}
