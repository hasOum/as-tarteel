import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'services/notifications.dart';
import 'state/prefs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  if (DefaultFirebaseOptions.isConfigured) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    // Keep the user's data on the device so the app works offline and syncs later
    // (on by default on phones; the web needs it turned on).
    FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true, cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED);
    firebaseReady = true;
  }
  try {
    await Notifications.init();
  } catch (_) {}
  final prefs = Prefs();
  await prefs.load();
  runApp(
    ChangeNotifierProvider.value(
      value: prefs,
      child: AsTarteelApp(firebaseReady: firebaseReady),
    ),
  );
}
