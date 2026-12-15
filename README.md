# As Tarteel · الترتيل

A Quran memorization (hifz) and review (muraja'ah) app for Android, iPhone and the web, in English and Arabic.

## What it does
- **Accounts:** email + password and Google (Sign in with Apple is added before the App Store release). Each person's progress is private and synced across their devices.
- **Your plan:** pick the surahs you know and the ones to memorize next. The app runs the plan: week 1 test & sort, then yellow pages, then red pages, then new memorization, at the pace you choose.
- **Today:** the 9-then-30 counter (3 listens, 3 readings, 3 recitations, then 7 after Dhuhr, Asr and Maghrib, once in Witr), the day's minor review (last 20 pages) and major review (2 juz in rotation), and your streak.
- **Pages:** every page coloured green, yellow or red, marked done, with notes on mistakes and similar verses.
- **Mushaf:** read any page (Uthmani text) and listen verse by verse with Alafasy, Al-Husary or Al-Minshawi, with repeat ×1/×3/×5/×10.
- **Reminders:** daily notifications at the times you choose (phone app only).

## Get the app
- **Android:** open the latest release on this repository's **Releases** page from your phone and install `as-tarteel.apk`.
- **iPhone or any phone:** open the web version at `https://<owner>.github.io/as-tarteel/`, then *Share → Add to Home Screen*.
- **App Store / Google Play:** see SETUP.md (Apple $99/year, Google Play $25 once).

## For developers
```
flutter pub get
flutter test
flutter run                                   # needs lib/firebase_options.dart filled in
flutter run -t lib/dev/preview_main.dart      # preview with sample data, no Firebase
```
Code: `lib/logic/plan_engine.dart` (the plan), `lib/screens/` (UI), `lib/services/` (Firestore, Quran text and audio, notifications), `lib/l10n/` (English and Arabic text).

Every push to `main` runs `.github/workflows/build.yml`: analyze, test, build the APK (published as a release) and the web version (published on GitHub Pages).

## Credits
Quran text: Tanzil Uthmani via api.alquran.cloud. Audio: cdn.islamic.network. Page data: quran-meta (MIT). Fonts: Amiri Quran and IBM Plex Sans Arabic (SIL Open Font License).
