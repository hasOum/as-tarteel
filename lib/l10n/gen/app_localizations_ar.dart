// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'الترتيل';

  @override
  String get tagline => 'احفظ، وراجع، وثبّت.';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get name => 'اسمك';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get resetSent => 'أرسلنا رابط إعادة التعيين إلى بريدك.';

  @override
  String get continueWithGoogle => 'المتابعة بحساب Google';

  @override
  String get noAccount => 'جديد هنا؟ أنشئ حسابًا';

  @override
  String get haveAccount => 'لديك حساب؟ سجّل الدخول';

  @override
  String get orDivider => 'أو';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get deleteAccount => 'حذف حسابي';

  @override
  String get deleteAccountConfirm =>
      'سيُحذف حسابك وكل تقدّمك، ولا يمكن التراجع عن ذلك.';

  @override
  String get reauthNeeded =>
      'لأمان حسابك: سجّل الخروج ثم الدخول من جديد، ثم احذف الحساب.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get save => 'حفظ';

  @override
  String get next => 'التالي';

  @override
  String get back => 'رجوع';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get today => 'اليوم';

  @override
  String get pages => 'الصفحات';

  @override
  String get plan => 'الخطة';

  @override
  String get mushaf => 'المصحف';

  @override
  String get settings => 'الإعدادات';

  @override
  String get account => 'الحساب';

  @override
  String get errorGeneric => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get errorWeakPassword => 'استعمل 6 أحرف على الأقل في كلمة المرور.';

  @override
  String get errorEmailInUse => 'يوجد حساب بهذا البريد من قبل.';

  @override
  String get errorCredentials => 'البريد أو كلمة المرور غير صحيحة.';

  @override
  String get errorInvalidEmail => 'عنوان البريد غير صالح.';

  @override
  String get phaseBefore => 'قبل البداية';

  @override
  String get phaseTest => 'الاختبار والفرز';

  @override
  String get phaseYellow => 'استرجاع الأصفر';

  @override
  String get phaseRed => 'استرجاع الأحمر';

  @override
  String get phaseNew => 'الحفظ الجديد';

  @override
  String get phaseReview => 'المراجعة';

  @override
  String weekN(int n) {
    return 'الأسبوع $n';
  }

  @override
  String taskBefore(String date) {
    return 'تبدأ خطتك يوم $date. يمكنك أن تبدأ فرز صفحاتك الآن.';
  }

  @override
  String taskTest(int from, int to) {
    return 'سمّع الصفحات $from–$to غيبًا ولوّن كل صفحة.';
  }

  @override
  String taskTestProgress(int done, int total) {
    return 'لوّنت $done من $total';
  }

  @override
  String get taskRetest => 'أعد اختبار الصفحات المشكوك فيها وثبّت ألوانها.';

  @override
  String taskYellow(int n) {
    return '$n صفحة صفراء يوميًّا بطريقة 9 ثم 30.';
  }

  @override
  String taskRed(int n) {
    return '$n صفحة حمراء يوميًّا بطريقة 9 ثم 30، دون استعجال.';
  }

  @override
  String taskNew(int n) {
    return '$n صفحة جديدة يوميًّا بطريقة 9 ثم 30.';
  }

  @override
  String get taskUncoloured => 'بعض صفحات محفوظك بلا لون بعد. اختبرها ولوّنها.';

  @override
  String get taskReviewOnly =>
      'اكتملت خطتك. داوم على المراجعة الصغرى والكبرى كل يوم.';

  @override
  String get weeklyReview =>
      'يوم المراجعة الأسبوعية: سمّع كل ما عملت عليه هذا الأسبوع غيبًا بلا مصحف، ثم حدّث الألوان.';

  @override
  String get counterTitle => '9 ثم 30';

  @override
  String get listen => 'استماع';

  @override
  String get listenSub => 'في الطريق أو أثناء العمل';

  @override
  String get readMushaf => 'قراءة من المصحف';

  @override
  String get reciteMemory => 'تسميع غيبًا';

  @override
  String get afterFajr => 'بعد الفجر';

  @override
  String get afterDhuhr => 'بعد الظهر';

  @override
  String get afterAsr => 'بعد العصر';

  @override
  String get afterMaghrib => 'بعد المغرب';

  @override
  String get sevenTimes => '7 تكرارات';

  @override
  String get inWitr => 'مرة في الوتر';

  @override
  String get witrSub => 'للتثبيت قبل النوم';

  @override
  String get ofThirty => 'من 30';

  @override
  String firstNine(int n) {
    return 'الحفظ الأول: $n من 9';
  }

  @override
  String remaining(int n) {
    return 'بقي $n موزّعة على الصلوات';
  }

  @override
  String get complete => 'اكتمل العدد 30، ما شاء الله';

  @override
  String get pageWord => 'الصفحة';

  @override
  String get otherPage => 'صفحة أخرى';

  @override
  String get finishPage => 'أتممت هذه الصفحة';

  @override
  String get finishedUndo => 'أُتمّت الصفحة ✓ (اضغط للتراجع)';

  @override
  String get noPageToday =>
      'لا صفحة مقرّرة اليوم. اكتب رقم صفحة لتستعمل العدّاد.';

  @override
  String get typePage => 'رقم الصفحة (1–604)';

  @override
  String get todaysReview => 'مراجعة اليوم';

  @override
  String get minorReview => 'المراجعة الصغرى';

  @override
  String get majorReview => 'المراجعة الكبرى';

  @override
  String pagesRange(int from, int to, int count) {
    return 'الصفحات $from–$to ($count صفحة)';
  }

  @override
  String get minorNone => 'تبدأ بعد أول صفحة تتمّها';

  @override
  String get majorNone => 'لوّن صفحاتك بالأخضر لتُبنى دورة مراجعتك';

  @override
  String get majorTest => 'الاختبار نفسه مراجعة لكل محفوظك';

  @override
  String cycleDay(int i, int n) {
    return 'اليوم $i من $n';
  }

  @override
  String get streakTitle => 'المداومة';

  @override
  String get daysInARow => 'يومًا متتاليًا';

  @override
  String get streakHint =>
      'يُحسب اليوم إذا بلغت صفحةٌ 30 تكرارًا وأتممت المراجعة الصغرى.';

  @override
  String get statusTitle => 'حالة محفوظك';

  @override
  String get green => 'أخضر';

  @override
  String get yellow => 'أصفر';

  @override
  String get red => 'أحمر';

  @override
  String get noColor => 'بلا لون';

  @override
  String get doneLabel => 'تمّت';

  @override
  String get greenHint => 'تقرؤها بطلاقة';

  @override
  String get yellowHint => 'تتردّد أو تتعثّر فيها';

  @override
  String get redHint => 'نسيت أكثرها';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterPlan => 'خطتي';

  @override
  String get filterMemorized => 'المحفوظ';

  @override
  String get filterNew => 'الجديد';

  @override
  String get pagesHint =>
      'اضغط على صفحة لتلوينها وتأشيرها وكتابة أخطائها. الإطار الذهبي المتقطّع: الحفظ الجديد.';

  @override
  String juzN(int n) {
    return 'الجزء $n';
  }

  @override
  String pageN(int n) {
    return 'صفحة $n';
  }

  @override
  String get mistakes => 'الأخطاء والمتشابهات';

  @override
  String get mistakesHint => 'مثلًا: الآية 12، أخلط بين «يعلمون» و«تعلمون»';

  @override
  String get markDone => 'تمّ استرجاعها أو حفظها';

  @override
  String get markDoneSub => 'تدخل بعدها في المراجعة';

  @override
  String get clearColor => 'مسح اللون';

  @override
  String get openInMushaf => 'افتحها في المصحف';

  @override
  String get newMemo => 'حفظ جديد';

  @override
  String get planTitle => 'خطتك';

  @override
  String get startDate => 'تاريخ البداية';

  @override
  String estimate(int n) {
    return 'بقي نحو $n أسابيع بهذا الإيقاع';
  }

  @override
  String memorizedCount(int n) {
    return '$n صفحة محفوظة';
  }

  @override
  String newCount(int n) {
    return '$n صفحة جديدة للحفظ';
  }

  @override
  String get editPlan => 'تعديل الخطة';

  @override
  String get phasesTitle => 'كيف تسير الخطة';

  @override
  String get phase0Desc => 'الأسبوع الأول: سمّع كل محفوظك غيبًا ولوّن كل صفحة.';

  @override
  String get phase1Desc => 'استرجع الأصفر أولًا، فهو يعود سريعًا.';

  @override
  String get phase2Desc => 'ثم الأحمر، وعامله معاملة الحفظ الجديد.';

  @override
  String get phase3Desc => 'ثم الحفظ الجديد، صفحة كل يوم موصولة بمحفوظك.';

  @override
  String get methodTitle => 'الطريقة';

  @override
  String get method9 =>
      '9 ثم 30: 3 استماعات، 3 قراءات، 3 تسميعات غيبًا، ثم 7 بعد الظهر والعصر والمغرب، ومرة في الوتر.';

  @override
  String get methodReview =>
      'المراجعة الصغرى: آخر 20 صفحة كل يوم ولا تُترك أبدًا. المراجعة الكبرى: جزءان يوميًّا بالتناوب.';

  @override
  String get methodWeekly =>
      'اليوم السابع: سمّع صفحات الأسبوع غيبًا بلا مصحف، ثم حدّث الألوان.';

  @override
  String get perDay => 'في اليوم';

  @override
  String get yellowPerDay => 'صفحات صفراء';

  @override
  String get redPerDay => 'صفحات حمراء';

  @override
  String get newPerDay => 'صفحات جديدة';

  @override
  String get setupTitle => 'إعداد خطتك';

  @override
  String get step1 => 'ما السور التي تحفظها؟';

  @override
  String get step1Hint =>
      'اختر كل ما تحفظه ولو ضعيفًا، وستفرزه في الأسبوع الأول.';

  @override
  String get step2 => 'ماذا تريد أن تحفظ بعد ذلك؟';

  @override
  String get step2Hint =>
      'اختر السور التي تريد حفظها، وسيتبع التطبيق ترتيب المصحف.';

  @override
  String get step3 => 'متى تبدأ؟';

  @override
  String get presetTitle => 'بداية سريعة';

  @override
  String get presetMine =>
      'من يس إلى ص ومن الفتح إلى الناس، ثم حفظ الزمر إلى محمد';

  @override
  String get presetJuz30 => 'جزء عمّ محفوظ، ثم حفظ جزء تبارك';

  @override
  String selectedPages(int n) {
    return '$n صفحة مختارة';
  }

  @override
  String get searchSurah => 'ابحث عن سورة';

  @override
  String get startPlan => 'ابدأ خطتي';

  @override
  String get playPage => 'تشغيل الصفحة';

  @override
  String get stop => 'إيقاف';

  @override
  String get reciter => 'القارئ';

  @override
  String get repeat => 'تكرار كل آية';

  @override
  String get loadError => 'تعذّر تحميل الصفحة. تحقّق من الاتصال.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get sourceNote =>
      'النص: تنزيل (الرسم العثماني) عبر alquran.cloud · الصوت: islamic.network';

  @override
  String get remindersTitle => 'التذكيرات اليومية';

  @override
  String get remindersHint => 'تذكيرات لطيفة لكل خطوة من يومك.';

  @override
  String get remindersWeb =>
      'التذكيرات تعمل في تطبيق الهاتف (أندرويد وآيفون)، لا في نسخة الويب.';

  @override
  String get remFajr => 'بعد الفجر: استماع وقراءة وتسميع (9)';

  @override
  String get remDhuhr => 'بعد الظهر: 7 تكرارات';

  @override
  String get remAsr => 'بعد العصر: 7 تكرارات';

  @override
  String get remMaghrib => 'بعد المغرب: 7 تكرارات';

  @override
  String get remNight => 'قبل النوم: المراجعة الصغرى والوتر';

  @override
  String get remBody => 'افتح الترتيل لتسجّلها.';

  @override
  String get notifPermission =>
      'اسمح بالإشعارات في إعدادات هاتفك لتصلك التذكيرات.';

  @override
  String get aboutTitle => 'حول التطبيق';

  @override
  String get fontsNote =>
      'الخطوط: Amiri Quran وIBM Plex Sans Arabic (رخصة SIL المفتوحة).';

  @override
  String get notConfiguredTitle => 'اقترب الجاهز';

  @override
  String get notConfiguredBody =>
      'الحسابات غير موصولة بعد. أضف إعدادات Firebase في lib/firebase_options.dart (انظر SETUP.md)، ثم أعد تشغيل التطبيق.';
}
