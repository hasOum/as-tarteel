import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/journal.dart';
import '../logic/similar.dart';
import '../services/quran_text.dart';
import '../state/app_state.dart';
import '../state/prefs.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/audio_report.dart';
import '../widgets/bookmarks.dart';
import '../widgets/more_cards.dart' show openWithState;
import '../widgets/tajweed.dart';
import 'record_screen.dart';
import 'similar_screen.dart';

const _arDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
String arNum(int n) => n.toString().split('').map((c) => _arDigits[int.parse(c)]).join();

const _hafsBasmala = 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';
const _plainBasmala = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

/// Reads the mushaf page by page in the user's riwayah, with audio.
/// Hafs: verse by verse (tap a verse to start there). Warsh and Qalun: the whole surah.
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
  int? _playingId; // verse id (Hafs) or -surah (Warsh, Qalun)
  bool _surahMode = false;
  bool _tajweed = false;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    final d = s.today;
    _page = (d != null && d.newPages.isNotEmpty)
        ? d.newPages.first
        : (s.plan?.newPages.firstOrNull ?? s.plan?.reviewPages.firstOrNull ?? 1);
    _pager = PageController(initialPage: _page - 1);
    _sub = _player.playerStateStream.listen((st) {
      if (st.processingState == ProcessingState.completed) _advance();
    });
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _tajweed = p.getBool('tajweed') ?? false);
    });
  }

  Future<void> _setTajweed(bool v) async {
    setState(() => _tajweed = v);
    final p = await SharedPreferences.getInstance();
    await p.setBool('tajweed', v);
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

  Future<void> _openBookmarks() async {
    final p = await showBookmarks(context);
    if (p != null && mounted) jumpTo(p);
  }

  Reciter get _reciter {
    final s = context.read<AppState>();
    return QuranText.reciter(s.riwayah, s.reciterId(s.riwayah));
  }

  Future<void> _playVerses(List<Ayah> ayahs, int index) async {
    _surahMode = false;
    _queue = ayahs;
    _qi = index;
    _repDone = 0;
    await _playCurrent();
  }

  Future<void> _playSurah(int surah) async {
    _surahMode = true;
    _repDone = 0;
    setState(() => _playingId = -surah);
    try {
      await _player.setUrl(QuranText.surahUrl(_reciter, surah));
      await _player.play();
    } catch (_) {
      _stop();
    }
  }

  Future<void> _playCurrent() async {
    if (_qi >= _queue.length) return _stop();
    final a = _queue[_qi];
    setState(() => _playingId = a.id);
    try {
      await _player.setUrl(QuranText.verseUrl(_reciter, a.id));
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
    if (_surahMode) {
      _stop();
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
    final r = s.riwayah;
    final ar = isArabic(context);
    final theme = Theme.of(context);
    final reciters = QuranText.reciters(r);
    final current = QuranText.reciter(r, s.reciterId(r));
    final bySurah = r.isNafi; // whole-surah audio, no tajweed colours
    final surahsHere = Quran.surahsOnPage(r, _page);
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
              key: ValueKey('${riwayahCode(r)}-${i + 1}-${_tajweed && !bySurah}'),
              riwayah: r,
              page: i + 1,
              tajweed: _tajweed && !bySurah,
              playingId: _playingId,
              onTapAyah: bySurah ? null : _playVerses,
              onBookmarks: _openBookmarks,
            ),
          ),
        ),
      ),
      Material(
        color: theme.cardTheme.color,
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (!bySurah)
              Row(children: [
                Expanded(
                  child: SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    value: _tajweed,
                    onChanged: _setTajweed,
                    title: Text(t.tajweedMushaf, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
                if (_tajweed)
                  IconButton(tooltip: t.tajweedLegend, icon: const Icon(Icons.palette_outlined), onPressed: () => showTajweedLegend(context)),
              ]),
            Row(children: [
              if (bySurah && _playingId == null && surahsHere.length > 1)
                PopupMenuButton<int>(
                  onSelected: _playSurah,
                  itemBuilder: (_) => [
                    for (final su in surahsHere) PopupMenuItem(value: su, child: Text(Quran.surahName(su, arabic: ar))),
                  ],
                  child: Chip(avatar: const Icon(Icons.play_arrow), label: Text(t.playSurah)),
                )
              else
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(44, 44)),
                  onPressed: () async {
                    if (_playingId != null) return _stop();
                    if (bySurah) return _playSurah(surahsHere.first);
                    await _playVerses(await QuranText.page(r, _page), 0);
                  },
                  icon: Icon(_playingId != null ? Icons.stop : Icons.play_arrow),
                  label: Text(_playingId != null ? t.stop : (bySurah ? t.playSurah : t.playPage)),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: current.id,
                  underline: const SizedBox(),
                  items: [
                    for (final rc in reciters)
                      DropdownMenuItem(value: rc.id, child: Text(ar ? rc.nameAr : rc.nameEn, overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (v) {
                    if (v != null) s.setReciter(r, v);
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
            _more(context, t, r),
            if (r == Riwayah.qalun)
              Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: .18), borderRadius: BorderRadius.circular(99)),
                  child: Text(t.beta, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
                Text(t.betaAudioNote, style: TextStyle(fontSize: 12, color: theme.hintColor)),
                TextButton.icon(
                  onPressed: () => showAudioReport(
                    context,
                    reciter: current,
                    page: _page,
                    surahs: surahsHere,
                    playing: _playingId == null ? null : -_playingId!,
                    seconds: _playingId == null ? null : _player.position.inSeconds,
                  ),
                  icon: const Icon(Icons.flag_outlined, size: 18),
                  label: Text(t.reportAudio),
                ),
              ]),
            if (bySurah) Text(t.surahAudioNote, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: theme.hintColor)),
          ]),
        ),
      ),
    ]);
  }
}

extension on MushafScreenState {
  /// Recording and the similar verses of this page.
  Widget _more(BuildContext context, AppLocalizations t, Riwayah r) => FutureBuilder(
        future: SimilarLibrary.load(r),
        builder: (context, snap) {
          final n = snap.data?.onPage(_page).length ?? 0;
          return Row(children: [
            Expanded(
              child: TextButton.icon(
                onPressed: () {
                  _stop();
                  openWithState(context, RecordScreen(page: _page));
                },
                icon: const Icon(Icons.mic_none, size: 20),
                label: Text(t.recShort),
              ),
            ),
            if (n > 0)
              Expanded(
                child: TextButton.icon(
                  onPressed: () => openWithState(context, SimilarScreen(page: _page)),
                  icon: const Icon(Icons.compare_outlined, size: 20),
                  label: FittedBox(child: Text(t.simOnPage(n))),
                ),
              ),
          ]);
        },
      );
}

class _PageView extends StatefulWidget {
  const _PageView({
    super.key,
    required this.riwayah,
    required this.page,
    required this.tajweed,
    required this.playingId,
    required this.onTapAyah,
    required this.onBookmarks,
  });
  final Riwayah riwayah;
  final int page;
  final bool tajweed;
  final int? playingId;
  final void Function(List<Ayah>, int)? onTapAyah;
  final VoidCallback onBookmarks;

  @override
  State<_PageView> createState() => _PageViewState();
}

/// The touches on a verse: a tap plays it (Hafs), holding it adds or removes its bookmark.
class _VerseTouch extends TapGestureRecognizer {
  _VerseTouch({VoidCallback? onPlay, required VoidCallback onHold}) {
    onTap = onPlay;
    _hold.onLongPress = onHold;
  }
  final _hold = LongPressGestureRecognizer();

  @override
  void addPointer(PointerDownEvent event) {
    super.addPointer(event);
    _hold.addPointer(event);
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }
}

class _PageViewState extends State<_PageView> {
  late final Future<List<Ayah>> _future = QuranText.page(widget.riwayah, widget.page);
  late final Future<List<TajweedAyah>>? _tajweedFuture = widget.tajweed ? QuranText.tajweedPage(widget.page) : null;
  final List<TapGestureRecognizer> _taps = [];

  _VerseTouch _touch(List<Ayah> ayahs, int i) {
    final a = ayahs[i];
    final r = _VerseTouch(
      onPlay: widget.onTapAyah == null ? null : () => widget.onTapAyah!(ayahs, i),
      onHold: () => toggleBookmark(
        context,
        Bookmark(riwayah: widget.riwayah, page: widget.page, surah: a.surah, ayah: a.number, at: DateTime.now()),
      ),
    );
    _taps.add(r);
    return r;
  }

  /// Gold behind the verse being played, the app's colour behind a bookmarked one.
  Color? _behind(AppState s, int surah, int ayah, {required bool playing}) => playing
      ? AppColors.gold.withValues(alpha: .25)
      : s.isBookmarked(Bookmark.verseId(widget.riwayah, surah, ayah))
          ? context.palette.main.withValues(alpha: .28)
          : null;

  @override
  void dispose() {
    for (final r in _taps) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    final r = widget.riwayah;
    final font = QuranText.fontFamily(r);
    final s = context.watch<AppState>();
    final t = AppLocalizations.of(context);
    final marked = s.isBookmarked(Bookmark.pageId(r, widget.page));
    final surahs = Quran.surahsOnPage(r, widget.page).map((s) => Quran.surahName(s, arabic: true)).join(' · ');
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(6, 2, 18, 0),
        child: Row(children: [
          Expanded(child: Text(surahs, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
          Text('الجزء ${arNum(Quran.juzOfPage(r, widget.page))} · ${arNum(widget.page)}', style: TextStyle(color: theme.hintColor)),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: marked ? t.removeBookmark : t.bookmarkPage,
            icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border, color: marked ? AppColors.gold : theme.hintColor),
            onPressed: () => toggleBookmark(context, Bookmark(riwayah: r, page: widget.page, at: DateTime.now())),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: t.bookmarks,
            icon: Icon(Icons.bookmarks_outlined, color: theme.hintColor),
            onPressed: widget.onBookmarks,
          ),
        ]),
      ),
      const Divider(height: 1),
      Expanded(
        child: FutureBuilder<List<Ayah>>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final ayahs = snap.data!;
            if (_tajweedFuture != null) return _tajweedBody(ayahs, ink, s);
            for (final x in _taps) {
              x.dispose();
            }
            _taps.clear();
            final blocks = <Widget>[];
            var spans = <InlineSpan>[];
            void flush() {
              if (spans.isEmpty) return;
              blocks.add(Text.rich(
                TextSpan(children: spans),
                textAlign: TextAlign.justify,
                style: TextStyle(fontFamily: font, fontSize: context.watch<Prefs>().quranScale * 23, height: 2.0, color: ink),
              ));
              spans = [];
            }

            for (var i = 0; i < ayahs.length; i++) {
              final a = ayahs[i];
              if (a.number == 1) {
                flush();
                blocks.add(_SurahHeader(riwayah: r, surah: a.surah));
              }
              final playing = widget.playingId == a.id || widget.playingId == -a.surah;
              spans.add(TextSpan(
                text: '${a.text} ',
                recognizer: _touch(ayahs, i),
                style: TextStyle(backgroundColor: _behind(s, a.surah, a.number, playing: playing)),
              ));
            }
            flush();
            return ListView(padding: const EdgeInsets.fromLTRB(18, 6, 18, 18), children: blocks);
          },
        ),
      ),
    ]);
  }
}

extension on _PageViewState {
  Widget _tajweedBody(List<Ayah> ayahs, Color ink, AppState s) {
    final b = Theme.of(context).brightness;
    return FutureBuilder<List<TajweedAyah>>(
      future: _tajweedFuture,
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final list = snap.data!;
        for (final x in _taps) {
          x.dispose();
        }
        _taps.clear();
        final blocks = <Widget>[];
        var spans = <InlineSpan>[];
        void flush() {
          if (spans.isEmpty) return;
          blocks.add(Text.rich(
            TextSpan(children: spans),
            textAlign: TextAlign.justify,
            style: TextStyle(fontFamily: 'AmiriQuran', fontSize: context.watch<Prefs>().quranScale * 23, height: 2.15, color: ink),
          ));
          spans = [];
        }

        for (var i = 0; i < list.length; i++) {
          final a = list[i];
          if (a.number == 1) {
            flush();
            blocks.add(_SurahHeader(riwayah: Riwayah.hafs, surah: a.surah));
          }
          final idx = ayahs.indexWhere((x) => x.id == a.id);
          final tap = idx < 0 ? null : _touch(ayahs, idx);
          final bg = _behind(s, a.surah, a.number, playing: widget.playingId == a.id);
          for (final (rule, text) in a.runs) {
            spans.add(TextSpan(
              text: text,
              recognizer: tap,
              style: TextStyle(color: rule.isEmpty ? null : tajweedColor(rule, b), backgroundColor: bg),
            ));
          }
          spans.add(TextSpan(text: ' ﴿${arNum(a.number)}﴾ ', recognizer: tap, style: TextStyle(color: Theme.of(context).colorScheme.primary)));
        }
        flush();
        return ListView(padding: const EdgeInsets.fromLTRB(18, 6, 18, 18), children: blocks);
      },
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.riwayah, required this.surah});
  final Riwayah riwayah;
  final int surah;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    // Hafs counts the basmala of Al-Fatiha as its first verse; Warsh and Qalun do not.
    final basmala = surah != 9 && (surah != 1 || riwayah.isNafi);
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
              textAlign: TextAlign.center, style: TextStyle(fontFamily: 'AmiriQuran', fontSize: context.watch<Prefs>().quranScale * 21, color: ink, height: 1.8)),
        ),
        if (basmala)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              riwayah == Riwayah.hafs ? _hafsBasmala : _plainBasmala,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: riwayah == Riwayah.hafs ? 'KFGQPCHafs' : 'AmiriQuran', fontSize: context.watch<Prefs>().quranScale * 22, color: ink, height: 2),
            ),
          ),
      ]),
    );
  }
}
