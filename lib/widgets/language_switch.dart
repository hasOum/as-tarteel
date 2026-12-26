import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/prefs.dart';
import '../theme.dart';

/// EN | ع toggle.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key, this.onDark = false});
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final fg = onDark ? context.palette.onMain : Theme.of(context).colorScheme.primary;
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'en', label: Text('EN')),
        ButtonSegment(value: 'ar', label: Text('ع')),
      ],
      selected: {isAr ? 'ar' : 'en'},
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        foregroundColor: fg,
        selectedForegroundColor: onDark ? Colors.white : Theme.of(context).colorScheme.onPrimary,
        selectedBackgroundColor: onDark ? context.palette.onMain : Theme.of(context).colorScheme.primary,
        side: BorderSide(color: fg.withValues(alpha: .6)),
        visualDensity: VisualDensity.compact,
      ),
      onSelectionChanged: (s) => context.read<Prefs>().setLanguage(s.first),
    );
  }
}
