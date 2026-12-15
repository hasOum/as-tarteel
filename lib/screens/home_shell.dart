import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

import '../l10n/gen/app_localizations.dart';
import 'mushaf_screen.dart';
import 'pages_screen.dart';
import 'plan_screen.dart';
import 'settings_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  /// Lets any screen jump to the mushaf at a page.
  static void openMushaf(BuildContext context, int page) =>
      context.findAncestorStateOfType<_HomeShellState>()?._openMushaf(page);

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  final _mushafKey = GlobalKey<MushafScreenState>();

  void _openMushaf(int page) {
    setState(() => _tab = 2);
    WidgetsBinding.instance.addPostFrameCallback((_) => _mushafKey.currentState?.jumpTo(page));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final titles = [t.today, t.pages, t.mushaf, t.plan];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_tab], style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: t.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(value: context.read<AppState>(), child: const SettingsScreen()),
            )),
          ),
        ],
      ),
      body: IndexedStack(index: _tab, children: [
        const TodayScreen(),
        const PagesScreen(),
        MushafScreen(key: _mushafKey),
        const PlanScreen(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.today_outlined), selectedIcon: const Icon(Icons.today), label: t.today),
          NavigationDestination(icon: const Icon(Icons.grid_view_outlined), selectedIcon: const Icon(Icons.grid_view), label: t.pages),
          NavigationDestination(icon: const Icon(Icons.menu_book_outlined), selectedIcon: const Icon(Icons.menu_book), label: t.mushaf),
          NavigationDestination(icon: const Icon(Icons.route_outlined), selectedIcon: const Icon(Icons.route), label: t.plan),
        ],
      ),
    );
  }
}
