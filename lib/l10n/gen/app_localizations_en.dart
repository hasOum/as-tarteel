// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'As Tarteel';

  @override
  String get tagline => 'Memorize, review, and keep it.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get name => 'Your name';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetSent => 'We sent a reset link to your email.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get noAccount => 'New here? Create an account';

  @override
  String get haveAccount => 'Already have an account? Sign in';

  @override
  String get orDivider => 'or';

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountConfirm =>
      'This deletes your account and all your progress. It can\'t be undone.';

  @override
  String get reauthNeeded =>
      'For your security, sign out, sign in again, then delete your account.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get language => 'Language';

  @override
  String get today => 'Today';

  @override
  String get pages => 'Pages';

  @override
  String get schedule => 'Schedule';

  @override
  String get mushaf => 'Mushaf';

  @override
  String get settings => 'Settings';

  @override
  String get account => 'Account';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorWeakPassword =>
      'Use at least 6 characters for your password.';

  @override
  String get errorEmailInUse => 'An account already exists with this email.';

  @override
  String get errorCredentials => 'Wrong email or password.';

  @override
  String get errorInvalidEmail => 'This email address isn\'t valid.';

  @override
  String get riwayah => 'Riwayah';

  @override
  String get hafs => 'Hafs \'an \'Asim';

  @override
  String get hafsHint => 'The most widespread recitation worldwide.';

  @override
  String get warsh => 'Warsh \'an Nafi\'';

  @override
  String get warshHint => 'Read in Morocco, the Maghreb and West Africa.';

  @override
  String get setupTitle => 'Set up your plan';

  @override
  String get stepRiwayah => 'Which riwayah do you recite?';

  @override
  String get stepReview => 'What have you already memorized?';

  @override
  String get stepReviewHint =>
      'These pages go into your daily review (muraja\'ah). Leave empty if you\'re starting from zero.';

  @override
  String get stepNew => 'What do you want to memorize?';

  @override
  String get stepNewHint =>
      'Pick the surahs to memorize. Already-memorized surahs are greyed out.';

  @override
  String get stepPace => 'Your pace';

  @override
  String get orderTitle => 'Memorization order';

  @override
  String get orderStart => 'Mushaf order';

  @override
  String get orderEnd => 'From the end (An-Nas first)';

  @override
  String get presetJuz30 => 'Juz 30 (\'Amma)';

  @override
  String get presetJuz29 => 'Juz 29 (Tabarak)';

  @override
  String get presetJuz28 => 'Juz 28';

  @override
  String get presetBaqarah => 'Al-Baqarah';

  @override
  String get presetAll => 'Whole Quran';

  @override
  String get clearAll => 'Clear';

  @override
  String get searchSurah => 'Search surahs';

  @override
  String selectedPages(int n) {
    return '$n pages';
  }

  @override
  String get startDate => 'Start date';

  @override
  String get newPerDay => 'New pages a day';

  @override
  String get reviewPerDay => 'Review pages a day';

  @override
  String get reviewPerDayHint => '20 pages ≈ 1 juz';

  @override
  String get daysPerWeek => 'Memorization days a week';

  @override
  String get daysPerWeekHint => 'The other days are for the weekly review.';

  @override
  String get testWeekTitle => 'Start with a test week';

  @override
  String get testWeekHint =>
      'Recite what you know from memory and colour each page green, yellow or red.';

  @override
  String finishOn(int n, String date) {
    return '$n days · last new page on $date';
  }

  @override
  String get reviewOnly => 'Review only: no new pages to memorize.';

  @override
  String get startPlan => 'Start my plan';

  @override
  String get needSomething => 'Choose pages to review or to memorize.';

  @override
  String get kindTest => 'Test & sort';

  @override
  String get kindRetest => 'Re-test';

  @override
  String get kindHifz => 'Memorization';

  @override
  String get kindWeekly => 'Weekly review';

  @override
  String get kindReview => 'Review';

  @override
  String get statusDone => 'Done';

  @override
  String get statusPartial => 'Partly done';

  @override
  String get statusMissed => 'Missed';

  @override
  String get statusToday => 'Today';

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String weekN(int n) {
    return 'Week $n';
  }

  @override
  String dayN(int n) {
    return 'Day $n';
  }

  @override
  String tasksDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String beforeStart(String date) {
    return 'Your plan starts on $date.';
  }

  @override
  String get allDone => 'Everything for today is done, masha\'Allah.';

  @override
  String get newToday => 'Memorize today';

  @override
  String get testTask =>
      'Recite today\'s pages from memory and colour each one';

  @override
  String testPagesRange(int from, int to) {
    return 'Pages $from–$to';
  }

  @override
  String get retestTask =>
      'Re-test the pages you weren\'t sure about and fix their colours';

  @override
  String get weeklyTask =>
      'Recite this week\'s new pages from memory, without the mushaf';

  @override
  String get minorReview => 'Minor review';

  @override
  String get minorHint => 'Your last pages, every day';

  @override
  String get majorReview => 'Major review';

  @override
  String get majorHint => 'Everything you know, in rotation';

  @override
  String get openPages => 'Colour pages';

  @override
  String get markMemorized => 'Mark as memorized';

  @override
  String get memorized => 'Memorized ✓';

  @override
  String get strengthen => 'Strengthen a weak page';

  @override
  String get strengthenHint =>
      'Optional: your yellow and red pages, with 9 then 30.';

  @override
  String get otherPage => 'Other page';

  @override
  String pageN(int n) {
    return 'Page $n';
  }

  @override
  String pagesRange(int from, int to, int count) {
    return 'Pages $from–$to ($count)';
  }

  @override
  String juzN(int n) {
    return 'Juz $n';
  }

  @override
  String get counterTitle => '9 then 30';

  @override
  String get listen => 'Listen';

  @override
  String get listenSub => 'On the way, or while you work';

  @override
  String get readMushaf => 'Read from the mushaf';

  @override
  String get reciteMemory => 'Recite from memory';

  @override
  String get afterFajr => 'After Fajr';

  @override
  String get afterDhuhr => 'After Dhuhr';

  @override
  String get afterAsr => 'After Asr';

  @override
  String get afterMaghrib => 'After Maghrib';

  @override
  String get sevenTimes => '7 times';

  @override
  String get inWitr => 'Once in Witr';

  @override
  String get witrSub => 'To seal it before sleep';

  @override
  String get ofThirty => 'of 30';

  @override
  String firstNine(int n) {
    return 'First memorization: $n of 9';
  }

  @override
  String remaining(int n) {
    return '$n left, spread over the prayers';
  }

  @override
  String get complete => '30 complete, masha\'Allah';

  @override
  String get streakTitle => 'Consistency';

  @override
  String get daysInARow => 'days in a row';

  @override
  String get streakHint => 'A day counts when all its tasks are done.';

  @override
  String progressDays(int done, int total) {
    return '$done of $total days done';
  }

  @override
  String missedDays(int n) {
    return '$n days missed';
  }

  @override
  String get restart => 'Restart from today with what\'s left';

  @override
  String get restartConfirm =>
      'Your finished pages move to review, and the remaining pages get a new schedule starting today.';

  @override
  String get editPlan => 'Edit plan';

  @override
  String get newShort => 'New';

  @override
  String get minorShort => 'Minor';

  @override
  String get majorShort => 'Major';

  @override
  String pageShort(int n) {
    return 'p. $n';
  }

  @override
  String pagesShort(int from, int to) {
    return 'p. $from–$to';
  }

  @override
  String get close => 'Close';

  @override
  String get method => 'The method';

  @override
  String get method9 =>
      '9 then 30: 3 listens, 3 readings, 3 recitations from memory, then 7 after Dhuhr, Asr and Maghrib, and once in Witr.';

  @override
  String get methodReview =>
      'Minor review: your last 20 pages, every day. Major review: everything else, in rotation.';

  @override
  String get statusTitle => 'Your pages';

  @override
  String get green => 'Green';

  @override
  String get yellow => 'Yellow';

  @override
  String get red => 'Red';

  @override
  String get noColor => 'No colour';

  @override
  String get doneLabel => 'Done';

  @override
  String get greenHint => 'You recite it smoothly';

  @override
  String get yellowHint => 'You hesitate or stumble';

  @override
  String get redHint => 'You\'ve mostly forgotten it';

  @override
  String get filterPlan => 'My plan';

  @override
  String get filterReview => 'Review';

  @override
  String get filterNew => 'To memorize';

  @override
  String get filterAll => 'All';

  @override
  String get pagesHint =>
      'Tap a page to colour it and note your mistakes. Gold dashed border: pages to memorize.';

  @override
  String get mistakes => 'Mistakes and similar verses';

  @override
  String get mistakesHint => 'e.g. verse 12: I mix up two similar endings';

  @override
  String get markDone => 'Memorized / recovered';

  @override
  String get markDoneSub => 'It then counts as known';

  @override
  String get clearColor => 'Clear colour';

  @override
  String get openInMushaf => 'Open in mushaf';

  @override
  String get toMemorize => 'To memorize';

  @override
  String get playPage => 'Play page';

  @override
  String get playSurah => 'Play surah';

  @override
  String get stop => 'Stop';

  @override
  String get reciter => 'Reciter';

  @override
  String get repeat => 'Repeat';

  @override
  String get warshAudioNote => 'Warsh audio plays the whole surah.';

  @override
  String get sourceNote =>
      'Text and fonts: King Fahd Glorious Quran Printing Complex (Hafs and Warsh). Audio: islamic.network (Hafs), mp3quran.net (Warsh).';

  @override
  String get remindersTitle => 'Daily reminders';

  @override
  String get remindersHint => 'Gentle reminders for each step of your day.';

  @override
  String get remindersWeb =>
      'Reminders work in the phone app (Android and iPhone), not in the web version.';

  @override
  String get remFajr => 'After Fajr: listen, read and recite (9)';

  @override
  String get remDhuhr => 'After Dhuhr: 7 repetitions';

  @override
  String get remAsr => 'After Asr: 7 repetitions';

  @override
  String get remMaghrib => 'After Maghrib: 7 repetitions';

  @override
  String get remNight => 'Before sleep: minor review and Witr';

  @override
  String get remBody => 'Open As Tarteel to log it.';

  @override
  String get notifPermission =>
      'Allow notifications in your phone settings to get reminders.';

  @override
  String get aboutTitle => 'About';

  @override
  String get fontsNote =>
      'Interface font: IBM Plex Sans Arabic (SIL Open Font License).';

  @override
  String get notConfiguredTitle => 'Almost ready';

  @override
  String get notConfiguredBody =>
      'Accounts aren\'t connected yet. Add your Firebase settings to lib/firebase_options.dart (see SETUP.md), then restart the app.';

  @override
  String get murajaah => 'Muraja\'ah';

  @override
  String get hifzPlan => 'Hifz plan';

  @override
  String get editReview => 'Edit my review';

  @override
  String get editHifz => 'Edit what I memorize';

  @override
  String reviewCount(int n) {
    return '$n pages in your review';
  }

  @override
  String reviewCycle(int x, int d) {
    return '$x pages a day · full review every $d days';
  }

  @override
  String get next7 => 'Next 7 days';

  @override
  String hifzInfo(int n, int k, int d) {
    return '$n pages to memorize · $k a day · $d days a week';
  }

  @override
  String finishDate(String date) {
    return 'Last new page: $date';
  }

  @override
  String get tajweedMushaf => 'Tajweed colours';

  @override
  String get tajweedLegend => 'Tajweed colours';

  @override
  String get tajweedSource =>
      'Tajweed rules: quran-tajweed by cpfair (CC BY 4.0), on the Tanzil Uthmani text. Hafs only.';

  @override
  String get tjGhunnah => 'Ghunnah (2 counts)';

  @override
  String get tjIkhfa => 'Ikhfa\'';

  @override
  String get tjIkhfaShafawi => 'Ikhfa\' shafawi';

  @override
  String get tjIdghamGhunnah => 'Idgham with ghunnah';

  @override
  String get tjIdghamNoGhunnah => 'Idgham without ghunnah';

  @override
  String get tjIdghamShafawi => 'Idgham shafawi';

  @override
  String get tjIdghamOther => 'Idgham mutajanisayn / mutaqaribayn';

  @override
  String get tjIqlab => 'Iqlab';

  @override
  String get tjQalqalah => 'Qalqalah';

  @override
  String get tjMadd2 => 'Natural madd (2)';

  @override
  String get tjMadd246 => 'Madd \'arid / leen (2, 4, 6)';

  @override
  String get tjMadd45 => 'Madd muttasil / munfasil (4, 5)';

  @override
  String get tjMadd6 => 'Madd lazim (6)';

  @override
  String get tjSilent => 'Silent letters, hamzat al-wasl, lam shamsiyyah';

  @override
  String get remindersTest => 'Send a test reminder now';

  @override
  String get remindersTestBody => 'Reminders work on this phone.';

  @override
  String remindersScheduled(int n) {
    return '$n reminders scheduled on this phone';
  }

  @override
  String get remindersBattery =>
      'On Samsung: Settings → Apps → As Tarteel → Battery → Unrestricted, so reminders aren\'t blocked.';

  @override
  String get riwayahChangeHint =>
      'Your pages and plan keep their page numbers; colours and notes are kept separately for each riwayah.';
}
