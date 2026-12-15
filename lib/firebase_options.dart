// Firebase settings for As Tarteel (project as-tarteel).
// These values identify the app to Firebase; they are not secrets.
// Access to data is protected by Firebase Auth and firestore.rules.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static const bool isConfigured = true;

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      _ => throw UnsupportedError('As Tarteel runs on Android, iPhone and the web.'),
    };
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDShtcsmYBdLqRvzpTSpvl6ZUQMp9lljBs',
    appId: '1:822363103771:web:09694b01d63896aaed8ebe',
    messagingSenderId: '822363103771',
    projectId: 'as-tarteel',
    authDomain: 'as-tarteel.firebaseapp.com',
    storageBucket: 'as-tarteel.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBreUnGuMAL8VPZFQ0ewPbLQ6QoryliWFg',
    appId: '1:822363103771:android:a5ad5da1d7d9173ced8ebe',
    messagingSenderId: '822363103771',
    projectId: 'as-tarteel',
    storageBucket: 'as-tarteel.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBsHIJIgKWRNOMoTVBPost4VWLO9OanPaE',
    appId: '1:822363103771:ios:164bec1cb27dbe93ed8ebe',
    messagingSenderId: '822363103771',
    projectId: 'as-tarteel',
    storageBucket: 'as-tarteel.firebasestorage.app',
    iosBundleId: 'com.astarteel.asTarteel',
  );
}
