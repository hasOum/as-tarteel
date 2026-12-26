// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'محراب';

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
  String get today => 'اليوم';

  @override
  String get pages => 'الصفحات';

  @override
  String get schedule => 'الجدول';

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
  String get riwayah => 'الرواية';

  @override
  String get hafs => 'حفص عن عاصم';

  @override
  String get hafsHint => 'الرواية الأكثر انتشارًا في العالم.';

  @override
  String get warsh => 'ورش عن نافع';

  @override
  String get warshHint => 'يُقرأ بها في المغرب والمغرب العربي وغرب إفريقيا.';

  @override
  String get qalun => 'قالون عن نافع';

  @override
  String get qalunHint => 'يُقرأ بها في ليبيا وتونس وبعض موريتانيا.';

  @override
  String get setupTitle => 'إعداد خطتك';

  @override
  String get stepRiwayah => 'بأي رواية تقرأ؟';

  @override
  String get stepReview => 'ماذا تحفظ من قبل؟';

  @override
  String get stepReviewHint =>
      'تدخل هذه الصفحات في مراجعتك اليومية. اتركها فارغة إن كنت تبدأ من الصفر.';

  @override
  String get stepNew => 'ماذا تريد أن تحفظ؟';

  @override
  String get stepNewHint =>
      'اختر السور التي تريد حفظها. السور المحفوظة تظهر باهتة.';

  @override
  String get stepPace => 'إيقاعك';

  @override
  String get orderTitle => 'ترتيب الحفظ';

  @override
  String get orderStart => 'ترتيب المصحف';

  @override
  String get orderEnd => 'من آخر المصحف (الناس أولًا)';

  @override
  String get presetJuz30 => 'جزء عمّ';

  @override
  String get presetJuz29 => 'جزء تبارك';

  @override
  String get presetJuz28 => 'الجزء 28';

  @override
  String get presetBaqarah => 'البقرة';

  @override
  String get presetAll => 'القرآن كاملًا';

  @override
  String get clearAll => 'مسح';

  @override
  String get searchSurah => 'ابحث عن سورة';

  @override
  String selectedPages(int n) {
    return '$n صفحة';
  }

  @override
  String get startDate => 'تاريخ البداية';

  @override
  String get newPerDay => 'صفحات جديدة في اليوم';

  @override
  String get reviewPerDay => 'صفحات المراجعة في اليوم';

  @override
  String get reviewPerDayHint => '20 صفحة ≈ جزء';

  @override
  String get daysPerWeek => 'أيام الحفظ في الأسبوع';

  @override
  String get daysPerWeekHint => 'باقي الأيام للمراجعة الأسبوعية.';

  @override
  String finishOn(int n, String date) {
    return '$n يومًا · آخر صفحة جديدة يوم $date';
  }

  @override
  String get reviewOnly => 'مراجعة فقط: لا صفحات جديدة للحفظ.';

  @override
  String get startPlan => 'ابدأ خطتي';

  @override
  String get needSomething => 'اختر صفحات للمراجعة أو للحفظ.';

  @override
  String get kindTest => 'الاختبار والفرز';

  @override
  String get kindRetest => 'إعادة الاختبار';

  @override
  String get kindHifz => 'حفظ';

  @override
  String get kindWeekly => 'مراجعة أسبوعية';

  @override
  String get kindReview => 'مراجعة';

  @override
  String get statusDone => 'تمّ';

  @override
  String get statusPartial => 'تمّ جزئيًّا';

  @override
  String get statusToday => 'اليوم';

  @override
  String get statusUpcoming => 'قادم';

  @override
  String weekN(int n) {
    return 'الأسبوع $n';
  }

  @override
  String dayN(int n) {
    return 'اليوم $n';
  }

  @override
  String tasksDone(int done, int total) {
    return '$done من $total تمّت';
  }

  @override
  String beforeStart(String date) {
    return 'تبدأ خطتك يوم $date.';
  }

  @override
  String get allDone => 'أتممت كل مهام اليوم، ما شاء الله.';

  @override
  String get newToday => 'حفظ اليوم';

  @override
  String get testTask => 'سمّع صفحات اليوم غيبًا ولوّن كل صفحة';

  @override
  String testPagesRange(int from, int to) {
    return 'الصفحات $from–$to';
  }

  @override
  String get retestTask => 'أعد اختبار الصفحات المشكوك فيها وثبّت ألوانها';

  @override
  String get weeklyTask => 'سمّع صفحات الأسبوع الجديدة غيبًا بلا مصحف';

  @override
  String get minorReview => 'المراجعة الصغرى';

  @override
  String get minorHint => 'آخر صفحاتك، كل يوم';

  @override
  String get majorReview => 'المراجعة الكبرى';

  @override
  String get majorHint => 'كل محفوظك بالتناوب';

  @override
  String get openPages => 'لوّن الصفحات';

  @override
  String get markMemorized => 'تمّ حفظها';

  @override
  String get memorized => 'حُفظت ✓';

  @override
  String get strengthen => 'تثبيت صفحة ضعيفة';

  @override
  String get strengthenHint =>
      'اختياري: صفحاتك الصفراء والحمراء بعدد تكراراتك.';

  @override
  String get otherPage => 'صفحة أخرى';

  @override
  String pageN(int n) {
    return 'صفحة $n';
  }

  @override
  String pagesRange(int from, int to, int count) {
    return 'الصفحات $from–$to ($count)';
  }

  @override
  String juzN(int n) {
    return 'الجزء $n';
  }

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
  String get inWitr => 'مرة في الوتر';

  @override
  String get witrSub => 'للتثبيت قبل النوم';

  @override
  String remaining(int n) {
    return 'بقي $n موزّعة على الصلوات';
  }

  @override
  String get streakTitle => 'المداومة';

  @override
  String get daysInARow => 'يومًا متتاليًا';

  @override
  String get streakHint => 'يُحسب اليوم إذا أتممت كل مهامه.';

  @override
  String progressDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تمّ $n يومًا',
      few: 'تمّت $n أيام',
      two: 'تمّ يومان',
      one: 'تمّ يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String get editPlan => 'تعديل الخطة';

  @override
  String get newShort => 'حفظ';

  @override
  String get minorShort => 'صغرى';

  @override
  String get majorShort => 'كبرى';

  @override
  String pageShort(int n) {
    return 'ص $n';
  }

  @override
  String pagesShort(int from, int to) {
    return 'ص $from–$to';
  }

  @override
  String get close => 'إغلاق';

  @override
  String get statusTitle => 'صفحاتك';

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
  String get filterPlan => 'خطتي';

  @override
  String get filterReview => 'المراجعة';

  @override
  String get filterNew => 'للحفظ';

  @override
  String get filterAll => 'الكل';

  @override
  String get pagesHint =>
      'اسحب الصفحة يمينًا للأخضر، ويسارًا للأحمر، أو اضغط مطوّلًا للأصفر. اضغط عليها لكتابة الملاحظات. الإطار الذهبي: صفحات للحفظ.';

  @override
  String get mistakes => 'الأخطاء والمتشابهات';

  @override
  String get mistakesHint => 'مثلًا: الآية 12، أخلط بين خاتمتين متشابهتين';

  @override
  String get markDone => 'محفوظة / مسترجعة';

  @override
  String get markDoneSub => 'تُحسب بعدها من محفوظك';

  @override
  String get clearColor => 'مسح اللون';

  @override
  String get openInMushaf => 'افتحها في المصحف';

  @override
  String get toMemorize => 'للحفظ';

  @override
  String get playPage => 'تشغيل الصفحة';

  @override
  String get playSurah => 'تشغيل السورة';

  @override
  String get stop => 'إيقاف';

  @override
  String get reciter => 'القارئ';

  @override
  String get repeat => 'تكرار';

  @override
  String get surahAudioNote => 'الصوت في هذه الرواية يشغّل السورة كاملة.';

  @override
  String get sourceNote =>
      'النص والخطوط: مجمع الملك فهد لطباعة المصحف الشريف (حفص وورش وقالون). الصوت: islamic.network (حفص)، mp3quran.net (ورش وقالون).';

  @override
  String get remindersTitle => 'التذكيرات اليومية';

  @override
  String get remindersHint => 'تذكيرات لطيفة لكل خطوة من يومك.';

  @override
  String get remindersWeb =>
      'التذكيرات تعمل في تطبيق الهاتف (أندرويد وآيفون)، لا في نسخة الويب.';

  @override
  String get remFajr => 'بعد الفجر: استماع وقراءة وتسميع';

  @override
  String get remDhuhr => 'بعد الظهر: كرّر صفحة اليوم';

  @override
  String get remAsr => 'بعد العصر: كرّر صفحة اليوم';

  @override
  String get remMaghrib => 'بعد المغرب: كرّر صفحة اليوم';

  @override
  String get remNight => 'قبل النوم: المراجعة الصغرى والوتر';

  @override
  String get remBody => 'افتح محراب لتسجّلها.';

  @override
  String get notifPermission =>
      'اسمح بالإشعارات في إعدادات هاتفك لتصلك التذكيرات.';

  @override
  String get aboutTitle => 'حول التطبيق';

  @override
  String get fontsNote =>
      'خط الواجهة: IBM Plex Sans Arabic (رخصة SIL المفتوحة).';

  @override
  String get notConfiguredTitle => 'اقترب الجاهز';

  @override
  String get notConfiguredBody =>
      'الحسابات غير موصولة بعد. أضف إعدادات Firebase في lib/firebase_options.dart (انظر SETUP.md)، ثم أعد تشغيل التطبيق.';

  @override
  String get murajaah => 'المراجعة';

  @override
  String get hifzPlan => 'خطة الحفظ';

  @override
  String get editReview => 'تعديل مراجعتي';

  @override
  String get editHifz => 'تعديل ما أحفظ';

  @override
  String reviewCount(int n) {
    return '$n صفحة في مراجعتك';
  }

  @override
  String reviewCycle(int x, int d) {
    String _temp0 = intl.Intl.pluralLogic(
      d,
      locale: localeName,
      other: 'كل $d يومًا',
      few: 'كل $d أيام',
      two: 'كل يومين',
      one: 'كل يوم',
    );
    return '$x صفحة يوميًّا · مراجعة كاملة $_temp0';
  }

  @override
  String get next7 => 'الأيام السبعة القادمة';

  @override
  String hifzInfo(int n, int k, int d) {
    String _temp0 = intl.Intl.pluralLogic(
      d,
      locale: localeName,
      other: '$d أيام',
      few: '$d أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$n صفحة للحفظ · $k في اليوم · $_temp0 في الأسبوع';
  }

  @override
  String finishDate(String date) {
    return 'آخر صفحة جديدة: $date';
  }

  @override
  String get tajweedMushaf => 'ألوان التجويد';

  @override
  String get tajweedLegend => 'ألوان التجويد';

  @override
  String get tajweedSource =>
      'أحكام التجويد: quran-tajweed لـ cpfair (رخصة CC BY 4.0) على نص تنزيل العثماني. لرواية حفص فقط.';

  @override
  String get tjGhunnah => 'غنّة (حركتان)';

  @override
  String get tjIkhfa => 'إخفاء';

  @override
  String get tjIkhfaShafawi => 'إخفاء شفوي';

  @override
  String get tjIdghamGhunnah => 'إدغام بغنّة';

  @override
  String get tjIdghamNoGhunnah => 'إدغام بغير غنّة';

  @override
  String get tjIdghamShafawi => 'إدغام شفوي';

  @override
  String get tjIdghamOther => 'إدغام متجانسين / متقاربين';

  @override
  String get tjIqlab => 'إقلاب';

  @override
  String get tjQalqalah => 'قلقلة';

  @override
  String get tjMadd2 => 'مدّ طبيعي (2)';

  @override
  String get tjMadd246 => 'مدّ عارض / لين (2، 4، 6)';

  @override
  String get tjMadd45 => 'مدّ متصل / منفصل (4، 5)';

  @override
  String get tjMadd6 => 'مدّ لازم (6)';

  @override
  String get tjSilent => 'حروف لا تُنطق، همزة الوصل، اللام الشمسية';

  @override
  String get remindersTest => 'أرسل تذكيرًا تجريبيًّا الآن';

  @override
  String get remindersTestBody => 'التذكيرات تعمل على هذا الهاتف.';

  @override
  String remindersScheduled(int n) {
    return '$n تذكيرات مجدولة على هذا الهاتف';
  }

  @override
  String get remindersBattery =>
      'على سامسونج: الإعدادات ← التطبيقات ← محراب ← البطارية ← غير مقيّد، حتى لا تُحجب التذكيرات.';

  @override
  String get riwayahChangeHint =>
      'تحتفظ خطتك بأرقام الصفحات، وتُحفظ الألوان والملاحظات منفصلة لكل رواية.';

  @override
  String get unitSurah => 'سورة';

  @override
  String get unitJuz => 'جزء';

  @override
  String get unitHizb => 'حزب';

  @override
  String get unitPages => 'صفحات';

  @override
  String hizbN(int n) {
    return 'الحزب $n';
  }

  @override
  String get nothingChosen => 'لم تختر شيئًا بعد';

  @override
  String get fromPage => 'من صفحة';

  @override
  String get toPage => 'إلى صفحة';

  @override
  String get add => 'إضافة';

  @override
  String pagesN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n صفحة',
      few: '$n صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get halfJuz => 'نصف جزء (10 صفحات)';

  @override
  String get oneJuz => 'جزء (20 صفحة)';

  @override
  String get twoJuz => 'جزءان (40 صفحة)';

  @override
  String get threeJuz => '3 أجزاء (60 صفحة)';

  @override
  String get oneHizb => 'حزب (10 صفحات)';

  @override
  String get twoHizb => 'حزبان (20 صفحة)';

  @override
  String get fourHizb => '4 أحزاب (40 صفحة)';

  @override
  String get introTitle => 'مرحبًا بك في محراب';

  @override
  String get introBody =>
      'يساعدك هذا التطبيق على حفظ القرآن وتثبيت محفوظك، قليلًا كل يوم. تعدّه مرة واحدة، ثم يخبرك كل يوم بما تفعل:';

  @override
  String get introReview =>
      'المراجعة: ما تحفظه من قبل، تراجعه بالتناوب حتى لا تنساه.';

  @override
  String get introHifz => 'الحفظ: ما تريد حفظه، صفحات قليلة كل أسبوع.';

  @override
  String get introToday =>
      'اليوم: ما عليك فعله اليوم بالضبط، وتؤشّر عليه حين تتمّه.';

  @override
  String get introSchedule => 'الجدول: كل أيام خطتك، بما أتممت وما هو قادم.';

  @override
  String get introPages =>
      'الصفحات: لوّن كل صفحة بالأخضر أو الأصفر أو الأحمر لترى المتين منها والضعيف.';

  @override
  String get introMushaf => 'المصحف: اقرأ واستمع، مع ألوان التجويد لرواية حفص.';

  @override
  String get letsStart => 'لنبدأ';

  @override
  String get planInWords => 'خطتك بكلمات بسيطة';

  @override
  String get wordsTestWeek =>
      'في الأسبوع الأول تسمّع محفوظك غيبًا وتلوّن كل صفحة بالأخضر أو الأصفر أو الأحمر.';

  @override
  String wordsHifz(int n, String portion, String order) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n صفحة جديدة',
      few: '$n صفحات جديدة',
      two: 'صفحتين جديدتين',
      one: 'صفحة جديدة',
    );
    return 'في أيام الحفظ تحفظ $_temp0 من $portion، $order.';
  }

  @override
  String get orderStartShort => 'بترتيب المصحف';

  @override
  String get orderEndShort => 'بدءًا من الآخر';

  @override
  String get words930 =>
      'لكل صفحة جديدة: 3 استماعات، و3 قراءات، و3 تسميعات غيبًا، ثم 7 تكرارات بعد الظهر والعصر والمغرب: 30 في المجموع.';

  @override
  String wordsMinor(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n صفحة',
      few: '$n صفحات',
    );
    return 'وكل يوم تراجع آخر $_temp0 حفظتها (المراجعة الصغرى).';
  }

  @override
  String wordsMajor(int n, String portion, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n صفحة',
      few: '$n صفحات',
      two: 'صفحتين',
      one: 'صفحة واحدة',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'كل $days يومًا',
      few: 'كل $days أيام',
      two: 'كل يومين',
      one: 'كل يوم',
    );
    return 'وكل يوم تراجع $_temp0 من محفوظك ($portion) (المراجعة الكبرى): فتمرّ عليه كله $_temp1.';
  }

  @override
  String wordsWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n أيام في الأسبوع',
      two: 'يومان في الأسبوع',
      one: 'يوم واحد في الأسبوع',
    );
    return '$_temp0 بلا حفظ جديد: تسمّع فيه صفحات الأسبوع غيبًا.';
  }

  @override
  String wordsFinish(String date) {
    return 'تُتمّ الحفظ يوم $date.';
  }

  @override
  String get wordsTrack =>
      'أشّر كل يوم على ما أتممت. وإن تركت يومًا، تتقدّم الخطة من تلقاء نفسها.';

  @override
  String get myReview => 'مراجعتي';

  @override
  String get myHifz => 'حفظي';

  @override
  String get noReviewYet => 'لم تحدّد ما تراجعه بعد.';

  @override
  String get noHifzYet => 'لم تحدّد ما تحفظه بعد.';

  @override
  String get howItWorks => 'كيف يعمل التطبيق';

  @override
  String get helpIntro =>
      'ينظّم لك محراب أمرين: المراجعة (تثبيت ما تحفظه) والحفظ (حفظ صفحات جديدة). تختارهما مرة واحدة، ثم يُريك التطبيق كل يوم ما تفعل، وتؤشّر عليه حين تتمّه.';

  @override
  String get help1Title => '1. خطتك';

  @override
  String get help1Body =>
      'اختر روايتك (حفص أو ورش أو قالون)، وما تحفظه من قبل (المراجعة)، وما تريد حفظه (الحفظ). يمكنك الاختيار بالسورة أو الجزء أو الحزب أو بنطاق الصفحات، ثم اختر إيقاعك: كم تحفظ في اليوم (من نصف صفحة)، وفي أي أيام الأسبوع، وكم مرة تكرّر الصفحة. تغيّرها متى شئت بأزرار التعديل في صفحة اليوم: تبقى الأيام الماضية كما هي، ويبدأ الإيقاع الجديد من اليوم.';

  @override
  String get help2Title => '2. اليوم';

  @override
  String get help2Body =>
      'تُظهر صفحة اليوم مهام يومك: الصفحة الجديدة للحفظ، والمراجعة الصغرى، والمراجعة الكبرى. أشّر على كل مهمة حين تتمّها. الشريط في الأعلى يُظهر ما أتممت من يومك. وتضيف المراجعة المقترحة صفحات حين يحين دورها: الحمراء بعد يوم، والصفراء بعد 3 أيام، والخضراء بعد 7 أيام. ولإبقاء البطاقات التي تستعملها أكثر في الأعلى، اضغط على الدبوس أعلى الصفحة.';

  @override
  String get help3Title => '3. كيف تحفظ الصفحة';

  @override
  String get help3Body =>
      'أنت تختار كم مرة تكرّر كل صفحة جديدة. الطريقة المقترحة هي 9 ثم 30: استمع 3 مرات، واقرأها 3 مرات من المصحف، وسمّعها 3 مرات غيبًا (هذه 9). ثم كرّرها 7 مرات بعد الظهر و7 بعد العصر و7 بعد المغرب (30 في المجموع)، ومرة في الوتر. اضغط على الدوائر وأزرار + كلما تقدّمت. ويمكنك الاكتفاء بالتسع الأولى، أو اختيار أعدادك، أو ترك العدّ: اضغط على «تعديل ما أحفظ».';

  @override
  String get help4Title => '4. المراجعة الصغرى والكبرى';

  @override
  String get help4Body =>
      'المراجعة الصغرى: آخر ما حفظت (20 صفحة، أو العدد الذي تختاره)، كل يوم، حتى يثبت الحفظ الجديد. المراجعة الكبرى: باقي محفوظك، قدر ثابت كل يوم بالتناوب، حتى لا يُنسى شيء.';

  @override
  String get help5Title => '5. الجدول';

  @override
  String get help5Body =>
      'كل أيام خطتك بمهامها: لون التطبيق = تمّ، ودرجته الفاتحة = تمّ جزئيًّا، الرمادي = لا شيء مسجّل. إن تركت يومًا فلا شيء عليك إصلاحه: يعود ما بقي إلى اليوم وتتقدّم الخطة من تلقاء نفسها. وإن أتممت شيئًا ونسيت أن تؤشّر عليه، فاضغط على ذلك اليوم وأشّر عليه. يومك الأول هو يوم أول مهمة تؤشّر عليها.';

  @override
  String get help6Title => '6. ألوان الصفحات';

  @override
  String get help6Body =>
      'لوّن كل صفحة: أخضر إن قرأتها بطلاقة، وأصفر إن تردّدت، وأحمر إن نسيت أكثرها. اسحب الصفحة يمينًا للأخضر، ويسارًا للأحمر، أو اضغط مطوّلًا للأصفر. ولتلوين صفحات كثيرة معًا، اضغط «تحديد صفحات» أو المربّع بجانب الجزء. وزر التراجع يلغي آخر تغيير. اضغط على الصفحة لتكتب أخطاءك والمتشابهات. ويمكنك إملاء ملاحظاتك بزر الميكروفون. ويُريك سجل المراجعة متى راجعت كل صفحة والألوان التي أعطيتها لها.';

  @override
  String get help7Title => '7. المصحف';

  @override
  String get help7Body =>
      'اقرأ أي صفحة بروايتك واستمع. حفص: اضغط على آية لتسمعها، مع التكرار من ×1 إلى ×10، وشغّل ألوان التجويد (زر الألوان يشرحها). ورش وقالون: تُشغَّل السورة كاملة. صوت قالون ما زال قيد التحقق: إن سمعت خطأ، فاضغط «أبلغ عن مشكلة في الصوت». اضغط مطوّلًا على آية لتضع عليها علامة، أو اضغط على العلامة في الأعلى للصفحة كلها.';

  @override
  String get help8Title => '8. التذكيرات';

  @override
  String get help8Body =>
      'في تطبيق أندرويد تصلك التذكيرات بعد كل صلاة في الأوقات التي تحدّدها في الإعدادات. على الآيفون (نسخة الويب): ادخل الإعدادات وأضف كل تذكير إلى تقويم الآيفون.';

  @override
  String get calendarTitle => 'أضف التذكيرات إلى تقويم الآيفون';

  @override
  String get calendarHint =>
      'على الآيفون لا تستطيع صفحات الويب إرسال الإشعارات. اضغط على تذكير بالأسفل ثم «إضافة الكل»: يصير تنبيهًا يوميًّا في تقويمك. تُقرَّب الأوقات إلى 5 دقائق.';

  @override
  String get worship => 'العبادات';

  @override
  String get wGroupPrayers => 'الصلوات';

  @override
  String get wGroupSunnah => 'السنن والنوافل';

  @override
  String get wGroupFasting => 'الصيام';

  @override
  String get wGroupAdhkar => 'الأذكار';

  @override
  String get wGroupQuran => 'القرآن الكريم';

  @override
  String get wGroupCustom => 'أخرى';

  @override
  String get wFajr => 'الفجر';

  @override
  String get wDhuhr => 'الظهر';

  @override
  String get wAsr => 'العصر';

  @override
  String get wMaghrib => 'المغرب';

  @override
  String get wIsha => 'العشاء';

  @override
  String get wDuha => 'صلاة الضحى';

  @override
  String get wQiyam => 'قيام الليل';

  @override
  String get wWitr => 'صلاة الوتر';

  @override
  String get wFast => 'صمتُ اليوم';

  @override
  String get wAdhkarMorning => 'أذكار الصباح';

  @override
  String get wAdhkarEvening => 'أذكار المساء';

  @override
  String get wAdhkarSleep => 'أذكار النوم';

  @override
  String get wAdhkarAfterPrayer => 'الأذكار بعد الصلوات';

  @override
  String get wQuranReading => 'قراءة القرآن';

  @override
  String get wCharity => 'الصدقة';

  @override
  String get wChoose => 'اختر ما تتابعه';

  @override
  String get wChooseHint =>
      'فعّل ما تريد أن تؤشّر عليه كل يوم، وأضف عباداتك الخاصة في الأسفل. يبقى ما أشّرت عليه سابقًا محفوظًا.';

  @override
  String get wAddOwn => 'أضف عبادة';

  @override
  String get wRename => 'إعادة التسمية';

  @override
  String wDeleteConfirm(String name) {
    return 'هل تحذف «$name» من قائمتك؟';
  }

  @override
  String get wNothing => 'لا تتابع شيئًا بعد. اختر ما تؤشّر عليه كل يوم.';

  @override
  String get wAllDone => 'أتممت كل شيء اليوم، الحمد لله.';

  @override
  String get wPastDay => 'تؤشّر على يوم مضى.';

  @override
  String get wBackToToday => 'العودة إلى اليوم';

  @override
  String get help9Title => '9. العبادات';

  @override
  String get help9Body =>
      'في تبويب العبادات، أشّر كل يوم على صلواتك وأذكارك ووِرد القرآن والسنن والضحى والصيام وعباداتك الخاصة. اضغط على يوم من الأسبوع لتستدرك ما فاتك. اعرض أوقات الصلاة بموقعك، وأوقف تتبع الصلاة أثناء العذر الشرعي، واختر كيف يُحسب كل قسم. وفي الإحصائيات ترى مداومتك وتقدّمك. و«دفتر أدعيتي» مكان خاص تكتب فيه أدعيتك وتسجّل متى استُجيبت.';

  @override
  String get wGroupDaily => 'عبادات يومية';

  @override
  String get wQuranReadingSub => 'وِردك اليومي من القرآن الكريم';

  @override
  String get wSunnahFajr => 'سنة الفجر';

  @override
  String get wSunnahFajrSub => 'ركعتان قبل صلاة الفجر';

  @override
  String get wSunnahDhuhrBefore => 'سنة الظهر القبلية';

  @override
  String get wSunnahDhuhrBeforeSub => '4 ركعات قبل صلاة الظهر';

  @override
  String get wSunnahDhuhrAfter => 'سنة الظهر البعدية';

  @override
  String get wSunnahDhuhrAfterSub => 'ركعتان بعد صلاة الظهر';

  @override
  String get wSunnahMaghrib => 'سنة المغرب';

  @override
  String get wSunnahMaghribSub => 'ركعتان بعد صلاة المغرب';

  @override
  String get wSunnahIsha => 'سنة العشاء';

  @override
  String get wSunnahIshaSub => 'ركعتان بعد صلاة العشاء';

  @override
  String get wQiyamSub => 'من بعد صلاة العشاء حتى طلوع الفجر';

  @override
  String get wWitrSub => 'ركعة أو ثلاث أو خمس أو سبع أو إحدى عشرة';

  @override
  String get wDuhaSub => 'من ركعتين إلى 8 ركعات بعد شروق الشمس';

  @override
  String get wFastMonday => 'صيام يوم الاثنين';

  @override
  String get wFastThursday => 'صيام يوم الخميس';

  @override
  String get wFastWhite => 'صيام الأيام البيض';

  @override
  String get wFastVoluntary => 'صيام تطوّع';

  @override
  String get wOwnHint => 'مثال: صلة الرحم';

  @override
  String get wTracking => 'المتابعة';

  @override
  String get wStats => 'الإحصائيات';

  @override
  String get hijriMonths =>
      'محرم,صفر,ربيع الأول,ربيع الآخر,جمادى الأولى,جمادى الآخرة,رجب,شعبان,رمضان,شوال,ذو القعدة,ذو الحجة';

  @override
  String get wPrevWeek => 'الأسبوع السابق';

  @override
  String get wNextWeek => 'الأسبوع التالي';

  @override
  String get wShowTimes => 'اعرض أوقات الصلاة';

  @override
  String get wLocationFailed =>
      'تعذّر تحديد موقعك. اسمح للتطبيق باستعمال الموقع ثم حاول مجددًا.';

  @override
  String get wPrayerTimes => 'أوقات الصلاة';

  @override
  String get wPrayerTimesHint =>
      'تُحسب على هاتفك من موقعك التقريبي (نحو 1 كم).';

  @override
  String get wUpdateLocation => 'حدّث موقعي';

  @override
  String get wMethod => 'طريقة الحساب';

  @override
  String get wHanafiAsr => 'العصر على المذهب الحنفي (وقت متأخر)';

  @override
  String get wHideTimes => 'لا تعرض أوقات الصلاة';

  @override
  String get wHowCounted => 'كيف يُحسب إنجاز اليوم؟';

  @override
  String get wWeightsHint =>
      'نصيب كل قسم من اليوم. الأقسام التي لا تتابعها لا تُحسب، والصيام يُحسب فقط يومي الاثنين والخميس والأيام البيض (أو إذا صمت).';

  @override
  String get wEdit => 'تعديل';

  @override
  String get wReset => 'إعادة الضبط';

  @override
  String get wExcuse => 'العذر الشرعي';

  @override
  String get wExcuseSub => 'إيقاف مؤقت لتتبع الصلاة والنوافل والصيام';

  @override
  String wExcuseSince(String date) {
    return 'منذ $date';
  }

  @override
  String get wExcused => 'عذر شرعي';

  @override
  String get wStatsNote =>
      'هذه الإحصائيات تعكس ما سجّلته في التطبيق فقط. الأيام التي لم تسجّل فيها شيئًا لا تدخل في المعدل.';

  @override
  String get wAverage => 'المعدل العام';

  @override
  String get wAverageSub => 'نسبة الإنجاز اليومي، آخر 30 يومًا';

  @override
  String get wBestStreak => 'أفضل مداومة';

  @override
  String get wBestStreakSub => 'أيام متتالية أدّيت فيها الصلوات الخمس';

  @override
  String get wCurrentStreak => 'المداومة الحالية';

  @override
  String get wCurrentStreakSub => 'أيام متتالية أدّيت فيها الصلوات الخمس';

  @override
  String get wSectionStreaks => 'المداومة حسب القسم';

  @override
  String get wSectionStreaksSub =>
      'عدد الأيام المتتالية التي أتممت فيها كل قسم';

  @override
  String get wCurrent => 'الحالية';

  @override
  String get wBest => 'الأفضل';

  @override
  String get wBestDay => 'أفضل يوم';

  @override
  String wBestDaySub(int pct) {
    return 'بمعدل $pct%';
  }

  @override
  String get wVsLastWeek => 'مقارنة بالأسبوع الماضي';

  @override
  String get wDailyTrend => 'مسار الإنجاز اليومي';

  @override
  String get wDailyTrendSub => 'آخر 14 يومًا';

  @override
  String get wEachPrayer => 'نسبة إتمام كل صلاة';

  @override
  String get wLast7 => 'نسبة الأيام من آخر 7 أيام';

  @override
  String get wFastShareSub => 'أيام الصيام المسنونة التي صمتها، آخر 30 يومًا';

  @override
  String get wPrayerGrid => 'الصلاة، آخر أسبوعين';

  @override
  String get wPrayerGridSub => 'كل دائرة يوم، ولونها عدد الصلوات التي أدّيتها.';

  @override
  String get wNotRecorded => 'لم يُسجَّل';

  @override
  String get wNoData => 'لم تسجّل شيئًا بعد';

  @override
  String wDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم',
      many: '$n يومًا',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String get appearance => 'فاتح أو داكن';

  @override
  String get themeAuto => 'تلقائي';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get textSize => 'حجم الخط';

  @override
  String get sizeSmall => 'صغير';

  @override
  String get sizeNormal => 'عادي';

  @override
  String get sizeLarge => 'كبير';

  @override
  String get sizeLarger => 'أكبر';

  @override
  String get sizeLargest => 'الأكبر';

  @override
  String get boldText => 'خط عريض';

  @override
  String get quranTextSize => 'حجم خط المصحف';

  @override
  String placeSaved(String name) {
    return 'تم ضبط مواقيت الصلاة لـ$name';
  }

  @override
  String get myLocation => 'موقعي';

  @override
  String get locationFailed =>
      'موقعك غير متاح. اسمح لمحراب بالوصول إلى الموقع، أو اختر مدينتك من القائمة.';

  @override
  String get prayerPlace => 'مكان الصلاة';

  @override
  String get useMyLocation => 'استعمل موقعي';

  @override
  String get searchCity => 'ابحث عن مدينة';

  @override
  String get prayerTimesTitle => 'مواقيت الصلاة';

  @override
  String get prayerTimesHint =>
      'تظهر في الصفحة الرئيسية، مع تنبيهات إن شئت. موقعك يبقى على هذا الهاتف.';

  @override
  String get notSet => 'غير محدد';

  @override
  String get prayerMethod => 'طريقة الحساب';

  @override
  String get hanafiAsr => 'العصر المتأخر (الحنفي)';

  @override
  String get prayerAlerts => 'تنبيه عند كل صلاة';

  @override
  String get prayerAlertsHint => 'إشعار عند دخول وقت الصلاة.';

  @override
  String get followPrayers => 'تذكيرات الحفظ بعد الصلاة';

  @override
  String followPrayersHint(int n) {
    return 'تأتي تذكيرات الفجر والظهر والعصر والمغرب بعد الصلاة بـ$n دقيقة كل يوم.';
  }

  @override
  String minutesN(int n) {
    return '$n د';
  }

  @override
  String get prayerAlertsWeb =>
      'تنبيهات الصلاة تحتاج تطبيق أندرويد. على الآيفون تظهر المواقيت في الصفحة الرئيسية.';

  @override
  String get prayerTimesNote =>
      'مواقيت محسوبة. قارنها بمسجدك واختر طريقة حساب أخرى إن لزم.';

  @override
  String get remAdhkarMorning => 'أذكار الصباح';

  @override
  String get remAdhkarEvening => 'أذكار المساء';

  @override
  String get remWird => 'وِردك اليومي';

  @override
  String get remBodyAdhkar => 'افتح محراب لتؤشّر عليها.';

  @override
  String get remBodyWird => 'اقرأ وِردك اليومي وأشّر عليه في محراب.';

  @override
  String prayerAlertTitle(String name) {
    return 'حان وقت $name';
  }

  @override
  String get prayerAlertBody => 'أشّر عليها في محراب بعد أن تصلّي.';

  @override
  String get widgetTitle => 'محراب · اليوم';

  @override
  String get widgetNoTasks => 'لا شيء مقرّر اليوم';

  @override
  String widgetWorship(int done, int total) {
    return 'العبادات: $done من $total';
  }

  @override
  String get widgetOpenApp => 'افتح التطبيق لترى اليوم';

  @override
  String get weeklySummary => 'ملخص الأسبوع';

  @override
  String get sameAsLastWeek => 'مثل هذا اليوم من الأسبوع الماضي';

  @override
  String moreThanLastWeek(String diff) {
    return '$diff عن هذا اليوم من الأسبوع الماضي';
  }

  @override
  String lessThanLastWeek(String diff) {
    return '$diff عن هذا اليوم من الأسبوع الماضي';
  }

  @override
  String get statMemorized => 'صفحات حُفظت';

  @override
  String get statReviewed => 'صفحات رُوجعت';

  @override
  String get statWorship => 'العبادات المنجزة';

  @override
  String get streaksTitle => 'الأيام المتتالية';

  @override
  String get planStreak => 'الحفظ والمراجعة';

  @override
  String get worshipStreak => 'الصلوات الخمس';

  @override
  String daysN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يومًا',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String get planDaysThisWeek => 'أيام الخطة المكتملة هذا الأسبوع';

  @override
  String get suggestedTitle => 'مراجعة مقترحة';

  @override
  String get suggestedHint =>
      'تعود الصفحات الحمراء بعد يوم، والصفراء بعد 3 أيام، والخضراء بعد 7 أيام. اضغط على اللون لتحدّد قوة الصفحة.';

  @override
  String get suggestedSetting =>
      'أقصى عدد من الصفحات الإضافية المقترحة في اليوم. تعود الحمراء بعد يوم، والصفراء بعد 3 أيام، والخضراء بعد 7 أيام.';

  @override
  String get reasonRed => 'ضعيفة';

  @override
  String get reasonYellow => 'تحتاج تثبيتًا';

  @override
  String get reasonGreen => 'قوية';

  @override
  String get reasonNone => 'لم تُلوَّن بعد';

  @override
  String get reasonNever => 'لا مراجعة مسجّلة';

  @override
  String reasonDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'آخر مراجعة قبل $n يومًا',
      few: 'آخر مراجعة قبل $n أيام',
      two: 'آخر مراجعة قبل يومين',
      one: 'رُوجعت أمس',
    );
    return '$_temp0';
  }

  @override
  String howStrong(int page) {
    return 'ما مدى قوة الصفحة $page؟';
  }

  @override
  String get worshipToday => 'الصلوات والعبادات اليوم';

  @override
  String get setCityForTimes => 'حدّد مدينتك لمواقيت الصلاة';

  @override
  String get thisWeek => 'هذا الأسبوع';

  @override
  String get notSyncedYet => 'محفوظ على هذا الهاتف';

  @override
  String get notSyncedYetLong =>
      'أنت غير متصل. ما أشّرت عليه محفوظ على هذا الهاتف وسيُزامَن عند عودة الإنترنت.';

  @override
  String get off => 'متوقف';

  @override
  String get addWidget => 'أضف الأداة إلى الشاشة الرئيسية';

  @override
  String get addWidgetHint =>
      'شاهد تقدّم اليوم وأشّر على صلواتك دون فتح التطبيق.';

  @override
  String get addWidgetManual =>
      'اضغط مطولًا على الشاشة الرئيسية، واختر الأدوات (Widgets)، ثم محراب.';

  @override
  String afterPrayer(int n) {
    return 'بعد الصلاة بـ$n دقيقة';
  }

  @override
  String get welcomeTitle => 'مرحبًا';

  @override
  String get welcomeStep1 => 'اللغة والقراءة';

  @override
  String get welcomeStep1Hint =>
      'اجعل التطبيق مريحًا للقراءة. يمكنك تغيير ذلك متى شئت من الإعدادات.';

  @override
  String get welcomeStep2 => 'ما تريد متابعته';

  @override
  String get welcomeStep2Hint =>
      'اختر العبادات التي تريد التأشير عليها كل يوم.';

  @override
  String get welcomeStep3 => 'مواقيت الصلاة';

  @override
  String get welcomeStep3Hint =>
      'اختياري: حدّد مدينتك لترى مواقيت الصلاة وتصلك التنبيهات.';

  @override
  String get welcomeNext => 'التالي: خطة الحفظ';

  @override
  String get welcomeRemindersPhone =>
      'تذكيرات الحفظ والمراجعة اليومية مفعّلة. غيّرها من الإعدادات.';

  @override
  String get welcomeRemindersWeb =>
      'على الآيفون، أضف تذكيرات يومية إلى التقويم من الإعدادات.';

  @override
  String get welcomeTrackLater =>
      'يمكنك إضافة عباداتك الخاصة لاحقًا في تبويب العبادات.';

  @override
  String get help10Title => '10. التفضيلات ومواقيت الصلاة وأسبوعك';

  @override
  String get help10Body =>
      'في الإعدادات: الوضع الفاتح أو الداكن، لون التطبيق (أو لون من اختيارك)، حجم الخط وحجم خط المصحف، مواقيت الصلاة لمدينتك (مع التنبيهات والأذان)، وعدد الصفحات الإضافية المقترحة كل يوم. تعرض الصفحة الرئيسية صلوات اليوم وعباداته والمراجعة المقترحة وملخص الأسبوع. كل شيء يعمل دون إنترنت ويُزامَن لاحقًا. على أندرويد، أضف أداة الشاشة الرئيسية لتؤشّر على صلواتك دون فتح التطبيق. ومن ملخص الأسبوع يمكنك مشاركة صورة لأسبوعك: أنت تختار ما يظهر فيها، ولا تظهر فيها ملاحظاتك ولا أدعيتك أبدًا.';

  @override
  String ofN(int n) {
    return 'من $n';
  }

  @override
  String firstReps(int n, int of) {
    return 'الحفظ الأول: $n من $of';
  }

  @override
  String goalComplete(int n) {
    return 'اكتمل العدد $n، ما شاء الله';
  }

  @override
  String timesN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تكرارًا',
      few: '$n تكرارات',
      two: 'تكراران',
      one: 'تكرار واحد',
    );
    return '$_temp0';
  }

  @override
  String repsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تكرارًا',
      few: '$n تكرارات',
      two: 'تكراران',
      one: 'تكرار واحد',
    );
    return '$_temp0';
  }

  @override
  String get firstHalf => 'النصف الأول';

  @override
  String get secondHalf => 'النصف الثاني';

  @override
  String get secondHalfHint =>
      'احفظ النصف الثاني، ثم صِله بالأول وسمّع الصفحة كاملة.';

  @override
  String get markFirstHalf => 'حفظت النصف الأول';

  @override
  String get firstHalfDone => 'تمّ النصف الأول ✓';

  @override
  String get halfPage => 'نصف صفحة';

  @override
  String get halfPageHint => 'كل صفحة في يومَي حفظ: نصفها، ثم النصف الآخر.';

  @override
  String get hifzDays => 'أيام الحفظ';

  @override
  String get methodChoice => 'كيف تحفظ الصفحة';

  @override
  String get methodChoiceHint => 'كم مرة تكرّر كل صفحة جديدة.';

  @override
  String get methodEditHint =>
      'كم مرة تكرّر كل صفحة جديدة. الصفحات التي بدأتها تحتفظ بعددها.';

  @override
  String get methodShort => '9 فقط';

  @override
  String get methodNone => 'بلا عدّ';

  @override
  String get methodOwn => 'أختار العدد بنفسي';

  @override
  String get minorChoiceHint => 'كم صفحة من آخر ما حفظت تراجعها كل يوم.';

  @override
  String get quarterJuz => 'ربع جزء (5 صفحات)';

  @override
  String get fiveJuz => '5 أجزاء (100 صفحة)';

  @override
  String get halfHizb => 'نصف حزب (5 صفحات)';

  @override
  String hifzInfoHalf(int n, int d) {
    String _temp0 = intl.Intl.pluralLogic(
      d,
      locale: localeName,
      other: '$d أيام',
      few: '$d أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$n صفحة للحفظ · نصف صفحة في اليوم · $_temp0 في الأسبوع';
  }

  @override
  String wordsHifzHalf(String portion, String order) {
    return 'في أيام الحفظ تحفظ نصف صفحة جديدة من $portion، $order: صفحة كل يومَي حفظ.';
  }

  @override
  String wordsReps(String steps, int n) {
    return 'لكل صفحة جديدة: $steps: $n في المجموع.';
  }

  @override
  String get wordsNoCount =>
      'تكرّر كل صفحة جديدة بطريقتك، ثم تؤشّر أنك حفظتها.';

  @override
  String repListen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n استماعًا',
      few: '$n استماعات',
      two: 'استماعان',
      one: 'استماع واحد',
    );
    return '$_temp0';
  }

  @override
  String repRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n قراءة',
      few: '$n قراءات',
      two: 'قراءتان',
      one: 'قراءة واحدة',
    );
    return '$_temp0';
  }

  @override
  String repRecite(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تسميعًا',
      few: '$n تسميعات',
      two: 'تسميعان',
      one: 'تسميع واحد',
    );
    return '$_temp0 غيبًا';
  }

  @override
  String repAfter(int n, String prayer) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تكرارًا',
      few: '$n تكرارات',
      two: 'تكراران',
      one: 'تكرار',
    );
    return '$_temp0 $prayer';
  }

  @override
  String get stepBegin => 'كيف تريد أن تبدأ؟';

  @override
  String get stepBeginHint =>
      'اختيارك لليوم الأول. يمكنك تغييره إلى أن تؤشّر على أول مهمة.';

  @override
  String get beginTodayHint =>
      'يومك الأول هو يوم أول مهمة تؤشّر عليها. ابدأ متى كنت مستعدًّا.';

  @override
  String get beginEditHint =>
      'تغيير هذا الاختيار يبدأ جدولًا جديدًا من اليوم، ويبقى ما أتممته محفوظًا.';

  @override
  String get beginNow => 'أبدأ الحفظ والمراجعة الآن';

  @override
  String get beginNowHint => 'صفحات جديدة ومراجعة من اليوم الأول.';

  @override
  String get beginNowReview => 'أبدأ المراجعة الآن';

  @override
  String get beginNowReviewHint => 'مراجعتك اليومية من اليوم الأول.';

  @override
  String get beginCheck => 'أختبر محفوظي وألوّن صفحاته أولًا';

  @override
  String get beginCheckHint =>
      'أسبوع تسمّع فيه محفوظك وتلوّن كل صفحة بالأخضر أو الأصفر أو الأحمر، ثم تبدأ الخطة.';

  @override
  String get notBegun => 'جاهز للبدء';

  @override
  String get endCheck => 'أنهِ الاختبار وابدأ الخطة';

  @override
  String get endCheckConfirm =>
      'يبدأ الحفظ والمراجعة من اليوم. تبقى ألوان صفحاتك محفوظة، ويبدأ الجدول من يومه الأول.';

  @override
  String get planMoved => 'تقدّمت خطتك من تلقاء نفسها، ولم يضع شيء.';

  @override
  String get dayMovedHint =>
      'ما بقي من هذا اليوم انتقل إلى ما بعده. إن أتممته ونسيت أن تؤشّر عليه، فأشّر عليه هنا.';

  @override
  String get undo => 'تراجع';

  @override
  String get undone => 'أُلغي آخر تغيير';

  @override
  String get selectPages => 'تحديد صفحات';

  @override
  String get selectHint =>
      'اضغط على الصفحات لتحديدها. اضغط مطوّلًا على صفحة لتحديد كل ما بينها وبين آخر صفحة حدّدتها، أو اضغط المربّع بجانب الجزء.';

  @override
  String selectJuz(int n) {
    return 'تحديد الجزء $n';
  }

  @override
  String selectedN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n صفحة محدّدة',
      few: '$n صفحات محدّدة',
      two: 'صفحتان محدّدتان',
      one: 'صفحة واحدة محدّدة',
      zero: 'لم تُحدَّد أي صفحة',
    );
    return '$_temp0';
  }

  @override
  String get rFastRamadan => 'صيام رمضان';

  @override
  String get moreTitle => 'مع القرآن';

  @override
  String get simTitle => 'المتشابهات';

  @override
  String get simHint => 'آيات يسهل الخلط بينها، جنبًا إلى جنب';

  @override
  String simIntro(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مجموعة',
      few: '$n مجموعات',
      two: 'مجموعتان',
      one: 'مجموعة واحدة',
    );
    return '$_temp0 من الآيات المتقاربة في اللفظ. الكلمات المظللة بالذهبي هي موضع الاختلاف.';
  }

  @override
  String get simNafiNote =>
      'الكتب تقارن الآيات برواية حفص، والنص هنا بروايتك، فقد تتطابق كلمة مظللة في الموضعين.';

  @override
  String get simTest => 'اختبر نفسك';

  @override
  String get simTestHint => 'حتى 10 أسئلة، تبدأ بما حان وقت مراجعته';

  @override
  String get simAll => 'الكل';

  @override
  String get simMine => 'صفحاتي';

  @override
  String get simDue => 'للمراجعة';

  @override
  String simDueN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مجموعة للمراجعة اليوم',
      few: '$n مجموعات للمراجعة اليوم',
      two: 'مجموعتان للمراجعة اليوم',
      one: 'مجموعة واحدة للمراجعة اليوم',
    );
    return '$_temp0';
  }

  @override
  String simOnPage(int n) {
    return 'المتشابهات ($n)';
  }

  @override
  String simPageTitle(int n) {
    return 'المتشابهات · صفحة $n';
  }

  @override
  String simPlaces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n موضعًا',
      few: '$n مواضع',
      two: 'موضعان',
      one: 'موضع واحد',
    );
    return '$_temp0';
  }

  @override
  String get simNoneMine => 'لا متشابهات في صفحاتك بعد.';

  @override
  String get simNoneDue =>
      'لا شيء للمراجعة الآن. اختبر نفسك أو لوّن مجموعة، وستعود هنا في وقتها.';

  @override
  String get simNoneFound => 'لا شيء لهذه السورة.';

  @override
  String get simAnySurah => 'كل السور';

  @override
  String get simHow => 'كيف تمييزك بينها؟';

  @override
  String get simKnow => 'جيد';

  @override
  String get simSome => 'يحتاج مراجعة';

  @override
  String get simMix => 'أخلط بينها';

  @override
  String get simCited => 'ورد في:';

  @override
  String simVerse(String surah, String n) {
    return '$surah $n';
  }

  @override
  String get simSource =>
      'المجموعات والكلمات المظللة والمراجع من مجموعة quran-mutashabihat المفتوحة. وهي ليست حصرًا للمتشابهات، ولم يراجعها عالم مراجعة كاملة.';

  @override
  String get simQComplete => 'ما الكلمات التي تكمل الآية؟';

  @override
  String get simQSurah => 'في أي سورة هذه الكلمات؟';

  @override
  String get simQRecall => 'أين وردت هذه الكلمات؟ تذكّر ثم انظر.';

  @override
  String get simShow => 'أظهر';

  @override
  String get simKnew => 'عرفتها';

  @override
  String get simNotYet => 'ليس بعد';

  @override
  String get simRight => 'صحيح';

  @override
  String get simWrong => 'انظر إليها معًا';

  @override
  String simQn(int n, int total) {
    return '$n من $total';
  }

  @override
  String get simDoneTitle => 'انتهيت، ثبّت الله حفظك';

  @override
  String simDoneBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مجموعة تعود غدًا لتثبت.',
      few: '$n مجموعات تعود غدًا لتثبت.',
      two: 'مجموعتان تعودان غدًا لتثبتا.',
      one: 'مجموعة واحدة تعود غدًا لتثبت.',
      zero: 'ميّزت بين الآيات كلها.',
    );
    return '$_temp0';
  }

  @override
  String get simAgain => 'جولة أخرى';

  @override
  String get simNothingToTest =>
      'لا شيء للاختبار الآن. عد حين يحين وقت مجموعة.';

  @override
  String get ramadan => 'رمضان';

  @override
  String ramadanYear(int y) {
    return 'رمضان $y';
  }

  @override
  String get rCardHint => 'الختمة والتراويح والصيام';

  @override
  String rInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'بعد $n يومًا إن شاء الله',
      few: 'بعد $n أيام إن شاء الله',
      two: 'بعد يومين إن شاء الله',
      one: 'غدًا إن شاء الله',
    );
    return '$_temp0';
  }

  @override
  String rDayOf(int n, int total) {
    return 'اليوم $n من $total';
  }

  @override
  String get rOver => 'انتهى رمضان، تقبّل الله منك.';

  @override
  String rFrom(String a, String b) {
    return 'من $a إلى $b';
  }

  @override
  String get rAdjust => 'أول يوم';

  @override
  String get rAdjustHint => 'محسوب فلكيًا. غيّره إذا أعلن بلدك يومًا آخر.';

  @override
  String get rEarlier => 'قبل بيوم';

  @override
  String get rLater => 'بعد بيوم';

  @override
  String rLength(int n) {
    return '$n يومًا';
  }

  @override
  String get rKhatmah => 'الختمة';

  @override
  String get rKhatmahGoal => 'كم ختمة تنوي؟';

  @override
  String rPerDay(int n, int k) {
    return '$n صفحة في اليوم، نحو $k بعد كل صلاة';
  }

  @override
  String rToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n صفحة',
      few: '$n صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
    );
    return 'اليوم: $_temp0';
  }

  @override
  String get rReadToday => 'قرأت اليوم';

  @override
  String rFromPage(int p) {
    return 'تابع من الصفحة $p';
  }

  @override
  String get rAllToday => 'قرأت ورد اليوم';

  @override
  String rProgress(int n, int total) {
    return '$n من $total صفحة';
  }

  @override
  String get rFollows =>
      'يتبع الورد اليومي ما قرأته فعلًا، فيمكنك دائمًا المتابعة من حيث أنت.';

  @override
  String get rKhatmahDone => 'أتممت ختمتك، تقبّل الله منك.';

  @override
  String get rTaraweeh => 'التراويح';

  @override
  String get rTaraweehHint => 'اضغط على ليلة لتكتب كم ركعة صليت.';

  @override
  String rNights(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ليلة',
      few: '$n ليالٍ',
      two: 'ليلتان',
      one: 'ليلة واحدة',
      zero: 'لم تُكتب ليلة بعد',
    );
    return '$_temp0';
  }

  @override
  String rNight(int n) {
    return 'الليلة $n';
  }

  @override
  String rRakaat(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ركعة',
      few: '$n ركعات',
      two: 'ركعتان',
      one: 'ركعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get rClear => 'اتركها فارغة';

  @override
  String get rFasting => 'الصيام';

  @override
  String get rFastingHint => 'اضغط على يوم: صمته، ثم أقضيه لاحقًا، ثم فارغ.';

  @override
  String get rFasted => 'صمته';

  @override
  String get rMakeUp => 'للقضاء';

  @override
  String get rBlank => 'غير مكتوب';

  @override
  String rFastedN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'صمت $n يومًا',
      few: 'صمت $n أيام',
      two: 'صمت يومين',
      one: 'صمت يومًا واحدًا',
      zero: 'لم يُكتب يوم بعد',
    );
    return '$_temp0';
  }

  @override
  String rMakeUpLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يومًا للقضاء',
      few: '$n أيام للقضاء',
      two: 'يومان للقضاء',
      one: 'يوم واحد للقضاء',
      zero: 'قضيت كل الأيام',
    );
    return '$_temp0';
  }

  @override
  String get rMadeUpOne => 'قضيت يومًا';

  @override
  String get rMadeUpUndo => 'تراجع عن يوم';

  @override
  String get recTitle => 'سجّل وقارن';

  @override
  String get recHint => 'استمع إلى تلاوتك بجانب تلاوة القارئ';

  @override
  String get recShort => 'سجّل';

  @override
  String get recFromVerse => 'من الآية';

  @override
  String get recToVerse => 'إلى الآية';

  @override
  String get recHide => 'أخفِ النص للتسميع من الحفظ';

  @override
  String get recReciter => 'القارئ';

  @override
  String get recMine => 'تلاوتي';

  @override
  String get recStart => 'سجّل تلاوتي';

  @override
  String get recStop => 'أوقف التسجيل';

  @override
  String get recCompare => 'قارن: القارئ ثم أنا';

  @override
  String get recDenied =>
      'الميكروفون غير مسموح. اسمح به لتطبيق محراب في إعدادات الهاتف أو المتصفح.';

  @override
  String get recFailed => 'لم يبدأ التسجيل. حاول مرة أخرى.';

  @override
  String get recPlayFailed =>
      'تعذّر تشغيل الصوت الآن. أصوات القراء تحتاج إلى الإنترنت.';

  @override
  String get recSaved => 'تسجيلاتي';

  @override
  String get recOnPhone => 'محفوظة على هذا الجهاز فقط، ولا يسمعها أحد غيرك.';

  @override
  String get recOnWeb =>
      'تبقى حتى تغلق الموقع أو تعيد تحميله. في تطبيق أندرويد تبقى على هاتفك.';

  @override
  String get recNone => 'لا تسجيل لهذه الصفحة بعد.';

  @override
  String get recSurahNote =>
      'في هذه الرواية صوت القارئ للسورة كاملة: حرّك الشريط إلى آياتك.';

  @override
  String get recPlay => 'تشغيل';

  @override
  String recVerses(int a, int b) {
    return 'الآيات $a–$b';
  }

  @override
  String recVerse(int a) {
    return 'الآية $a';
  }

  @override
  String get recDelete => 'حذف هذا التسجيل؟';

  @override
  String get jTitle => 'سنتي مع القرآن';

  @override
  String get jHint => 'كل يوم قرأت فيه أو راجعت أو حفظت';

  @override
  String jDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'يومًا مع القرآن',
      few: 'أيام مع القرآن',
      two: 'يومان مع القرآن',
      one: 'يوم مع القرآن',
    );
    return '$_temp0';
  }

  @override
  String get jPages => 'صفحات محفوظة';

  @override
  String get jReviews => 'أيام مراجعة';

  @override
  String get jLegend =>
      'كلما اجتمع في اليوم أكثر (قراءة ومراجعة وحفظ) ازداد لونه وضوحًا.';

  @override
  String get jRest => 'اليوم الفاتح يوم كغيره، والصفحة التالية مفتوحة دائمًا.';

  @override
  String get jPrev => 'السنة السابقة';

  @override
  String get jNext => 'السنة التالية';

  @override
  String get jEmptyMonth => 'لا شيء مكتوب هذا الشهر.';

  @override
  String jMemorized(String pages) {
    return 'حفظ: $pages';
  }

  @override
  String get jReviewed => 'مراجعة';

  @override
  String get jRead => 'قراءة القرآن';

  @override
  String get jLoadFailed =>
      'تعذّر تحميل هذه السنة. تحقق من الإنترنت وحاول مرة أخرى.';

  @override
  String get help11Title => '11. المتشابهات والتسجيل ورمضان وسنتك';

  @override
  String get help11Body =>
      'في الصفحة الرئيسية، تحت «مع القرآن»: قارن المتشابهات واختبر نفسك (وما تخلط فيه يعود في اليوم التالي)، وسجّل تلاوتك واسمعها بجانب تلاوة القارئ، وانظر سنتك مع القرآن. وتجد المتشابهات والتسجيل أيضًا تحت كل صفحة من المصحف. وفي بطاقة رمضان في تبويب العبادات خطة ختمتك والتراويح والصيام. واليوم الذي تتركه فارغًا لا يُحسب عليك أبدًا.';

  @override
  String get beta => 'تجريبي';

  @override
  String get betaAudioNote => 'ما زال هذا الصوت قيد التحقق.';

  @override
  String get reportAudio => 'أبلغ عن مشكلة في الصوت';

  @override
  String get reportRiwayah => 'ليست رواية قالون';

  @override
  String get reportSurah => 'سورة أخرى';

  @override
  String get reportRecitation => 'خطأ أو انقطاع في التلاوة';

  @override
  String get reportPlayback => 'لا يعمل الصوت';

  @override
  String get reportOther => 'شيء آخر';

  @override
  String get reportNote => 'تفاصيل (اختياري)';

  @override
  String get reportNoteHint => 'مثال: الآية 12، حوالي الدقيقة 3';

  @override
  String get reportSend => 'إرسال';

  @override
  String get reportThanks => 'شكرًا لك، حُفظ بلاغك.';

  @override
  String get bookmarks => 'العلامات';

  @override
  String get bookmarksHint =>
      'اضغط مطوّلًا على آية لتضع عليها علامة، أو اضغط على العلامة في الأعلى للصفحة كلها.';

  @override
  String get noBookmarks => 'لا توجد علامات بعد.';

  @override
  String get bookmarkPage => 'ضع علامة على هذه الصفحة';

  @override
  String get removeBookmark => 'أزل العلامة';

  @override
  String get bookmarkAdded => 'وُضعت العلامة';

  @override
  String get bookmarkRemoved => 'أُزيلت العلامة';

  @override
  String verseN(int n) {
    return 'الآية $n';
  }

  @override
  String get reviewHistory => 'سجل المراجعة';

  @override
  String get historyEmpty =>
      'ستظهر هنا مراجعاتك والألوان التي تعطيها للصفحات، يومًا بيوم.';

  @override
  String get historyMemorized => 'حفظ جديد';

  @override
  String get historyExtra => 'مراجعة إضافية';

  @override
  String historyColored(String color) {
    return 'لُوّنت: $color';
  }

  @override
  String get dictate => 'إملاء بالصوت';

  @override
  String get listeningArabic => 'أستمع بالعربية…';

  @override
  String get listeningEnglish => 'أستمع بالإنجليزية…';

  @override
  String get switchToArabic => 'عربي';

  @override
  String get switchToEnglish => 'English';

  @override
  String get dictationOff => 'الإملاء الصوتي غير متاح';

  @override
  String get dictationOffHint =>
      'اسمح للتطبيق باستخدام الميكروفون ثم أعد المحاولة. وإن لم ينجح ذلك، فاستعمل زر الميكروفون في لوحة المفاتيح.';

  @override
  String get duaJournal => 'دفتر أدعيتي';

  @override
  String get duaJournalSub => 'اكتب أدعيتك وارجع إليها. خاص بك.';

  @override
  String get duaPrivate =>
      'مساحة خاصة بينك وبين الله. لا تظهر أدعيتك في ملخصك ولا في أي شيء تشاركه.';

  @override
  String get duaWrite => 'اكتب دعاء';

  @override
  String get duaEdit => 'تعديل الدعاء';

  @override
  String get duaHint => 'اللهم…';

  @override
  String get duaEmpty => 'لم تكتب أي دعاء بعد.';

  @override
  String get duaNoneHere => 'لا شيء هنا بعد.';

  @override
  String get duaAsking => 'ما زلت أدعو به';

  @override
  String get duaAnswered => 'استُجيب';

  @override
  String get duaMarkAnswered => 'استُجيب، والحمد لله';

  @override
  String duaAnsweredOn(String date) {
    return 'استُجيب في $date، والحمد لله';
  }

  @override
  String get duaDeleted => 'حُذف الدعاء';

  @override
  String get shareWeek => 'شارك أسبوعي';

  @override
  String get shareImage => 'شارك الصورة';

  @override
  String get shareTitle => 'أسبوعي مع القرآن';

  @override
  String get shareChoose => 'ما يظهر في الصورة';

  @override
  String get shareName => 'اسمي';

  @override
  String get sharePrivate =>
      'لا يُشارَك إلا ما تراه في الأعلى. ملاحظاتك وألوان صفحاتك وأدعيتك وعباداتك الخاصة لا تظهر أبدًا.';

  @override
  String get shareQuranDays => 'أيام قراءة القرآن';

  @override
  String get sharePrayers => 'الصلوات';

  @override
  String get shareAdhkar => 'الأذكار';

  @override
  String get shareFasting => 'أيام الصيام';

  @override
  String get lastWeek => 'الأسبوع الماضي';

  @override
  String get pinCards => 'تثبيت البطاقات';

  @override
  String get pinCardsHint =>
      'اضغط على بطاقة لتبقى في أعلى هذه الصفحة. والسهم يرفعها.';

  @override
  String get moveUp => 'ارفعها';

  @override
  String get cardReviews => 'مراجعات اليوم';

  @override
  String get cardPlan => 'خطتي بالكلمات';

  @override
  String get appColor => 'لون التطبيق';

  @override
  String get colorBlue => 'أزرق';

  @override
  String get colorTeal => 'فيروزي';

  @override
  String get colorGreen => 'أخضر';

  @override
  String get colorSand => 'رملي';

  @override
  String get colorTerracotta => 'قرميدي';

  @override
  String get colorRose => 'وردي';

  @override
  String get colorPurple => 'بنفسجي';

  @override
  String get colorGraphite => 'رمادي';

  @override
  String get colorCustom => 'لون من اختيارك';

  @override
  String get colorHue => 'اللون';

  @override
  String get colorStrength => 'قوة اللون';

  @override
  String get colorUse => 'استعمل هذا اللون';

  @override
  String get adhan => 'الأذان عند دخول الوقت';

  @override
  String get adhanHint =>
      'يُرفع الأذان كاملًا. أزل الإشعار لإيقافه. ولا يُسمع إن كان الهاتف صامتًا.';

  @override
  String get adhanHintWeb =>
      'يُرفع فقط والتطبيق مفتوح على الشاشة. ولسماعه والتطبيق مغلق، استعمل تطبيق أندرويد.';

  @override
  String get adhanListen => 'استمع للأذان';

  @override
  String get adhanListenFajr => 'استمع لأذان الفجر';

  @override
  String get adhanStop => 'إيقاف';

  @override
  String get adhanNote =>
      'الأذان: المسجد النبوي، تسجيل ejaz215؛ أذان الفجر: Besim Azemi، المركز الإسلامي في مالمو (كلاهما برخصة CC BY 3.0، مع التحويل إلى صوت أحادي، وقصّ أذان الفجر).';
}
