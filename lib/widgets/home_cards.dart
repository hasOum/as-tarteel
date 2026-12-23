import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../state/prefs.dart';
import '../theme.dart';

/// The home page's cards, in their usual order. The names are saved on the device: never rename one.
enum HomeCard { newPages, reviews, suggested, worship, streak, week, ramadan, more, myReview, myHifz, planWords }

String homeCardName(AppLocalizations t, HomeCard c) => switch (c) {
      HomeCard.newPages => t.newToday,
      HomeCard.reviews => t.cardReviews,
      HomeCard.suggested => t.suggestedTitle,
      HomeCard.worship => t.worshipToday,
      HomeCard.streak => t.streakTitle,
      HomeCard.week => t.weeklySummary,
      HomeCard.ramadan => t.ramadan,
      HomeCard.more => t.moreTitle,
      HomeCard.myReview => t.myReview,
      HomeCard.myHifz => t.myHifz,
      HomeCard.planWords => t.cardPlan,
    };

/// The pinned cards first, in the order the user pinned them, then the others in their usual order.
List<HomeCard> orderCards(List<String> pinned) {
  final first = [for (final n in pinned) ?HomeCard.values.asNameMap()[n]];
  return [...first, for (final c in HomeCard.values) if (!first.contains(c)) c];
}

/// Lets the user pin cards to the top of the home page.
Future<void> showPinCards(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _PinSheet(),
    );

class _PinSheet extends StatelessWidget {
  const _PinSheet();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final prefs = context.watch<Prefs>();
    final theme = Theme.of(context);
    final pins = prefs.pinnedCards;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .8),
      child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(18, 0, 18, 18), children: [
        Text(t.pinCards, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        Text(t.pinCardsHint, style: TextStyle(color: theme.hintColor, fontSize: 13)),
        const SizedBox(height: 6),
        for (final c in orderCards(pins))
          Builder(builder: (_) {
            final i = pins.indexOf(c.name);
            final on = i >= 0;
            return ListTile(
              key: ValueKey(c),
              contentPadding: EdgeInsets.zero,
              title: Text(homeCardName(t, c), style: TextStyle(fontWeight: on ? FontWeight.w700 : FontWeight.w400)),
              onTap: () => prefs.setPinnedCards(on ? ([...pins]..removeAt(i)) : [...pins, c.name]),
              leading: Icon(on ? Icons.push_pin : Icons.push_pin_outlined, color: on ? AppColors.gold : theme.hintColor),
              trailing: i > 0
                  ? IconButton(
                      tooltip: t.moveUp,
                      icon: const Icon(Icons.arrow_upward),
                      onPressed: () => prefs.setPinnedCards([...pins]
                        ..removeAt(i)
                        ..insert(i - 1, c.name)),
                    )
                  : null,
            );
          }),
      ]),
    );
  }
}
