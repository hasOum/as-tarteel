import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/gen/app_localizations.dart';
import '../logic/week_share.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/gradients.dart';

/// Makes an image of the week to share. The user sees exactly what will be sent and chooses each line.
class ShareWeekScreen extends StatefulWidget {
  const ShareWeekScreen({super.key});
  @override
  State<ShareWeekScreen> createState() => _ShareWeekScreenState();
}

class _ShareWeekScreenState extends State<ShareWeekScreen> {
  final _image = GlobalKey();
  bool _last = false; // the week before this one
  bool _name = false;
  bool _busy = false;
  Set<ShareLine>? _chosen;

  Future<void> _share() async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject() as RenderBox?;
    setState(() => _busy = true);
    try {
      final boundary = _image.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1080 / WeekImage.width);
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
      image.dispose();
      // Where a browser can't share files, the image is downloaded instead.
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'image/png', name: 'mihrab-week.png')],
        fileNameOverrides: const ['mihrab-week.png'],
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size, // iPad
      ));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.errorGeneric)));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final theme = Theme.of(context);
    final start = _last ? addDays(s.weekStart, -7) : s.weekStart;
    final lines = shareLines(s.schedule, s.days, s.worshipDays, s.worship, start, s.now);
    final chosen = _chosen ?? defaultShareLines(lines, s.worship, start);
    final shown = {for (final e in lines.entries) if (chosen.contains(e.key)) e.key: e.value};
    final name = s.name?.trim() ?? '';
    return Scaffold(
      appBar: AppBar(flexibleSpace: const GradientBar(), title: Text(t.shareWeek)),
      body: GradientBody(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Center(
            child: Wrap(spacing: 8, children: [
              for (final (v, label) in [(false, t.thisWeek), (true, t.lastWeek)])
                ChoiceChip(label: Text(label), selected: _last == v, onSelected: (_) => setState(() {
                  _last = v;
                  _chosen = null;
                })),
            ]),
          ),
          const SizedBox(height: 10),
          Center(
            child: FittedBox(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: RepaintBoundary(
                  key: _image,
                  child: WeekImage(start: start, lines: shown, name: _name && name.isNotEmpty ? name : null),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _busy || shown.isEmpty ? null : _share,
              icon: const Icon(Icons.ios_share),
              label: Text(t.shareImage),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.shareChoose, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 6, children: [
                  for (final l in lines.keys)
                    FilterChip(
                      label: Text(shareLineName(t, l)),
                      selected: chosen.contains(l),
                      onSelected: (v) => setState(() => _chosen = v ? {...chosen, l} : ({...chosen}..remove(l))),
                    ),
                  if (name.isNotEmpty) FilterChip(label: Text(t.shareName), selected: _name, onSelected: (v) => setState(() => _name = v)),
                ]),
                const SizedBox(height: 8),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.lock_outline, size: 18, color: theme.hintColor),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t.sharePrivate, style: TextStyle(color: theme.hintColor, fontSize: 13))),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

String shareLineName(AppLocalizations t, ShareLine l) => switch (l) {
      ShareLine.hifz => t.statMemorized,
      ShareLine.review => t.statReviewed,
      ShareLine.quran => t.shareQuranDays,
      ShareLine.prayers => t.sharePrayers,
      ShareLine.adhkar => t.shareAdhkar,
      ShareLine.fasting => t.shareFasting,
    };

IconData _lineIcon(ShareLine l) => switch (l) {
      ShareLine.hifz => Icons.add_task,
      ShareLine.review => Icons.autorenew,
      ShareLine.quran => Icons.menu_book,
      ShareLine.prayers => Icons.mosque,
      ShareLine.adhkar => Icons.auto_awesome,
      ShareLine.fasting => Icons.brightness_3,
    };

/// The image itself, 4:5. It looks the same whatever the phone's theme and text size.
class WeekImage extends StatelessWidget {
  const WeekImage({super.key, required this.start, required this.lines, this.name});
  static const width = 360.0;
  static const height = 450.0;
  final DateTime start;
  final Map<ShareLine, int> lines;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final date = intl.DateFormat.MMMMd(isArabic(context) ? 'ar' : 'en');
    final compact = lines.length > 4;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling, boldText: false),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(gradient: context.palette.gradient),
        padding: const EdgeInsets.fromLTRB(26, 26, 26, 18),
        child: DefaultTextStyle(
          style: TextStyle(fontFamily: 'Plex', fontFamilyFallback: const ['MihrabLatin'], color: context.palette.onMain, height: 1.35),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name ?? t.shareTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
            if (name != null) Text(t.shareTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            Text('${date.format(start)} – ${date.format(addDays(start, 6))}', style: TextStyle(fontSize: 14, color: context.palette.onMainMuted)),
            const SizedBox(height: 8),
            Container(width: 48, height: 4, decoration: BoxDecoration(gradient: AppGradients.gold, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (final e in lines.entries)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: compact ? 3 : 5),
                    child: Container(
                      height: compact ? 38 : 50,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(color: context.palette.pale, borderRadius: BorderRadius.circular(14)),
                      child: Row(children: [
                        Icon(_lineIcon(e.key), color: context.palette.deep, size: 22),
                        const SizedBox(width: 12),
                        Expanded(child: Text(shareLineName(t, e.key), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
                        Text('${e.value}', style: TextStyle(fontSize: compact ? 22 : 26, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ),
              ]),
            ),
            Center(child: Text(t.appTitle, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: context.palette.onMainMuted))),
          ]),
        ),
      ),
    );
  }
}
