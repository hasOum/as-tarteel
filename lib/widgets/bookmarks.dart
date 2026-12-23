import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/quran.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/journal.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'common.dart';

/// "Al-Baqarah · verse 5", or the surahs of a bookmarked page.
String bookmarkTitle(AppLocalizations t, Bookmark b, {required bool arabic}) => b.isVerse
    ? '${Quran.surahName(b.surah!, arabic: arabic)} · ${t.verseN(b.ayah!)}'
    : Quran.pageLabel(b.riwayah, b.page, arabic: arabic);

/// Adds or removes a bookmark and says so, with a way back.
void toggleBookmark(BuildContext context, Bookmark b) {
  final t = AppLocalizations.of(context);
  final s = context.read<AppState>();
  HapticFeedback.selectionClick();
  final added = s.toggleBookmark(b);
  final what = b.isVerse ? bookmarkTitle(t, b, arabic: isArabic(context)) : t.pageN(b.page);
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text('$what: ${added ? t.bookmarkAdded : t.bookmarkRemoved}'),
      persist: false,
      action: SnackBarAction(label: t.undo, onPressed: () => s.toggleBookmark(b)),
    ));
}

/// The bookmarks of this riwayah. Returns the page chosen, if any.
Future<int?> showBookmarks(BuildContext context) {
  final s = context.read<AppState>();
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ChangeNotifierProvider.value(value: s, child: const _BookmarksSheet()),
  );
}

class _BookmarksSheet extends StatelessWidget {
  const _BookmarksSheet();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final theme = Theme.of(context);
    final ar = isArabic(context);
    final list = s.bookmarks;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .75),
      child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(18, 0, 18, 18), children: [
        Text(t.bookmarks, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        Text(t.bookmarksHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
        const SizedBox(height: 8),
        if (list.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Text(t.noBookmarks, textAlign: TextAlign.center)),
        for (final b in list)
          ListTile(
            key: ValueKey(b.id),
            contentPadding: EdgeInsets.zero,
            leading: Icon(b.isVerse ? Icons.format_quote : Icons.bookmark, color: AppColors.gold),
            title: Text(bookmarkTitle(t, b, arabic: ar), style: const TextStyle(fontWeight: FontWeight.w500)),
            subtitle: Text('${t.pageN(b.page)} · ${t.juzN(Quran.juzOfPage(b.riwayah, b.page))}'),
            trailing: IconButton(tooltip: t.removeBookmark, icon: const Icon(Icons.close), onPressed: () => s.toggleBookmark(b)),
            onTap: () => Navigator.pop(context, b.page),
          ),
      ]),
    );
  }
}
