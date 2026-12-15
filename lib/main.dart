import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'services/notifications.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  if (DefaultFirebaseOptions.isConfigured) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    firebaseReady = true;
  }
  try {
    await Notifications.init();
  } catch (_) {}
  final locale = LocaleState();
  await locale.load();
  runApp(
    ChangeNotifierProvider.value(
      value: locale,
      child: AsTarteelApp(firebaseReady: firebaseReady),
    ),
  );
}
