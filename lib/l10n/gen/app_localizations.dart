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
  /// **'As Tarteel'**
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

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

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

  /// No description provided for @plan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get plan;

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

  /// No description provided for @phaseBefore.
  ///
  /// In en, this message translates to:
  /// **'Before the start'**
  String get phaseBefore;

  /// No description provided for @phaseTest.
  ///
  /// In en, this message translates to:
  /// **'Test & sort'**
  String get phaseTest;

  /// No description provided for @phaseYellow.
  ///
  /// In en, this message translates to:
  /// **'Recover yellow'**
  String get phaseYellow;

  /// No description provided for @phaseRed.
  ///
  /// In en, this message translates to:
  /// **'Recover red'**
  String get phaseRed;

  /// No description provided for @phaseNew.
  ///
  /// In en, this message translates to:
  /// **'New memorization'**
  String get phaseNew;

  /// No description provided for @phaseReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get phaseReview;

  /// No description provided for @weekN.
  ///
  /// In en, this message translates to:
  /// **'Week {n}'**
  String weekN(int n);

  /// No description provided for @taskBefore.
  ///
  /// In en, this message translates to:
  /// **'Your plan starts on {date}. You can start sorting your pages now.'**
  String taskBefore(String date);

  /// No description provided for @taskTest.
  ///
  /// In en, this message translates to:
  /// **'Recite pages {from}–{to} from memory and colour each one.'**
  String taskTest(int from, int to);

  /// No description provided for @taskTestProgress.
  ///
  /// In en, this message translates to:
  /// **'Coloured {done} of {total}'**
  String taskTestProgress(int done, int total);

  /// No description provided for @taskRetest.
  ///
  /// In en, this message translates to:
  /// **'Re-test the pages you weren\'t sure about and fix their colours.'**
  String get taskRetest;

  /// No description provided for @taskYellow.
  ///
  /// In en, this message translates to:
  /// **'{n} yellow pages a day with 9 then 30.'**
  String taskYellow(int n);

  /// No description provided for @taskRed.
  ///
  /// In en, this message translates to:
  /// **'{n} red page a day with 9 then 30. Take your time.'**
  String taskRed(int n);

  /// No description provided for @taskNew.
  ///
  /// In en, this message translates to:
  /// **'{n} new page a day with 9 then 30.'**
  String taskNew(int n);

  /// No description provided for @taskUncoloured.
  ///
  /// In en, this message translates to:
  /// **'Some memorized pages have no colour yet. Test them and colour them.'**
  String get taskUncoloured;

  /// No description provided for @taskReviewOnly.
  ///
  /// In en, this message translates to:
  /// **'Your plan is complete. Keep up the minor and major review every day.'**
  String get taskReviewOnly;

  /// No description provided for @weeklyReview.
  ///
  /// In en, this message translates to:
  /// **'Weekly review day: recite everything you worked on this week from memory, without the mushaf, then update the colours.'**
  String get weeklyReview;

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

  /// No description provided for @sevenTimes.
  ///
  /// In en, this message translates to:
  /// **'7 times'**
  String get sevenTimes;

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

  /// No description provided for @ofThirty.
  ///
  /// In en, this message translates to:
  /// **'of 30'**
  String get ofThirty;

  /// No description provided for @firstNine.
  ///
  /// In en, this message translates to:
  /// **'First memorization: {n} of 9'**
  String firstNine(int n);

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'{n} left, spread over the prayers'**
  String remaining(int n);

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'30 complete, masha\'Allah'**
  String get complete;

  /// No description provided for @pageWord.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get pageWord;

  /// No description provided for @otherPage.
  ///
  /// In en, this message translates to:
  /// **'Other page'**
  String get otherPage;

  /// No description provided for @finishPage.
  ///
  /// In en, this message translates to:
  /// **'I finished this page'**
  String get finishPage;

  /// No description provided for @finishedUndo.
  ///
  /// In en, this message translates to:
  /// **'Page finished ✓ (tap to undo)'**
  String get finishedUndo;

  /// No description provided for @noPageToday.
  ///
  /// In en, this message translates to:
  /// **'No page to work on today. Type a page number to use the counter.'**
  String get noPageToday;

  /// No description provided for @typePage.
  ///
  /// In en, this message translates to:
  /// **'Page number (1–604)'**
  String get typePage;

  /// No description provided for @todaysReview.
  ///
  /// In en, this message translates to:
  /// **'Today\'s review'**
  String get todaysReview;

  /// No description provided for @minorReview.
  ///
  /// In en, this message translates to:
  /// **'Minor review'**
  String get minorReview;

  /// No description provided for @majorReview.
  ///
  /// In en, this message translates to:
  /// **'Major review'**
  String get majorReview;

  /// No description provided for @pagesRange.
  ///
  /// In en, this message translates to:
  /// **'Pages {from}–{to} ({count} pages)'**
  String pagesRange(int from, int to, int count);

  /// No description provided for @minorNone.
  ///
  /// In en, this message translates to:
  /// **'Starts after your first finished page'**
  String get minorNone;

  /// No description provided for @majorNone.
  ///
  /// In en, this message translates to:
  /// **'Colour your pages green to build your review cycle'**
  String get majorNone;

  /// No description provided for @majorTest.
  ///
  /// In en, this message translates to:
  /// **'The test itself reviews everything you know'**
  String get majorTest;

  /// No description provided for @cycleDay.
  ///
  /// In en, this message translates to:
  /// **'Day {i} of {n}'**
  String cycleDay(int i, int n);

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
  /// **'A day counts when a page reaches 30 and the minor review is done.'**
  String get streakHint;

  /// No description provided for @statusTitle.
  ///
  /// In en, this message translates to:
  /// **'Your memorization'**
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

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterPlan.
  ///
  /// In en, this message translates to:
  /// **'My plan'**
  String get filterPlan;

  /// No description provided for @filterMemorized.
  ///
  /// In en, this message translates to:
  /// **'Memorized'**
  String get filterMemorized;

  /// No description provided for @filterNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get filterNew;

  /// No description provided for @pagesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a page to colour it, mark it done and note your mistakes. Dashed gold border: new memorization.'**
  String get pagesHint;

  /// No description provided for @juzN.
  ///
  /// In en, this message translates to:
  /// **'Juz {n}'**
  String juzN(int n);

  /// No description provided for @pageN.
  ///
  /// In en, this message translates to:
  /// **'Page {n}'**
  String pageN(int n);

  /// No description provided for @mistakes.
  ///
  /// In en, this message translates to:
  /// **'Mistakes and similar verses'**
  String get mistakes;

  /// No description provided for @mistakesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. verse 12: I mix up “ya\'lamun” and “ta\'lamun”'**
  String get mistakesHint;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Recovered or memorized'**
  String get markDone;

  /// No description provided for @markDoneSub.
  ///
  /// In en, this message translates to:
  /// **'It then joins your review'**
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

  /// No description provided for @newMemo.
  ///
  /// In en, this message translates to:
  /// **'New memorization'**
  String get newMemo;

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get planTitle;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @estimate.
  ///
  /// In en, this message translates to:
  /// **'About {n} weeks left at this pace'**
  String estimate(int n);

  /// No description provided for @memorizedCount.
  ///
  /// In en, this message translates to:
  /// **'{n} memorized pages'**
  String memorizedCount(int n);

  /// No description provided for @newCount.
  ///
  /// In en, this message translates to:
  /// **'{n} new pages to memorize'**
  String newCount(int n);

  /// No description provided for @editPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get editPlan;

  /// No description provided for @phasesTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get phasesTitle;

  /// No description provided for @phase0Desc.
  ///
  /// In en, this message translates to:
  /// **'Week 1: recite all you know from memory and colour every page.'**
  String get phase0Desc;

  /// No description provided for @phase1Desc.
  ///
  /// In en, this message translates to:
  /// **'Recover yellow pages first: they come back fast.'**
  String get phase1Desc;

  /// No description provided for @phase2Desc.
  ///
  /// In en, this message translates to:
  /// **'Then red pages, treated like new memorization.'**
  String get phase2Desc;

  /// No description provided for @phase3Desc.
  ///
  /// In en, this message translates to:
  /// **'Then new pages, one a day, linked to what you know.'**
  String get phase3Desc;

  /// No description provided for @methodTitle.
  ///
  /// In en, this message translates to:
  /// **'The method'**
  String get methodTitle;

  /// No description provided for @method9.
  ///
  /// In en, this message translates to:
  /// **'9 then 30: 3 listens, 3 readings, 3 recitations from memory, then 7 after Dhuhr, Asr and Maghrib, and once in Witr.'**
  String get method9;

  /// No description provided for @methodReview.
  ///
  /// In en, this message translates to:
  /// **'Minor review: the last 20 pages, every day, never skipped. Major review: 2 juz a day, in rotation.'**
  String get methodReview;

  /// No description provided for @methodWeekly.
  ///
  /// In en, this message translates to:
  /// **'Day 7: recite the week\'s pages from memory without the mushaf, then update the colours.'**
  String get methodWeekly;

  /// No description provided for @perDay.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get perDay;

  /// No description provided for @yellowPerDay.
  ///
  /// In en, this message translates to:
  /// **'Yellow pages'**
  String get yellowPerDay;

  /// No description provided for @redPerDay.
  ///
  /// In en, this message translates to:
  /// **'Red pages'**
  String get redPerDay;

  /// No description provided for @newPerDay.
  ///
  /// In en, this message translates to:
  /// **'New pages'**
  String get newPerDay;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your plan'**
  String get setupTitle;

  /// No description provided for @step1.
  ///
  /// In en, this message translates to:
  /// **'Which surahs have you memorized?'**
  String get step1;

  /// No description provided for @step1Hint.
  ///
  /// In en, this message translates to:
  /// **'Tick everything you know, even weakly. You\'ll sort them in week 1.'**
  String get step1Hint;

  /// No description provided for @step2.
  ///
  /// In en, this message translates to:
  /// **'What do you want to memorize next?'**
  String get step2;

  /// No description provided for @step2Hint.
  ///
  /// In en, this message translates to:
  /// **'Tick the surahs to memorize, in any order. The app follows mushaf order.'**
  String get step2Hint;

  /// No description provided for @step3.
  ///
  /// In en, this message translates to:
  /// **'When do you start?'**
  String get step3;

  /// No description provided for @presetTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick start'**
  String get presetTitle;

  /// No description provided for @presetMine.
  ///
  /// In en, this message translates to:
  /// **'Ya-Sin → Sad and Al-Fath → An-Nas, then memorize Az-Zumar → Muhammad'**
  String get presetMine;

  /// No description provided for @presetJuz30.
  ///
  /// In en, this message translates to:
  /// **'Juz \'Amma memorized, then Juz Tabarak'**
  String get presetJuz30;

  /// No description provided for @selectedPages.
  ///
  /// In en, this message translates to:
  /// **'{n} pages selected'**
  String selectedPages(int n);

  /// No description provided for @searchSurah.
  ///
  /// In en, this message translates to:
  /// **'Search surahs'**
  String get searchSurah;

  /// No description provided for @startPlan.
  ///
  /// In en, this message translates to:
  /// **'Start my plan'**
  String get startPlan;

  /// No description provided for @playPage.
  ///
  /// In en, this message translates to:
  /// **'Play page'**
  String get playPage;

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
  /// **'Repeat each verse'**
  String get repeat;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this page. Check your connection.'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @sourceNote.
  ///
  /// In en, this message translates to:
  /// **'Text: Tanzil Uthmani via alquran.cloud · Audio: islamic.network'**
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
  /// **'After Fajr: listen, read and recite (9)'**
  String get remFajr;

  /// No description provided for @remDhuhr.
  ///
  /// In en, this message translates to:
  /// **'After Dhuhr: 7 repetitions'**
  String get remDhuhr;

  /// No description provided for @remAsr.
  ///
  /// In en, this message translates to:
  /// **'After Asr: 7 repetitions'**
  String get remAsr;

  /// No description provided for @remMaghrib.
  ///
  /// In en, this message translates to:
  /// **'After Maghrib: 7 repetitions'**
  String get remMaghrib;

  /// No description provided for @remNight.
  ///
  /// In en, this message translates to:
  /// **'Before sleep: minor review and Witr'**
  String get remNight;

  /// No description provided for @remBody.
  ///
  /// In en, this message translates to:
  /// **'Open As Tarteel to log it.'**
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
  /// **'Fonts: Amiri Quran and IBM Plex Sans Arabic (SIL Open Font License).'**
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
