import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Mihrāb'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Memorize, review, and keep it.'**
  String get tagline;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get name;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a reset link to your email.'**
  String get resetSent;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccount;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'This deletes your account and all your progress. It can\'t be undone.'**
  String get deleteAccountConfirm;

  /// No description provided for @reauthNeeded.
  ///
  /// In en, this message translates to:
  /// **'For your security, sign out, sign in again, then delete your account.'**
  String get reauthNeeded;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @pages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get pages;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @mushaf.
  ///
  /// In en, this message translates to:
  /// **'Mushaf'**
  String get mushaf;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters for your password.'**
  String get errorWeakPassword;

  /// No description provided for @errorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with this email.'**
  String get errorEmailInUse;

  /// No description provided for @errorCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get errorCredentials;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'This email address isn\'t valid.'**
  String get errorInvalidEmail;

  /// No description provided for @riwayah.
  ///
  /// In en, this message translates to:
  /// **'Riwayah'**
  String get riwayah;

  /// No description provided for @hafs.
  ///
  /// In en, this message translates to:
  /// **'Hafs \'an \'Asim'**
  String get hafs;

  /// No description provided for @hafsHint.
  ///
  /// In en, this message translates to:
  /// **'The most widespread recitation worldwide.'**
  String get hafsHint;

  /// No description provided for @warsh.
  ///
  /// In en, this message translates to:
  /// **'Warsh \'an Nafi\''**
  String get warsh;

  /// No description provided for @warshHint.
  ///
  /// In en, this message translates to:
  /// **'Read in Morocco, the Maghreb and West Africa.'**
  String get warshHint;

  /// No description provided for @qalun.
  ///
  /// In en, this message translates to:
  /// **'Qalun \'an Nafi\''**
  String get qalun;

  /// No description provided for @qalunHint.
  ///
  /// In en, this message translates to:
  /// **'Read in Libya, Tunisia and parts of Mauritania.'**
  String get qalunHint;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your plan'**
  String get setupTitle;

  /// No description provided for @stepRiwayah.
  ///
  /// In en, this message translates to:
  /// **'Which riwayah do you recite?'**
  String get stepRiwayah;

  /// No description provided for @stepReview.
  ///
  /// In en, this message translates to:
  /// **'What have you already memorized?'**
  String get stepReview;

  /// No description provided for @stepReviewHint.
  ///
  /// In en, this message translates to:
  /// **'These pages go into your daily review (muraja\'ah). Leave empty if you\'re starting from zero.'**
  String get stepReviewHint;

  /// No description provided for @stepNew.
  ///
  /// In en, this message translates to:
  /// **'What do you want to memorize?'**
  String get stepNew;

  /// No description provided for @stepNewHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the surahs to memorize. Already-memorized surahs are greyed out.'**
  String get stepNewHint;

  /// No description provided for @stepPace.
  ///
  /// In en, this message translates to:
  /// **'Your pace'**
  String get stepPace;

  /// No description provided for @orderTitle.
  ///
  /// In en, this message translates to:
  /// **'Memorization order'**
  String get orderTitle;

  /// No description provided for @orderStart.
  ///
  /// In en, this message translates to:
  /// **'Mushaf order'**
  String get orderStart;

  /// No description provided for @orderEnd.
  ///
  /// In en, this message translates to:
  /// **'From the end (An-Nas first)'**
  String get orderEnd;

  /// No description provided for @presetJuz30.
  ///
  /// In en, this message translates to:
  /// **'Juz 30 (\'Amma)'**
  String get presetJuz30;

  /// No description provided for @presetJuz29.
  ///
  /// In en, this message translates to:
  /// **'Juz 29 (Tabarak)'**
  String get presetJuz29;

  /// No description provided for @presetJuz28.
  ///
  /// In en, this message translates to:
  /// **'Juz 28'**
  String get presetJuz28;

  /// No description provided for @presetBaqarah.
  ///
  /// In en, this message translates to:
  /// **'Al-Baqarah'**
  String get presetBaqarah;

  /// No description provided for @presetAll.
  ///
  /// In en, this message translates to:
  /// **'Whole Quran'**
  String get presetAll;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearAll;

  /// No description provided for @searchSurah.
  ///
  /// In en, this message translates to:
  /// **'Search surahs'**
  String get searchSurah;

  /// No description provided for @selectedPages.
  ///
  /// In en, this message translates to:
  /// **'{n} pages'**
  String selectedPages(int n);

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @newPerDay.
  ///
  /// In en, this message translates to:
  /// **'New pages a day'**
  String get newPerDay;

  /// No description provided for @reviewPerDay.
  ///
  /// In en, this message translates to:
  /// **'Review pages a day'**
  String get reviewPerDay;

  /// No description provided for @reviewPerDayHint.
  ///
  /// In en, this message translates to:
  /// **'20 pages ≈ 1 juz'**
  String get reviewPerDayHint;

  /// No description provided for @daysPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Memorization days a week'**
  String get daysPerWeek;

  /// No description provided for @daysPerWeekHint.
  ///
  /// In en, this message translates to:
  /// **'The other days are for the weekly review.'**
  String get daysPerWeekHint;

  /// No description provided for @finishOn.
  ///
  /// In en, this message translates to:
  /// **'{n} days · last new page on {date}'**
  String finishOn(int n, String date);

  /// No description provided for @reviewOnly.
  ///
  /// In en, this message translates to:
  /// **'Review only: no new pages to memorize.'**
  String get reviewOnly;

  /// No description provided for @startPlan.
  ///
  /// In en, this message translates to:
  /// **'Start my plan'**
  String get startPlan;

  /// No description provided for @needSomething.
  ///
  /// In en, this message translates to:
  /// **'Choose pages to review or to memorize.'**
  String get needSomething;

  /// No description provided for @kindTest.
  ///
  /// In en, this message translates to:
  /// **'Test & sort'**
  String get kindTest;

  /// No description provided for @kindRetest.
  ///
  /// In en, this message translates to:
  /// **'Re-test'**
  String get kindRetest;

  /// No description provided for @kindHifz.
  ///
  /// In en, this message translates to:
  /// **'Memorization'**
  String get kindHifz;

  /// No description provided for @kindWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get kindWeekly;

  /// No description provided for @kindReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get kindReview;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @statusPartial.
  ///
  /// In en, this message translates to:
  /// **'Partly done'**
  String get statusPartial;

  /// No description provided for @statusToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get statusToday;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statusUpcoming;

  /// No description provided for @weekN.
  ///
  /// In en, this message translates to:
  /// **'Week {n}'**
  String weekN(int n);

  /// No description provided for @dayN.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String dayN(int n);

  /// No description provided for @tasksDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String tasksDone(int done, int total);

  /// No description provided for @beforeStart.
  ///
  /// In en, this message translates to:
  /// **'Your plan starts on {date}.'**
  String beforeStart(String date);

  /// No description provided for @allDone.
  ///
  /// In en, this message translates to:
  /// **'Everything for today is done, masha\'Allah.'**
  String get allDone;

  /// No description provided for @newToday.
  ///
  /// In en, this message translates to:
  /// **'Memorize today'**
  String get newToday;

  /// No description provided for @testTask.
  ///
  /// In en, this message translates to:
  /// **'Recite today\'s pages from memory and colour each one'**
  String get testTask;

  /// No description provided for @testPagesRange.
  ///
  /// In en, this message translates to:
  /// **'Pages {from}–{to}'**
  String testPagesRange(int from, int to);

  /// No description provided for @retestTask.
  ///
  /// In en, this message translates to:
  /// **'Re-test the pages you weren\'t sure about and fix their colours'**
  String get retestTask;

  /// No description provided for @weeklyTask.
  ///
  /// In en, this message translates to:
  /// **'Recite this week\'s new pages from memory, without the mushaf'**
  String get weeklyTask;

  /// No description provided for @minorReview.
  ///
  /// In en, this message translates to:
  /// **'Minor review'**
  String get minorReview;

  /// No description provided for @minorHint.
  ///
  /// In en, this message translates to:
  /// **'Your last pages, every day'**
  String get minorHint;

  /// No description provided for @majorReview.
  ///
  /// In en, this message translates to:
  /// **'Major review'**
  String get majorReview;

  /// No description provided for @majorHint.
  ///
  /// In en, this message translates to:
  /// **'Everything you know, in rotation'**
  String get majorHint;

  /// No description provided for @openPages.
  ///
  /// In en, this message translates to:
  /// **'Colour pages'**
  String get openPages;

  /// No description provided for @markMemorized.
  ///
  /// In en, this message translates to:
  /// **'Mark as memorized'**
  String get markMemorized;

  /// No description provided for @memorized.
  ///
  /// In en, this message translates to:
  /// **'Memorized ✓'**
  String get memorized;

  /// No description provided for @strengthen.
  ///
  /// In en, this message translates to:
  /// **'Strengthen a weak page'**
  String get strengthen;

  /// No description provided for @strengthenHint.
  ///
  /// In en, this message translates to:
  /// **'Optional: your yellow and red pages, with your repetitions.'**
  String get strengthenHint;

  /// No description provided for @otherPage.
  ///
  /// In en, this message translates to:
  /// **'Other page'**
  String get otherPage;

  /// No description provided for @pageN.
  ///
  /// In en, this message translates to:
  /// **'Page {n}'**
  String pageN(int n);

  /// No description provided for @pagesRange.
  ///
  /// In en, this message translates to:
  /// **'Pages {from}–{to} ({count})'**
  String pagesRange(int from, int to, int count);

  /// No description provided for @juzN.
  ///
  /// In en, this message translates to:
  /// **'Juz {n}'**
  String juzN(int n);

  /// No description provided for @counterTitle.
  ///
  /// In en, this message translates to:
  /// **'9 then 30'**
  String get counterTitle;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @listenSub.
  ///
  /// In en, this message translates to:
  /// **'On the way, or while you work'**
  String get listenSub;

  /// No description provided for @readMushaf.
  ///
  /// In en, this message translates to:
  /// **'Read from the mushaf'**
  String get readMushaf;

  /// No description provided for @reciteMemory.
  ///
  /// In en, this message translates to:
  /// **'Recite from memory'**
  String get reciteMemory;

  /// No description provided for @afterFajr.
  ///
  /// In en, this message translates to:
  /// **'After Fajr'**
  String get afterFajr;

  /// No description provided for @afterDhuhr.
  ///
  /// In en, this message translates to:
  /// **'After Dhuhr'**
  String get afterDhuhr;

  /// No description provided for @afterAsr.
  ///
  /// In en, this message translates to:
  /// **'After Asr'**
  String get afterAsr;

  /// No description provided for @afterMaghrib.
  ///
  /// In en, this message translates to:
  /// **'After Maghrib'**
  String get afterMaghrib;

  /// No description provided for @inWitr.
  ///
  /// In en, this message translates to:
  /// **'Once in Witr'**
  String get inWitr;

  /// No description provided for @witrSub.
  ///
  /// In en, this message translates to:
  /// **'To seal it before sleep'**
  String get witrSub;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'{n} left, spread over the prayers'**
  String remaining(int n);

  /// No description provided for @streakTitle.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get streakTitle;

  /// No description provided for @daysInARow.
  ///
  /// In en, this message translates to:
  /// **'days in a row'**
  String get daysInARow;

  /// No description provided for @streakHint.
  ///
  /// In en, this message translates to:
  /// **'A day counts when all its tasks are done.'**
  String get streakHint;

  /// No description provided for @progressDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day done} other{{n} days done}}'**
  String progressDays(int n);

  /// No description provided for @editPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get editPlan;

  /// No description provided for @newShort.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newShort;

  /// No description provided for @minorShort.
  ///
  /// In en, this message translates to:
  /// **'Minor'**
  String get minorShort;

  /// No description provided for @majorShort.
  ///
  /// In en, this message translates to:
  /// **'Major'**
  String get majorShort;

  /// No description provided for @pageShort.
  ///
  /// In en, this message translates to:
  /// **'p. {n}'**
  String pageShort(int n);

  /// No description provided for @pagesShort.
  ///
  /// In en, this message translates to:
  /// **'p. {from}–{to}'**
  String pagesShort(int from, int to);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @statusTitle.
  ///
  /// In en, this message translates to:
  /// **'Your pages'**
  String get statusTitle;

  /// No description provided for @green.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get green;

  /// No description provided for @yellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get yellow;

  /// No description provided for @red.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get red;

  /// No description provided for @noColor.
  ///
  /// In en, this message translates to:
  /// **'No colour'**
  String get noColor;

  /// No description provided for @doneLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneLabel;

  /// No description provided for @greenHint.
  ///
  /// In en, this message translates to:
  /// **'You recite it smoothly'**
  String get greenHint;

  /// No description provided for @yellowHint.
  ///
  /// In en, this message translates to:
  /// **'You hesitate or stumble'**
  String get yellowHint;

  /// No description provided for @redHint.
  ///
  /// In en, this message translates to:
  /// **'You\'ve mostly forgotten it'**
  String get redHint;

  /// No description provided for @filterPlan.
  ///
  /// In en, this message translates to:
  /// **'My plan'**
  String get filterPlan;

  /// No description provided for @filterReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get filterReview;

  /// No description provided for @filterNew.
  ///
  /// In en, this message translates to:
  /// **'To memorize'**
  String get filterNew;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @pagesHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe a page right for green, left for red, or hold it for yellow. Tap it to write notes. Gold border: pages to memorize.'**
  String get pagesHint;

  /// No description provided for @mistakes.
  ///
  /// In en, this message translates to:
  /// **'Mistakes and similar verses'**
  String get mistakes;

  /// No description provided for @mistakesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. verse 12: I mix up two similar endings'**
  String get mistakesHint;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Memorized / recovered'**
  String get markDone;

  /// No description provided for @markDoneSub.
  ///
  /// In en, this message translates to:
  /// **'It then counts as known'**
  String get markDoneSub;

  /// No description provided for @clearColor.
  ///
  /// In en, this message translates to:
  /// **'Clear colour'**
  String get clearColor;

  /// No description provided for @openInMushaf.
  ///
  /// In en, this message translates to:
  /// **'Open in mushaf'**
  String get openInMushaf;

  /// No description provided for @toMemorize.
  ///
  /// In en, this message translates to:
  /// **'To memorize'**
  String get toMemorize;

  /// No description provided for @playPage.
  ///
  /// In en, this message translates to:
  /// **'Play page'**
  String get playPage;

  /// No description provided for @playSurah.
  ///
  /// In en, this message translates to:
  /// **'Play surah'**
  String get playSurah;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @reciter.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get reciter;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @surahAudioNote.
  ///
  /// In en, this message translates to:
  /// **'In this riwayah, the audio plays the whole surah.'**
  String get surahAudioNote;

  /// No description provided for @sourceNote.
  ///
  /// In en, this message translates to:
  /// **'Text and fonts: King Fahd Glorious Quran Printing Complex (Hafs, Warsh and Qalun). Audio: islamic.network (Hafs), mp3quran.net (Warsh and Qalun).'**
  String get sourceNote;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminders'**
  String get remindersTitle;

  /// No description provided for @remindersHint.
  ///
  /// In en, this message translates to:
  /// **'Gentle reminders for each step of your day.'**
  String get remindersHint;

  /// No description provided for @remindersWeb.
  ///
  /// In en, this message translates to:
  /// **'Reminders work in the phone app (Android and iPhone), not in the web version.'**
  String get remindersWeb;

  /// No description provided for @remFajr.
  ///
  /// In en, this message translates to:
  /// **'After Fajr: listen, read and recite'**
  String get remFajr;

  /// No description provided for @remDhuhr.
  ///
  /// In en, this message translates to:
  /// **'After Dhuhr: repeat today\'s page'**
  String get remDhuhr;

  /// No description provided for @remAsr.
  ///
  /// In en, this message translates to:
  /// **'After Asr: repeat today\'s page'**
  String get remAsr;

  /// No description provided for @remMaghrib.
  ///
  /// In en, this message translates to:
  /// **'After Maghrib: repeat today\'s page'**
  String get remMaghrib;

  /// No description provided for @remNight.
  ///
  /// In en, this message translates to:
  /// **'Before sleep: minor review and Witr'**
  String get remNight;

  /// No description provided for @remBody.
  ///
  /// In en, this message translates to:
  /// **'Open Mihrāb to log it.'**
  String get remBody;

  /// No description provided for @notifPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications in your phone settings to get reminders.'**
  String get notifPermission;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @fontsNote.
  ///
  /// In en, this message translates to:
  /// **'Interface font: IBM Plex Sans Arabic (SIL Open Font License).'**
  String get fontsNote;

  /// No description provided for @notConfiguredTitle.
  ///
  /// In en, this message translates to:
  /// **'Almost ready'**
  String get notConfiguredTitle;

  /// No description provided for @notConfiguredBody.
  ///
  /// In en, this message translates to:
  /// **'Accounts aren\'t connected yet. Add your Firebase settings to lib/firebase_options.dart (see SETUP.md), then restart the app.'**
  String get notConfiguredBody;

  /// No description provided for @murajaah.
  ///
  /// In en, this message translates to:
  /// **'Muraja\'ah'**
  String get murajaah;

  /// No description provided for @hifzPlan.
  ///
  /// In en, this message translates to:
  /// **'Hifz plan'**
  String get hifzPlan;

  /// No description provided for @editReview.
  ///
  /// In en, this message translates to:
  /// **'Edit my review'**
  String get editReview;

  /// No description provided for @editHifz.
  ///
  /// In en, this message translates to:
  /// **'Edit what I memorize'**
  String get editHifz;

  /// No description provided for @reviewCount.
  ///
  /// In en, this message translates to:
  /// **'{n} pages in your review'**
  String reviewCount(int n);

  /// No description provided for @reviewCycle.
  ///
  /// In en, this message translates to:
  /// **'{x} pages a day · full review every {d, plural, =1{day} other{{d} days}}'**
  String reviewCycle(int x, int d);

  /// No description provided for @next7.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get next7;

  /// No description provided for @hifzInfo.
  ///
  /// In en, this message translates to:
  /// **'{n} pages to memorize · {k} a day · {d, plural, =1{1 day} other{{d} days}} a week'**
  String hifzInfo(int n, int k, int d);

  /// No description provided for @finishDate.
  ///
  /// In en, this message translates to:
  /// **'Last new page: {date}'**
  String finishDate(String date);

  /// No description provided for @tajweedMushaf.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colours'**
  String get tajweedMushaf;

  /// No description provided for @tajweedLegend.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colours'**
  String get tajweedLegend;

  /// No description provided for @tajweedSource.
  ///
  /// In en, this message translates to:
  /// **'Tajweed rules: quran-tajweed by cpfair (CC BY 4.0), on the Tanzil Uthmani text. Hafs only.'**
  String get tajweedSource;

  /// No description provided for @tjGhunnah.
  ///
  /// In en, this message translates to:
  /// **'Ghunnah (2 counts)'**
  String get tjGhunnah;

  /// No description provided for @tjIkhfa.
  ///
  /// In en, this message translates to:
  /// **'Ikhfa\''**
  String get tjIkhfa;

  /// No description provided for @tjIkhfaShafawi.
  ///
  /// In en, this message translates to:
  /// **'Ikhfa\' shafawi'**
  String get tjIkhfaShafawi;

  /// No description provided for @tjIdghamGhunnah.
  ///
  /// In en, this message translates to:
  /// **'Idgham with ghunnah'**
  String get tjIdghamGhunnah;

  /// No description provided for @tjIdghamNoGhunnah.
  ///
  /// In en, this message translates to:
  /// **'Idgham without ghunnah'**
  String get tjIdghamNoGhunnah;

  /// No description provided for @tjIdghamShafawi.
  ///
  /// In en, this message translates to:
  /// **'Idgham shafawi'**
  String get tjIdghamShafawi;

  /// No description provided for @tjIdghamOther.
  ///
  /// In en, this message translates to:
  /// **'Idgham mutajanisayn / mutaqaribayn'**
  String get tjIdghamOther;

  /// No description provided for @tjIqlab.
  ///
  /// In en, this message translates to:
  /// **'Iqlab'**
  String get tjIqlab;

  /// No description provided for @tjQalqalah.
  ///
  /// In en, this message translates to:
  /// **'Qalqalah'**
  String get tjQalqalah;

  /// No description provided for @tjMadd2.
  ///
  /// In en, this message translates to:
  /// **'Natural madd (2)'**
  String get tjMadd2;

  /// No description provided for @tjMadd246.
  ///
  /// In en, this message translates to:
  /// **'Madd \'arid / leen (2, 4, 6)'**
  String get tjMadd246;

  /// No description provided for @tjMadd45.
  ///
  /// In en, this message translates to:
  /// **'Madd muttasil / munfasil (4, 5)'**
  String get tjMadd45;

  /// No description provided for @tjMadd6.
  ///
  /// In en, this message translates to:
  /// **'Madd lazim (6)'**
  String get tjMadd6;

  /// No description provided for @tjSilent.
  ///
  /// In en, this message translates to:
  /// **'Silent letters, hamzat al-wasl, lam shamsiyyah'**
  String get tjSilent;

  /// No description provided for @remindersTest.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder now'**
  String get remindersTest;

  /// No description provided for @remindersTestBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders work on this phone.'**
  String get remindersTestBody;

  /// No description provided for @remindersScheduled.
  ///
  /// In en, this message translates to:
  /// **'{n} reminders scheduled on this phone'**
  String remindersScheduled(int n);

  /// No description provided for @remindersBattery.
  ///
  /// In en, this message translates to:
  /// **'On Samsung: Settings → Apps → Mihrāb → Battery → Unrestricted, so reminders aren\'t blocked.'**
  String get remindersBattery;

  /// No description provided for @riwayahChangeHint.
  ///
  /// In en, this message translates to:
  /// **'Your pages and plan keep their page numbers; colours and notes are kept separately for each riwayah.'**
  String get riwayahChangeHint;

  /// No description provided for @unitSurah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get unitSurah;

  /// No description provided for @unitJuz.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get unitJuz;

  /// No description provided for @unitHizb.
  ///
  /// In en, this message translates to:
  /// **'Hizb'**
  String get unitHizb;

  /// No description provided for @unitPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get unitPages;

  /// No description provided for @hizbN.
  ///
  /// In en, this message translates to:
  /// **'Hizb {n}'**
  String hizbN(int n);

  /// No description provided for @nothingChosen.
  ///
  /// In en, this message translates to:
  /// **'Nothing chosen yet'**
  String get nothingChosen;

  /// No description provided for @fromPage.
  ///
  /// In en, this message translates to:
  /// **'From page'**
  String get fromPage;

  /// No description provided for @toPage.
  ///
  /// In en, this message translates to:
  /// **'To page'**
  String get toPage;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @pagesN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 page} other{{n} pages}}'**
  String pagesN(int n);

  /// No description provided for @halfJuz.
  ///
  /// In en, this message translates to:
  /// **'½ juz (10 pages)'**
  String get halfJuz;

  /// No description provided for @oneJuz.
  ///
  /// In en, this message translates to:
  /// **'1 juz (20 pages)'**
  String get oneJuz;

  /// No description provided for @twoJuz.
  ///
  /// In en, this message translates to:
  /// **'2 juz (40 pages)'**
  String get twoJuz;

  /// No description provided for @threeJuz.
  ///
  /// In en, this message translates to:
  /// **'3 juz (60 pages)'**
  String get threeJuz;

  /// No description provided for @oneHizb.
  ///
  /// In en, this message translates to:
  /// **'1 hizb (10 pages)'**
  String get oneHizb;

  /// No description provided for @twoHizb.
  ///
  /// In en, this message translates to:
  /// **'2 hizb (20 pages)'**
  String get twoHizb;

  /// No description provided for @fourHizb.
  ///
  /// In en, this message translates to:
  /// **'4 hizb (40 pages)'**
  String get fourHizb;

  /// No description provided for @introTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Mihrāb'**
  String get introTitle;

  /// No description provided for @introBody.
  ///
  /// In en, this message translates to:
  /// **'This app helps you memorize the Quran and keep what you know, a little every day. You set it up once, then the app tells you what to do each day:'**
  String get introBody;

  /// No description provided for @introReview.
  ///
  /// In en, this message translates to:
  /// **'Muraja\'ah: what you already know, reviewed in rotation so you don\'t forget it.'**
  String get introReview;

  /// No description provided for @introHifz.
  ///
  /// In en, this message translates to:
  /// **'Hifz: what you want to memorize, a few pages a week.'**
  String get introHifz;

  /// No description provided for @introToday.
  ///
  /// In en, this message translates to:
  /// **'Today: exactly what to do today, and you tick it off.'**
  String get introToday;

  /// No description provided for @introSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule: every day of your plan, with what you did and what\'s next.'**
  String get introSchedule;

  /// No description provided for @introPages.
  ///
  /// In en, this message translates to:
  /// **'Pages: colour each page green, yellow or red to see what is solid and what needs work.'**
  String get introPages;

  /// No description provided for @introMushaf.
  ///
  /// In en, this message translates to:
  /// **'Mushaf: read and listen, with tajweed colours for Hafs.'**
  String get introMushaf;

  /// No description provided for @letsStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start'**
  String get letsStart;

  /// No description provided for @planInWords.
  ///
  /// In en, this message translates to:
  /// **'Your plan in words'**
  String get planInWords;

  /// No description provided for @wordsTestWeek.
  ///
  /// In en, this message translates to:
  /// **'The first week, you recite what you know from memory and colour each page green, yellow or red.'**
  String get wordsTestWeek;

  /// No description provided for @wordsHifz.
  ///
  /// In en, this message translates to:
  /// **'On memorization days you learn {n, plural, =1{1 new page} other{{n} new pages}} of {portion}, {order}.'**
  String wordsHifz(int n, String portion, String order);

  /// No description provided for @orderStartShort.
  ///
  /// In en, this message translates to:
  /// **'in mushaf order'**
  String get orderStartShort;

  /// No description provided for @orderEndShort.
  ///
  /// In en, this message translates to:
  /// **'starting from the end'**
  String get orderEndShort;

  /// No description provided for @words930.
  ///
  /// In en, this message translates to:
  /// **'For each new page: 3 listens, 3 readings, 3 recitations from memory, then 7 repetitions after Dhuhr, Asr and Maghrib: 30 in total.'**
  String get words930;

  /// No description provided for @wordsMinor.
  ///
  /// In en, this message translates to:
  /// **'Every day you also review your last {n} memorized pages (minor review).'**
  String wordsMinor(int n);

  /// No description provided for @wordsMajor.
  ///
  /// In en, this message translates to:
  /// **'Every day you review {n, plural, =1{1 page} other{{n} pages}} of what you know ({portion}) (major review): you go through all of it every {days, plural, =1{day} other{{days} days}}.'**
  String wordsMajor(int n, String portion, int days);

  /// No description provided for @wordsWeekly.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day a week has} other{{n} days a week have}} no new page: you recite the week\'s pages from memory instead.'**
  String wordsWeekly(int n);

  /// No description provided for @wordsFinish.
  ///
  /// In en, this message translates to:
  /// **'You\'ll finish memorizing on {date}.'**
  String wordsFinish(String date);

  /// No description provided for @wordsTrack.
  ///
  /// In en, this message translates to:
  /// **'Each day, tick what you did. If you skip a day, the plan moves forward by itself.'**
  String get wordsTrack;

  /// No description provided for @myReview.
  ///
  /// In en, this message translates to:
  /// **'My muraja\'ah'**
  String get myReview;

  /// No description provided for @myHifz.
  ///
  /// In en, this message translates to:
  /// **'My hifz'**
  String get myHifz;

  /// No description provided for @noReviewYet.
  ///
  /// In en, this message translates to:
  /// **'No review portion yet.'**
  String get noReviewYet;

  /// No description provided for @noHifzYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing to memorize yet.'**
  String get noHifzYet;

  /// No description provided for @howItWorks.
  ///
  /// In en, this message translates to:
  /// **'How the app works'**
  String get howItWorks;

  /// No description provided for @helpIntro.
  ///
  /// In en, this message translates to:
  /// **'Mihrāb organizes two things for you: muraja\'ah (keeping what you already know) and hifz (memorizing new pages). You choose them once; every day the app shows what to do, and you tick it off.'**
  String get helpIntro;

  /// No description provided for @help1Title.
  ///
  /// In en, this message translates to:
  /// **'1. Your plan'**
  String get help1Title;

  /// No description provided for @help1Body.
  ///
  /// In en, this message translates to:
  /// **'Choose your riwayah (Hafs, Warsh or Qalun), what you already know (muraja\'ah) and what you want to memorize (hifz). You can choose by surah, juz, hizb or page range, then your pace: how much each day (from half a page), which days of the week, and how many times you repeat a page. Change it any time with the edit buttons on the Today page: past days stay as they were, and the new pace starts today.'**
  String get help1Body;

  /// No description provided for @help2Title.
  ///
  /// In en, this message translates to:
  /// **'2. Today'**
  String get help2Title;

  /// No description provided for @help2Body.
  ///
  /// In en, this message translates to:
  /// **'The Today page shows today\'s tasks: the new page(s) to memorize, the minor review and the major review. Tick each one when it\'s done. The bar at the top shows how much of today is done. Suggested review adds a few pages when their turn comes: red pages after 1 day, yellow after 3 and green after 7. To keep the cards you use most at the top, tap the pin at the top of the page.'**
  String get help2Body;

  /// No description provided for @help3Title.
  ///
  /// In en, this message translates to:
  /// **'3. How you memorize a page'**
  String get help3Title;

  /// No description provided for @help3Body.
  ///
  /// In en, this message translates to:
  /// **'You choose how many times to repeat each new page. The suggested way is 9 then 30: listen 3 times, read it 3 times from the mushaf, recite it 3 times from memory (that\'s 9). Then repeat it 7 times after Dhuhr, 7 after Asr and 7 after Maghrib (30 in total), and once in Witr. Tap the circles and + buttons as you go. You can also keep only the first 9, set your own numbers, or not count at all: tap Edit what I memorize.'**
  String get help3Body;

  /// No description provided for @help4Title.
  ///
  /// In en, this message translates to:
  /// **'4. Minor and major review'**
  String get help4Title;

  /// No description provided for @help4Body.
  ///
  /// In en, this message translates to:
  /// **'Minor review: your latest memorized pages (20, or the number you choose), every day, so new pages settle. Major review: everything else you know, a fixed amount a day in rotation, so nothing is forgotten.'**
  String get help4Body;

  /// No description provided for @help5Title.
  ///
  /// In en, this message translates to:
  /// **'5. Schedule'**
  String get help5Title;

  /// No description provided for @help5Body.
  ///
  /// In en, this message translates to:
  /// **'Every day of your plan with its tasks: the app\'s colour = done, a paler shade = partly done, grey = nothing recorded. If you skip a day, there is nothing to fix: what was left comes back today and the plan moves forward by itself. If you did something and forgot to tick it, tap that day and tick it. Day one is the day of your first tick.'**
  String get help5Body;

  /// No description provided for @help6Title.
  ///
  /// In en, this message translates to:
  /// **'6. Page colours'**
  String get help6Title;

  /// No description provided for @help6Body.
  ///
  /// In en, this message translates to:
  /// **'Colour each page: green when you recite it smoothly, yellow when you hesitate, red when you\'ve mostly forgotten it. Swipe a page right for green, left for red, or hold it for yellow. To colour many at once, tap Select pages, or the box next to a juz. Undo takes back the last change. Tap a page to write your mistakes and similar verses. You can also dictate your notes with the microphone button. Review history shows when each page was reviewed and the colours you gave it.'**
  String get help6Body;

  /// No description provided for @help7Title.
  ///
  /// In en, this message translates to:
  /// **'7. Mushaf'**
  String get help7Title;

  /// No description provided for @help7Body.
  ///
  /// In en, this message translates to:
  /// **'Read any page in your riwayah and listen. Hafs: tap a verse to hear it, with repeat ×1 to ×10, and turn on tajweed colours (the palette button explains them). Warsh and Qalun: the whole surah plays. The Qalun audio is still being checked: if something sounds wrong, tap Report audio issue. Hold a verse to bookmark it, or tap the bookmark at the top for the whole page.'**
  String get help7Body;

  /// No description provided for @help8Title.
  ///
  /// In en, this message translates to:
  /// **'8. Reminders'**
  String get help8Title;

  /// No description provided for @help8Body.
  ///
  /// In en, this message translates to:
  /// **'In the Android app, reminders arrive after each prayer at the times you set in Settings. On iPhone (web version), go to Settings and add each reminder to your iPhone Calendar.'**
  String get help8Body;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Add reminders to your iPhone Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarHint.
  ///
  /// In en, this message translates to:
  /// **'On iPhone, web pages can\'t send notifications. Tap a reminder below, then \"Add All\": it becomes a daily alert in your Calendar. Times are rounded to 5 minutes.'**
  String get calendarHint;

  /// No description provided for @worship.
  ///
  /// In en, this message translates to:
  /// **'Worship'**
  String get worship;

  /// No description provided for @wGroupPrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get wGroupPrayers;

  /// No description provided for @wGroupSunnah.
  ///
  /// In en, this message translates to:
  /// **'Sunnah and nawafil'**
  String get wGroupSunnah;

  /// No description provided for @wGroupFasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get wGroupFasting;

  /// No description provided for @wGroupAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Adhkar'**
  String get wGroupAdhkar;

  /// No description provided for @wGroupQuran.
  ///
  /// In en, this message translates to:
  /// **'The Quran'**
  String get wGroupQuran;

  /// No description provided for @wGroupCustom.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get wGroupCustom;

  /// No description provided for @wFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get wFajr;

  /// No description provided for @wDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get wDhuhr;

  /// No description provided for @wAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get wAsr;

  /// No description provided for @wMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get wMaghrib;

  /// No description provided for @wIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get wIsha;

  /// No description provided for @wDuha.
  ///
  /// In en, this message translates to:
  /// **'Duha prayer'**
  String get wDuha;

  /// No description provided for @wQiyam.
  ///
  /// In en, this message translates to:
  /// **'Night prayer (qiyam)'**
  String get wQiyam;

  /// No description provided for @wWitr.
  ///
  /// In en, this message translates to:
  /// **'Witr'**
  String get wWitr;

  /// No description provided for @wFast.
  ///
  /// In en, this message translates to:
  /// **'I fasted today'**
  String get wFast;

  /// No description provided for @wAdhkarMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning adhkar'**
  String get wAdhkarMorning;

  /// No description provided for @wAdhkarEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening adhkar'**
  String get wAdhkarEvening;

  /// No description provided for @wAdhkarSleep.
  ///
  /// In en, this message translates to:
  /// **'Adhkar before sleep'**
  String get wAdhkarSleep;

  /// No description provided for @wAdhkarAfterPrayer.
  ///
  /// In en, this message translates to:
  /// **'Adhkar after the prayers'**
  String get wAdhkarAfterPrayer;

  /// No description provided for @wQuranReading.
  ///
  /// In en, this message translates to:
  /// **'Quran reading'**
  String get wQuranReading;

  /// No description provided for @wCharity.
  ///
  /// In en, this message translates to:
  /// **'Charity (sadaqah)'**
  String get wCharity;

  /// No description provided for @wChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose what to track'**
  String get wChoose;

  /// No description provided for @wChooseHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on what you want to tick each day. Add your own at the bottom. Your past ticks are kept.'**
  String get wChooseHint;

  /// No description provided for @wAddOwn.
  ///
  /// In en, this message translates to:
  /// **'Add your own'**
  String get wAddOwn;

  /// No description provided for @wRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get wRename;

  /// No description provided for @wDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\" from your list?'**
  String wDeleteConfirm(String name);

  /// No description provided for @wNothing.
  ///
  /// In en, this message translates to:
  /// **'You\'re not tracking anything yet. Choose what to tick each day.'**
  String get wNothing;

  /// No description provided for @wAllDone.
  ///
  /// In en, this message translates to:
  /// **'Everything ticked today, alhamdulillah.'**
  String get wAllDone;

  /// No description provided for @wPastDay.
  ///
  /// In en, this message translates to:
  /// **'You\'re ticking a past day.'**
  String get wPastDay;

  /// No description provided for @wBackToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get wBackToToday;

  /// No description provided for @help9Title.
  ///
  /// In en, this message translates to:
  /// **'9. Worship'**
  String get help9Title;

  /// No description provided for @help9Body.
  ///
  /// In en, this message translates to:
  /// **'In the Worship tab, tick your prayers, adhkar, Quran reading, sunnah prayers, Duha, fasting and your own items each day. Tap a day of the week to catch up. Show prayer times with your location, pause prayers during an excuse (period), and choose how each section counts. Statistics shows your streaks and progress. My dua journal is a private place to write your duas and note when they are answered.'**
  String get help9Body;

  /// No description provided for @wGroupDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily worship'**
  String get wGroupDaily;

  /// No description provided for @wQuranReadingSub.
  ///
  /// In en, this message translates to:
  /// **'Your daily wird'**
  String get wQuranReadingSub;

  /// No description provided for @wSunnahFajr.
  ///
  /// In en, this message translates to:
  /// **'Sunnah of Fajr'**
  String get wSunnahFajr;

  /// No description provided for @wSunnahFajrSub.
  ///
  /// In en, this message translates to:
  /// **'2 rak\'ahs before Fajr'**
  String get wSunnahFajrSub;

  /// No description provided for @wSunnahDhuhrBefore.
  ///
  /// In en, this message translates to:
  /// **'Sunnah before Dhuhr'**
  String get wSunnahDhuhrBefore;

  /// No description provided for @wSunnahDhuhrBeforeSub.
  ///
  /// In en, this message translates to:
  /// **'4 rak\'ahs before Dhuhr'**
  String get wSunnahDhuhrBeforeSub;

  /// No description provided for @wSunnahDhuhrAfter.
  ///
  /// In en, this message translates to:
  /// **'Sunnah after Dhuhr'**
  String get wSunnahDhuhrAfter;

  /// No description provided for @wSunnahDhuhrAfterSub.
  ///
  /// In en, this message translates to:
  /// **'2 rak\'ahs after Dhuhr'**
  String get wSunnahDhuhrAfterSub;

  /// No description provided for @wSunnahMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Sunnah of Maghrib'**
  String get wSunnahMaghrib;

  /// No description provided for @wSunnahMaghribSub.
  ///
  /// In en, this message translates to:
  /// **'2 rak\'ahs after Maghrib'**
  String get wSunnahMaghribSub;

  /// No description provided for @wSunnahIsha.
  ///
  /// In en, this message translates to:
  /// **'Sunnah of Isha'**
  String get wSunnahIsha;

  /// No description provided for @wSunnahIshaSub.
  ///
  /// In en, this message translates to:
  /// **'2 rak\'ahs after Isha'**
  String get wSunnahIshaSub;

  /// No description provided for @wQiyamSub.
  ///
  /// In en, this message translates to:
  /// **'From after Isha until Fajr'**
  String get wQiyamSub;

  /// No description provided for @wWitrSub.
  ///
  /// In en, this message translates to:
  /// **'1, 3, 5, 7 or 11 rak\'ahs'**
  String get wWitrSub;

  /// No description provided for @wDuhaSub.
  ///
  /// In en, this message translates to:
  /// **'2 to 8 rak\'ahs after sunrise'**
  String get wDuhaSub;

  /// No description provided for @wFastMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday fast'**
  String get wFastMonday;

  /// No description provided for @wFastThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday fast'**
  String get wFastThursday;

  /// No description provided for @wFastWhite.
  ///
  /// In en, this message translates to:
  /// **'White days fast'**
  String get wFastWhite;

  /// No description provided for @wFastVoluntary.
  ///
  /// In en, this message translates to:
  /// **'Voluntary fast'**
  String get wFastVoluntary;

  /// No description provided for @wOwnHint.
  ///
  /// In en, this message translates to:
  /// **'For example: visiting family'**
  String get wOwnHint;

  /// No description provided for @wTracking.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get wTracking;

  /// No description provided for @wStats.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get wStats;

  /// No description provided for @hijriMonths.
  ///
  /// In en, this message translates to:
  /// **'Muharram,Safar,Rabi\' al-awwal,Rabi\' al-thani,Jumada al-ula,Jumada al-akhirah,Rajab,Sha\'ban,Ramadan,Shawwal,Dhu al-Qa\'dah,Dhu al-Hijjah'**
  String get hijriMonths;

  /// No description provided for @wPrevWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get wPrevWeek;

  /// No description provided for @wNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get wNextWeek;

  /// No description provided for @wShowTimes.
  ///
  /// In en, this message translates to:
  /// **'Show prayer times'**
  String get wShowTimes;

  /// No description provided for @wLocationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Allow location for this app, then try again.'**
  String get wLocationFailed;

  /// No description provided for @wPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get wPrayerTimes;

  /// No description provided for @wPrayerTimesHint.
  ///
  /// In en, this message translates to:
  /// **'Calculated on your phone from your approximate location (about 1 km).'**
  String get wPrayerTimesHint;

  /// No description provided for @wUpdateLocation.
  ///
  /// In en, this message translates to:
  /// **'Update my location'**
  String get wUpdateLocation;

  /// No description provided for @wMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get wMethod;

  /// No description provided for @wHanafiAsr.
  ///
  /// In en, this message translates to:
  /// **'Hanafi Asr (later)'**
  String get wHanafiAsr;

  /// No description provided for @wHideTimes.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show prayer times'**
  String get wHideTimes;

  /// No description provided for @wHowCounted.
  ///
  /// In en, this message translates to:
  /// **'How the day\'s completion is counted'**
  String get wHowCounted;

  /// No description provided for @wWeightsHint.
  ///
  /// In en, this message translates to:
  /// **'Each section\'s share of the day. Sections you don\'t track are left out, and fasting counts only on Mondays, Thursdays and the white days (or when you fast).'**
  String get wWeightsHint;

  /// No description provided for @wEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get wEdit;

  /// No description provided for @wReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get wReset;

  /// No description provided for @wExcuse.
  ///
  /// In en, this message translates to:
  /// **'Excuse (period)'**
  String get wExcuse;

  /// No description provided for @wExcuseSub.
  ///
  /// In en, this message translates to:
  /// **'Pauses the prayers, sunnah prayers and fasting'**
  String get wExcuseSub;

  /// No description provided for @wExcuseSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String wExcuseSince(String date);

  /// No description provided for @wExcused.
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get wExcused;

  /// No description provided for @wStatsNote.
  ///
  /// In en, this message translates to:
  /// **'These statistics only count what you record in the app. Days with nothing ticked are left out of the averages.'**
  String get wStatsNote;

  /// No description provided for @wAverage.
  ///
  /// In en, this message translates to:
  /// **'Overall average'**
  String get wAverage;

  /// No description provided for @wAverageSub.
  ///
  /// In en, this message translates to:
  /// **'Daily completion, last 30 days'**
  String get wAverageSub;

  /// No description provided for @wBestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get wBestStreak;

  /// No description provided for @wBestStreakSub.
  ///
  /// In en, this message translates to:
  /// **'Days in a row with all five prayers'**
  String get wBestStreakSub;

  /// No description provided for @wCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get wCurrentStreak;

  /// No description provided for @wCurrentStreakSub.
  ///
  /// In en, this message translates to:
  /// **'Days in a row with all five prayers'**
  String get wCurrentStreakSub;

  /// No description provided for @wSectionStreaks.
  ///
  /// In en, this message translates to:
  /// **'Streaks by section'**
  String get wSectionStreaks;

  /// No description provided for @wSectionStreaksSub.
  ///
  /// In en, this message translates to:
  /// **'Days in a row with the whole section done'**
  String get wSectionStreaksSub;

  /// No description provided for @wCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get wCurrent;

  /// No description provided for @wBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get wBest;

  /// No description provided for @wBestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get wBestDay;

  /// No description provided for @wBestDaySub.
  ///
  /// In en, this message translates to:
  /// **'{pct}% on average'**
  String wBestDaySub(int pct);

  /// No description provided for @wVsLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Compared with last week'**
  String get wVsLastWeek;

  /// No description provided for @wDailyTrend.
  ///
  /// In en, this message translates to:
  /// **'Daily completion'**
  String get wDailyTrend;

  /// No description provided for @wDailyTrendSub.
  ///
  /// In en, this message translates to:
  /// **'Last 14 days'**
  String get wDailyTrendSub;

  /// No description provided for @wEachPrayer.
  ///
  /// In en, this message translates to:
  /// **'Each prayer'**
  String get wEachPrayer;

  /// No description provided for @wLast7.
  ///
  /// In en, this message translates to:
  /// **'Share of the last 7 days'**
  String get wLast7;

  /// No description provided for @wFastShareSub.
  ///
  /// In en, this message translates to:
  /// **'Sunnah fasting days you fasted, last 30 days'**
  String get wFastShareSub;

  /// No description provided for @wPrayerGrid.
  ///
  /// In en, this message translates to:
  /// **'Prayers, last 2 weeks'**
  String get wPrayerGrid;

  /// No description provided for @wPrayerGridSub.
  ///
  /// In en, this message translates to:
  /// **'Each circle is a day. Its colour is how many of the five prayers you ticked.'**
  String get wPrayerGridSub;

  /// No description provided for @wNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get wNotRecorded;

  /// No description provided for @wNoData.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet'**
  String get wNoData;

  /// No description provided for @wDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String wDays(int n);

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Light or dark'**
  String get appearance;

  /// No description provided for @themeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeAuto;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @sizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get sizeSmall;

  /// No description provided for @sizeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get sizeNormal;

  /// No description provided for @sizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get sizeLarge;

  /// No description provided for @sizeLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get sizeLarger;

  /// No description provided for @sizeLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get sizeLargest;

  /// No description provided for @boldText.
  ///
  /// In en, this message translates to:
  /// **'Bold text'**
  String get boldText;

  /// No description provided for @quranTextSize.
  ///
  /// In en, this message translates to:
  /// **'Quran text size'**
  String get quranTextSize;

  /// No description provided for @placeSaved.
  ///
  /// In en, this message translates to:
  /// **'Prayer times set for {name}'**
  String placeSaved(String name);

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Your location isn\'t available. Allow location for Mihrāb, or choose your city below.'**
  String get locationFailed;

  /// No description provided for @prayerPlace.
  ///
  /// In en, this message translates to:
  /// **'Where you pray'**
  String get prayerPlace;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search a city'**
  String get searchCity;

  /// No description provided for @prayerTimesTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get prayerTimesTitle;

  /// No description provided for @prayerTimesHint.
  ///
  /// In en, this message translates to:
  /// **'Shown on the home page, with alerts if you want them. Your location stays on this phone.'**
  String get prayerTimesHint;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @prayerMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation'**
  String get prayerMethod;

  /// No description provided for @hanafiAsr.
  ///
  /// In en, this message translates to:
  /// **'Later Asr (Hanafi)'**
  String get hanafiAsr;

  /// No description provided for @prayerAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alert at each prayer time'**
  String get prayerAlerts;

  /// No description provided for @prayerAlertsHint.
  ///
  /// In en, this message translates to:
  /// **'A notification when it\'s time to pray.'**
  String get prayerAlertsHint;

  /// No description provided for @followPrayers.
  ///
  /// In en, this message translates to:
  /// **'Hifz reminders after the prayer'**
  String get followPrayers;

  /// No description provided for @followPrayersHint.
  ///
  /// In en, this message translates to:
  /// **'The Fajr, Dhuhr, Asr and Maghrib reminders come {n} minutes after the prayer, every day.'**
  String followPrayersHint(int n);

  /// No description provided for @minutesN.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutesN(int n);

  /// No description provided for @prayerAlertsWeb.
  ///
  /// In en, this message translates to:
  /// **'Prayer alerts need the Android app. On iPhone, the times show on the home page.'**
  String get prayerAlertsWeb;

  /// No description provided for @prayerTimesNote.
  ///
  /// In en, this message translates to:
  /// **'Calculated times. Check them against your local mosque and choose another calculation if needed.'**
  String get prayerTimesNote;

  /// No description provided for @remAdhkarMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning adhkar'**
  String get remAdhkarMorning;

  /// No description provided for @remAdhkarEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening adhkar'**
  String get remAdhkarEvening;

  /// No description provided for @remWird.
  ///
  /// In en, this message translates to:
  /// **'Your daily wird'**
  String get remWird;

  /// No description provided for @remBodyAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Open Mihrāb to tick them.'**
  String get remBodyAdhkar;

  /// No description provided for @remBodyWird.
  ///
  /// In en, this message translates to:
  /// **'Read your daily portion and tick it in Mihrāb.'**
  String get remBodyWird;

  /// No description provided for @prayerAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for {name}'**
  String prayerAlertTitle(String name);

  /// No description provided for @prayerAlertBody.
  ///
  /// In en, this message translates to:
  /// **'Tick it in Mihrāb once you\'ve prayed.'**
  String get prayerAlertBody;

  /// No description provided for @widgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Mihrāb · Today'**
  String get widgetTitle;

  /// No description provided for @widgetNoTasks.
  ///
  /// In en, this message translates to:
  /// **'Nothing due today'**
  String get widgetNoTasks;

  /// No description provided for @widgetWorship.
  ///
  /// In en, this message translates to:
  /// **'Worship: {done} of {total}'**
  String widgetWorship(int done, int total);

  /// No description provided for @widgetOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open the app to see today'**
  String get widgetOpenApp;

  /// No description provided for @weeklySummary.
  ///
  /// In en, this message translates to:
  /// **'Weekly summary'**
  String get weeklySummary;

  /// No description provided for @sameAsLastWeek.
  ///
  /// In en, this message translates to:
  /// **'same as this day last week'**
  String get sameAsLastWeek;

  /// No description provided for @moreThanLastWeek.
  ///
  /// In en, this message translates to:
  /// **'{diff} vs this day last week'**
  String moreThanLastWeek(String diff);

  /// No description provided for @lessThanLastWeek.
  ///
  /// In en, this message translates to:
  /// **'{diff} vs this day last week'**
  String lessThanLastWeek(String diff);

  /// No description provided for @statMemorized.
  ///
  /// In en, this message translates to:
  /// **'Pages memorized'**
  String get statMemorized;

  /// No description provided for @statReviewed.
  ///
  /// In en, this message translates to:
  /// **'Pages reviewed'**
  String get statReviewed;

  /// No description provided for @statWorship.
  ///
  /// In en, this message translates to:
  /// **'Worship done'**
  String get statWorship;

  /// No description provided for @streaksTitle.
  ///
  /// In en, this message translates to:
  /// **'Streaks'**
  String get streaksTitle;

  /// No description provided for @planStreak.
  ///
  /// In en, this message translates to:
  /// **'Hifz and review'**
  String get planStreak;

  /// No description provided for @worshipStreak.
  ///
  /// In en, this message translates to:
  /// **'All five prayers'**
  String get worshipStreak;

  /// No description provided for @daysN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String daysN(int n);

  /// No description provided for @planDaysThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Full days of your plan this week'**
  String get planDaysThisWeek;

  /// No description provided for @suggestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested review'**
  String get suggestedTitle;

  /// No description provided for @suggestedHint.
  ///
  /// In en, this message translates to:
  /// **'Red pages come back after 1 day, yellow after 3 and green after 7. Tap the colour to say how strong a page is.'**
  String get suggestedHint;

  /// No description provided for @suggestedSetting.
  ///
  /// In en, this message translates to:
  /// **'The most extra pages to suggest in a day. Red pages come back after 1 day, yellow after 3 and green after 7.'**
  String get suggestedSetting;

  /// No description provided for @reasonRed.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get reasonRed;

  /// No description provided for @reasonYellow.
  ///
  /// In en, this message translates to:
  /// **'Needs work'**
  String get reasonYellow;

  /// No description provided for @reasonGreen.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get reasonGreen;

  /// No description provided for @reasonNone.
  ///
  /// In en, this message translates to:
  /// **'Not coloured yet'**
  String get reasonNone;

  /// No description provided for @reasonNever.
  ///
  /// In en, this message translates to:
  /// **'no review recorded'**
  String get reasonNever;

  /// No description provided for @reasonDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{reviewed yesterday} other{last reviewed {n} days ago}}'**
  String reasonDays(int n);

  /// No description provided for @howStrong.
  ///
  /// In en, this message translates to:
  /// **'How strong is page {page}?'**
  String howStrong(int page);

  /// No description provided for @worshipToday.
  ///
  /// In en, this message translates to:
  /// **'Prayers and worship today'**
  String get worshipToday;

  /// No description provided for @setCityForTimes.
  ///
  /// In en, this message translates to:
  /// **'Set your city for prayer times'**
  String get setCityForTimes;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @notSyncedYet.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get notSyncedYet;

  /// No description provided for @notSyncedYetLong.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Your ticks are saved on this phone and will sync when you\'re back online.'**
  String get notSyncedYetLong;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @addWidget.
  ///
  /// In en, this message translates to:
  /// **'Add the widget to your home screen'**
  String get addWidget;

  /// No description provided for @addWidgetHint.
  ///
  /// In en, this message translates to:
  /// **'See today\'s progress and tick your prayers without opening the app.'**
  String get addWidgetHint;

  /// No description provided for @addWidgetManual.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold your home screen, choose Widgets, then Mihrāb.'**
  String get addWidgetManual;

  /// No description provided for @afterPrayer.
  ///
  /// In en, this message translates to:
  /// **'{n} minutes after the prayer'**
  String afterPrayer(int n);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeTitle;

  /// No description provided for @welcomeStep1.
  ///
  /// In en, this message translates to:
  /// **'Language and reading'**
  String get welcomeStep1;

  /// No description provided for @welcomeStep1Hint.
  ///
  /// In en, this message translates to:
  /// **'Make the app comfortable to read. You can change this any time in Settings.'**
  String get welcomeStep1Hint;

  /// No description provided for @welcomeStep2.
  ///
  /// In en, this message translates to:
  /// **'What to track'**
  String get welcomeStep2;

  /// No description provided for @welcomeStep2Hint.
  ///
  /// In en, this message translates to:
  /// **'Choose the worship you want to tick each day.'**
  String get welcomeStep2Hint;

  /// No description provided for @welcomeStep3.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get welcomeStep3;

  /// No description provided for @welcomeStep3Hint.
  ///
  /// In en, this message translates to:
  /// **'Optional: set your city to see prayer times and get alerts.'**
  String get welcomeStep3Hint;

  /// No description provided for @welcomeNext.
  ///
  /// In en, this message translates to:
  /// **'Next: my hifz plan'**
  String get welcomeNext;

  /// No description provided for @welcomeRemindersPhone.
  ///
  /// In en, this message translates to:
  /// **'Daily reminders for hifz and review are on. Change them in Settings.'**
  String get welcomeRemindersPhone;

  /// No description provided for @welcomeRemindersWeb.
  ///
  /// In en, this message translates to:
  /// **'On iPhone, add daily reminders to your Calendar from Settings.'**
  String get welcomeRemindersWeb;

  /// No description provided for @welcomeTrackLater.
  ///
  /// In en, this message translates to:
  /// **'You can add your own items later in the Worship tab.'**
  String get welcomeTrackLater;

  /// No description provided for @help10Title.
  ///
  /// In en, this message translates to:
  /// **'10. Preferences, prayer times and your week'**
  String get help10Title;

  /// No description provided for @help10Body.
  ///
  /// In en, this message translates to:
  /// **'In Settings: light or dark, the app\'s colour (or one of your own), text size and Quran text size, prayer times for your city (with alerts and the adhan), and how many extra pages to suggest each day. The home page shows today\'s prayers and worship, suggested review and a weekly summary. Everything works offline and syncs later. On Android, add the home screen widget to tick your prayers without opening the app. From the weekly summary you can share an image of your week: you choose what it shows, and your notes and duas are never in it.'**
  String get help10Body;

  /// No description provided for @ofN.
  ///
  /// In en, this message translates to:
  /// **'of {n}'**
  String ofN(int n);

  /// No description provided for @firstReps.
  ///
  /// In en, this message translates to:
  /// **'First memorization: {n} of {of}'**
  String firstReps(int n, int of);

  /// No description provided for @goalComplete.
  ///
  /// In en, this message translates to:
  /// **'{n} complete, masha\'Allah'**
  String goalComplete(int n);

  /// No description provided for @timesN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 time} other{{n} times}}'**
  String timesN(int n);

  /// No description provided for @repsN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 repetition} other{{n} repetitions}}'**
  String repsN(int n);

  /// No description provided for @firstHalf.
  ///
  /// In en, this message translates to:
  /// **'first half'**
  String get firstHalf;

  /// No description provided for @secondHalf.
  ///
  /// In en, this message translates to:
  /// **'second half'**
  String get secondHalf;

  /// No description provided for @secondHalfHint.
  ///
  /// In en, this message translates to:
  /// **'Memorize the second half, then join it to the first and recite the whole page.'**
  String get secondHalfHint;

  /// No description provided for @markFirstHalf.
  ///
  /// In en, this message translates to:
  /// **'I memorized the first half'**
  String get markFirstHalf;

  /// No description provided for @firstHalfDone.
  ///
  /// In en, this message translates to:
  /// **'First half done ✓'**
  String get firstHalfDone;

  /// No description provided for @halfPage.
  ///
  /// In en, this message translates to:
  /// **'½ page'**
  String get halfPage;

  /// No description provided for @halfPageHint.
  ///
  /// In en, this message translates to:
  /// **'Each page takes two memorization days: one half, then the other.'**
  String get halfPageHint;

  /// No description provided for @hifzDays.
  ///
  /// In en, this message translates to:
  /// **'Memorization days'**
  String get hifzDays;

  /// No description provided for @methodChoice.
  ///
  /// In en, this message translates to:
  /// **'How you memorize a page'**
  String get methodChoice;

  /// No description provided for @methodChoiceHint.
  ///
  /// In en, this message translates to:
  /// **'How many times you repeat each new page.'**
  String get methodChoiceHint;

  /// No description provided for @methodEditHint.
  ///
  /// In en, this message translates to:
  /// **'How many times you repeat each new page. Pages you\'ve already started keep their count.'**
  String get methodEditHint;

  /// No description provided for @methodShort.
  ///
  /// In en, this message translates to:
  /// **'9 only'**
  String get methodShort;

  /// No description provided for @methodNone.
  ///
  /// In en, this message translates to:
  /// **'No counting'**
  String get methodNone;

  /// No description provided for @methodOwn.
  ///
  /// In en, this message translates to:
  /// **'My own numbers'**
  String get methodOwn;

  /// No description provided for @minorChoiceHint.
  ///
  /// In en, this message translates to:
  /// **'How many of your latest pages to repeat every day.'**
  String get minorChoiceHint;

  /// No description provided for @quarterJuz.
  ///
  /// In en, this message translates to:
  /// **'¼ juz (5 pages)'**
  String get quarterJuz;

  /// No description provided for @fiveJuz.
  ///
  /// In en, this message translates to:
  /// **'5 juz (100 pages)'**
  String get fiveJuz;

  /// No description provided for @halfHizb.
  ///
  /// In en, this message translates to:
  /// **'½ hizb (5 pages)'**
  String get halfHizb;

  /// No description provided for @hifzInfoHalf.
  ///
  /// In en, this message translates to:
  /// **'{n} pages to memorize · ½ a day · {d, plural, =1{1 day} other{{d} days}} a week'**
  String hifzInfoHalf(int n, int d);

  /// No description provided for @wordsHifzHalf.
  ///
  /// In en, this message translates to:
  /// **'On memorization days you learn half a new page of {portion}, {order}: one page every two memorization days.'**
  String wordsHifzHalf(String portion, String order);

  /// No description provided for @wordsReps.
  ///
  /// In en, this message translates to:
  /// **'For each new page: {steps}: {n} in total.'**
  String wordsReps(String steps, int n);

  /// No description provided for @wordsNoCount.
  ///
  /// In en, this message translates to:
  /// **'You repeat each new page your own way, then mark it as memorized.'**
  String get wordsNoCount;

  /// No description provided for @repListen.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 listen} other{{n} listens}}'**
  String repListen(int n);

  /// No description provided for @repRead.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 reading} other{{n} readings}}'**
  String repRead(int n);

  /// No description provided for @repRecite.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 recitation} other{{n} recitations}} from memory'**
  String repRecite(int n);

  /// No description provided for @repAfter.
  ///
  /// In en, this message translates to:
  /// **'{n} {prayer}'**
  String repAfter(int n, String prayer);

  /// No description provided for @stepBegin.
  ///
  /// In en, this message translates to:
  /// **'How do you want to begin?'**
  String get stepBegin;

  /// No description provided for @stepBeginHint.
  ///
  /// In en, this message translates to:
  /// **'Your choice for day one. You can change it until your first tick.'**
  String get stepBeginHint;

  /// No description provided for @beginTodayHint.
  ///
  /// In en, this message translates to:
  /// **'Day one is the day you make your first tick. Start whenever you\'re ready.'**
  String get beginTodayHint;

  /// No description provided for @beginEditHint.
  ///
  /// In en, this message translates to:
  /// **'Changing this starts a new schedule today. What you\'ve finished is kept.'**
  String get beginEditHint;

  /// No description provided for @beginNow.
  ///
  /// In en, this message translates to:
  /// **'Start memorizing and murajaa now'**
  String get beginNow;

  /// No description provided for @beginNowHint.
  ///
  /// In en, this message translates to:
  /// **'New pages and review from day one.'**
  String get beginNowHint;

  /// No description provided for @beginNowReview.
  ///
  /// In en, this message translates to:
  /// **'Start murajaa now'**
  String get beginNowReview;

  /// No description provided for @beginNowReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Your daily review from day one.'**
  String get beginNowReviewHint;

  /// No description provided for @beginCheck.
  ///
  /// In en, this message translates to:
  /// **'Check and colour my pages first'**
  String get beginCheck;

  /// No description provided for @beginCheckHint.
  ///
  /// In en, this message translates to:
  /// **'For a week, recite what you know and colour each page green, yellow or red. Then the plan begins.'**
  String get beginCheckHint;

  /// No description provided for @notBegun.
  ///
  /// In en, this message translates to:
  /// **'Ready to begin'**
  String get notBegun;

  /// No description provided for @endCheck.
  ///
  /// In en, this message translates to:
  /// **'Finish checking and start the plan'**
  String get endCheck;

  /// No description provided for @endCheckConfirm.
  ///
  /// In en, this message translates to:
  /// **'Memorization and murajaa start today. Your page colours are kept, and the schedule starts again from day one.'**
  String get endCheckConfirm;

  /// No description provided for @planMoved.
  ///
  /// In en, this message translates to:
  /// **'Your plan moved forward by itself. Nothing is lost.'**
  String get planMoved;

  /// No description provided for @dayMovedHint.
  ///
  /// In en, this message translates to:
  /// **'What was left on this day has moved forward. If you did it and forgot to tick it, tick it here.'**
  String get dayMovedHint;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @undone.
  ///
  /// In en, this message translates to:
  /// **'Last change undone'**
  String get undone;

  /// No description provided for @selectPages.
  ///
  /// In en, this message translates to:
  /// **'Select pages'**
  String get selectPages;

  /// No description provided for @selectHint.
  ///
  /// In en, this message translates to:
  /// **'Tap pages to select them. Hold a page to select everything up to it, or tap the box next to a juz.'**
  String get selectHint;

  /// No description provided for @selectJuz.
  ///
  /// In en, this message translates to:
  /// **'Select juz {n}'**
  String selectJuz(int n);

  /// No description provided for @selectedN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No page selected} =1{1 page selected} other{{n} pages selected}}'**
  String selectedN(int n);

  /// No description provided for @rFastRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan fast'**
  String get rFastRamadan;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'Go further'**
  String get moreTitle;

  /// No description provided for @simTitle.
  ///
  /// In en, this message translates to:
  /// **'Similar verses'**
  String get simTitle;

  /// No description provided for @simHint.
  ///
  /// In en, this message translates to:
  /// **'Verses that are easy to mix up, side by side'**
  String get simHint;

  /// No description provided for @simIntro.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 group} other{{n} groups}} of verses with close wording. The words in gold are where they differ.'**
  String simIntro(int n);

  /// No description provided for @simNafiNote.
  ///
  /// In en, this message translates to:
  /// **'The books compare the verses in Hafs. The text here is your riwayah, so a highlighted word may be the same in both verses.'**
  String get simNafiNote;

  /// No description provided for @simTest.
  ///
  /// In en, this message translates to:
  /// **'Test yourself'**
  String get simTest;

  /// No description provided for @simTestHint.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 questions, starting with the ones whose turn has come'**
  String get simTestHint;

  /// No description provided for @simAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get simAll;

  /// No description provided for @simMine.
  ///
  /// In en, this message translates to:
  /// **'My pages'**
  String get simMine;

  /// No description provided for @simDue.
  ///
  /// In en, this message translates to:
  /// **'To review'**
  String get simDue;

  /// No description provided for @simDueN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 to review today} other{{n} to review today}}'**
  String simDueN(int n);

  /// No description provided for @simOnPage.
  ///
  /// In en, this message translates to:
  /// **'Similar verses ({n})'**
  String simOnPage(int n);

  /// No description provided for @simPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Similar verses · page {n}'**
  String simPageTitle(int n);

  /// No description provided for @simPlaces.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 place} other{{n} places}}'**
  String simPlaces(int n);

  /// No description provided for @simNoneMine.
  ///
  /// In en, this message translates to:
  /// **'No similar verses in your pages yet.'**
  String get simNoneMine;

  /// No description provided for @simNoneDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review now. Test yourself or mark a group, and it comes back here in time.'**
  String get simNoneDue;

  /// No description provided for @simNoneFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing for this surah.'**
  String get simNoneFound;

  /// No description provided for @simAnySurah.
  ///
  /// In en, this message translates to:
  /// **'Every surah'**
  String get simAnySurah;

  /// No description provided for @simHow.
  ///
  /// In en, this message translates to:
  /// **'How well do you tell them apart?'**
  String get simHow;

  /// No description provided for @simKnow.
  ///
  /// In en, this message translates to:
  /// **'Well'**
  String get simKnow;

  /// No description provided for @simSome.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get simSome;

  /// No description provided for @simMix.
  ///
  /// In en, this message translates to:
  /// **'I mix them up'**
  String get simMix;

  /// No description provided for @simCited.
  ///
  /// In en, this message translates to:
  /// **'Compared in:'**
  String get simCited;

  /// No description provided for @simVerse.
  ///
  /// In en, this message translates to:
  /// **'{surah} {n}'**
  String simVerse(String surah, String n);

  /// No description provided for @simSource.
  ///
  /// In en, this message translates to:
  /// **'Groups, highlighted words and books come from the open quran-mutashabihat collection. It isn\'t complete, and no scholar has reviewed it as a whole.'**
  String get simSource;

  /// No description provided for @simQComplete.
  ///
  /// In en, this message translates to:
  /// **'Which words complete the verse?'**
  String get simQComplete;

  /// No description provided for @simQSurah.
  ///
  /// In en, this message translates to:
  /// **'Which surah are these words in?'**
  String get simQSurah;

  /// No description provided for @simQRecall.
  ///
  /// In en, this message translates to:
  /// **'Where do these words appear? Think, then look.'**
  String get simQRecall;

  /// No description provided for @simShow.
  ///
  /// In en, this message translates to:
  /// **'Show me'**
  String get simShow;

  /// No description provided for @simKnew.
  ///
  /// In en, this message translates to:
  /// **'I knew it'**
  String get simKnew;

  /// No description provided for @simNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get simNotYet;

  /// No description provided for @simRight.
  ///
  /// In en, this message translates to:
  /// **'That\'s it'**
  String get simRight;

  /// No description provided for @simWrong.
  ///
  /// In en, this message translates to:
  /// **'Look at them together'**
  String get simWrong;

  /// No description provided for @simQn.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String simQn(int n, int total);

  /// No description provided for @simDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Done, may Allah make it firm'**
  String get simDoneTitle;

  /// No description provided for @simDoneBody.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{You told every verse apart.} =1{1 group comes back tomorrow, so it stays fresh.} other{{n} groups come back tomorrow, so they stay fresh.}}'**
  String simDoneBody(int n);

  /// No description provided for @simAgain.
  ///
  /// In en, this message translates to:
  /// **'Another round'**
  String get simAgain;

  /// No description provided for @simNothingToTest.
  ///
  /// In en, this message translates to:
  /// **'Nothing to test right now. Come back when a group\'s turn comes.'**
  String get simNothingToTest;

  /// No description provided for @ramadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get ramadan;

  /// No description provided for @ramadanYear.
  ///
  /// In en, this message translates to:
  /// **'Ramadan {y}'**
  String ramadanYear(int y);

  /// No description provided for @rCardHint.
  ///
  /// In en, this message translates to:
  /// **'Khatmah, taraweeh and fasting'**
  String get rCardHint;

  /// No description provided for @rInDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Tomorrow, in sha Allah} other{In {n} days, in sha Allah}}'**
  String rInDays(int n);

  /// No description provided for @rDayOf.
  ///
  /// In en, this message translates to:
  /// **'Day {n} of {total}'**
  String rDayOf(int n, int total);

  /// No description provided for @rOver.
  ///
  /// In en, this message translates to:
  /// **'Ramadan has ended. May Allah accept it from you.'**
  String get rOver;

  /// No description provided for @rFrom.
  ///
  /// In en, this message translates to:
  /// **'From {a} to {b}'**
  String rFrom(String a, String b);

  /// No description provided for @rAdjust.
  ///
  /// In en, this message translates to:
  /// **'First day'**
  String get rAdjust;

  /// No description provided for @rAdjustHint.
  ///
  /// In en, this message translates to:
  /// **'Calculated. Move it if your country announces another day.'**
  String get rAdjustHint;

  /// No description provided for @rEarlier.
  ///
  /// In en, this message translates to:
  /// **'One day earlier'**
  String get rEarlier;

  /// No description provided for @rLater.
  ///
  /// In en, this message translates to:
  /// **'One day later'**
  String get rLater;

  /// No description provided for @rLength.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String rLength(int n);

  /// No description provided for @rKhatmah.
  ///
  /// In en, this message translates to:
  /// **'Khatmah'**
  String get rKhatmah;

  /// No description provided for @rKhatmahGoal.
  ///
  /// In en, this message translates to:
  /// **'How many times would you like to complete the Quran?'**
  String get rKhatmahGoal;

  /// No description provided for @rPerDay.
  ///
  /// In en, this message translates to:
  /// **'{n} pages a day, about {k} after each prayer'**
  String rPerDay(int n, int k);

  /// No description provided for @rToday.
  ///
  /// In en, this message translates to:
  /// **'Today: {n, plural, =1{1 page} other{{n} pages}}'**
  String rToday(int n);

  /// No description provided for @rReadToday.
  ///
  /// In en, this message translates to:
  /// **'Read today'**
  String get rReadToday;

  /// No description provided for @rFromPage.
  ///
  /// In en, this message translates to:
  /// **'Continue from page {p}'**
  String rFromPage(int p);

  /// No description provided for @rAllToday.
  ///
  /// In en, this message translates to:
  /// **'I read today\'s pages'**
  String get rAllToday;

  /// No description provided for @rProgress.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} pages'**
  String rProgress(int n, int total);

  /// No description provided for @rFollows.
  ///
  /// In en, this message translates to:
  /// **'The daily amount follows what you really read, so you can always go on from where you are.'**
  String get rFollows;

  /// No description provided for @rKhatmahDone.
  ///
  /// In en, this message translates to:
  /// **'You completed your khatmah. May Allah accept it.'**
  String get rKhatmahDone;

  /// No description provided for @rTaraweeh.
  ///
  /// In en, this message translates to:
  /// **'Taraweeh'**
  String get rTaraweeh;

  /// No description provided for @rTaraweehHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a night to write how many rak\'ahs you prayed.'**
  String get rTaraweehHint;

  /// No description provided for @rNights.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No night written yet} =1{1 night} other{{n} nights}}'**
  String rNights(int n);

  /// No description provided for @rNight.
  ///
  /// In en, this message translates to:
  /// **'Night {n}'**
  String rNight(int n);

  /// No description provided for @rRakaat.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 rak\'ah} other{{n} rak\'ahs}}'**
  String rRakaat(int n);

  /// No description provided for @rClear.
  ///
  /// In en, this message translates to:
  /// **'Leave blank'**
  String get rClear;

  /// No description provided for @rFasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get rFasting;

  /// No description provided for @rFastingHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a day: fasted, then to make up later, then blank.'**
  String get rFastingHint;

  /// No description provided for @rFasted.
  ///
  /// In en, this message translates to:
  /// **'Fasted'**
  String get rFasted;

  /// No description provided for @rMakeUp.
  ///
  /// In en, this message translates to:
  /// **'To make up'**
  String get rMakeUp;

  /// No description provided for @rBlank.
  ///
  /// In en, this message translates to:
  /// **'Not written'**
  String get rBlank;

  /// No description provided for @rFastedN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No day written yet} =1{1 day fasted} other{{n} days fasted}}'**
  String rFastedN(int n);

  /// No description provided for @rMakeUpLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{All made up} =1{1 day to make up} other{{n} days to make up}}'**
  String rMakeUpLeft(int n);

  /// No description provided for @rMadeUpOne.
  ///
  /// In en, this message translates to:
  /// **'I made up a day'**
  String get rMadeUpOne;

  /// No description provided for @rMadeUpUndo.
  ///
  /// In en, this message translates to:
  /// **'Take one back'**
  String get rMadeUpUndo;

  /// No description provided for @recTitle.
  ///
  /// In en, this message translates to:
  /// **'Record and compare'**
  String get recTitle;

  /// No description provided for @recHint.
  ///
  /// In en, this message translates to:
  /// **'Hear your recitation next to the reciter\'s'**
  String get recHint;

  /// No description provided for @recShort.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get recShort;

  /// No description provided for @recFromVerse.
  ///
  /// In en, this message translates to:
  /// **'From verse'**
  String get recFromVerse;

  /// No description provided for @recToVerse.
  ///
  /// In en, this message translates to:
  /// **'To verse'**
  String get recToVerse;

  /// No description provided for @recHide.
  ///
  /// In en, this message translates to:
  /// **'Hide the text, to recite from memory'**
  String get recHide;

  /// No description provided for @recReciter.
  ///
  /// In en, this message translates to:
  /// **'The reciter'**
  String get recReciter;

  /// No description provided for @recMine.
  ///
  /// In en, this message translates to:
  /// **'My recitation'**
  String get recMine;

  /// No description provided for @recStart.
  ///
  /// In en, this message translates to:
  /// **'Record my recitation'**
  String get recStart;

  /// No description provided for @recStop.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get recStop;

  /// No description provided for @recCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare: the reciter, then me'**
  String get recCompare;

  /// No description provided for @recDenied.
  ///
  /// In en, this message translates to:
  /// **'The microphone isn\'t allowed. Allow it for Mihrāb in your phone or browser settings.'**
  String get recDenied;

  /// No description provided for @recFailed.
  ///
  /// In en, this message translates to:
  /// **'The recording didn\'t start. Please try again.'**
  String get recFailed;

  /// No description provided for @recPlayFailed.
  ///
  /// In en, this message translates to:
  /// **'This audio can\'t be played now. The reciters need internet.'**
  String get recPlayFailed;

  /// No description provided for @recSaved.
  ///
  /// In en, this message translates to:
  /// **'My recordings'**
  String get recSaved;

  /// No description provided for @recOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Kept on this device only. Nobody else can hear them.'**
  String get recOnPhone;

  /// No description provided for @recOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Kept until you close or reload this site. In the Android app they stay on your phone.'**
  String get recOnWeb;

  /// No description provided for @recNone.
  ///
  /// In en, this message translates to:
  /// **'No recording on this page yet.'**
  String get recNone;

  /// No description provided for @recSurahNote.
  ///
  /// In en, this message translates to:
  /// **'In this riwayah the reciter\'s audio is the whole surah: move the slider to your verses.'**
  String get recSurahNote;

  /// No description provided for @recPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get recPlay;

  /// No description provided for @recVerses.
  ///
  /// In en, this message translates to:
  /// **'Verses {a}–{b}'**
  String recVerses(int a, int b);

  /// No description provided for @recVerse.
  ///
  /// In en, this message translates to:
  /// **'Verse {a}'**
  String recVerse(int a);

  /// No description provided for @recDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this recording?'**
  String get recDelete;

  /// No description provided for @jTitle.
  ///
  /// In en, this message translates to:
  /// **'My year with the Quran'**
  String get jTitle;

  /// No description provided for @jHint.
  ///
  /// In en, this message translates to:
  /// **'Every day you recited, reviewed or memorized'**
  String get jHint;

  /// No description provided for @jDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{day with the Quran} other{days with the Quran}}'**
  String jDays(int n);

  /// No description provided for @jPages.
  ///
  /// In en, this message translates to:
  /// **'pages memorized'**
  String get jPages;

  /// No description provided for @jReviews.
  ///
  /// In en, this message translates to:
  /// **'days of review'**
  String get jReviews;

  /// No description provided for @jLegend.
  ///
  /// In en, this message translates to:
  /// **'The more a day held (reading, review, memorizing), the stronger its blue.'**
  String get jLegend;

  /// No description provided for @jRest.
  ///
  /// In en, this message translates to:
  /// **'A light day is just a day. The next page is always open.'**
  String get jRest;

  /// No description provided for @jPrev.
  ///
  /// In en, this message translates to:
  /// **'Year before'**
  String get jPrev;

  /// No description provided for @jNext.
  ///
  /// In en, this message translates to:
  /// **'Year after'**
  String get jNext;

  /// No description provided for @jEmptyMonth.
  ///
  /// In en, this message translates to:
  /// **'Nothing written this month.'**
  String get jEmptyMonth;

  /// No description provided for @jMemorized.
  ///
  /// In en, this message translates to:
  /// **'Memorized: {pages}'**
  String jMemorized(String pages);

  /// No description provided for @jReviewed.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get jReviewed;

  /// No description provided for @jRead.
  ///
  /// In en, this message translates to:
  /// **'Quran reading'**
  String get jRead;

  /// No description provided for @jLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this year. Check your internet and try again.'**
  String get jLoadFailed;

  /// No description provided for @help11Title.
  ///
  /// In en, this message translates to:
  /// **'11. Similar verses, recording, Ramadan and your year'**
  String get help11Title;

  /// No description provided for @help11Body.
  ///
  /// In en, this message translates to:
  /// **'On the home page, under Go further: compare similar verses and test yourself (a group you mix up comes back the next day), record your recitation and hear it next to the reciter\'s, and see your year with the Quran. Similar verses and Record are also under each Mushaf page. The Ramadan card in the Worship tab holds your khatmah plan, taraweeh and fasting. A day you leave blank is never counted against you.'**
  String get help11Body;

  /// No description provided for @beta.
  ///
  /// In en, this message translates to:
  /// **'Beta'**
  String get beta;

  /// No description provided for @betaAudioNote.
  ///
  /// In en, this message translates to:
  /// **'This audio is still being checked.'**
  String get betaAudioNote;

  /// No description provided for @reportAudio.
  ///
  /// In en, this message translates to:
  /// **'Report audio issue'**
  String get reportAudio;

  /// No description provided for @reportRiwayah.
  ///
  /// In en, this message translates to:
  /// **'Not the Qalun riwayah'**
  String get reportRiwayah;

  /// No description provided for @reportSurah.
  ///
  /// In en, this message translates to:
  /// **'Wrong surah'**
  String get reportSurah;

  /// No description provided for @reportRecitation.
  ///
  /// In en, this message translates to:
  /// **'A mistake or a cut in the recitation'**
  String get reportRecitation;

  /// No description provided for @reportPlayback.
  ///
  /// In en, this message translates to:
  /// **'It doesn\'t play'**
  String get reportPlayback;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportOther;

  /// No description provided for @reportNote.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get reportNote;

  /// No description provided for @reportNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. verse 12, around minute 3'**
  String get reportNoteHint;

  /// No description provided for @reportSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get reportSend;

  /// No description provided for @reportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Your report is saved.'**
  String get reportThanks;

  /// No description provided for @bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarks;

  /// No description provided for @bookmarksHint.
  ///
  /// In en, this message translates to:
  /// **'Hold a verse to bookmark it, or tap the bookmark at the top for the whole page.'**
  String get bookmarksHint;

  /// No description provided for @noBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet.'**
  String get noBookmarks;

  /// No description provided for @bookmarkPage.
  ///
  /// In en, this message translates to:
  /// **'Bookmark this page'**
  String get bookmarkPage;

  /// No description provided for @removeBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get removeBookmark;

  /// No description provided for @bookmarkAdded.
  ///
  /// In en, this message translates to:
  /// **'bookmarked'**
  String get bookmarkAdded;

  /// No description provided for @bookmarkRemoved.
  ///
  /// In en, this message translates to:
  /// **'bookmark removed'**
  String get bookmarkRemoved;

  /// No description provided for @verseN.
  ///
  /// In en, this message translates to:
  /// **'verse {n}'**
  String verseN(int n);

  /// No description provided for @reviewHistory.
  ///
  /// In en, this message translates to:
  /// **'Review history'**
  String get reviewHistory;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your reviews and the colours you give will appear here, day by day.'**
  String get historyEmpty;

  /// No description provided for @historyMemorized.
  ///
  /// In en, this message translates to:
  /// **'Memorized'**
  String get historyMemorized;

  /// No description provided for @historyExtra.
  ///
  /// In en, this message translates to:
  /// **'Extra review'**
  String get historyExtra;

  /// No description provided for @historyColored.
  ///
  /// In en, this message translates to:
  /// **'Coloured: {color}'**
  String historyColored(String color);

  /// No description provided for @dictate.
  ///
  /// In en, this message translates to:
  /// **'Dictate'**
  String get dictate;

  /// No description provided for @listeningArabic.
  ///
  /// In en, this message translates to:
  /// **'Listening in Arabic…'**
  String get listeningArabic;

  /// No description provided for @listeningEnglish.
  ///
  /// In en, this message translates to:
  /// **'Listening in English…'**
  String get listeningEnglish;

  /// No description provided for @switchToArabic.
  ///
  /// In en, this message translates to:
  /// **'عربي'**
  String get switchToArabic;

  /// No description provided for @switchToEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get switchToEnglish;

  /// No description provided for @dictationOff.
  ///
  /// In en, this message translates to:
  /// **'Dictation isn\'t available'**
  String get dictationOff;

  /// No description provided for @dictationOffHint.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone for this app and try again. If it still doesn\'t work, tap the microphone on your keyboard instead.'**
  String get dictationOffHint;

  /// No description provided for @duaJournal.
  ///
  /// In en, this message translates to:
  /// **'My dua journal'**
  String get duaJournal;

  /// No description provided for @duaJournalSub.
  ///
  /// In en, this message translates to:
  /// **'Write your duas and come back to them. Private.'**
  String get duaJournalSub;

  /// No description provided for @duaPrivate.
  ///
  /// In en, this message translates to:
  /// **'A private space between you and Allah. Your duas never appear in your summary or in anything you share.'**
  String get duaPrivate;

  /// No description provided for @duaWrite.
  ///
  /// In en, this message translates to:
  /// **'Write a dua'**
  String get duaWrite;

  /// No description provided for @duaEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit dua'**
  String get duaEdit;

  /// No description provided for @duaHint.
  ///
  /// In en, this message translates to:
  /// **'O Allah…'**
  String get duaHint;

  /// No description provided for @duaEmpty.
  ///
  /// In en, this message translates to:
  /// **'No duas written yet.'**
  String get duaEmpty;

  /// No description provided for @duaNoneHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get duaNoneHere;

  /// No description provided for @duaAsking.
  ///
  /// In en, this message translates to:
  /// **'Still asking'**
  String get duaAsking;

  /// No description provided for @duaAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get duaAnswered;

  /// No description provided for @duaMarkAnswered.
  ///
  /// In en, this message translates to:
  /// **'Mark as answered'**
  String get duaMarkAnswered;

  /// No description provided for @duaAnsweredOn.
  ///
  /// In en, this message translates to:
  /// **'Answered on {date}, alhamdulillah'**
  String duaAnsweredOn(String date);

  /// No description provided for @duaDeleted.
  ///
  /// In en, this message translates to:
  /// **'Dua deleted'**
  String get duaDeleted;

  /// No description provided for @shareWeek.
  ///
  /// In en, this message translates to:
  /// **'Share my week'**
  String get shareWeek;

  /// No description provided for @shareImage.
  ///
  /// In en, this message translates to:
  /// **'Share the image'**
  String get shareImage;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'My week with the Quran'**
  String get shareTitle;

  /// No description provided for @shareChoose.
  ///
  /// In en, this message translates to:
  /// **'What the image shows'**
  String get shareChoose;

  /// No description provided for @shareName.
  ///
  /// In en, this message translates to:
  /// **'My name'**
  String get shareName;

  /// No description provided for @sharePrivate.
  ///
  /// In en, this message translates to:
  /// **'Only what you see above is shared. Your notes, page colours, duas and own worship items are never included.'**
  String get sharePrivate;

  /// No description provided for @shareQuranDays.
  ///
  /// In en, this message translates to:
  /// **'Days of Quran reading'**
  String get shareQuranDays;

  /// No description provided for @sharePrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get sharePrayers;

  /// No description provided for @shareAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Adhkar'**
  String get shareAdhkar;

  /// No description provided for @shareFasting.
  ///
  /// In en, this message translates to:
  /// **'Days of fasting'**
  String get shareFasting;

  /// No description provided for @lastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get lastWeek;

  /// No description provided for @pinCards.
  ///
  /// In en, this message translates to:
  /// **'Pin cards'**
  String get pinCards;

  /// No description provided for @pinCardsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a card to keep it at the top of this page. The arrow moves it up.'**
  String get pinCardsHint;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @cardReviews.
  ///
  /// In en, this message translates to:
  /// **'Today\'s reviews'**
  String get cardReviews;

  /// No description provided for @cardPlan.
  ///
  /// In en, this message translates to:
  /// **'My plan in words'**
  String get cardPlan;

  /// No description provided for @appColor.
  ///
  /// In en, this message translates to:
  /// **'App colour'**
  String get appColor;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get colorTeal;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorSand.
  ///
  /// In en, this message translates to:
  /// **'Sand'**
  String get colorSand;

  /// No description provided for @colorTerracotta.
  ///
  /// In en, this message translates to:
  /// **'Terracotta'**
  String get colorTerracotta;

  /// No description provided for @colorRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get colorRose;

  /// No description provided for @colorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorPurple;

  /// No description provided for @colorGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get colorGraphite;

  /// No description provided for @colorCustom.
  ///
  /// In en, this message translates to:
  /// **'Your own colour'**
  String get colorCustom;

  /// No description provided for @colorHue.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colorHue;

  /// No description provided for @colorStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get colorStrength;

  /// No description provided for @colorUse.
  ///
  /// In en, this message translates to:
  /// **'Use this colour'**
  String get colorUse;

  /// No description provided for @adhan.
  ///
  /// In en, this message translates to:
  /// **'Adhan at prayer time'**
  String get adhan;

  /// No description provided for @adhanHint.
  ///
  /// In en, this message translates to:
  /// **'Plays the full adhan. Swipe the notification away to stop it. It stays quiet when your phone is on silent.'**
  String get adhanHint;

  /// No description provided for @adhanHintWeb.
  ///
  /// In en, this message translates to:
  /// **'Plays only while the app is open on your screen. For the adhan with the app closed, use the Android app.'**
  String get adhanHintWeb;

  /// No description provided for @adhanListen.
  ///
  /// In en, this message translates to:
  /// **'Hear the adhan'**
  String get adhanListen;

  /// No description provided for @adhanListenFajr.
  ///
  /// In en, this message translates to:
  /// **'Hear the Fajr adhan'**
  String get adhanListenFajr;

  /// No description provided for @adhanStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get adhanStop;

  /// No description provided for @adhanNote.
  ///
  /// In en, this message translates to:
  /// **'Adhan: the Prophet\'s Mosque, recorded by ejaz215; Fajr: Besim Azemi, Islamic Center Malmö (both CC BY 3.0, converted to mono; Fajr trimmed).'**
  String get adhanNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
