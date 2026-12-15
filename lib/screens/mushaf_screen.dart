import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/quran_api.dart';
import '../state/app_state.dart';
import '../theme.dart';

const _arDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
String arNum(int n) => n.toString().split('').map((c) => _arDigits[int.parse(c)]).join();

/// Reads the mushaf page by page and recites verses with a chosen reciter.
class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key});
  @override
  State<MushafScreen> createState() => MushafScreenState();
}

class MushafScreenState extends State<MushafScreen> {
  late final PageController _pager;
  final _player = AudioPlayer();
  StreamSubscription<PlayerState>? _sub;
  int _page = 1;
  List<Ayah> _queue = [];
  int _qi = 0;
  int _rep = 1;
  int _repDone = 0;
  int? _playingId;
  final Map<int, Future<List<Ayah>>> _cache = {};

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    final tp = s.todayPlan;
    _page = (tp != null && tp.suggested.isNotEmpty) ? tp.suggested.first : (s.plan?.newPages.firstOrNull ?? s.plan?.memorized.firstOrNull ?? 1);
    _pager = PageController(initialPage: _page - 1);
    _sub = _player.playerStateStream.listen((st) {
      if (st.processingState == ProcessingState.completed) _advance();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _player.dispose();
    _pager.dispose();
    super.dispose();
  }

  void jumpTo(int page) {
    if (_pager.hasClients) _pager.jumpToPage(page - 1);
    setState(() => _page = page);
  }

  Future<List<Ayah>> _load(int page) => _cache.putIfAbsent(page, () => QuranApi.page(page));

  Future<void> _playFrom(List<Ayah> ayahs, int index) async {
    _queue = ayahs;
    _qi = index;
    _repDone = 0;
    await _playCurrent();
  }

  Future<void> _playCurrent() async {
    if (_qi >= _queue.length) return _stop();
    final a = _queue[_qi];
    setState(() => _playingId = a.id);
    try {
      await _player.setUrl(QuranApi.audioUrl(context.read<AppState>().reciter, a.id));
      await _player.play();
    } catch (_) {
      _stop();
    }
  }

  void _advance() {
    _repDone++;
    if (_repDone < _rep) {
      _player.seek(Duration.zero);
      _player.play();
      return;
    }
    _repDone = 0;
    _qi++;
    _playCurrent();
  }

  Future<void> _stop() async {
    await _player.stop();
    if (mounted) setState(() => _playingId = null);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);
    return Column(children: [
      Expanded(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: PageView.builder(
            controller: _pager,
            itemCount: Quran.pageCount,
            onPageChanged: (i) {
              _stop();
              setState(() => _page = i + 1);
            },
            itemBuilder: (_, i) => _PageView(
              page: i + 1,
              load: _load,
              playingId: _playingId,
              onTapAyah: (ayahs, idx) => _playFrom(ayahs, idx),
            ),
          ),
        ),
      ),
      Material(
        color: theme.cardTheme.color,
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          child: Row(children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(44, 44)),
              onPressed: () async {
                if (_playingId != null) return _stop();
                final ayahs = await _load(_page);
                await _playFrom(ayahs, 0);
              },
              icon: Icon(_playingId != null ? Icons.stop : Icons.play_arrow),
              label: Text(_playingId != null ? t.stop : t.playPage),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButton<String>(
                isExpanded: true,
                value: s.reciter,
                underline: const SizedBox(),
                items: [
                  for (final r in QuranApi.reciters)
                    DropdownMenuItem(value: r.id, child: Text(ar ? r.nameAr : r.nameEn, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) {
                  if (v != null) s.setReciter(v);
                },
              ),
            ),
            Tooltip(
              message: t.repeat,
              child: DropdownButton<int>(
                value: _rep,
                underline: const SizedBox(),
                items: [for (final n in [1, 3, 5, 10]) DropdownMenuItem(value: n, child: Text('×$n'))],
                onChanged: (v) => setState(() => _rep = v ?? 1),
              ),
            ),
          ]),
        ),
      ),
    ]);
  }
}

class _PageView extends StatefulWidget {
  const _PageView({required this.page, required this.load, required this.playingId, required this.onTapAyah});
  final int page;
  final Future<List<Ayah>> Function(int) load;
  final int? playingId;
  final void Function(List<Ayah>, int) onTapAyah;

  @override
  State<_PageView> createState() => _PageViewState();
}

class _PageViewState extends State<_PageView> {
  late Future<List<Ayah>> _future;
  final List<TapGestureRecognizer> _taps = [];

  @override
  void initState() {
    super.initState();
    _future = widget.load(widget.page);
  }

  @override
  void dispose() {
    for (final r in _taps) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    final surahs = Quran.surahsOnPage(widget.page).map((s) => Quran.surahName(s, arabic: true)).join(' · ');
    return FutureBuilder<List<Ayah>>(
      future: _future,
      builder: (context, snap) {
        Widget body;
        if (snap.hasError) {
          final appDir = Localizations.localeOf(context).languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr;
          body = Directionality(
            textDirection: appDir,
            child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(t.loadError, textAlign: TextAlign.center),
              const SizedBox(height: 10),
              OutlinedButton(onPressed: () => setState(() => _future = QuranApi.page(widget.page)), child: Text(t.retry)),
            ]),
            ),
          );
        } else if (!snap.hasData) {
          body = const Center(child: CircularProgressIndicator());
        } else {
          final ayahs = snap.data!;
          for (final r in _taps) {
            r.dispose();
          }
          _taps.clear();
          final blocks = <Widget>[];
          var spans = <InlineSpan>[];
          void flush() {
            if (spans.isEmpty) return;
            blocks.add(Text.rich(
              TextSpan(children: spans),
              textAlign: TextAlign.justify,
              style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 22, height: 2.1, color: ink),
            ));
            spans = [];
          }

          for (var i = 0; i < ayahs.length; i++) {
            final a = ayahs[i];
            if (a.number == 1) {
              flush();
              blocks.add(_SurahHeader(surah: a.surah));
            }
            final tap = TapGestureRecognizer()..onTap = () => widget.onTapAyah(ayahs, i);
            _taps.add(tap);
            final playing = widget.playingId == a.id;
            spans.add(TextSpan(
              text: '${a.text} ',
              recognizer: tap,
              style: playing ? TextStyle(backgroundColor: AppColors.gold.withValues(alpha: .28)) : null,
            ));
            spans.add(TextSpan(text: '﴿${arNum(a.number)}﴾ ', style: const TextStyle(color: AppColors.deep)));
          }
          flush();
          body = ListView(padding: const EdgeInsets.fromLTRB(18, 6, 18, 18), children: blocks);
        }
        return Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
            child: Row(children: [
              Expanded(child: Text(surahs, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
              Text('الجزء ${arNum(Quran.juzOfPage(widget.page))} · ${arNum(widget.page)}',
                  style: TextStyle(color: theme.hintColor)),
            ]),
          ),
          const Divider(height: 1),
          Expanded(child: body),
          if (widget.page == 1 || widget.page == Quran.pageCount)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(t.sourceNote, style: TextStyle(fontSize: 11, color: theme.hintColor), textAlign: TextAlign.center),
            ),
        ]);
      },
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.surah});
  final int surah;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.gold, width: 1.5),
            borderRadius: BorderRadius.circular(10),
            color: AppColors.gold.withValues(alpha: .08),
          ),
          child: Text('سورة ${Quran.surahName(surah, arabic: true)}',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 22, color: ink, height: 1.8)),
        ),
        if (surah != 1 && surah != 9)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(QuranApi.basmala,
                textAlign: TextAlign.center, style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 21, color: ink, height: 2)),
          ),
      ]),
    );
  }
}
