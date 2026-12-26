import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../state/app_state.dart';
import 'mushaf_screen.dart';
import 'pages_screen.dart';
import 'schedule_screen.dart';
import 'settings_screen.dart';
import 'today_screen.dart';
import 'worship_screen.dart';
import 'help_screen.dart';
import '../services/home_widget_sync.dart';
import '../services/reminder_sync.dart';
import '../theme.dart';
import '../widgets/adhan_watcher.dart';
import '../widgets/gradients.dart';
import '../widgets/home_cards.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  static const today = 0, schedule = 1, pages = 2, mushaf = 3, worship = 4;

  /// Lets any screen switch tab.
  static void goTo(BuildContext context, int tab) => context.findAncestorStateOfType<_HomeShellState>()?._go(tab);

  static _HomeShellState? _shown;

  /// Lets any screen open the mushaf at a page, closing the screens above the tabs.
  static void openMushaf(BuildContext context, int page) {
    final here = context.findAncestorStateOfType<_HomeShellState>();
    if (here == null) Navigator.of(context).popUntil((r) => r.isFirst);
    (here ?? _shown)?._openMushaf(page);
  }

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  final _mushafKey = GlobalKey<MushafScreenState>();

  void _go(int tab) => setState(() => _tab = tab);

  void _openMushaf(int page) {
    setState(() => _tab = HomeShell.mushaf);
    WidgetsBinding.instance.addPostFrameCallback((_) => _mushafKey.currentState?.jumpTo(page));
  }

  @override
  void dispose() {
    if (HomeShell._shown == this) HomeShell._shown = null;
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    HomeShell._shown = this;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) syncReminders(context, ask: true);
    });
    HomeWidgetSync.init();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Keep the home screen widget up to date with every change.
    HomeWidgetSync.update(context.watch<AppState>(), AppLocalizations.of(context), context.palette);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final titles = [t.today, t.schedule, t.pages, t.mushaf, t.worship];
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GradientBar(),
        title: Text(titles[_tab], style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          if (context.watch<AppState>().syncing)
            IconButton(
              tooltip: t.notSyncedYet,
              icon: const Icon(Icons.cloud_upload_outlined),
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.notSyncedYetLong))),
            ),
          if (_tab == HomeShell.today)
            IconButton(tooltip: t.pinCards, icon: const Icon(Icons.push_pin_outlined), onPressed: () => showPinCards(context)),
          IconButton(
            tooltip: t.howItWorks,
            icon: const Icon(Icons.help_outline),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HelpScreen())),
          ),
          IconButton(
            tooltip: t.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(value: context.read<AppState>(), child: const SettingsScreen()),
            )),
          ),
        ],
      ),
      body: AdhanWatcher(child: GradientBody(child: IndexedStack(index: _tab, children: [
        const TodayScreen(),
        const ScheduleScreen(),
        const PagesScreen(),
        MushafScreen(key: _mushafKey),
        const WorshipScreen(),
      ]))),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(gradient: context.palette.nav(Theme.of(context).brightness)),
        child: NavigationBar(
          backgroundColor: Colors.transparent,
          selectedIndex: _tab,
          onDestinationSelected: _go,
          destinations: [
            NavigationDestination(icon: const Icon(Icons.today_outlined), selectedIcon: const Icon(Icons.today), label: t.today),
            NavigationDestination(icon: const Icon(Icons.calendar_month_outlined), selectedIcon: const Icon(Icons.calendar_month), label: t.schedule),
            NavigationDestination(icon: const Icon(Icons.grid_view_outlined), selectedIcon: const Icon(Icons.grid_view), label: t.pages),
            NavigationDestination(icon: const Icon(Icons.menu_book_outlined), selectedIcon: const Icon(Icons.menu_book), label: t.mushaf),
            NavigationDestination(icon: const Icon(Icons.mosque_outlined), selectedIcon: const Icon(Icons.mosque), label: t.worship),
          ],
        ),
      ),
    );
  }
}
