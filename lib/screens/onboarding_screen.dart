import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../logic/schedule.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/language_switch.dart';

enum SetupMode { all, review, hifz }

/// Four steps: riwayah, what you know (review), what to memorize, your pace.
/// Also used to edit an existing plan (pass [initial]): the whole plan, the review part
/// or the memorization part ([mode]).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.initial, this.mode = SetupMode.all});
  final Plan? initial;
  final SetupMode mode;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  late final List<int> _steps = switch (widget.mode) {
    SetupMode.all => [0, 1, 2, 3],
    SetupMode.review => [1, 3],
    SetupMode.hifz => [2, 3],
  };
  bool get _showReview => widget.mode != SetupMode.hifz;
  bool get _showHifz => widget.mode != SetupMode.review;
  Riwayah _riwayah = Riwayah.hafs;
  Set<int> _known = {};
  Set<int> _next = {};
  bool _fromEnd = false;
  late DateTime _start;
  int _newPerDay = 1;
  int _reviewPerDay = 20;
  int _daysPerWeek = 6;
  bool _testWeek = false;

  static final _presets = <(String, List<int>)>[
    ('presetJuz30', [for (var s = 78; s <= 114; s++) s]),
    ('presetJuz29', [for (var s = 67; s <= 77; s++) s]),
    ('presetJuz28', [for (var s = 58; s <= 66; s++) s]),
    ('presetBaqarah', [2]),
    ('presetAll', [for (var s = 1; s <= 114; s++) s]),
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _start = DateTime(now.year, now.month, now.day);
    final p = widget.initial;
    if (p != null) {
      _riwayah = p.riwayah;
      final review = p.reviewPages.toSet();
      final fresh = p.newPages.toSet();
      _known = {
        for (var s = 1; s <= 114; s++)
          if (Quran.pagesOfSurahs(_riwayah, [s]).every(review.contains)) s,
      };
      _next = {
        for (var s = 1; s <= 114; s++)
          if (!_known.contains(s) && Quran.pagesOfSurahs(_riwayah, [s]).any(fresh.contains)) s,
      };
      _fromEnd = p.newPages.length > 1 && p.newPages.first > p.newPages.last;
      _start = p.start;
      _newPerDay = p.newPerDay;
      _reviewPerDay = p.reviewPerDay;
      _daysPerWeek = p.daysPerWeek;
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

  List<int> get _reviewPages => Quran.pagesOfSurahs(_riwayah, _known);
  List<int> get _newPages =>
      Quran.orderedPages(_riwayah, _next.difference(_known), fromEnd: _fromEnd, exclude: _reviewPages.toSet());

  Plan get _plan => Plan(
        riwayah: _riwayah,
        start: _start,
        reviewPages: _reviewPages,
        newPages: _newPages,
        newPerDay: _newPerDay,
        reviewPerDay: _reviewPerDay,
        daysPerWeek: _daysPerWeek,
        testWeek: _testWeek && _known.isNotEmpty,
      );

  Future<void> _finish() async {
    final nav = Navigator.of(context);
    await context.read<AppState>().setPlan(_plan);
    if (widget.initial != null && nav.canPop()) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final ar = isArabic(context);
    final titles = [t.stepRiwayah, t.stepReview, t.stepNew, t.stepPace];
    final hints = ['', t.stepReviewHint, t.stepNewHint, ''];
    final cur = _steps[_step];
    final last = _step == _steps.length - 1;
    final canFinish = _known.isNotEmpty || _next.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Text(switch (widget.mode) {
          SetupMode.review => t.editReview,
          SetupMode.hifz => t.editHifz,
          _ => t.setupTitle,
        }),
        actions: const [Padding(padding: EdgeInsetsDirectional.only(end: 12), child: LanguageSwitch(onDark: true))],
      ),
      body: Column(children: [
        LinearProgressIndicator(value: (_step + 1) / _steps.length, color: AppColors.gold, minHeight: 4),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titles[cur], style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            if (hints[cur].isNotEmpty) Text(hints[cur], style: TextStyle(color: Theme.of(context).hintColor)),
          ]),
        ),
        Expanded(
          child: switch (cur) {
            0 => _riwayahStep(t),
            1 => Column(children: [
                _presetRow(t, (s) => setState(() {
                      _known = {..._known, ...s};
                      _next = _next.difference(_known);
                    }), () => setState(() => _known = {})),
                Expanded(
                  child: SurahPicker(
                    riwayah: _riwayah,
                    selected: _known,
                    arabic: ar,
                    onChanged: (s) => setState(() {
                      _known = s;
                      _next = _next.difference(s);
                    }),
                  ),
                ),
              ]),
            2 => Column(children: [
                _presetRow(t, (s) => setState(() => _next = {..._next, ...s}.difference(_known)),
                    () => setState(() => _next = {})),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(value: false, label: Text(t.orderStart)),
                      ButtonSegment(value: true, label: Text(t.orderEnd)),
                    ],
                    selected: {_fromEnd},
                    onSelectionChanged: (v) => setState(() => _fromEnd = v.first),
                  ),
                ),
                Expanded(
                  child: SurahPicker(
                    riwayah: _riwayah,
                    selected: _next,
                    disabled: _known,
                    arabic: ar,
                    onChanged: (s) => setState(() => _next = s),
                  ),
                ),
              ]),
            _ => _paceStep(t, ar),
          },
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(children: [
              if (_step > 0) ...[
                Expanded(child: OutlinedButton(onPressed: () => setState(() => _step--), child: Text(t.back))),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: !last ? () => setState(() => _step++) : (canFinish ? _finish : null),
                  child: Text(switch (cur) {
                    _ when last => widget.initial == null ? t.startPlan : t.save,
                    1 => '${t.next} · ${t.selectedPages(_reviewPages.length)}',
                    2 => '${t.next} · ${t.selectedPages(_newPages.length)}',
                    _ => t.next,
                  }),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _riwayahStep(AppLocalizations t) {
    Widget card(Riwayah r, String title, String hint, String sample) {
      final on = _riwayah == r;
      return Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: on ? AppColors.gold : Theme.of(context).dividerColor, width: on ? 2.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => setState(() {
            if (_riwayah != r) {
              _riwayah = r;
            }
          }),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              Icon(on ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: AppColors.gold),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text(hint, style: TextStyle(color: Theme.of(context).hintColor)),
                  const SizedBox(height: 8),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(sample,
                        style: TextStyle(fontFamily: r == Riwayah.warsh ? 'KFGQPCWarsh' : 'KFGQPCHafs', fontSize: 22, height: 1.9)),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );
    }

    return ListView(padding: const EdgeInsets.all(16), children: [
      card(Riwayah.hafs, t.hafs, t.hafsHint, 'مَٰلِكِ يَوۡمِ ٱلدِّينِ'),
      card(Riwayah.warsh, t.warsh, t.warshHint, 'مَلِكِ يَوْمِ اِ۬لدِّينِۖ'),
    ]);
  }

  Widget _presetRow(AppLocalizations t, ValueChanged<List<int>> add, VoidCallback clear) => SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          children: [
            for (final (key, surahs) in _presets)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ActionChip(label: Text(_presetLabel(t, key)), onPressed: () => add(surahs)),
              ),
            ActionChip(avatar: const Icon(Icons.clear, size: 18), label: Text(t.clearAll), onPressed: clear),
          ],
        ),
      );

  Widget _paceStep(AppLocalizations t, bool ar) {
    final fmt = intl.DateFormat.yMMMMEEEEd(ar ? 'ar' : 'en');
    final short = intl.DateFormat.yMMMd(ar ? 'ar' : 'en');
    final sched = _known.isEmpty && _next.isEmpty ? null : Schedule.build(_plan);
    Widget choice<T>(String label, String? hint, List<T> values, T value, ValueChanged<T> on, String Function(T) text) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (hint != null) Text(hint, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, children: [
              for (final v in values) ChoiceChip(label: Text(text(v)), selected: v == value, onSelected: (_) => on(v)),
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
            final d = await showDatePicker(context: context, initialDate: _start, firstDate: DateTime(2024), lastDate: DateTime(2035));
            if (d != null) setState(() => _start = d);
          },
        ),
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(children: [
            if (_showHifz && _newPages.isNotEmpty) ...[
              choice<int>(t.newPerDay, null, const [1, 2, 3, 4, 5], _newPerDay, (v) => setState(() => _newPerDay = v), (v) => '$v'),
              choice<int>(t.daysPerWeek, t.daysPerWeekHint, const [5, 6, 7], _daysPerWeek, (v) => setState(() => _daysPerWeek = v), (v) => '$v'),
            ],
            if (_showReview)
              choice<int>(t.reviewPerDay, t.reviewPerDayHint, const [10, 20, 40, 60], _reviewPerDay,
                  (v) => setState(() => _reviewPerDay = v), (v) => '$v'),
            if (_showReview && _known.isNotEmpty)
              SwitchListTile(
                value: _testWeek,
                onChanged: (v) => setState(() => _testWeek = v),
                title: Text(t.testWeekTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(t.testWeekHint),
              ),
          ]),
        ),
      ),
      if (sched != null)
        Card(
          color: AppColors.deep,
          child: ListTile(
            leading: const Icon(Icons.flag_outlined, color: AppColors.gold),
            title: Text(
              _newPages.isEmpty ? t.reviewOnly : t.finishOn(sched.days.where((d) => d.kind != DayKind.review).length, short.format(sched.lastNewDay)),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
            subtitle: Text('${t.selectedPages(_reviewPages.length)} · ${t.selectedPages(_newPages.length)}',
                style: const TextStyle(color: Colors.white70)),
          ),
        )
      else
        Padding(padding: const EdgeInsets.all(8), child: Text(t.needSomething, style: TextStyle(color: Theme.of(context).colorScheme.error))),
    ]);
  }
}

/// Searchable list of the 114 surahs with checkboxes.
class SurahPicker extends StatefulWidget {
  const SurahPicker({
    super.key,
    required this.riwayah,
    required this.selected,
    required this.onChanged,
    required this.arabic,
    this.disabled = const {},
  });
  final Riwayah riwayah;
  final Set<int> selected;
  final Set<int> disabled;
  final bool arabic;
  final ValueChanged<Set<int>> onChanged;

  @override
  State<SurahPicker> createState() => _SurahPickerState();
}

class _SurahPickerState extends State<SurahPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final items = [
      for (var s = 1; s <= 114; s++)
        if (_q.isEmpty ||
            Quran.surahName(s, arabic: true).contains(_q) ||
            Quran.surahName(s, arabic: false).toLowerCase().contains(_q.toLowerCase()) ||
            '$s' == _q)
          s,
    ];
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
        child: TextField(
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: t.searchSurah, isDense: true),
          onChanged: (v) => setState(() => _q = v.trim()),
        ),
      ),
      Expanded(
        child: ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final s = items[i];
            final off = widget.disabled.contains(s);
            final on = widget.selected.contains(s) || off;
            final sp = Quran.startPage(widget.riwayah, s);
            return CheckboxListTile(
              value: on,
              onChanged: off
                  ? null
                  : (v) {
                      final n = {...widget.selected};
                      v == true ? n.add(s) : n.remove(s);
                      widget.onChanged(n);
                    },
              title: Text('$s. ${Quran.surahName(s, arabic: widget.arabic)}'),
              subtitle: Text('${t.juzN(Quran.juzOfPage(widget.riwayah, sp))} · ${t.pageN(sp)}', style: const TextStyle(fontSize: 13)),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
            );
          },
        ),
      ),
    ]);
  }
}
