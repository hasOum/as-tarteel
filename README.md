# As Tarteel · الترتيل

A Quran memorization (hifz) and review (muraja'ah) app for Android, iPhone and the web, in English and Arabic, for the **Hafs** and **Warsh** riwayat.

## What it does
- **Accounts:** email + password and Google (Sign in with Apple is added before the App Store release). Each person's progress is private and synced across their devices.
- **Your plan:** choose your riwayah (Hafs or Warsh), what you already know (for review) and what to memorize (in mushaf order or from the end), then your pace: new pages a day, review pages a day, memorization days a week, and an optional first week to test and colour your pages.
- **Schedule:** the whole plan day by day: what to memorize, the minor review (your last 20 pages) and the major review (everything else, in rotation), with each day marked done, partly done, missed or upcoming. Past days can be caught up, and *Restart from today* reschedules what's left.
- **Today:** today's tasks with the 9-then-30 counter (3 listens, 3 readings, 3 recitations, then 7 after Dhuhr, Asr and Maghrib, once in Witr), an optional card to strengthen weak pages, and your streak.
- **Pages:** every page coloured green, yellow or red, marked done, with notes on mistakes and similar verses.
- **Mushaf:** the full text of both riwayat, bundled in the app (works offline). Hafs audio verse by verse (Alafasy, Al-Husary, Al-Minshawi); Warsh audio by surah (Al-Husary, Benkirane, El Kouchi, Al-Dosari, Al-Jazairi), with repeat ×1/×3/×5/×10.
- **Tabs:** Today · Muraja'ah (your review settings, the next 7 days of review, and every page coloured green/yellow/red) · Hifz plan (what you memorize, the pace, and the day-by-day schedule) · Mushaf (with optional tajweed colours for Hafs).
- **Reminders:** daily notifications at the times you choose (phone app only), scheduled every time the app opens, with a test button in Settings.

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
Code: `lib/logic/schedule.dart` (the day-by-day plan), `lib/screens/` (UI), `lib/services/` (Firestore, Quran text and audio, notifications), `lib/l10n/` (English and Arabic text).

Every push to `main` runs `.github/workflows/build.yml`: analyze, test, build the APK (published as a release) and the web version (published on GitHub Pages).

## Credits
Quran text and fonts (Hafs v18, Warsh v10): King Fahd Glorious Quran Printing Complex (qurancomplex.gov.sa), via github.com/thetruetruth/quran-data-kfgqpc. Tajweed colours (Hafs): github.com/cpfair/quran-tajweed (CC BY 4.0) on the Tanzil Uthmani text (tanzil.net), built by `.github/workflows/tajweed-data.yml`. Audio: cdn.islamic.network (Hafs), cdn.mp3quran.net (Warsh). Surah names: quran-meta (MIT). Fonts: Amiri Quran and IBM Plex Sans Arabic (SIL Open Font License).
