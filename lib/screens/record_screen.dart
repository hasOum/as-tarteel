import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart' as intl;
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/quran_text.dart';
import '../services/recordings.dart';
import '../state/app_state.dart';
import '../state/prefs.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/gradients.dart';

/// Records the user's recitation of some verses of a page and plays it next to a reciter's.
/// Hafs: the same verses. Warsh and Qalun: the reciter's whole surah, with a slider.
class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key, required this.page});
  final int page;
  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

/// What is playing.
enum _Playing { reciter, mine, both }

class _RecordScreenState extends State<RecordScreen> {
  late final Riwayah _r = context.read<AppState>().riwayah;
  late int _page = widget.page;
  AudioRecorder? _recorder; // made the first time the user records
  final _player = AudioPlayer();
  StreamSubscription<PlayerState>? _sub;
  List<Ayah> _ayahs = const [];
  int _from = 0; // indexes in [_ayahs]
  int _to = 0;
  bool _hide = false;
  DateTime? _since; // recording since
  Timer? _tick;
  bool _busy = false; // starting or stopping
  _Playing? _playing;
  Recording? _current; // the recording to compare
  List<Recording> _saved = const [];

  @override
  void initState() {
    super.initState();
    _sub = _player.playerStateStream.listen((st) {
      if (st.processingState == ProcessingState.completed && _playing != null) _stopPlaying();
    });
    _open(_page);
  }

  @override
  void dispose() {
    _tick?.cancel();
    _sub?.cancel();
    _player.dispose();
    // Leaving while recording throws the unfinished recording away.
    final recorder = _recorder;
    if (recorder != null) (_since != null ? recorder.cancel() : Future<void>.value()).whenComplete(recorder.dispose);
    super.dispose();
  }

  Future<void> _open(int page) async {
    await _stopPlaying();
    final ayahs = await QuranText.page(_r, page);
    final saved = await _list(page);
    if (!mounted) return;
    setState(() {
      _page = page;
      _ayahs = ayahs;
      _from = 0;
      _to = 0;
      _saved = saved;
      _current = null;
    });
  }

  Future<List<Recording>> _list(int page) async {
    try {
      return await Recordings.ofPage(_r, page);
    } catch (_) {
      return const []; // no storage on this device
    }
  }

  void _say(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  // ---------- recording ----------
  Future<void> _record() async {
    if (_busy || _ayahs.isEmpty) return;
    final t = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await _stopPlaying();
      final recorder = _recorder ??= AudioRecorder();
      if (!await recorder.hasPermission()) {
        if (mounted) _say(t.recDenied);
        return;
      }
      final now = DateTime.now();
      final path = await Recordings.newPath(_r, _page, _ayahs[_from].id, _ayahs[_to].id, now);
      // Every browser can write and play WAV; phones write small AAC files.
      await recorder.start(const RecordConfig(encoder: kIsWeb ? AudioEncoder.wav : AudioEncoder.aacLc, numChannels: 1), path: path);
      if (!mounted) return;
      _since = now;
      _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    } catch (_) {
      if (mounted) _say(t.recFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finish() async {
    final since = _since;
    if (_busy || since == null) return;
    setState(() => _busy = true);
    _tick?.cancel();
    try {
      final path = await _recorder!.stop();
      if (path != null) {
        final rec = Recording(path, _r, _page, _ayahs[_from].id, _ayahs[_to].id, since);
        Recordings.add(rec);
        final saved = await _list(_page);
        _current = rec;
        _saved = saved;
      }
    } catch (_) {
      if (mounted) _say(AppLocalizations.of(context).recFailed);
    } finally {
      _since = null;
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---------- playing ----------
  AudioSource _source(Recording r) => AudioSource.uri(kIsWeb ? Uri.parse(r.path) : Uri.file(r.path));

  List<AudioSource> _reciter(int fromId, int toId) {
    final s = context.read<AppState>();
    final rc = QuranText.reciter(_r, s.reciterId(_r));
    if (_r.isNafi) return [AudioSource.uri(Uri.parse(QuranText.surahUrl(rc, _ayahs.firstWhere((a) => a.id == fromId).surah)))];
    return [for (var id = fromId; id <= toId; id++) AudioSource.uri(Uri.parse(QuranText.verseUrl(rc, id)))];
  }

  Future<void> _play(_Playing what, {Recording? rec}) async {
    final t = AppLocalizations.of(context);
    final mine = rec ?? _current;
    final from = mine != null && what == _Playing.both ? mine.from : _ayahs[_from].id;
    final to = mine != null && what == _Playing.both ? mine.to : _ayahs[_to].id;
    setState(() {
      _playing = what;
      if (rec != null) _current = rec;
    });
    try {
      await _player.setAudioSources([
        if (what != _Playing.mine) ..._reciter(from, to),
        if (what != _Playing.reciter) _source(mine!),
      ]);
      await _player.play();
    } on PlayerInterruptedException {
      // Another button was tapped, or the user left.
    } catch (_) {
      if (!mounted) return;
      await _stopPlaying();
      if (mounted) _say(t.recPlayFailed);
    }
  }

  Future<void> _stopPlaying() async {
    if (_playing == null) return;
    setState(() => _playing = null);
    await _player.stop();
  }

  Future<void> _delete(Recording r) async {
    final t = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(t.recDelete),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dctx, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(dctx, true), child: Text(t.delete)),
        ],
      ),
    );
    if (ok != true) return;
    await _stopPlaying();
    await Recordings.delete(r);
    final saved = await _list(_page);
    if (mounted) {
      setState(() {
        _saved = saved;
        if (_current?.path == r.path) _current = null;
      });
    }
  }

  String _verses(AppLocalizations t, int fromId, int toId) {
    final a = _ayahs.where((x) => x.id == fromId).firstOrNull, b = _ayahs.where((x) => x.id == toId).firstOrNull;
    if (a == null || b == null) return t.pageN(_page);
    final name = Quran.surahName(a.surah, arabic: isArabic(context));
    return '$name · ${a.id == b.id ? t.recVerse(a.number) : t.recVerses(a.number, b.number)}';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final theme = Theme.of(context);
    final ar = isArabic(context);
    final recording = _since != null;
    final free = !recording && !_busy;
    final surah = _ayahs.isEmpty ? 0 : _ayahs[_from].surah;
    return Scaffold(
      appBar: AppBar(flexibleSpace: const GradientBar(), title: Text(t.recTitle)),
      body: GradientBody(
        child: _ayahs.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
                Row(children: [
                  IconButton(
                    tooltip: t.pageN(_page - 1),
                    onPressed: free && _page > 1 ? () => _open(_page - 1) : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text('${t.pageN(_page)} · ${Quran.pageLabel(_r, _page, arabic: ar)}',
                        textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  IconButton(
                    tooltip: t.pageN(_page + 1),
                    onPressed: free && _page < Quran.pageCount ? () => _open(_page + 1) : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ]),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      for (final start in [true, false])
                        Row(children: [
                          Text('${start ? t.recFromVerse : t.recToVerse}  ', style: TextStyle(color: theme.hintColor)),
                          Expanded(
                            child: DropdownButton<int>(
                              isExpanded: true,
                              value: start ? _from : _to,
                              underline: const SizedBox(),
                              items: [
                                for (final (i, a) in _ayahs.indexed)
                                  // One surah at a time: the reciters' surahs are separate recordings.
                                  if (start || (i >= _from && a.surah == surah))
                                    DropdownMenuItem(
                                      value: i,
                                      child: Text(_ayahs.first.surah == _ayahs.last.surah ? '${a.number}' : '${Quran.surahName(a.surah, arabic: ar)} ${a.number}'),
                                    ),
                              ],
                              onChanged: !free
                                  ? null
                                  : (v) {
                                      _stopPlaying();
                                      setState(() {
                                        if (start) {
                                          _from = v!;
                                          if (_to < _from || _ayahs[_to].surah != _ayahs[_from].surah) _to = _from;
                                        } else {
                                          _to = v!;
                                        }
                                        _current = null;
                                      });
                                    },
                            ),
                          ),
                        ]),
                      if (!_hide)
                        Text(
                          [for (var i = _from; i <= _to; i++) _ayahs[i].text].join(' '),
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                              fontFamily: QuranText.fontFamily(_r), fontSize: context.watch<Prefs>().quranScale * 23, height: 2, color: theme.colorScheme.onSurface),
                        ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _hide,
                        onChanged: (v) => setState(() => _hide = v),
                        title: Text(t.recHide, style: const TextStyle(fontSize: 14)),
                      ),
                      FilledButton.icon(
                        style: recording ? filledStyle(theme.colorScheme.error, foreground: theme.colorScheme.onError) : null,
                        onPressed: _busy ? null : (recording ? _finish : _record),
                        icon: Icon(recording ? Icons.stop : Icons.mic),
                        label: Text(recording ? '${t.recStop} · ${_clock(DateTime.now().difference(_since!))}' : t.recStart),
                      ),
                    ]),
                  ),
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      DropdownButton<String>(
                        isExpanded: true,
                        value: QuranText.reciter(_r, s.reciterId(_r)).id,
                        underline: const SizedBox(),
                        items: [
                          for (final rc in QuranText.reciters(_r))
                            DropdownMenuItem(value: rc.id, child: Text(ar ? rc.nameAr : rc.nameEn, overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: !free
                            ? null
                            : (v) {
                                _stopPlaying();
                                s.setReciter(_r, v!);
                              },
                      ),
                      Row(children: [
                        Expanded(child: _playButton(t, t.recReciter, _Playing.reciter, free)),
                        const SizedBox(width: 10),
                        Expanded(child: _playButton(t, t.recMine, _Playing.mine, free && _current != null)),
                      ]),
                      // A whole surah can't be followed by the user's verses: there, listen to each in turn.
                      if (!_r.isNafi) ...[
                        const SizedBox(height: 8),
                        _playButton(t, t.recCompare, _Playing.both, free && _current != null),
                      ],
                      if (_r.isNafi) ...[
                        const SizedBox(height: 8),
                        if (_playing == _Playing.reciter) _slider(),
                        Text(t.recSurahNote, style: TextStyle(color: theme.hintColor, fontSize: 13)),
                      ],
                    ]),
                  ),
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.recSaved, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                      Text(kIsWeb ? t.recOnWeb : t.recOnPhone, style: TextStyle(color: theme.hintColor, fontSize: 13)),
                      if (_saved.isEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(t.recNone)),
                      for (final r in _saved)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          selected: _current?.path == r.path,
                          leading: IconButton(tooltip: t.recPlay, onPressed: free ? () => _play(_Playing.mine, rec: r) : null, icon: const Icon(Icons.play_circle_outline)),
                          title: Text(_verses(t, r.from, r.to)),
                          subtitle: Text(intl.DateFormat.MMMd(ar ? 'ar' : 'en').add_Hm().format(r.at)),
                          trailing: IconButton(tooltip: t.delete, onPressed: free ? () => _delete(r) : null, icon: const Icon(Icons.delete_outline)),
                          onTap: free ? () => setState(() => _current = r) : null,
                        ),
                    ]),
                  ),
                ),
              ]),
      ),
    );
  }

  Widget _playButton(AppLocalizations t, String label, _Playing what, bool enabled) {
    final on = _playing == what;
    return OutlinedButton.icon(
      onPressed: !enabled ? null : (on ? _stopPlaying : () => _play(what)),
      icon: Icon(on ? Icons.stop : Icons.play_arrow),
      label: Text(on ? t.stop : label, textAlign: TextAlign.center),
    );
  }

  Widget _slider() => StreamBuilder<Duration>(
        stream: _player.positionStream,
        builder: (context, snap) {
          final total = _player.duration ?? Duration.zero;
          final at = snap.data ?? Duration.zero;
          return Row(children: [
            Text(_clock(at)),
            Expanded(
              child: Slider(
                value: at.inMilliseconds.clamp(0, total.inMilliseconds).toDouble(),
                max: total.inMilliseconds.toDouble(),
                onChanged: total == Duration.zero ? null : (v) => _player.seek(Duration(milliseconds: v.round())),
              ),
            ),
            Text(_clock(total)),
          ]);
        },
      );

  static String _clock(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}
