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
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get today => 'Today';

  @override
  String get pages => 'Pages';

  @override
  String get plan => 'Plan';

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
  String get phaseBefore => 'Before the start';

  @override
  String get phaseTest => 'Test & sort';

  @override
  String get phaseYellow => 'Recover yellow';

  @override
  String get phaseRed => 'Recover red';

  @override
  String get phaseNew => 'New memorization';

  @override
  String get phaseReview => 'Review';

  @override
  String weekN(int n) {
    return 'Week $n';
  }

  @override
  String taskBefore(String date) {
    return 'Your plan starts on $date. You can start sorting your pages now.';
  }

  @override
  String taskTest(int from, int to) {
    return 'Recite pages $from–$to from memory and colour each one.';
  }

  @override
  String taskTestProgress(int done, int total) {
    return 'Coloured $done of $total';
  }

  @override
  String get taskRetest =>
      'Re-test the pages you weren\'t sure about and fix their colours.';

  @override
  String taskYellow(int n) {
    return '$n yellow pages a day with 9 then 30.';
  }

  @override
  String taskRed(int n) {
    return '$n red page a day with 9 then 30. Take your time.';
  }

  @override
  String taskNew(int n) {
    return '$n new page a day with 9 then 30.';
  }

  @override
  String get taskUncoloured =>
      'Some memorized pages have no colour yet. Test them and colour them.';

  @override
  String get taskReviewOnly =>
      'Your plan is complete. Keep up the minor and major review every day.';

  @override
  String get weeklyReview =>
      'Weekly review day: recite everything you worked on this week from memory, without the mushaf, then update the colours.';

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
  String get pageWord => 'Page';

  @override
  String get otherPage => 'Other page';

  @override
  String get finishPage => 'I finished this page';

  @override
  String get finishedUndo => 'Page finished ✓ (tap to undo)';

  @override
  String get noPageToday =>
      'No page to work on today. Type a page number to use the counter.';

  @override
  String get typePage => 'Page number (1–604)';

  @override
  String get todaysReview => 'Today\'s review';

  @override
  String get minorReview => 'Minor review';

  @override
  String get majorReview => 'Major review';

  @override
  String pagesRange(int from, int to, int count) {
    return 'Pages $from–$to ($count pages)';
  }

  @override
  String get minorNone => 'Starts after your first finished page';

  @override
  String get majorNone => 'Colour your pages green to build your review cycle';

  @override
  String get majorTest => 'The test itself reviews everything you know';

  @override
  String cycleDay(int i, int n) {
    return 'Day $i of $n';
  }

  @override
  String get streakTitle => 'Consistency';

  @override
  String get daysInARow => 'days in a row';

  @override
  String get streakHint =>
      'A day counts when a page reaches 30 and the minor review is done.';

  @override
  String get statusTitle => 'Your memorization';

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
  String get filterAll => 'All';

  @override
  String get filterPlan => 'My plan';

  @override
  String get filterMemorized => 'Memorized';

  @override
  String get filterNew => 'New';

  @override
  String get pagesHint =>
      'Tap a page to colour it, mark it done and note your mistakes. Dashed gold border: new memorization.';

  @override
  String juzN(int n) {
    return 'Juz $n';
  }

  @override
  String pageN(int n) {
    return 'Page $n';
  }

  @override
  String get mistakes => 'Mistakes and similar verses';

  @override
  String get mistakesHint =>
      'e.g. verse 12: I mix up “ya\'lamun” and “ta\'lamun”';

  @override
  String get markDone => 'Recovered or memorized';

  @override
  String get markDoneSub => 'It then joins your review';

  @override
  String get clearColor => 'Clear colour';

  @override
  String get openInMushaf => 'Open in mushaf';

  @override
  String get newMemo => 'New memorization';

  @override
  String get planTitle => 'Your plan';

  @override
  String get startDate => 'Start date';

  @override
  String estimate(int n) {
    return 'About $n weeks left at this pace';
  }

  @override
  String memorizedCount(int n) {
    return '$n memorized pages';
  }

  @override
  String newCount(int n) {
    return '$n new pages to memorize';
  }

  @override
  String get editPlan => 'Edit plan';

  @override
  String get phasesTitle => 'How it works';

  @override
  String get phase0Desc =>
      'Week 1: recite all you know from memory and colour every page.';

  @override
  String get phase1Desc => 'Recover yellow pages first: they come back fast.';

  @override
  String get phase2Desc => 'Then red pages, treated like new memorization.';

  @override
  String get phase3Desc =>
      'Then new pages, one a day, linked to what you know.';

  @override
  String get methodTitle => 'The method';

  @override
  String get method9 =>
      '9 then 30: 3 listens, 3 readings, 3 recitations from memory, then 7 after Dhuhr, Asr and Maghrib, and once in Witr.';

  @override
  String get methodReview =>
      'Minor review: the last 20 pages, every day, never skipped. Major review: 2 juz a day, in rotation.';

  @override
  String get methodWeekly =>
      'Day 7: recite the week\'s pages from memory without the mushaf, then update the colours.';

  @override
  String get perDay => 'Per day';

  @override
  String get yellowPerDay => 'Yellow pages';

  @override
  String get redPerDay => 'Red pages';

  @override
  String get newPerDay => 'New pages';

  @override
  String get setupTitle => 'Set up your plan';

  @override
  String get step1 => 'Which surahs have you memorized?';

  @override
  String get step1Hint =>
      'Tick everything you know, even weakly. You\'ll sort them in week 1.';

  @override
  String get step2 => 'What do you want to memorize next?';

  @override
  String get step2Hint =>
      'Tick the surahs to memorize, in any order. The app follows mushaf order.';

  @override
  String get step3 => 'When do you start?';

  @override
  String get presetTitle => 'Quick start';

  @override
  String get presetMine =>
      'Ya-Sin → Sad and Al-Fath → An-Nas, then memorize Az-Zumar → Muhammad';

  @override
  String get presetJuz30 => 'Juz \'Amma memorized, then Juz Tabarak';

  @override
  String selectedPages(int n) {
    return '$n pages selected';
  }

  @override
  String get searchSurah => 'Search surahs';

  @override
  String get startPlan => 'Start my plan';

  @override
  String get playPage => 'Play page';

  @override
  String get stop => 'Stop';

  @override
  String get reciter => 'Reciter';

  @override
  String get repeat => 'Repeat each verse';

  @override
  String get loadError => 'Couldn\'t load this page. Check your connection.';

  @override
  String get retry => 'Retry';

  @override
  String get sourceNote =>
      'Text: Tanzil Uthmani via alquran.cloud · Audio: islamic.network';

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
      'Fonts: Amiri Quran and IBM Plex Sans Arabic (SIL Open Font License).';

  @override
  String get notConfiguredTitle => 'Almost ready';

  @override
  String get notConfiguredBody =>
      'Accounts aren\'t connected yet. Add your Firebase settings to lib/firebase_options.dart (see SETUP.md), then restart the app.';
}
