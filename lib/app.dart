import 'package:firebase_auth/firebase_auth.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'l10n/gen/app_localizations.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/welcome_screen.dart';
import 'state/app_state.dart';
import 'state/prefs.dart';
import 'theme.dart';

class AsTarteelApp extends StatelessWidget {
  const AsTarteelApp({super.key, required this.firebaseReady});
  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<Prefs>();
    return MaterialApp(
      title: 'Mihrāb',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light, prefs.palette),
      darkTheme: buildTheme(Brightness.dark, prefs.palette),
      themeMode: prefs.themeMode,
      builder: applyTextPrefs,
      locale: prefs.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: firebaseReady ? const _AuthGate() : const NotConfiguredScreen(),
    );
  }
}

/// Applies the text size and bold text chosen in Settings on top of the phone's own.
Widget applyTextPrefs(BuildContext context, Widget? child) {
  final prefs = context.watch<Prefs>();
  final mq = MediaQuery.of(context);
  final scale = mq.textScaler.scale(16) / 16 * prefs.textScale;
  return MediaQuery(
    data: mq.copyWith(textScaler: TextScaler.linear(scale.clamp(0.8, 2.2)), boldText: mq.boldText || prefs.boldText),
    child: child ?? const SizedBox.shrink(),
  );
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const _Loading();
        final user = snap.data;
        if (user == null) return const AuthScreen();
        return ChangeNotifierProvider(
          key: ValueKey(user.uid),
          create: (_) => AppState(uid: user.uid, name: user.displayName, email: user.email),
          child: const _PlanGate(),
        );
      },
    );
  }
}

class _PlanGate extends StatelessWidget {
  const _PlanGate();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    if (!s.loaded) return const _Loading();
    if (s.plan == null) return context.watch<Prefs>().welcomed ? const OnboardingScreen() : const WelcomeScreen();
    return const HomeShell();
  }
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class NotConfiguredScreen extends StatelessWidget {
  const NotConfiguredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.cloud_off_outlined, size: 56, color: context.palette.deep),
            const SizedBox(height: 16),
            Text(t.notConfiguredTitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 10),
            Text(t.notConfiguredBody, textAlign: TextAlign.center),
          ]),
        ),
      ),
    );
  }
}
