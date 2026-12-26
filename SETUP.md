# Setup

## 1. Firebase (accounts and data), once
1. In the Firebase console, open the **As Tarteel** project (the app's first name; Firebase keeps it).
2. **Authentication → Sign-in method:** turn on **Email/Password** and **Google**.
3. **Authentication → Settings → Authorized domains:** add `<github-username>.github.io` (for the web version).
4. **Firestore Database → Rules:** paste the content of `firestore.rules` and click **Publish**.
5. **Project settings → Your apps**, add three apps:
   - **Web** (`</>`): nickname `As Tarteel web`. Copy the `firebaseConfig` it shows.
   - **Android**: package name `com.astarteel.as_tarteel`, SHA-1 `3A:5F:1D:78:69:3B:0B:1D:2F:49:0E:F2:A2:65:1E:E4:DE:57:F8:2F`. Download `google-services.json`.
   - **Apple (iOS)**: bundle ID `com.astarteel.asTarteel`. Download `GoogleService-Info.plist`.
6. Put those values in `lib/firebase_options.dart` (or run `flutterfire configure`) and set `isConfigured = true`.

## 2. GitHub
- **Settings → Pages → Build and deployment → Source: GitHub Actions** (once), so the web version is published.
- Each push to `main` builds a new APK under **Releases**.

## 3. Publishing in the stores (later, paid)
- **Google Play ($25 once):** create a private upload key, keep it in GitHub secrets, and replace `android/app/dev.keystore` in `android/app/build.gradle.kts`. Build an app bundle with `flutter build appbundle`.
- **App Store ($99/year):** needs a Mac or a cloud build service (for example Codemagic's free tier). Add **Sign in with Apple** first (Apple requires it when Google sign-in is offered) and the `REVERSED_CLIENT_ID` URL scheme from `GoogleService-Info.plist` to `ios/Runner/Info.plist`.
- Both stores need a privacy policy URL and an account-deletion option (already in Settings → Delete my account).

Note: `android/app/dev.keystore` is a development key committed on purpose so every build installs over the previous one. Don't use it for Google Play.
