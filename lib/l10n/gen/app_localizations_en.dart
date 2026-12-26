// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Mihrāb';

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
  String get qalun => 'Qalun \'an Nafi\'';

  @override
  String get qalunHint => 'Read in Libya, Tunisia and parts of Mauritania.';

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
      'Optional: your yellow and red pages, with your repetitions.';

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
  String get inWitr => 'Once in Witr';

  @override
  String get witrSub => 'To seal it before sleep';

  @override
  String remaining(int n) {
    return '$n left, spread over the prayers';
  }

  @override
  String get streakTitle => 'Consistency';

  @override
  String get daysInARow => 'days in a row';

  @override
  String get streakHint => 'A day counts when all its tasks are done.';

  @override
  String progressDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days done',
      one: '1 day done',
    );
    return '$_temp0';
  }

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
      'Swipe a page right for green, left for red, or hold it for yellow. Tap it to write notes. Gold border: pages to memorize.';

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
  String get surahAudioNote =>
      'In this riwayah, the audio plays the whole surah.';

  @override
  String get sourceNote =>
      'Text and fonts: King Fahd Glorious Quran Printing Complex (Hafs, Warsh and Qalun). Audio: islamic.network (Hafs), mp3quran.net (Warsh and Qalun).';

  @override
  String get remindersTitle => 'Daily reminders';

  @override
  String get remindersHint => 'Gentle reminders for each step of your day.';

  @override
  String get remindersWeb =>
      'Reminders work in the phone app (Android and iPhone), not in the web version.';

  @override
  String get remFajr => 'After Fajr: listen, read and recite';

  @override
  String get remDhuhr => 'After Dhuhr: repeat today\'s page';

  @override
  String get remAsr => 'After Asr: repeat today\'s page';

  @override
  String get remMaghrib => 'After Maghrib: repeat today\'s page';

  @override
  String get remNight => 'Before sleep: minor review and Witr';

  @override
  String get remBody => 'Open Mihrāb to log it.';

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
    String _temp0 = intl.Intl.pluralLogic(
      d,
      locale: localeName,
      other: '$d days',
      one: 'day',
    );
    return '$x pages a day · full review every $_temp0';
  }

  @override
  String get next7 => 'Next 7 days';

  @override
  String hifzInfo(int n, int k, int d) {
    String _temp0 = intl.Intl.pluralLogic(
      d,
      locale: localeName,
      other: '$d days',
      one: '1 day',
    );
    return '$n pages to memorize · $k a day · $_temp0 a week';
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
      'On Samsung: Settings → Apps → Mihrāb → Battery → Unrestricted, so reminders aren\'t blocked.';

  @override
  String get riwayahChangeHint =>
      'Your pages and plan keep their page numbers; colours and notes are kept separately for each riwayah.';

  @override
  String get unitSurah => 'Surah';

  @override
  String get unitJuz => 'Juz';

  @override
  String get unitHizb => 'Hizb';

  @override
  String get unitPages => 'Pages';

  @override
  String hizbN(int n) {
    return 'Hizb $n';
  }

  @override
  String get nothingChosen => 'Nothing chosen yet';

  @override
  String get fromPage => 'From page';

  @override
  String get toPage => 'To page';

  @override
  String get add => 'Add';

  @override
  String pagesN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get halfJuz => '½ juz (10 pages)';

  @override
  String get oneJuz => '1 juz (20 pages)';

  @override
  String get twoJuz => '2 juz (40 pages)';

  @override
  String get threeJuz => '3 juz (60 pages)';

  @override
  String get oneHizb => '1 hizb (10 pages)';

  @override
  String get twoHizb => '2 hizb (20 pages)';

  @override
  String get fourHizb => '4 hizb (40 pages)';

  @override
  String get introTitle => 'Welcome to Mihrāb';

  @override
  String get introBody =>
      'This app helps you memorize the Quran and keep what you know, a little every day. You set it up once, then the app tells you what to do each day:';

  @override
  String get introReview =>
      'Muraja\'ah: what you already know, reviewed in rotation so you don\'t forget it.';

  @override
  String get introHifz =>
      'Hifz: what you want to memorize, a few pages a week.';

  @override
  String get introToday =>
      'Today: exactly what to do today, and you tick it off.';

  @override
  String get introSchedule =>
      'Schedule: every day of your plan, with what you did and what\'s next.';

  @override
  String get introPages =>
      'Pages: colour each page green, yellow or red to see what is solid and what needs work.';

  @override
  String get introMushaf =>
      'Mushaf: read and listen, with tajweed colours for Hafs.';

  @override
  String get letsStart => 'Let\'s start';

  @override
  String get planInWords => 'Your plan in words';

  @override
  String get wordsTestWeek =>
      'The first week, you recite what you know from memory and colour each page green, yellow or red.';

  @override
  String wordsHifz(int n, String portion, String order) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new pages',
      one: '1 new page',
    );
    return 'On memorization days you learn $_temp0 of $portion, $order.';
  }

  @override
  String get orderStartShort => 'in mushaf order';

  @override
  String get orderEndShort => 'starting from the end';

  @override
  String get words930 =>
      'For each new page: 3 listens, 3 readings, 3 recitations from memory, then 7 repetitions after Dhuhr, Asr and Maghrib: 30 in total.';

  @override
  String wordsMinor(int n) {
    return 'Every day you also review your last $n memorized pages (minor review).';
  }

  @override
  String wordsMajor(int n, String portion, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pages',
      one: '1 page',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: 'day',
    );
    return 'Every day you review $_temp0 of what you know ($portion) (major review): you go through all of it every $_temp1.';
  }

  @override
  String wordsWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days a week have',
      one: '1 day a week has',
    );
    return '$_temp0 no new page: you recite the week\'s pages from memory instead.';
  }

  @override
  String wordsFinish(String date) {
    return 'You\'ll finish memorizing on $date.';
  }

  @override
  String get wordsTrack =>
      'Each day, tick what you did. If you skip a day, the plan moves forward by itself.';

  @override
  String get myReview => 'My muraja\'ah';

  @override
  String get myHifz => 'My hifz';

  @override
  String get noReviewYet => 'No review portion yet.';

  @override
  String get noHifzYet => 'Nothing to memorize yet.';

  @override
  String get howItWorks => 'How the app works';

  @override
  String get helpIntro =>
      'Mihrāb organizes two things for you: muraja\'ah (keeping what you already know) and hifz (memorizing new pages). You choose them once; every day the app shows what to do, and you tick it off.';

  @override
  String get help1Title => '1. Your plan';

  @override
  String get help1Body =>
      'Choose your riwayah (Hafs, Warsh or Qalun), what you already know (muraja\'ah) and what you want to memorize (hifz). You can choose by surah, juz, hizb or page range, then your pace: how much each day (from half a page), which days of the week, and how many times you repeat a page. Change it any time with the edit buttons on the Today page: past days stay as they were, and the new pace starts today.';

  @override
  String get help2Title => '2. Today';

  @override
  String get help2Body =>
      'The Today page shows today\'s tasks: the new page(s) to memorize, the minor review and the major review. Tick each one when it\'s done. The bar at the top shows how much of today is done. Suggested review adds a few pages when their turn comes: red pages after 1 day, yellow after 3 and green after 7. To keep the cards you use most at the top, tap the pin at the top of the page.';

  @override
  String get help3Title => '3. How you memorize a page';

  @override
  String get help3Body =>
      'You choose how many times to repeat each new page. The suggested way is 9 then 30: listen 3 times, read it 3 times from the mushaf, recite it 3 times from memory (that\'s 9). Then repeat it 7 times after Dhuhr, 7 after Asr and 7 after Maghrib (30 in total), and once in Witr. Tap the circles and + buttons as you go. You can also keep only the first 9, set your own numbers, or not count at all: tap Edit what I memorize.';

  @override
  String get help4Title => '4. Minor and major review';

  @override
  String get help4Body =>
      'Minor review: your latest memorized pages (20, or the number you choose), every day, so new pages settle. Major review: everything else you know, a fixed amount a day in rotation, so nothing is forgotten.';

  @override
  String get help5Title => '5. Schedule';

  @override
  String get help5Body =>
      'Every day of your plan with its tasks: the app\'s colour = done, a paler shade = partly done, grey = nothing recorded. If you skip a day, there is nothing to fix: what was left comes back today and the plan moves forward by itself. If you did something and forgot to tick it, tap that day and tick it. Day one is the day of your first tick.';

  @override
  String get help6Title => '6. Page colours';

  @override
  String get help6Body =>
      'Colour each page: green when you recite it smoothly, yellow when you hesitate, red when you\'ve mostly forgotten it. Swipe a page right for green, left for red, or hold it for yellow. To colour many at once, tap Select pages, or the box next to a juz. Undo takes back the last change. Tap a page to write your mistakes and similar verses. You can also dictate your notes with the microphone button. Review history shows when each page was reviewed and the colours you gave it.';

  @override
  String get help7Title => '7. Mushaf';

  @override
  String get help7Body =>
      'Read any page in your riwayah and listen. Hafs: tap a verse to hear it, with repeat ×1 to ×10, and turn on tajweed colours (the palette button explains them). Warsh and Qalun: the whole surah plays. The Qalun audio is still being checked: if something sounds wrong, tap Report audio issue. Hold a verse to bookmark it, or tap the bookmark at the top for the whole page.';

  @override
  String get help8Title => '8. Reminders';

  @override
  String get help8Body =>
      'In the Android app, reminders arrive after each prayer at the times you set in Settings. On iPhone (web version), go to Settings and add each reminder to your iPhone Calendar.';

  @override
  String get calendarTitle => 'Add reminders to your iPhone Calendar';

  @override
  String get calendarHint =>
      'On iPhone, web pages can\'t send notifications. Tap a reminder below, then \"Add All\": it becomes a daily alert in your Calendar. Times are rounded to 5 minutes.';

  @override
  String get worship => 'Worship';

  @override
  String get wGroupPrayers => 'Prayers';

  @override
  String get wGroupSunnah => 'Sunnah and nawafil';

  @override
  String get wGroupFasting => 'Fasting';

  @override
  String get wGroupAdhkar => 'Adhkar';

  @override
  String get wGroupQuran => 'The Quran';

  @override
  String get wGroupCustom => 'Other';

  @override
  String get wFajr => 'Fajr';

  @override
  String get wDhuhr => 'Dhuhr';

  @override
  String get wAsr => 'Asr';

  @override
  String get wMaghrib => 'Maghrib';

  @override
  String get wIsha => 'Isha';

  @override
  String get wDuha => 'Duha prayer';

  @override
  String get wQiyam => 'Night prayer (qiyam)';

  @override
  String get wWitr => 'Witr';

  @override
  String get wFast => 'I fasted today';

  @override
  String get wAdhkarMorning => 'Morning adhkar';

  @override
  String get wAdhkarEvening => 'Evening adhkar';

  @override
  String get wAdhkarSleep => 'Adhkar before sleep';

  @override
  String get wAdhkarAfterPrayer => 'Adhkar after the prayers';

  @override
  String get wQuranReading => 'Quran reading';

  @override
  String get wCharity => 'Charity (sadaqah)';

  @override
  String get wChoose => 'Choose what to track';

  @override
  String get wChooseHint =>
      'Turn on what you want to tick each day. Add your own at the bottom. Your past ticks are kept.';

  @override
  String get wAddOwn => 'Add your own';

  @override
  String get wRename => 'Rename';

  @override
  String wDeleteConfirm(String name) {
    return 'Delete \"$name\" from your list?';
  }

  @override
  String get wNothing =>
      'You\'re not tracking anything yet. Choose what to tick each day.';

  @override
  String get wAllDone => 'Everything ticked today, alhamdulillah.';

  @override
  String get wPastDay => 'You\'re ticking a past day.';

  @override
  String get wBackToToday => 'Back to today';

  @override
  String get help9Title => '9. Worship';

  @override
  String get help9Body =>
      'In the Worship tab, tick your prayers, adhkar, Quran reading, sunnah prayers, Duha, fasting and your own items each day. Tap a day of the week to catch up. Show prayer times with your location, pause prayers during an excuse (period), and choose how each section counts. Statistics shows your streaks and progress. My dua journal is a private place to write your duas and note when they are answered.';

  @override
  String get wGroupDaily => 'Daily worship';

  @override
  String get wQuranReadingSub => 'Your daily wird';

  @override
  String get wSunnahFajr => 'Sunnah of Fajr';

  @override
  String get wSunnahFajrSub => '2 rak\'ahs before Fajr';

  @override
  String get wSunnahDhuhrBefore => 'Sunnah before Dhuhr';

  @override
  String get wSunnahDhuhrBeforeSub => '4 rak\'ahs before Dhuhr';

  @override
  String get wSunnahDhuhrAfter => 'Sunnah after Dhuhr';

  @override
  String get wSunnahDhuhrAfterSub => '2 rak\'ahs after Dhuhr';

  @override
  String get wSunnahMaghrib => 'Sunnah of Maghrib';

  @override
  String get wSunnahMaghribSub => '2 rak\'ahs after Maghrib';

  @override
  String get wSunnahIsha => 'Sunnah of Isha';

  @override
  String get wSunnahIshaSub => '2 rak\'ahs after Isha';

  @override
  String get wQiyamSub => 'From after Isha until Fajr';

  @override
  String get wWitrSub => '1, 3, 5, 7 or 11 rak\'ahs';

  @override
  String get wDuhaSub => '2 to 8 rak\'ahs after sunrise';

  @override
  String get wFastMonday => 'Monday fast';

  @override
  String get wFastThursday => 'Thursday fast';

  @override
  String get wFastWhite => 'White days fast';

  @override
  String get wFastVoluntary => 'Voluntary fast';

  @override
  String get wOwnHint => 'For example: visiting family';

  @override
  String get wTracking => 'Tracking';

  @override
  String get wStats => 'Statistics';

  @override
  String get hijriMonths =>
      'Muharram,Safar,Rabi\' al-awwal,Rabi\' al-thani,Jumada al-ula,Jumada al-akhirah,Rajab,Sha\'ban,Ramadan,Shawwal,Dhu al-Qa\'dah,Dhu al-Hijjah';

  @override
  String get wPrevWeek => 'Previous week';

  @override
  String get wNextWeek => 'Next week';

  @override
  String get wShowTimes => 'Show prayer times';

  @override
  String get wLocationFailed =>
      'Couldn\'t get your location. Allow location for this app, then try again.';

  @override
  String get wPrayerTimes => 'Prayer times';

  @override
  String get wPrayerTimesHint =>
      'Calculated on your phone from your approximate location (about 1 km).';

  @override
  String get wUpdateLocation => 'Update my location';

  @override
  String get wMethod => 'Calculation method';

  @override
  String get wHanafiAsr => 'Hanafi Asr (later)';

  @override
  String get wHideTimes => 'Don\'t show prayer times';

  @override
  String get wHowCounted => 'How the day\'s completion is counted';

  @override
  String get wWeightsHint =>
      'Each section\'s share of the day. Sections you don\'t track are left out, and fasting counts only on Mondays, Thursdays and the white days (or when you fast).';

  @override
  String get wEdit => 'Edit';

  @override
  String get wReset => 'Reset';

  @override
  String get wExcuse => 'Excuse (period)';

  @override
  String get wExcuseSub => 'Pauses the prayers, sunnah prayers and fasting';

  @override
  String wExcuseSince(String date) {
    return 'Since $date';
  }

  @override
  String get wExcused => 'Excused';

  @override
  String get wStatsNote =>
      'These statistics only count what you record in the app. Days with nothing ticked are left out of the averages.';

  @override
  String get wAverage => 'Overall average';

  @override
  String get wAverageSub => 'Daily completion, last 30 days';

  @override
  String get wBestStreak => 'Best streak';

  @override
  String get wBestStreakSub => 'Days in a row with all five prayers';

  @override
  String get wCurrentStreak => 'Current streak';

  @override
  String get wCurrentStreakSub => 'Days in a row with all five prayers';

  @override
  String get wSectionStreaks => 'Streaks by section';

  @override
  String get wSectionStreaksSub => 'Days in a row with the whole section done';

  @override
  String get wCurrent => 'Current';

  @override
  String get wBest => 'Best';

  @override
  String get wBestDay => 'Best day';

  @override
  String wBestDaySub(int pct) {
    return '$pct% on average';
  }

  @override
  String get wVsLastWeek => 'Compared with last week';

  @override
  String get wDailyTrend => 'Daily completion';

  @override
  String get wDailyTrendSub => 'Last 14 days';

  @override
  String get wEachPrayer => 'Each prayer';

  @override
  String get wLast7 => 'Share of the last 7 days';

  @override
  String get wFastShareSub => 'Sunnah fasting days you fasted, last 30 days';

  @override
  String get wPrayerGrid => 'Prayers, last 2 weeks';

  @override
  String get wPrayerGridSub =>
      'Each circle is a day. Its colour is how many of the five prayers you ticked.';

  @override
  String get wNotRecorded => 'Not recorded';

  @override
  String get wNoData => 'Nothing recorded yet';

  @override
  String wDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get appearance => 'Light or dark';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get textSize => 'Text size';

  @override
  String get sizeSmall => 'Small';

  @override
  String get sizeNormal => 'Normal';

  @override
  String get sizeLarge => 'Large';

  @override
  String get sizeLarger => 'Larger';

  @override
  String get sizeLargest => 'Largest';

  @override
  String get boldText => 'Bold text';

  @override
  String get quranTextSize => 'Quran text size';

  @override
  String placeSaved(String name) {
    return 'Prayer times set for $name';
  }

  @override
  String get myLocation => 'My location';

  @override
  String get locationFailed =>
      'Your location isn\'t available. Allow location for Mihrāb, or choose your city below.';

  @override
  String get prayerPlace => 'Where you pray';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get searchCity => 'Search a city';

  @override
  String get prayerTimesTitle => 'Prayer times';

  @override
  String get prayerTimesHint =>
      'Shown on the home page, with alerts if you want them. Your location stays on this phone.';

  @override
  String get notSet => 'Not set';

  @override
  String get prayerMethod => 'Calculation';

  @override
  String get hanafiAsr => 'Later Asr (Hanafi)';

  @override
  String get prayerAlerts => 'Alert at each prayer time';

  @override
  String get prayerAlertsHint => 'A notification when it\'s time to pray.';

  @override
  String get followPrayers => 'Hifz reminders after the prayer';

  @override
  String followPrayersHint(int n) {
    return 'The Fajr, Dhuhr, Asr and Maghrib reminders come $n minutes after the prayer, every day.';
  }

  @override
  String minutesN(int n) {
    return '$n min';
  }

  @override
  String get prayerAlertsWeb =>
      'Prayer alerts need the Android app. On iPhone, the times show on the home page.';

  @override
  String get prayerTimesNote =>
      'Calculated times. Check them against your local mosque and choose another calculation if needed.';

  @override
  String get remAdhkarMorning => 'Morning adhkar';

  @override
  String get remAdhkarEvening => 'Evening adhkar';

  @override
  String get remWird => 'Your daily wird';

  @override
  String get remBodyAdhkar => 'Open Mihrāb to tick them.';

  @override
  String get remBodyWird => 'Read your daily portion and tick it in Mihrāb.';

  @override
  String prayerAlertTitle(String name) {
    return 'Time for $name';
  }

  @override
  String get prayerAlertBody => 'Tick it in Mihrāb once you\'ve prayed.';

  @override
  String get widgetTitle => 'Mihrāb · Today';

  @override
  String get widgetNoTasks => 'Nothing due today';

  @override
  String widgetWorship(int done, int total) {
    return 'Worship: $done of $total';
  }

  @override
  String get widgetOpenApp => 'Open the app to see today';

  @override
  String get weeklySummary => 'Weekly summary';

  @override
  String get sameAsLastWeek => 'same as this day last week';

  @override
  String moreThanLastWeek(String diff) {
    return '$diff vs this day last week';
  }

  @override
  String lessThanLastWeek(String diff) {
    return '$diff vs this day last week';
  }

  @override
  String get statMemorized => 'Pages memorized';

  @override
  String get statReviewed => 'Pages reviewed';

  @override
  String get statWorship => 'Worship done';

  @override
  String get streaksTitle => 'Streaks';

  @override
  String get planStreak => 'Hifz and review';

  @override
  String get worshipStreak => 'All five prayers';

  @override
  String daysN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get planDaysThisWeek => 'Full days of your plan this week';

  @override
  String get suggestedTitle => 'Suggested review';

  @override
  String get suggestedHint =>
      'Red pages come back after 1 day, yellow after 3 and green after 7. Tap the colour to say how strong a page is.';

  @override
  String get suggestedSetting =>
      'The most extra pages to suggest in a day. Red pages come back after 1 day, yellow after 3 and green after 7.';

  @override
  String get reasonRed => 'Weak';

  @override
  String get reasonYellow => 'Needs work';

  @override
  String get reasonGreen => 'Strong';

  @override
  String get reasonNone => 'Not coloured yet';

  @override
  String get reasonNever => 'no review recorded';

  @override
  String reasonDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'last reviewed $n days ago',
      one: 'reviewed yesterday',
    );
    return '$_temp0';
  }

  @override
  String howStrong(int page) {
    return 'How strong is page $page?';
  }

  @override
  String get worshipToday => 'Prayers and worship today';

  @override
  String get setCityForTimes => 'Set your city for prayer times';

  @override
  String get thisWeek => 'This week';

  @override
  String get notSyncedYet => 'Saved on this phone';

  @override
  String get notSyncedYetLong =>
      'You\'re offline. Your ticks are saved on this phone and will sync when you\'re back online.';

  @override
  String get off => 'Off';

  @override
  String get addWidget => 'Add the widget to your home screen';

  @override
  String get addWidgetHint =>
      'See today\'s progress and tick your prayers without opening the app.';

  @override
  String get addWidgetManual =>
      'Touch and hold your home screen, choose Widgets, then Mihrāb.';

  @override
  String afterPrayer(int n) {
    return '$n minutes after the prayer';
  }

  @override
  String get welcomeTitle => 'Welcome';

  @override
  String get welcomeStep1 => 'Language and reading';

  @override
  String get welcomeStep1Hint =>
      'Make the app comfortable to read. You can change this any time in Settings.';

  @override
  String get welcomeStep2 => 'What to track';

  @override
  String get welcomeStep2Hint =>
      'Choose the worship you want to tick each day.';

  @override
  String get welcomeStep3 => 'Prayer times';

  @override
  String get welcomeStep3Hint =>
      'Optional: set your city to see prayer times and get alerts.';

  @override
  String get welcomeNext => 'Next: my hifz plan';

  @override
  String get welcomeRemindersPhone =>
      'Daily reminders for hifz and review are on. Change them in Settings.';

  @override
  String get welcomeRemindersWeb =>
      'On iPhone, add daily reminders to your Calendar from Settings.';

  @override
  String get welcomeTrackLater =>
      'You can add your own items later in the Worship tab.';

  @override
  String get help10Title => '10. Preferences, prayer times and your week';

  @override
  String get help10Body =>
      'In Settings: light or dark, the app\'s colour (or one of your own), text size and Quran text size, prayer times for your city (with alerts and the adhan), and how many extra pages to suggest each day. The home page shows today\'s prayers and worship, suggested review and a weekly summary. Everything works offline and syncs later. On Android, add the home screen widget to tick your prayers without opening the app. From the weekly summary you can share an image of your week: you choose what it shows, and your notes and duas are never in it.';

  @override
  String ofN(int n) {
    return 'of $n';
  }

  @override
  String firstReps(int n, int of) {
    return 'First memorization: $n of $of';
  }

  @override
  String goalComplete(int n) {
    return '$n complete, masha\'Allah';
  }

  @override
  String timesN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String repsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n repetitions',
      one: '1 repetition',
    );
    return '$_temp0';
  }

  @override
  String get firstHalf => 'first half';

  @override
  String get secondHalf => 'second half';

  @override
  String get secondHalfHint =>
      'Memorize the second half, then join it to the first and recite the whole page.';

  @override
  String get markFirstHalf => 'I memorized the first half';

  @override
  String get firstHalfDone => 'First half done ✓';

  @override
  String get halfPage => '½ page';

  @override
  String get halfPageHint =>
      'Each page takes two memorization days: one half, then the other.';

  @override
  String get hifzDays => 'Memorization days';

  @override
  String get methodChoice => 'How you memorize a page';

  @override
  String get methodChoiceHint => 'How many times you repeat each new page.';

  @override
  String get methodEditHint =>
      'How many times you repeat each new page. Pages you\'ve already started keep their count.';

  @override
  String get methodShort => '9 only';

  @override
  String get methodNone => 'No counting';

  @override
  String get methodOwn => 'My own numbers';

  @override
  String get minorChoiceHint =>
      'How many of your latest pages to repeat every day.';

  @override
  String get quarterJuz => '¼ juz (5 pages)';

  @override
  String get fiveJuz => '5 juz (100 pages)';

  @override
  String get halfHizb => '½ hizb (5 pages)';

  @override
  String hifzInfoHalf(int n, int d) {
    String _temp0 = intl.Intl.pluralLogic(
      d,
      locale: localeName,
      other: '$d days',
      one: '1 day',
    );
    return '$n pages to memorize · ½ a day · $_temp0 a week';
  }

  @override
  String wordsHifzHalf(String portion, String order) {
    return 'On memorization days you learn half a new page of $portion, $order: one page every two memorization days.';
  }

  @override
  String wordsReps(String steps, int n) {
    return 'For each new page: $steps: $n in total.';
  }

  @override
  String get wordsNoCount =>
      'You repeat each new page your own way, then mark it as memorized.';

  @override
  String repListen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n listens',
      one: '1 listen',
    );
    return '$_temp0';
  }

  @override
  String repRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n readings',
      one: '1 reading',
    );
    return '$_temp0';
  }

  @override
  String repRecite(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n recitations',
      one: '1 recitation',
    );
    return '$_temp0 from memory';
  }

  @override
  String repAfter(int n, String prayer) {
    return '$n $prayer';
  }

  @override
  String get stepBegin => 'How do you want to begin?';

  @override
  String get stepBeginHint =>
      'Your choice for day one. You can change it until your first tick.';

  @override
  String get beginTodayHint =>
      'Day one is the day you make your first tick. Start whenever you\'re ready.';

  @override
  String get beginEditHint =>
      'Changing this starts a new schedule today. What you\'ve finished is kept.';

  @override
  String get beginNow => 'Start memorizing and murajaa now';

  @override
  String get beginNowHint => 'New pages and review from day one.';

  @override
  String get beginNowReview => 'Start murajaa now';

  @override
  String get beginNowReviewHint => 'Your daily review from day one.';

  @override
  String get beginCheck => 'Check and colour my pages first';

  @override
  String get beginCheckHint =>
      'For a week, recite what you know and colour each page green, yellow or red. Then the plan begins.';

  @override
  String get notBegun => 'Ready to begin';

  @override
  String get endCheck => 'Finish checking and start the plan';

  @override
  String get endCheckConfirm =>
      'Memorization and murajaa start today. Your page colours are kept, and the schedule starts again from day one.';

  @override
  String get planMoved => 'Your plan moved forward by itself. Nothing is lost.';

  @override
  String get dayMovedHint =>
      'What was left on this day has moved forward. If you did it and forgot to tick it, tick it here.';

  @override
  String get undo => 'Undo';

  @override
  String get undone => 'Last change undone';

  @override
  String get selectPages => 'Select pages';

  @override
  String get selectHint =>
      'Tap pages to select them. Hold a page to select everything up to it, or tap the box next to a juz.';

  @override
  String selectJuz(int n) {
    return 'Select juz $n';
  }

  @override
  String selectedN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pages selected',
      one: '1 page selected',
      zero: 'No page selected',
    );
    return '$_temp0';
  }

  @override
  String get rFastRamadan => 'Ramadan fast';

  @override
  String get moreTitle => 'Go further';

  @override
  String get simTitle => 'Similar verses';

  @override
  String get simHint => 'Verses that are easy to mix up, side by side';

  @override
  String simIntro(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n groups',
      one: '1 group',
    );
    return '$_temp0 of verses with close wording. The words in gold are where they differ.';
  }

  @override
  String get simNafiNote =>
      'The books compare the verses in Hafs. The text here is your riwayah, so a highlighted word may be the same in both verses.';

  @override
  String get simTest => 'Test yourself';

  @override
  String get simTestHint =>
      'Up to 10 questions, starting with the ones whose turn has come';

  @override
  String get simAll => 'All';

  @override
  String get simMine => 'My pages';

  @override
  String get simDue => 'To review';

  @override
  String simDueN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n to review today',
      one: '1 to review today',
    );
    return '$_temp0';
  }

  @override
  String simOnPage(int n) {
    return 'Similar verses ($n)';
  }

  @override
  String simPageTitle(int n) {
    return 'Similar verses · page $n';
  }

  @override
  String simPlaces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get simNoneMine => 'No similar verses in your pages yet.';

  @override
  String get simNoneDue =>
      'Nothing to review now. Test yourself or mark a group, and it comes back here in time.';

  @override
  String get simNoneFound => 'Nothing for this surah.';

  @override
  String get simAnySurah => 'Every surah';

  @override
  String get simHow => 'How well do you tell them apart?';

  @override
  String get simKnow => 'Well';

  @override
  String get simSome => 'Needs review';

  @override
  String get simMix => 'I mix them up';

  @override
  String get simCited => 'Compared in:';

  @override
  String simVerse(String surah, String n) {
    return '$surah $n';
  }

  @override
  String get simSource =>
      'Groups, highlighted words and books come from the open quran-mutashabihat collection. It isn\'t complete, and no scholar has reviewed it as a whole.';

  @override
  String get simQComplete => 'Which words complete the verse?';

  @override
  String get simQSurah => 'Which surah are these words in?';

  @override
  String get simQRecall => 'Where do these words appear? Think, then look.';

  @override
  String get simShow => 'Show me';

  @override
  String get simKnew => 'I knew it';

  @override
  String get simNotYet => 'Not yet';

  @override
  String get simRight => 'That\'s it';

  @override
  String get simWrong => 'Look at them together';

  @override
  String simQn(int n, int total) {
    return '$n of $total';
  }

  @override
  String get simDoneTitle => 'Done, may Allah make it firm';

  @override
  String simDoneBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n groups come back tomorrow, so they stay fresh.',
      one: '1 group comes back tomorrow, so it stays fresh.',
      zero: 'You told every verse apart.',
    );
    return '$_temp0';
  }

  @override
  String get simAgain => 'Another round';

  @override
  String get simNothingToTest =>
      'Nothing to test right now. Come back when a group\'s turn comes.';

  @override
  String get ramadan => 'Ramadan';

  @override
  String ramadanYear(int y) {
    return 'Ramadan $y';
  }

  @override
  String get rCardHint => 'Khatmah, taraweeh and fasting';

  @override
  String rInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In $n days, in sha Allah',
      one: 'Tomorrow, in sha Allah',
    );
    return '$_temp0';
  }

  @override
  String rDayOf(int n, int total) {
    return 'Day $n of $total';
  }

  @override
  String get rOver => 'Ramadan has ended. May Allah accept it from you.';

  @override
  String rFrom(String a, String b) {
    return 'From $a to $b';
  }

  @override
  String get rAdjust => 'First day';

  @override
  String get rAdjustHint =>
      'Calculated. Move it if your country announces another day.';

  @override
  String get rEarlier => 'One day earlier';

  @override
  String get rLater => 'One day later';

  @override
  String rLength(int n) {
    return '$n days';
  }

  @override
  String get rKhatmah => 'Khatmah';

  @override
  String get rKhatmahGoal =>
      'How many times would you like to complete the Quran?';

  @override
  String rPerDay(int n, int k) {
    return '$n pages a day, about $k after each prayer';
  }

  @override
  String rToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pages',
      one: '1 page',
    );
    return 'Today: $_temp0';
  }

  @override
  String get rReadToday => 'Read today';

  @override
  String rFromPage(int p) {
    return 'Continue from page $p';
  }

  @override
  String get rAllToday => 'I read today\'s pages';

  @override
  String rProgress(int n, int total) {
    return '$n of $total pages';
  }

  @override
  String get rFollows =>
      'The daily amount follows what you really read, so you can always go on from where you are.';

  @override
  String get rKhatmahDone => 'You completed your khatmah. May Allah accept it.';

  @override
  String get rTaraweeh => 'Taraweeh';

  @override
  String get rTaraweehHint =>
      'Tap a night to write how many rak\'ahs you prayed.';

  @override
  String rNights(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nights',
      one: '1 night',
      zero: 'No night written yet',
    );
    return '$_temp0';
  }

  @override
  String rNight(int n) {
    return 'Night $n';
  }

  @override
  String rRakaat(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n rak\'ahs',
      one: '1 rak\'ah',
    );
    return '$_temp0';
  }

  @override
  String get rClear => 'Leave blank';

  @override
  String get rFasting => 'Fasting';

  @override
  String get rFastingHint =>
      'Tap a day: fasted, then to make up later, then blank.';

  @override
  String get rFasted => 'Fasted';

  @override
  String get rMakeUp => 'To make up';

  @override
  String get rBlank => 'Not written';

  @override
  String rFastedN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days fasted',
      one: '1 day fasted',
      zero: 'No day written yet',
    );
    return '$_temp0';
  }

  @override
  String rMakeUpLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days to make up',
      one: '1 day to make up',
      zero: 'All made up',
    );
    return '$_temp0';
  }

  @override
  String get rMadeUpOne => 'I made up a day';

  @override
  String get rMadeUpUndo => 'Take one back';

  @override
  String get recTitle => 'Record and compare';

  @override
  String get recHint => 'Hear your recitation next to the reciter\'s';

  @override
  String get recShort => 'Record';

  @override
  String get recFromVerse => 'From verse';

  @override
  String get recToVerse => 'To verse';

  @override
  String get recHide => 'Hide the text, to recite from memory';

  @override
  String get recReciter => 'The reciter';

  @override
  String get recMine => 'My recitation';

  @override
  String get recStart => 'Record my recitation';

  @override
  String get recStop => 'Stop recording';

  @override
  String get recCompare => 'Compare: the reciter, then me';

  @override
  String get recDenied =>
      'The microphone isn\'t allowed. Allow it for Mihrāb in your phone or browser settings.';

  @override
  String get recFailed => 'The recording didn\'t start. Please try again.';

  @override
  String get recPlayFailed =>
      'This audio can\'t be played now. The reciters need internet.';

  @override
  String get recSaved => 'My recordings';

  @override
  String get recOnPhone =>
      'Kept on this device only. Nobody else can hear them.';

  @override
  String get recOnWeb =>
      'Kept until you close or reload this site. In the Android app they stay on your phone.';

  @override
  String get recNone => 'No recording on this page yet.';

  @override
  String get recSurahNote =>
      'In this riwayah the reciter\'s audio is the whole surah: move the slider to your verses.';

  @override
  String get recPlay => 'Play';

  @override
  String recVerses(int a, int b) {
    return 'Verses $a–$b';
  }

  @override
  String recVerse(int a) {
    return 'Verse $a';
  }

  @override
  String get recDelete => 'Delete this recording?';

  @override
  String get jTitle => 'My year with the Quran';

  @override
  String get jHint => 'Every day you recited, reviewed or memorized';

  @override
  String jDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days with the Quran',
      one: 'day with the Quran',
    );
    return '$_temp0';
  }

  @override
  String get jPages => 'pages memorized';

  @override
  String get jReviews => 'days of review';

  @override
  String get jLegend =>
      'The more a day held (reading, review, memorizing), the stronger its blue.';

  @override
  String get jRest =>
      'A light day is just a day. The next page is always open.';

  @override
  String get jPrev => 'Year before';

  @override
  String get jNext => 'Year after';

  @override
  String get jEmptyMonth => 'Nothing written this month.';

  @override
  String jMemorized(String pages) {
    return 'Memorized: $pages';
  }

  @override
  String get jReviewed => 'Review';

  @override
  String get jRead => 'Quran reading';

  @override
  String get jLoadFailed =>
      'Couldn\'t load this year. Check your internet and try again.';

  @override
  String get help11Title =>
      '11. Similar verses, recording, Ramadan and your year';

  @override
  String get help11Body =>
      'On the home page, under Go further: compare similar verses and test yourself (a group you mix up comes back the next day), record your recitation and hear it next to the reciter\'s, and see your year with the Quran. Similar verses and Record are also under each Mushaf page. The Ramadan card in the Worship tab holds your khatmah plan, taraweeh and fasting. A day you leave blank is never counted against you.';

  @override
  String get beta => 'Beta';

  @override
  String get betaAudioNote => 'This audio is still being checked.';

  @override
  String get reportAudio => 'Report audio issue';

  @override
  String get reportRiwayah => 'Not the Qalun riwayah';

  @override
  String get reportSurah => 'Wrong surah';

  @override
  String get reportRecitation => 'A mistake or a cut in the recitation';

  @override
  String get reportPlayback => 'It doesn\'t play';

  @override
  String get reportOther => 'Something else';

  @override
  String get reportNote => 'Details (optional)';

  @override
  String get reportNoteHint => 'e.g. verse 12, around minute 3';

  @override
  String get reportSend => 'Send';

  @override
  String get reportThanks => 'Thank you. Your report is saved.';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get bookmarksHint =>
      'Hold a verse to bookmark it, or tap the bookmark at the top for the whole page.';

  @override
  String get noBookmarks => 'No bookmarks yet.';

  @override
  String get bookmarkPage => 'Bookmark this page';

  @override
  String get removeBookmark => 'Remove bookmark';

  @override
  String get bookmarkAdded => 'bookmarked';

  @override
  String get bookmarkRemoved => 'bookmark removed';

  @override
  String verseN(int n) {
    return 'verse $n';
  }

  @override
  String get reviewHistory => 'Review history';

  @override
  String get historyEmpty =>
      'Your reviews and the colours you give will appear here, day by day.';

  @override
  String get historyMemorized => 'Memorized';

  @override
  String get historyExtra => 'Extra review';

  @override
  String historyColored(String color) {
    return 'Coloured: $color';
  }

  @override
  String get dictate => 'Dictate';

  @override
  String get listeningArabic => 'Listening in Arabic…';

  @override
  String get listeningEnglish => 'Listening in English…';

  @override
  String get switchToArabic => 'عربي';

  @override
  String get switchToEnglish => 'English';

  @override
  String get dictationOff => 'Dictation isn\'t available';

  @override
  String get dictationOffHint =>
      'Allow the microphone for this app and try again. If it still doesn\'t work, tap the microphone on your keyboard instead.';

  @override
  String get duaJournal => 'My dua journal';

  @override
  String get duaJournalSub => 'Write your duas and come back to them. Private.';

  @override
  String get duaPrivate =>
      'A private space between you and Allah. Your duas never appear in your summary or in anything you share.';

  @override
  String get duaWrite => 'Write a dua';

  @override
  String get duaEdit => 'Edit dua';

  @override
  String get duaHint => 'O Allah…';

  @override
  String get duaEmpty => 'No duas written yet.';

  @override
  String get duaNoneHere => 'Nothing here yet.';

  @override
  String get duaAsking => 'Still asking';

  @override
  String get duaAnswered => 'Answered';

  @override
  String get duaMarkAnswered => 'Mark as answered';

  @override
  String duaAnsweredOn(String date) {
    return 'Answered on $date, alhamdulillah';
  }

  @override
  String get duaDeleted => 'Dua deleted';

  @override
  String get shareWeek => 'Share my week';

  @override
  String get shareImage => 'Share the image';

  @override
  String get shareTitle => 'My week with the Quran';

  @override
  String get shareChoose => 'What the image shows';

  @override
  String get shareName => 'My name';

  @override
  String get sharePrivate =>
      'Only what you see above is shared. Your notes, page colours, duas and own worship items are never included.';

  @override
  String get shareQuranDays => 'Days of Quran reading';

  @override
  String get sharePrayers => 'Prayers';

  @override
  String get shareAdhkar => 'Adhkar';

  @override
  String get shareFasting => 'Days of fasting';

  @override
  String get lastWeek => 'Last week';

  @override
  String get pinCards => 'Pin cards';

  @override
  String get pinCardsHint =>
      'Tap a card to keep it at the top of this page. The arrow moves it up.';

  @override
  String get moveUp => 'Move up';

  @override
  String get cardReviews => 'Today\'s reviews';

  @override
  String get cardPlan => 'My plan in words';

  @override
  String get appColor => 'App colour';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorTeal => 'Teal';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorSand => 'Sand';

  @override
  String get colorTerracotta => 'Terracotta';

  @override
  String get colorRose => 'Rose';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorGraphite => 'Graphite';

  @override
  String get colorCustom => 'Your own colour';

  @override
  String get colorHue => 'Colour';

  @override
  String get colorStrength => 'Strength';

  @override
  String get colorUse => 'Use this colour';

  @override
  String get adhan => 'Adhan at prayer time';

  @override
  String get adhanHint =>
      'Plays the full adhan. Swipe the notification away to stop it. It stays quiet when your phone is on silent.';

  @override
  String get adhanHintWeb =>
      'Plays only while the app is open on your screen. For the adhan with the app closed, use the Android app.';

  @override
  String get adhanListen => 'Hear the adhan';

  @override
  String get adhanListenFajr => 'Hear the Fajr adhan';

  @override
  String get adhanStop => 'Stop';

  @override
  String get adhanNote =>
      'Adhan: the Prophet\'s Mosque, recorded by ejaz215; Fajr: Besim Azemi, Islamic Center Malmö (both CC BY 3.0, converted to mono; Fajr trimmed).';
}
