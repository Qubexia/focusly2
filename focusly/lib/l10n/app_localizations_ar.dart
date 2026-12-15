// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get languageName => 'العربية';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonDone => 'تم';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonNext => 'التالي';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonLoading => 'جارٍ التحميل…';

  @override
  String get commonError => 'حدث خطأ ما';

  @override
  String get commonSearch => 'بحث';

  @override
  String get commonAdd => 'إضافة';

  @override
  String get commonYes => 'نعم';

  @override
  String get commonNo => 'لا';

  @override
  String get commonOk => 'حسناً';

  @override
  String get commonSkip => 'تخطّي';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguageSection => 'اللغة';

  @override
  String get settingsLanguageTile => 'لغة التطبيق';

  @override
  String get languageSystemDefault => 'حسب الجهاز';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get settingsAccountSection => 'الحساب';

  @override
  String get settingsEditProfile => 'تعديل الملف الشخصي';

  @override
  String get settingsAiNotes => 'استوديو الذكاء الاصطناعي';

  @override
  String get settingsNotificationsSection => 'الإشعارات';

  @override
  String get settingsStudyReminders => 'تذكيرات المذاكرة';

  @override
  String get settingsStreakAlerts => 'تنبيهات التتابع';

  @override
  String get settingsProductUpdates => 'تحديثات التطبيق';

  @override
  String get settingsNotificationsSaved => 'تم حفظ تفضيلات الإشعارات';

  @override
  String get settingsFocusSection => 'التركيز';

  @override
  String get plannerSetDate => 'تحديد التاريخ';

  @override
  String get plannerRecurrence => 'التكرار';

  @override
  String get plannerRecurrenceOnce => 'مرة واحدة';

  @override
  String get plannerRecurrenceDaily => 'يومياً';

  @override
  String get plannerRecurrenceWeekly => 'أسبوعياً';

  @override
  String get plannerRecurrenceDaysLabel => 'أيام التكرار';

  @override
  String get plannerRecurrenceEndLabel => 'يتكرر حتى';

  @override
  String get plannerRecurrenceEndNever => 'بدون نهاية';

  @override
  String get plannerRecurrenceEndClear => 'إزالة تاريخ النهاية';

  @override
  String get subjectsStudyScheduleTitle => 'جدول المذاكرة';

  @override
  String get subjectsAddStudySchedule => 'إضافة جدول مذاكرة';

  @override
  String get subjectsStudyScheduleEmpty => 'لا يوجد جدول مذاكرة بعد';

  @override
  String get authRememberMe => 'الإبقاء على تسجيل الدخول';

  @override
  String get settingsFocusMode => 'وضع التركيز';

  @override
  String get settingsFocusModeSubtitle => 'تقليل الإشعارات غير الضرورية';

  @override
  String get settingsActiveDevices => 'الأجهزة النشطة';

  @override
  String get settingsThisDevice => 'هذا الجهاز';

  @override
  String get settingsOtherDevice => 'جهاز آخر';

  @override
  String get settingsDangerZone => 'منطقة الخطر';

  @override
  String get settingsLogOut => 'تسجيل الخروج';

  @override
  String get settingsDeleteAccount => 'حذف الحساب';

  @override
  String get settingsDeleteAccountConfirmTitle => 'حذف الحساب؟';

  @override
  String get settingsDeleteAccountConfirmBody =>
      'سيؤدي هذا إلى حذف بياناتك نهائياً. اكتب DELETE للتأكيد.';

  @override
  String get homeNavHome => 'الرئيسية';

  @override
  String get homeNavSchedule => 'الجدول';

  @override
  String get homeNavFocus => 'التركيز';

  @override
  String get homeNavStats => 'الإحصائيات';

  @override
  String get homeNavProfile => 'الملف الشخصي';

  @override
  String get homeNavPlanner => 'المخطط';

  @override
  String get homeDefaultName => 'طالب';

  @override
  String get homeGreetingMorning => 'صباح الخير';

  @override
  String get homeGreetingAfternoon => 'مساء الخير';

  @override
  String get homeGreetingEvening => 'مساء الخير';

  @override
  String homeGreetingName(String name) {
    return 'أهلاً $name 👋';
  }

  @override
  String get homeSubjectsTitle => 'موادك الدراسية';

  @override
  String get homeSeeAll => 'عرض الكل';

  @override
  String get homeDashboardLoadErrorTitle => 'تعذّر تحميل لوحتك';

  @override
  String get homeNoSubjectsTitle => 'لا توجد مواد بعد';

  @override
  String get homeNoSubjectsSubtitle =>
      'أضف أول مادة لك لتجعل الشاشة الرئيسية مفيدة ونابضة بالحياة.';

  @override
  String get homeCreateSubject => 'إنشاء مادة';

  @override
  String homeSubjectTargetMinutesDaily(int minutes) {
    return '· $minutes د/يوم';
  }

  @override
  String homeSubjectTargetMinutesWeekly(int minutes) {
    return '· $minutes د/أسبوع';
  }

  @override
  String get homeStudyOverview => 'نظرة عامة على الدراسة';

  @override
  String get homeOverallProgress => 'التقدّم الإجمالي';

  @override
  String get homeOverviewLoading => 'جارٍ جلب موادك وأهدافك…';

  @override
  String get homeOverviewEmpty => 'أضف موادًا لبدء تتبّع تقدّمك.';

  @override
  String homeSubjectsCompleted(int completed, int total) {
    return 'اكتملت $completed من $total مادة';
  }

  @override
  String get homeFocusedToday => 'ركّزت اليوم';

  @override
  String homeSessionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'جلسة',
      many: 'جلسة',
      few: 'جلسات',
      two: 'جلستان',
      one: 'جلسة',
      zero: 'جلسة',
    );
    return '$_temp0';
  }

  @override
  String get homeStartFocus => 'ابدأ التركيز';

  @override
  String get homeDayStreak => 'أيام متتالية';

  @override
  String get homeDailyTarget => 'الهدف اليومي';

  @override
  String get homeSubjectsStat => 'المواد';

  @override
  String get homeUpcomingToday => 'قادم اليوم';

  @override
  String get homeToday => 'اليوم';

  @override
  String get homeQuickActions => 'إجراءات سريعة';

  @override
  String get homeQuickFocusLabel => 'ابدأ التركيز';

  @override
  String get homeQuickFocusSubtitle => 'مؤقّت بومودورو';

  @override
  String get homeQuickAddTaskLabel => 'إضافة مذاكرة';

  @override
  String get homeQuickAddTaskSubtitle => 'خطّط ليومك';

  @override
  String get homeQuickScheduleLabel => 'الجدول';

  @override
  String get homeQuickScheduleSubtitle => 'جلسات الدراسة';

  @override
  String get homeQuickAiNotesLabel => 'استوديو الذكاء الاصطناعي';

  @override
  String get homeQuickAiNotesSubtitle => 'ملخصات واختبارات وأكثر';

  @override
  String get onboardingSlide1Title => 'نظّم\nحياتك الدراسية';

  @override
  String get onboardingSlide1Subtitle =>
      'أدِر المواد والجداول والمهام والامتحانات في مكان واحد، وكن دائمًا على اطلاع بكل موعد نهائي.';

  @override
  String get onboardingSlide2Title => 'جلسات\nتركيز عميق';

  @override
  String get onboardingSlide2Subtitle =>
      'استخدم مؤقت بومودورو لبناء تركيز حاد، وتابع ساعات مذاكرتك وحافظ على سلسلة إنجازاتك.';

  @override
  String get onboardingSlide3Title => 'ملاحظات دراسية\nبالذكاء الاصطناعي';

  @override
  String get onboardingSlide3Subtitle =>
      'ارفع ملف المحاضرة PDF ودع الذكاء الاصطناعي يحوّله إلى ملخص وبطاقات مراجعة وأسئلة تدريبية.';

  @override
  String get onboardingGetStarted => 'لنبدأ';

  @override
  String get splashTagline => 'ذاكِر بذكاء. وابقَ مُركّزًا.';

  @override
  String get aiNotesTitle => 'استوديو الذكاء الاصطناعي';

  @override
  String get aiStudyPack => 'حزمة المراجعة';

  @override
  String get aiNotesStudio => 'استوديو الذكاء الاصطناعي';

  @override
  String get aiNotesStudioSubtitle =>
      'ملخصات وامتحانات واختبارات وشروحات من مذكراتك أنت';

  @override
  String aiSubjectName(String subject) {
    return 'المادة: $subject';
  }

  @override
  String aiPacksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
      zero: 'لا نتائج',
    );
    return '$_temp0';
  }

  @override
  String get aiYourSubject => 'مادتك';

  @override
  String get aiSubjectLabel => 'المادة';

  @override
  String get aiBrowsePacksTitle => 'عرض نتائج مادة';

  @override
  String get aiBrowsePacksSubtitle =>
      'اختر مادة لمراجعة الملخصات والبطاقات وأسئلة الاختبار المولّدة من موادك بالذكاء الاصطناعي.';

  @override
  String get aiRecentPacksTitle => 'حزم المراجعة الأخيرة';

  @override
  String get aiRecentPacksSubtitle =>
      'افتح أي حزمة لمراجعة الملخص والبطاقات وأسئلة التدريب. اسحب أو اضغط حذف لإزالة واحدة.';

  @override
  String get aiNoSubjectsMessage =>
      'أنشئ مادة أولاً، ثم ولّد ملاحظات الذكاء الاصطناعي لها.';

  @override
  String get aiGoToSubjects => 'الذهاب إلى المواد';

  @override
  String get aiNoNotesYet => 'لا توجد نتائج بعد';

  @override
  String get aiNoNotesYetHint =>
      'اختر إجراءً من الأعلى وأضف مذكراتك أو ملف PDF أو تسجيل الدرس.';

  @override
  String get aiDeletePackTitle => 'حذف هذه النتيجة؟';

  @override
  String get aiDeletePackMessage => 'سيتم حذف هذه النتيجة وكل محتواها نهائيًا.';

  @override
  String get aiDeletePackTooltip => 'حذف النتيجة';

  @override
  String aiCardsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بطاقة',
      many: '$count بطاقة',
      few: '$count بطاقات',
      two: 'بطاقتان',
      one: 'بطاقة واحدة',
      zero: 'لا بطاقات',
    );
    return '$_temp0';
  }

  @override
  String aiQuestionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال',
      many: '$count سؤالًا',
      few: '$count أسئلة',
      two: 'سؤالان',
      one: 'سؤال واحد',
      zero: 'لا أسئلة',
    );
    return '$_temp0';
  }

  @override
  String get aiReadyToReview => 'محتوى جاهز للمراجعة';

  @override
  String aiMinRead(int minutes) {
    return '$minutes د قراءة تقريبية';
  }

  @override
  String get aiSections => 'أقسام';

  @override
  String get aiCards => 'بطاقات';

  @override
  String get aiQuiz => 'أسئلة';

  @override
  String get aiTabSummary => 'ملخص';

  @override
  String get aiTabCards => 'بطاقات';

  @override
  String get aiTabQuiz => 'اختبار';

  @override
  String aiSectionLabel(int number) {
    return 'قسم $number';
  }

  @override
  String get aiNoSummaryTitle => 'لا يوجد ملخص';

  @override
  String get aiNoSummaryMessage => 'سيظهر الملخص هنا بعد توليد حزمة المراجعة.';

  @override
  String get aiNoFlashcardsTitle => 'لا توجد بطاقات';

  @override
  String get aiNoFlashcardsMessage => 'ستظهر بطاقات المراجعة هنا بعد التوليد.';

  @override
  String get aiNoQuestionsTitle => 'لا توجد أسئلة';

  @override
  String get aiNoQuestionsMessage => 'ستظهر أسئلة التدريب هنا بعد التوليد.';

  @override
  String aiCardCounter(int current, int total) {
    return 'بطاقة $current من $total';
  }

  @override
  String get aiQuestion => 'السؤال';

  @override
  String get aiAnswer => 'الإجابة';

  @override
  String get aiTapToRevealAnswer => 'اضغط لإظهار الإجابة';

  @override
  String get aiTapToHideAnswer => 'اضغط للعودة';

  @override
  String get aiPrevious => 'السابق';

  @override
  String get aiShowAnswer => 'إظهار الإجابة';

  @override
  String get aiHideAnswer => 'إخفاء الإجابة';

  @override
  String get aiNoAnswerAvailable => 'لا توجد إجابة.';

  @override
  String get analyticsTitle => 'الإحصائيات';

  @override
  String get analyticsFocusTrend => 'اتجاه التركيز';

  @override
  String get analyticsBySubject => 'حسب المادة';

  @override
  String get analyticsPerformanceScore => 'درجة الأداء';

  @override
  String get analyticsTotalFocusTime => 'إجمالي وقت التركيز';

  @override
  String analyticsMinutesTotal(int minutes) {
    return '$minutes دقيقة إجمالاً';
  }

  @override
  String get analyticsSessionsLabel => 'جلسات';

  @override
  String analyticsDurationHours(int hours) {
    return '$hours س';
  }

  @override
  String analyticsDurationHoursMinutes(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String analyticsDurationMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String analyticsMinutesShort(int minutes) {
    return '$minutes د';
  }

  @override
  String analyticsPercent(int percent) {
    return '$percent٪';
  }

  @override
  String get analyticsTasksDone => 'المهام المنجزة';

  @override
  String get analyticsDailyAvg => 'المعدل اليومي';

  @override
  String get analyticsScore => 'الدرجة';

  @override
  String get analyticsUnlockDeeperInsights => 'افتح رؤى أعمق';

  @override
  String get analyticsUnlockFullInsights => 'افتح الرؤى الكاملة';

  @override
  String get analyticsReturnToCurrentWeek => 'العودة إلى الأسبوع الحالي';

  @override
  String get analyticsRangeWeek => 'أسبوع';

  @override
  String get analyticsRangeMonth => 'شهر';

  @override
  String get analyticsRangeYear => 'سنة';

  @override
  String get analyticsPerformance => 'الأداء';

  @override
  String get analyticsSessions => 'الجلسات';

  @override
  String get analyticsFocusMin => 'دقائق التركيز';

  @override
  String get analyticsNoSubjectData => 'لا توجد بيانات مواد لهذه الفترة.';

  @override
  String get authLoginTitle => 'مرحبًا\nبعودتك';

  @override
  String get authLoginSubtitle => 'سجّل الدخول لتكمل رحلة تركيزك.';

  @override
  String get authRegisterTitle => 'إنشاء حساب';

  @override
  String get authRegisterSubtitle => 'ابدأ رحلتك نحو التفوق الدراسي';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authEmailHint => 'your@email.com';

  @override
  String get authEmailRequired => 'من فضلك أدخل بريدك الإلكتروني';

  @override
  String get authEmailInvalid => 'من فضلك أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get authPasswordLabel => 'كلمة المرور';

  @override
  String get authPasswordRequired => 'من فضلك أدخل كلمة المرور';

  @override
  String get authPasswordTooShort =>
      'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل';

  @override
  String get authFullNameLabel => 'الاسم الكامل';

  @override
  String get authFullNameHint => 'محمد أحمد';

  @override
  String get authNameRequired => 'من فضلك أدخل اسمك';

  @override
  String get authConfirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get authConfirmPasswordHint => 'أعد إدخال كلمة المرور';

  @override
  String get authPasswordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get authForgotPasswordLink => 'هل نسيت كلمة المرور؟';

  @override
  String get authSignInButton => 'تسجيل الدخول';

  @override
  String get authNoAccountPrompt => 'ليس لديك حساب؟ ';

  @override
  String get authSignUpLink => 'إنشاء حساب';

  @override
  String get authHaveAccountPrompt => 'لديك حساب بالفعل؟ ';

  @override
  String get authSignInLink => 'تسجيل الدخول';

  @override
  String get authCreateAccountButton => 'إنشاء حساب';

  @override
  String get authContinueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get authOrDivider => 'أو';

  @override
  String get authForgotPasswordTitle => 'إعادة تعيين\nكلمة المرور 🔑';

  @override
  String get authForgotPasswordSubtitle =>
      'أدخل البريد الإلكتروني المرتبط بحسابك وسنرسل لك رمز تحقق لإعادة تعيين كلمة المرور.';

  @override
  String get authSendResetLinkButton => 'إرسال رابط إعادة التعيين';

  @override
  String get authSendResetOtpButton => 'إرسال رمز التحقق';

  @override
  String get authCheckEmailTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String authResetLinkSentTo(String email) {
    return 'لقد أرسلنا رابط إعادة تعيين كلمة المرور إلى\n$email';
  }

  @override
  String get authBackToSignInButton => 'العودة إلى تسجيل الدخول';

  @override
  String get authOtpAppBar => 'أدخل رمز التحقق';

  @override
  String authOtpSubtitle(String email) {
    return 'أرسلنا رمزًا مكوّنًا من 6 أرقام إلى\n$email';
  }

  @override
  String get authOtpLabel => 'رمز التحقق';

  @override
  String get authOtpHint => 'رمز من 6 أرقام';

  @override
  String get authOtpInvalidLength => 'أدخل الرمز المكوّن من 6 أرقام';

  @override
  String get authOtpInvalid => 'رمز التحقق غير صالح أو منتهي الصلاحية.';

  @override
  String get authVerifyOtpButton => 'تحقق من الرمز';

  @override
  String get authResendOtpButton => 'إعادة إرسال الرمز';

  @override
  String authResendOtpIn(int seconds) {
    return 'إعادة الإرسال خلال $secondsث';
  }

  @override
  String get authOtpResent => 'تم إرسال رمز تحقق جديد.';

  @override
  String get authOtpResendError => 'تعذّر إعادة إرسال الرمز الآن.';

  @override
  String get authResetPasswordAppBar => 'إعادة تعيين كلمة المرور';

  @override
  String get authResetPasswordSubtitle => 'اختر كلمة مرور جديدة لحسابك.';

  @override
  String get authNewPasswordLabel => 'كلمة المرور الجديدة';

  @override
  String get authNewPasswordHint => '8 أحرف على الأقل';

  @override
  String get authPasswordMinLength => '8 أحرف كحد أدنى';

  @override
  String get authUpdatePasswordButton => 'تحديث كلمة المرور';

  @override
  String get authPasswordUpdated =>
      'تم تحديث كلمة المرور. يمكنك تسجيل الدخول الآن.';

  @override
  String get authResetLinkInvalid =>
      'جلسة إعادة التعيين غير صالحة أو منتهية. اطلب رمزًا جديدًا.';

  @override
  String get authVerifyEmailAppBar => 'تأكيد البريد الإلكتروني';

  @override
  String get authEmailVerifiedSuccess => 'تم تأكيد البريد الإلكتروني بنجاح!';

  @override
  String get authContinueToLoginButton => 'المتابعة إلى تسجيل الدخول';

  @override
  String get authVerifyFailed => 'رابط التأكيد غير صالح أو منتهي الصلاحية.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsMarkAllRead => 'تحديد الكل كمقروء';

  @override
  String get notificationsDeleteAllShown => 'حذف كل المعروض';

  @override
  String get notificationsEmptyTitle => 'صندوق الإشعارات فارغ';

  @override
  String get notificationsEmptySubtitle => 'سنُعلمك بتقدّمك في الدراسة.';

  @override
  String get notificationsDeleteAllTitle => 'حذف كل الإشعارات؟';

  @override
  String get notificationsDeleteAllMessage =>
      'سيُحذف كل إشعار من صندوق الإشعارات.';

  @override
  String get notificationsDeleteAllConfirm => 'حذف الكل';

  @override
  String get plannerTitle => 'المخطط اليومي';

  @override
  String get plannerTabTasks => 'المذاكرة';

  @override
  String get plannerTabRevisions => 'المراجعات';

  @override
  String get plannerTabLectures => 'المحاضرات';

  @override
  String get plannerTabExams => 'الاختبارات';

  @override
  String get plannerEmptyTasks => 'لا توجد مهام لهذا اليوم.';

  @override
  String get plannerEmptyRevisions => 'لا توجد مراجعات لهذا اليوم.';

  @override
  String get plannerEmptyLectures => 'لا توجد محاضرات لهذا اليوم.';

  @override
  String get plannerEmptyExams => 'لا توجد اختبارات لهذا اليوم.';

  @override
  String get plannerAddNewPlan => 'إضافة خطة جديدة';

  @override
  String get plannerCategory => 'الفئة';

  @override
  String get plannerDetails => 'التفاصيل';

  @override
  String get plannerTitleLabel => 'العنوان';

  @override
  String get plannerTitleHint => 'مثال: الرياضيات الفصل الثالث';

  @override
  String get plannerTitleRequired => 'مطلوب';

  @override
  String get plannerNotesLabel => 'ملاحظات (اختياري)';

  @override
  String get plannerNotesHint => 'وصف مختصر...';

  @override
  String get plannerTime => 'الوقت';

  @override
  String get plannerSetTime => 'تحديد الوقت';

  @override
  String get plannerSubject => 'المادة';

  @override
  String get plannerSubjectSelect => 'اختيار';

  @override
  String get plannerSubjectGeneral => 'عام';

  @override
  String get plannerSavePlan => 'حفظ الخطة';

  @override
  String get plannerReminder => 'تذكير';

  @override
  String get plannerReminderOff => 'بدون تذكير';

  @override
  String get plannerReminderAtTime => 'في وقت الحدث';

  @override
  String plannerReminderMinutesBefore(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'قبل $minutes دقيقة',
      many: 'قبل $minutes دقيقة',
      few: 'قبل $minutes دقائق',
      two: 'قبل دقيقتين',
      one: 'قبل دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get plannerReminderHourBefore => 'قبل ساعة واحدة';

  @override
  String get plannerReminderDayBefore => 'قبل يوم واحد';

  @override
  String plannerReminderNotificationTitle(String title) {
    return '⏰ تذكير: $title';
  }

  @override
  String plannerReminderNotificationBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'تبدأ خلال $minutes دقيقة، استعد!',
      many: 'تبدأ خلال $minutes دقيقة، استعد!',
      few: 'تبدأ خلال $minutes دقائق، استعد!',
      two: 'تبدأ خلال دقيقتين، استعد!',
      one: 'تبدأ خلال دقيقة واحدة، استعد!',
    );
    return '$_temp0';
  }

  @override
  String plannerDueNotificationTitle(String title) {
    return '📚 $title';
  }

  @override
  String get plannerDueNotificationBody => 'حان وقت مذاكرتك، يلا نبدأ! ✨';

  @override
  String get plannerTypeTask => 'مذاكرة';

  @override
  String get plannerTypeRevision => 'مراجعة';

  @override
  String get plannerTypeLecture => 'محاضرة';

  @override
  String get plannerTypeExam => 'اختبار';

  @override
  String get pomodoroFocusTimer => 'مؤقّت التركيز';

  @override
  String get pomodoroPhaseFocus => 'تركيز';

  @override
  String get pomodoroPhaseBreak => 'استراحة';

  @override
  String get pomodoroPhaseReady => 'جاهز';

  @override
  String get pomodoroGeneralFocus => 'تركيز عام';

  @override
  String get pomodoroGeneral => 'عام';

  @override
  String get pomodoroFocus => 'تركيز';

  @override
  String get pomodoroBreak => 'استراحة';

  @override
  String get pomodoroBreakModeLabel => 'نمط الاستراحة';

  @override
  String get pomodoroBreakModeCycles => 'جلسات متكررة';

  @override
  String get pomodoroBreakModeMiddle => 'استراحة في المنتصف';

  @override
  String get pomodoroBreakModeMiddleHint =>
      'استراحة واحدة في منتصف الجلسة، وباقي الوقت يُقسَّم إلى فترتي مذاكرة.';

  @override
  String pomodoroMinutesShort(int minutes) {
    return '$minutes د';
  }

  @override
  String pomodoroMinutesUnit(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get pomodoroStartSession => 'ابدأ الجلسة';

  @override
  String get pomodoroStop => 'إيقاف';

  @override
  String get pomodoroResume => 'استئناف';

  @override
  String get pomodoroPause => 'إيقاف مؤقت';

  @override
  String get pomodoroSessionSetup => 'إعداد الجلسة';

  @override
  String get pomodoroSessionLength => 'مدة الجلسة';

  @override
  String pomodoroSessionProgress(int done, int total) {
    return '$done/$total د';
  }

  @override
  String get pomodoroBreakStartTitle => 'وقت الراحة';

  @override
  String get pomodoroBreakStartBody => 'خد نفسك وارجع بتركيز أعلى.';

  @override
  String get pomodoroFocusStartTitle => 'نرجع نذاكر';

  @override
  String get pomodoroFocusStartBody => 'خلصت الراحة، يلا نكمّل مذاكرة.';

  @override
  String get pomodoroSessionDoneTitle => 'خلصت الجلسة!';

  @override
  String get pomodoroSessionDoneBody => 'أنهيت جلسة التركيز كاملة. أحسنت!';

  @override
  String get pomodoroLocked => 'مقفل';

  @override
  String get pomodoroSubject => 'المادة';

  @override
  String get pomodoroFocusTime => 'وقت التركيز';

  @override
  String get pomodoroSessions => 'الجلسات';

  @override
  String get pomodoroTodaysSessions => 'جلسات اليوم';

  @override
  String pomodoroSessionsTotal(int count) {
    return '$count بالإجمالي';
  }

  @override
  String get pomodoroNoSessionsToday => 'لا توجد جلسات اليوم بعد';

  @override
  String pomodoroSessionMinutesStatus(int minutes, String status) {
    return '$minutes دقيقة · $status';
  }

  @override
  String get pomodoroStatusCompleted => 'مكتملة';

  @override
  String get pomodoroStatusAborted => 'ملغاة';

  @override
  String get pomodoroStatusPaused => 'متوقفة مؤقتًا';

  @override
  String get pomodoroStatusActive => 'نشطة';

  @override
  String get pomodoroHistoryTitle => 'سجل التركيز';

  @override
  String get pomodoroHistoryLoadError => 'تعذّر تحميل سجل الجلسات.';

  @override
  String get pomodoroHistoryEmpty => 'لا توجد جلسات تركيز خلال آخر 30 يومًا.';

  @override
  String pomodoroMinutesFocus(int minutes) {
    return '$minutes دقيقة تركيز';
  }

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get profileSettings => 'الإعدادات';

  @override
  String get profileSettingsSubtitle => 'إدارة إجراءات الحساب والتفضيلات.';

  @override
  String get profileOverviewTitle => 'نظرة عامة';

  @override
  String get profileOverviewSubtitle => 'لمحة سريعة عن حسابك ووتيرة دراستك.';

  @override
  String get profileTotalPoints => 'إجمالي النقاط';

  @override
  String get profileCurrentStreak => 'السلسلة الحالية';

  @override
  String profileStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '$count يوم',
    );
    return '$_temp0';
  }

  @override
  String get profileFocusSessions => 'جلسات التركيز';

  @override
  String get profilePlanStatus => 'حالة الخطة';

  @override
  String get profileFree => 'مجاني';

  @override
  String get profileAccountTitle => 'الحساب';

  @override
  String get profileAccountSubtitle =>
      'البريد الإلكتروني والتحقق والكوينز وتسجيل الخروج.';

  @override
  String get profileEmailAddress => 'عنوان البريد الإلكتروني';

  @override
  String get profileNoEmail => 'لا يوجد بريد إلكتروني متاح';

  @override
  String get profileCurrentPlan => 'الخطة الحالية';

  @override
  String get profileDailyPlanner => 'المخطط اليومي';

  @override
  String get profileDailyPlannerSubtitle =>
      'المهام والمراجعات والمحاضرات والامتحانات.';

  @override
  String get profileAiNotes => 'استوديو الذكاء الاصطناعي';

  @override
  String get profileAiNotesSubtitle => 'إنشاء الملخّصات والبطاقات التعليمية.';

  @override
  String get profileLogout => 'تسجيل الخروج';

  @override
  String get profileLogoutSubtitle => 'تسجيل الخروج من هذا الجهاز.';

  @override
  String get profileLogoutTitle => 'تسجيل الخروج؟';

  @override
  String get profileLogoutMessage =>
      'ستحتاج إلى تسجيل الدخول مرة أخرى للوصول إلى لوحة دراستك.';

  @override
  String get profileFreePlan => 'الخطة المجانية';

  @override
  String get profileDefaultName => 'طالب Zakerly';

  @override
  String get profileVerified => 'موثّق';

  @override
  String get profileUnverified => 'غير موثّق';

  @override
  String get profileHeroDescription =>
      'حسابك جاهز لجلسات تركيز، وتخطيط منظّم، وتتبّع تقدّمك على المدى الطويل.';

  @override
  String get profileEditProfile => 'تعديل الملف الشخصي';

  @override
  String get profileEditProfileSubtitle =>
      'حدّث صورة ملفك الشخصي واسمك وإعدادات الأمان.';

  @override
  String get profileVerification => 'التحقق';

  @override
  String get profileVerificationPending => 'قيد الانتظار — وثّق حسابك لحمايته.';

  @override
  String get profileResend => 'إعادة الإرسال';

  @override
  String get profileVerificationEmailSent =>
      'تم إرسال بريد التحقق. تحقّق من صندوق الوارد.';

  @override
  String get profileVerificationEmailError =>
      'تعذّر إرسال البريد الإلكتروني. يرجى المحاولة مرة أخرى.';

  @override
  String get profilePhotoAccessBlocked =>
      'الوصول إلى الصور محظور. يرجى تفعيله من إعدادات التطبيق.';

  @override
  String get profilePhotoAccessRequired =>
      'الوصول إلى الصور مطلوب لاختيار صورة شخصية.';

  @override
  String get profilePhotoLibraryError => 'تعذّر فتح مكتبة الصور الآن.';

  @override
  String get profilePasswordResetSent =>
      'تم إرسال رمز إعادة تعيين كلمة المرور إلى بريدك الإلكتروني.';

  @override
  String get profilePasswordResetError => 'تعذّر إرسال رمز إعادة التعيين الآن.';

  @override
  String get profileChangePhoto => 'تغيير الصورة';

  @override
  String get profileDisplayName => 'الاسم الظاهر';

  @override
  String get profileDisplayNameHint => 'أدخل اسمك الكامل';

  @override
  String get profileNameRequired => 'الاسم مطلوب';

  @override
  String get profileNameTooShort => 'الاسم قصير جدًا';

  @override
  String get profileEmail => 'البريد الإلكتروني';

  @override
  String get profileEmailChangeUnavailable =>
      'تغيير البريد الإلكتروني غير متاح بعد.';

  @override
  String get profileSendPasswordReset => 'إعادة تعيين كلمة المرور بالرمز';

  @override
  String get profileSaveChanges => 'حفظ التغييرات';

  @override
  String get schedulesTitle => 'جدول المذاكرة';

  @override
  String get schedulesEmptyMessage => 'لا توجد جلسات مذاكرة مجدولة لهذا اليوم.';

  @override
  String get schedulesEmptyAddFirst => 'أضف أول جلسة لك';

  @override
  String get schedulesActionsTooltip => 'إجراءات الجدول';

  @override
  String get schedulesDeleteDialogTitle => 'حذف الجدول؟';

  @override
  String schedulesDeleteDialogMessage(String title) {
    return 'ستتم إزالة «$title» من جدول مذاكرتك.';
  }

  @override
  String get schedulesCreateBlockTitle => 'إنشاء فترة مذاكرة';

  @override
  String get schedulesEditBlockTitle => 'تعديل فترة المذاكرة';

  @override
  String get schedulesSubjectLabel => 'المادة';

  @override
  String get schedulesSelectSubjectHint => 'اختر المادة';

  @override
  String get schedulesFieldRequired => 'مطلوب';

  @override
  String get schedulesBlockTitleLabel => 'عنوان الفترة';

  @override
  String get schedulesBlockTitleHint => 'مثال: جلسة تركيز عميق';

  @override
  String get schedulesSelectedDayLabel => 'اليوم المحدّد';

  @override
  String get schedulesTimeRangeLabel => 'النطاق الزمني';

  @override
  String schedulesStartsAt(String time) {
    return 'يبدأ في $time';
  }

  @override
  String schedulesEndsAt(String time) {
    return 'ينتهي في $time';
  }

  @override
  String get schedulesStartTimePastError =>
      'لا يمكنك اختيار وقت بدء قبل الوقت الحالي.';

  @override
  String get schedulesEndAfterStartError =>
      'يجب أن يكون وقت الانتهاء بعد وقت البدء.';

  @override
  String get schedulesDaysOfWeekLabel => 'أيام الأسبوع';

  @override
  String get schedulesRemindersLabel => 'التذكيرات';

  @override
  String get schedulesReminderAtStart => 'عند وقت البدء';

  @override
  String schedulesReminderMinutesBefore(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'قبل $minutes دقيقة',
      many: 'قبل $minutes دقيقة',
      few: 'قبل $minutes دقائق',
      two: 'قبل دقيقتين',
      one: 'قبل دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get schedulesCreateButton => 'إنشاء الجدول';

  @override
  String get schedulesPastDayError => 'لا يمكنك إنشاء جدول ليوم مضى.';

  @override
  String streaksDayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم متتالٍ',
      many: '$count يومًا متتاليًا',
      few: '$count أيام متتالية',
      two: 'يومان متتاليان',
      one: 'يوم واحد متتالٍ',
      zero: '$count يوم متتالٍ',
    );
    return '$_temp0';
  }

  @override
  String streaksBest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '$count يوم',
    );
    return 'الأفضل: $_temp0';
  }

  @override
  String get streaksTotalPoints => 'إجمالي النقاط';

  @override
  String get streaksLastActive => 'آخر نشاط';

  @override
  String get streaksMilestones => 'الإنجازات';

  @override
  String streaksMilestoneDays(int days) {
    return '$days يوم';
  }

  @override
  String get subjectsTitle => 'المواد';

  @override
  String get subjectsNewSubject => 'مادة جديدة';

  @override
  String get subjectsHeroTitle => 'ابنِ خريطة دراستك';

  @override
  String get subjectsHeroSubtitle =>
      'نظّم كل مادة بلونها وأيقونتها وهدفها اليومي الخاص.';

  @override
  String subjectsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مادة نشطة',
      many: '$count مادة نشطة',
      few: '$count مواد نشطة',
      two: 'مادتان نشطتان',
      one: 'مادة نشطة واحدة',
      zero: 'لا مواد نشطة',
    );
    return '$_temp0';
  }

  @override
  String get subjectsLoadErrorTitle => 'تعذّر تحميل المواد';

  @override
  String get subjectsEmptyTitle => 'لا توجد مواد بعد';

  @override
  String get subjectsEmptyDescription =>
      'أنشئ أول مادة لك لتبدأ تتبّع تقدّمك الدراسي وأهدافك اليومية.';

  @override
  String get subjectsCreateSubject => 'إنشاء مادة';

  @override
  String get subjectsEditSubject => 'تعديل المادة';

  @override
  String get subjectsEditorSubtitle =>
      'اختر اسمًا للمادة وأيقونة مميّزة وهدفًا يوميًا واقعيًا.';

  @override
  String get subjectsEditSubjectSubtitle =>
      'حدّث هوية المادة ولونها وأيقونتها وهدفها اليومي.';

  @override
  String get subjectsSubjectNameLabel => 'اسم المادة';

  @override
  String get subjectsSubjectNameHint => 'الفيزياء 101';

  @override
  String get subjectsNameRequired => 'يرجى إدخال اسم المادة';

  @override
  String get subjectsNameTooShort => 'اسم المادة قصير جدًا';

  @override
  String get subjectsColorLabel => 'اللون';

  @override
  String get subjectsIconLabel => 'الأيقونة';

  @override
  String get subjectsDailyTarget => 'الهدف';

  @override
  String subjectsWeeklyTargetLabel(int minutes) {
    return 'هدف أسبوعي $minutes دقيقة';
  }

  @override
  String get subjectsGoalTypeLabel => 'نوع الهدف';

  @override
  String get subjectsGoalDaily => 'يومي';

  @override
  String get subjectsGoalWeekly => 'أسبوعي';

  @override
  String get subjectsGoalTarget => 'الهدف';

  @override
  String get subjectsGoalDaysLabel => 'أيام الهدف (اختياري)';

  @override
  String get subjectsGoalDaysHint => 'اتركها فارغة لاحتساب كل الأيام.';

  @override
  String subjectsDailyTargetLabel(int minutes) {
    return 'هدف $minutes دقيقة';
  }

  @override
  String subjectsMinutesValue(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String subjectsMinutesPlannedDaily(int minutes) {
    return '$minutes دقيقة مخطّطة كل يوم';
  }

  @override
  String subjectsMinutesPlannedWeekly(int minutes) {
    return '$minutes دقيقة مخطّطة كل أسبوع';
  }

  @override
  String get subjectsProgressLabel => 'التقدّم';

  @override
  String subjectsPercentValue(int percent) {
    return '$percent٪';
  }

  @override
  String get subjectsSaveChanges => 'حفظ التغييرات';

  @override
  String get subjectsArchive => 'أرشفة';

  @override
  String get subjectsArchiveTitle => 'أرشفة المادة؟';

  @override
  String subjectsArchiveMessage(String name) {
    return 'ستتم إزالة «$name» من قائمة المواد النشطة.';
  }

  @override
  String get subjectsDetailTitle => 'تفاصيل المادة';

  @override
  String get subjectsAddChapter => 'إضافة فصل';

  @override
  String get subjectsChaptersHeader => 'الفصول';

  @override
  String get subjectsChaptersSubtitle =>
      'تتبّع الوحدات التي أنهيتها وأبقِ تقدّمك واضحًا.';

  @override
  String get subjectsChaptersDone => 'الفصول المنجزة';

  @override
  String get subjectsEditChapter => 'تعديل الفصل';

  @override
  String get subjectsChapterTitleLabel => 'عنوان الفصل';

  @override
  String get subjectsFieldRequired => 'هذا الحقل مطلوب';

  @override
  String get subjectsNoChaptersTitle => 'لا توجد فصول بعد';

  @override
  String get subjectsNoChaptersDescription =>
      'قسّم المادة إلى فصول واضحة ليصبح تتبّع التقدّم أسهل.';

  @override
  String get subjectsAddFirstChapter => 'إضافة أول فصل';

  @override
  String get subjectsAnalyzingPdf => 'جارٍ تحليل ملف PDF…';

  @override
  String get subjectsChapterCompleted => 'مكتمل';

  @override
  String get subjectsChapterInProgress => 'قيد التقدّم';

  @override
  String get subjectsAiStudyMaterialsTooltip => 'مواد دراسية بالذكاء الاصطناعي';

  @override
  String get subjectsAiCardTitle => 'مواد دراسية بالذكاء الاصطناعي';

  @override
  String get subjectsAiCardSubtitle =>
      'ارفع ملف PDF ودع الذكاء الاصطناعي يبني ملخّصًا وبطاقات تعليمية واختبارًا.';

  @override
  String get subjectsAnalyzing => 'جارٍ التحليل…';

  @override
  String get subjectsUploadPdf => 'رفع ملف PDF';

  @override
  String get subjectsView => 'عرض';

  @override
  String get subjectsAttachPdfHint =>
      'أرفِق ملف PDF (اختياري) للتحليل بالذكاء الاصطناعي';

  @override
  String get subjectsLanguageLabel => 'اللغة';

  @override
  String get subjectsSummaryLengthLabel => 'طول الملخّص';

  @override
  String get subjectsAnalysisLanguageAuto => 'تلقائي';

  @override
  String get subjectsLengthShort => 'قصير';

  @override
  String get subjectsLengthMedium => 'متوسط';

  @override
  String get subjectsLengthDetailed => 'مفصّل';

  @override
  String get subjectsAnalyzePdfTitle => 'تحليل ملف PDF';

  @override
  String get subjectsAnalyzeWithAi => 'تحليل بالذكاء الاصطناعي';

  @override
  String get subjectsNoMaterials =>
      'لا توجد مواد بالذكاء الاصطناعي بعد. ارفع ملف PDF لإنشائها.';

  @override
  String get subscriptionPaymentNotCompleted => 'لم يكتمل الدفع.';

  @override
  String get aiLoadSubjectsFailed => 'تعذّر تحميل المواد.';

  @override
  String get aiStudyPackDeleted => 'تم حذف حزمة المذاكرة.';

  @override
  String get aiDeleteStudyPackFailed => 'تعذّر حذف حزمة المذاكرة.';

  @override
  String get aiRateLimitReached =>
      'تم بلوغ الحد الأقصى لاستخدام الذكاء الاصطناعي. حاول لاحقًا.';

  @override
  String get analyticsLoadFailed => 'تعذّر تحميل بيانات الإحصائيات.';

  @override
  String get authGoogleTokenFailed =>
      'تعذّر الحصول على رمز تسجيل الدخول عبر Google. حاول مرة أخرى.';

  @override
  String get authGoogleSignInFailed =>
      'فشل تسجيل الدخول عبر Google. حاول مرة أخرى.';

  @override
  String get authGoogleNotConfigured =>
      'تسجيل الدخول عبر Google غير مضبوط لهذه النسخة. عيّن GOOGLE_SERVER_CLIENT_ID.';

  @override
  String get authServerUnreachable =>
      'تعذّر الوصول إلى الخادم. تحقّق من اتصالك بالإنترنت ثم حاول مرة أخرى.';

  @override
  String get authGenericRetry => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get homeLoadFailed => 'تعذّر تحميل بيانات الرئيسية.';

  @override
  String get notificationsLoadFailed => 'تعذّر تحميل الإشعارات';

  @override
  String get plannerLoadFailed => 'تعذّر تحميل العناصر لهذا اليوم.';

  @override
  String get plannerCreateSuccess => 'تم إنشاء العنصر بنجاح!';

  @override
  String get plannerCreateFailed => 'تعذّر إنشاء العنصر.';

  @override
  String get plannerCompleteSuccess => 'تم إكمال العنصر! حصلت على نقاط';

  @override
  String get plannerCompleteFailed => 'تعذّر إكمال العنصر.';

  @override
  String get plannerDeleteSuccess => 'تم حذف العنصر بنجاح.';

  @override
  String get plannerDeleteFailed => 'تعذّر حذف العنصر.';

  @override
  String get pomodoroLoadFailed => 'تعذّر تحميل بيانات التركيز.';

  @override
  String get pomodoroSessionStarted => 'بدأت جلسة التركيز.';

  @override
  String get pomodoroSessionRestored => 'تمت استعادة جلسة تركيز نشطة.';

  @override
  String get pomodoroStartFailed => 'تعذّر بدء الجلسة.';

  @override
  String get pomodoroSessionPaused => 'تم إيقاف الجلسة مؤقتًا.';

  @override
  String get pomodoroSessionResumed => 'تم استئناف الجلسة.';

  @override
  String get pomodoroSessionCompleted => 'اكتملت الجلسة بنجاح.';

  @override
  String get pomodoroSessionStopped => 'تم إيقاف الجلسة.';

  @override
  String get pomodoroTimeUpTitle => 'انتهى الوقت!';

  @override
  String get pomodoroBreakOverBody => 'أحسنت! خذ قسطًا من الراحة تستحقه.';

  @override
  String get schedulesLoadFailed => 'تعذّر تحميل الجداول.';

  @override
  String get schedulesCreateSuccess => 'تم إنشاء الجدول بنجاح!';

  @override
  String get schedulesCreateFailed => 'تعذّر إنشاء الجدول.';

  @override
  String get schedulesEditSuccess => 'تم تحديث الجدول بنجاح!';

  @override
  String get schedulesUpdateFailed => 'تعذّر تحديث الجدول.';

  @override
  String get schedulesCreateInvalidData =>
      'تعذّر إنشاء الجدول. يرجى التحقق من البيانات المحددة.';

  @override
  String get schedulesDeleteSuccess => 'تم حذف الجدول.';

  @override
  String get schedulesDeleteFailed => 'تعذّر حذف الجدول.';

  @override
  String schedulesReminderNotificationTitle(String title) {
    return 'تذكير بالمذاكرة: $title';
  }

  @override
  String schedulesReminderNotificationBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'تبدأ جلسة مذاكرتك بعد $minutes دقيقة.',
      many: 'تبدأ جلسة مذاكرتك بعد $minutes دقيقة.',
      few: 'تبدأ جلسة مذاكرتك بعد $minutes دقائق.',
      two: 'تبدأ جلسة مذاكرتك بعد دقيقتين.',
      one: 'تبدأ جلسة مذاكرتك بعد دقيقة واحدة.',
    );
    return '$_temp0';
  }

  @override
  String get streaksLoadFailed => 'تعذّر تحميل سلسلة الإنجاز.';

  @override
  String get subjectsLoadFailed => 'تعذّر تحميل المواد.';

  @override
  String get subjectsCreateSuccess => 'تم إنشاء المادة بنجاح.';

  @override
  String get subjectsCreateFailed => 'تعذّر إنشاء المادة.';

  @override
  String get subjectsUpdateSuccess => 'تم تحديث المادة بنجاح.';

  @override
  String get subjectsUpdateFailed => 'تعذّر تحديث المادة.';

  @override
  String get subjectsArchiveSuccess => 'تمت أرشفة المادة بنجاح.';

  @override
  String get subjectsArchiveFailed => 'تعذّر أرشفة المادة.';

  @override
  String get subjectsDetailLoadFailed => 'تعذّر تحميل تفاصيل المادة';

  @override
  String get subjectsChapterAddedAnalyzing =>
      'تمت إضافة الفصل. جارٍ تحليل ملف PDF…';

  @override
  String get subjectsChapterAddedSuccess => 'تمت إضافة الفصل بنجاح.';

  @override
  String get subjectsChapterAddFailed => 'تعذّر إضافة الفصل';

  @override
  String get subjectsChapterMaterialsReady =>
      'المواد الدراسية بالذكاء الاصطناعي جاهزة لهذا الفصل.';

  @override
  String get subjectsMaterialsReady =>
      'المواد الدراسية بالذكاء الاصطناعي جاهزة لهذه المادة.';

  @override
  String get subjectsAiJobFailed => 'فشلت مهمة الذكاء الاصطناعي.';

  @override
  String get subjectsAiAnalysisTimedOut => 'انتهت مهلة تحليل الذكاء الاصطناعي.';

  @override
  String get subjectsChapterUpdateSuccess => 'تم تحديث الفصل بنجاح.';

  @override
  String get subjectsChapterUpdateFailed => 'تعذّر تحديث الفصل';

  @override
  String get subjectsChapterUpdateFailedShort => 'تعذّر تحديث الفصل.';

  @override
  String get subjectsAnalyzePdfFailed => 'تعذّر تحليل ملف PDF.';

  @override
  String get subscriptionPaymobUnavailable =>
      'خدمة الدفع عبر Paymob غير متاحة مؤقتاً. جرّب طريقة أخرى أو حاول لاحقاً.';

  @override
  String get subscriptionPaymentRejected => 'تم رفض الدفع.';

  @override
  String get subscriptionPaymentFailed => 'تعذّر إتمام الدفع.';

  @override
  String get subscriptionCheckoutFailed => 'تعذّر بدء الدفع عبر Paymob.';

  @override
  String get commonNotNow => 'ليس الآن';

  @override
  String get coinsStoreTitle => 'الكوينز';

  @override
  String get coinsUnit => 'كوين';

  @override
  String get coinsYourBalance => 'رصيدك';

  @override
  String coinsBalanceSemantic(int balance) {
    return 'رصيدك $balance كوين. افتح متجر الكوينز';
  }

  @override
  String coinsAmount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كوين',
      many: '$count كوين',
      few: '$count كوين',
      two: '2 كوين',
      one: 'كوين واحد',
      zero: '0 كوين',
    );
    return '$_temp0';
  }

  @override
  String get coinsChoosePackage => 'اختر باقة';

  @override
  String get coinsBestValue => 'الأوفر';

  @override
  String get coinsNoPackages =>
      'لا توجد باقات متاحة حالياً. حاول مرة أخرى قريباً.';

  @override
  String get coinsLoadFailed =>
      'تعذّر تحميل الكوينز. تأكد من الاتصال وحاول مرة أخرى.';

  @override
  String get coinsStoreFootnote =>
      'الكوينز لا تنتهي صلاحيتها. كل المزايا متاحة للجميع، والكوينز تُستخدم فقط مع الذكاء الاصطناعي.';

  @override
  String get coinsWhatCostsTitle => 'ما الذي يستهلك كوينز';

  @override
  String get coinsFeatureStudyPack => 'ملخص ومراجعة بالذكاء الاصطناعي';

  @override
  String get coinsFeatureAudio => 'إضافة للملفات الصوتية';

  @override
  String get coinsFree => 'مجاني';

  @override
  String get coinsFeatureFree => 'هذه الميزة مجانية حالياً.';

  @override
  String coinsCostNote(int cost, int balance) {
    return 'تكلفتها $cost كوين · رصيدك $balance';
  }

  @override
  String get coinsNotEnoughTitle => 'رصيدك غير كافٍ';

  @override
  String coinsNotEnoughBody(int required, int balance) {
    return 'تحتاج $required كوين ورصيدك $balance. اشحن رصيدك للمتابعة.';
  }

  @override
  String get coinsNotEnoughBodyGeneric =>
      'رصيدك لا يكفي لهذه العملية. اشحن رصيدك للمتابعة.';

  @override
  String get coinsGetMore => 'اشحن كوينز';

  @override
  String coinsPurchaseSuccess(int coins) {
    return 'تمت إضافة $coins كوين إلى رصيدك.';
  }

  @override
  String get coinsPurchaseCredited => 'تم استلام الدفع وإضافة الكوينز لرصيدك.';

  @override
  String get coinsPurchaseProcessing =>
      'تم استلام الدفع. ستظهر الكوينز في رصيدك خلال لحظات.';

  @override
  String get coinsCompletePaymentInBrowser =>
      'أكمل الدفع في المتصفح ثم ارجع للتطبيق.';

  @override
  String get coinsVerifyEmailTitle => 'أكّد بريدك الإلكتروني أولًا';

  @override
  String coinsVerifyEmailBody(String email) {
    return 'لحماية عمليات الدفع، أكّد بريدك الإلكتروني قبل شراء الكوينز. سنرسل رابط التأكيد إلى $email.';
  }

  @override
  String get coinsVerifyEmailSend => 'إرسال رابط التأكيد';

  @override
  String get coinsHistoryTitle => 'سجل الكوينز';

  @override
  String get coinsHistoryEmpty => 'لا توجد حركات على رصيدك بعد.';

  @override
  String coinsBalanceAfter(int balance) {
    return 'الرصيد $balance';
  }

  @override
  String get coinsTxPurchase => 'شراء كوينز';

  @override
  String get coinsTxWelcome => 'هدية الترحيب';

  @override
  String get coinsTxGrant => 'هدية من ذاكرلي';

  @override
  String get coinsTxSpend => 'ميزة ذكاء اصطناعي';

  @override
  String get coinsTxRefund => 'استرجاع: الطلب لم يكتمل';

  @override
  String get coinsTxAdjust => 'تعديل من الدعم';

  @override
  String get coinsTxOther => 'حركة على الرصيد';

  @override
  String get coinsWalletTile => 'كوينزاتي';

  @override
  String coinsWalletTileSubtitle(int balance) {
    return '$balance كوين · اشحن أو اعرض السجل';
  }

  @override
  String get aiBrandName => 'ذاكرلي';

  @override
  String get aiHubActionsTitle => 'ماذا تريد أن تفعل؟';

  @override
  String get aiTypeStudyPackTitle => 'لخّصلي';

  @override
  String get aiTypeStudyPackSubtitle => 'ملخص وبطاقات مراجعة وأسئلة تدريب';

  @override
  String get aiTypeExamTitle => 'أسئلة امتحان';

  @override
  String get aiTypeExamSubtitle => 'أسئلة زي الامتحان بإجابات نموذجية';

  @override
  String get aiTypeQuizTitle => 'اختبرني';

  @override
  String get aiTypeQuizSubtitle => 'اختيار من متعدد وتصحيح فوري';

  @override
  String get aiTypeExplainTitle => 'اشرحلي';

  @override
  String get aiTypeExplainSubtitle => 'شرح مبسّط بالأمثلة';

  @override
  String get aiTypeSolveTitle => 'حل لي';

  @override
  String get aiTypeSolveSubtitle => 'حل المسائل خطوة بخطوة';

  @override
  String get aiRecentResultsTitle => 'آخر النتائج';

  @override
  String get aiRecentResultsSubtitle => 'كل ما أنشأته لهذه المادة. اسحب للحذف.';

  @override
  String get aiCreateSubject => 'المادة';

  @override
  String get aiCreateMaterial => 'المادة العلمية';

  @override
  String get aiSourceCamera => 'الكاميرا';

  @override
  String aiSourcePhotoLabel(int number) {
    return 'صورة $number';
  }

  @override
  String get aiSourceGallery => 'الصور';

  @override
  String get aiSourcePdf => 'PDF';

  @override
  String get aiSourceAudio => 'تسجيل صوتي';

  @override
  String get aiSourcesHint =>
      'أضف حتى 10 ملفات: صور لمذكراتك أو ملفات PDF أو تسجيل للدرس (حتى 20 ميجابايت).';

  @override
  String get aiReuseSource => 'سنستخدم نفس ملفات النتيجة السابقة.';

  @override
  String get aiQuestionLabelExplain => 'ماذا تريد أن أشرح؟';

  @override
  String get aiQuestionLabelSolve => 'اكتب المسألة';

  @override
  String get aiQuestionHintExplain => 'مثال: اشرح قانون نيوتن الثاني بمثال';

  @override
  String get aiQuestionHintSolve => 'مثال: حل المعادلة 2x + 5 = 17';

  @override
  String get aiQuestionOptionalWithFile => 'اختياري إذا أرفقت صورة أو ملفاً.';

  @override
  String get aiFocusLabel => 'تحب أركّز على حاجة معيّنة؟ (اختياري)';

  @override
  String get aiFocusHint => 'مثال: الفصل الثاني فقط';

  @override
  String get aiOptionLanguage => 'اللغة';

  @override
  String get aiLangAuto => 'نفس لغة المادة';

  @override
  String get aiLangArabic => 'العربية';

  @override
  String get aiLangEnglish => 'English';

  @override
  String get aiLangFrench => 'Français';

  @override
  String get aiOptionDetail => 'طول الملخص';

  @override
  String get aiOptionCount => 'عدد الأسئلة';

  @override
  String aiAudioSurchargeNote(int cost) {
    return 'شامل +$cost للصوت';
  }

  @override
  String get aiGenerateNow => 'ابدأ الآن';

  @override
  String aiCreateUploading(int current, int total) {
    return 'جارٍ رفع الملف $current من $total…';
  }

  @override
  String get aiWorkingStudyPack => 'جارٍ تلخيص المادة…';

  @override
  String get aiWorkingExam => 'جارٍ كتابة أسئلة الامتحان…';

  @override
  String get aiWorkingQuiz => 'جارٍ تجهيز الاختبار…';

  @override
  String get aiWorkingExplain => 'جارٍ تجهيز شرح مبسّط…';

  @override
  String get aiWorkingSolve => 'جارٍ الحل خطوة بخطوة…';

  @override
  String get aiCreateLeaveHint =>
      'يستغرق هذا عادة أقل من دقيقة. يمكنك الخروج وستجد النتيجة في آخر النتائج.';

  @override
  String get aiErrorJobFailed =>
      'لم نتمكن من إتمام الطلب. تم استرجاع الكوينز إلى رصيدك.';

  @override
  String get aiErrorTimedOut =>
      'الطلب يستغرق وقتاً أطول من المعتاد. راجع آخر النتائج بعد دقائق.';

  @override
  String get aiErrorFileTooLarge =>
      'الملف كبير جداً. الصوت حتى 20 ميجابايت، والصور حتى 12، وPDF حتى 25.';

  @override
  String get aiErrorUnsupportedFile =>
      'نوع الملف غير مدعوم. استخدم PDF أو صورة (JPG, PNG) أو صوت (MP3, M4A, WAV, OGG).';

  @override
  String get aiErrorNoSource => 'أضف ملفاً واحداً على الأقل أولاً.';

  @override
  String get aiErrorNoSourceOrQuestion => 'أرفق ملفاً أو اكتب سؤالك.';

  @override
  String get aiErrorUnavailable =>
      'الذكاء الاصطناعي غير متاح حالياً. حاول لاحقاً.';

  @override
  String get aiErrorConnection =>
      'مشكلة في الاتصال. تأكد من الإنترنت وحاول مرة أخرى.';

  @override
  String get aiTryAgain => 'حاول مرة أخرى';

  @override
  String aiQuizProgress(int current, int total) {
    return 'السؤال $current من $total';
  }

  @override
  String aiQuizAnsweredCount(int answered, int total) {
    return 'أجبت $answered من $total';
  }

  @override
  String get aiQuizPrevious => 'السابق';

  @override
  String get aiQuizNext => 'التالي';

  @override
  String get aiQuizSubmit => 'إنهاء وتصحيح';

  @override
  String get aiQuizUnansweredTitle => 'هناك أسئلة بدون إجابة';

  @override
  String aiQuizUnansweredBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تركت $count سؤالاً بدون إجابة. هل تريد التصحيح الآن؟',
      few: 'تركت $count أسئلة بدون إجابة. هل تريد التصحيح الآن؟',
      two: 'تركت سؤالين بدون إجابة. هل تريد التصحيح الآن؟',
      one: 'تركت سؤالاً واحداً بدون إجابة. هل تريد التصحيح الآن؟',
    );
    return '$_temp0';
  }

  @override
  String get aiQuizKeepAnswering => 'أكمل الإجابة';

  @override
  String get aiQuizSubmitFailed =>
      'تعذّر تصحيح إجاباتك. تأكد من الاتصال وحاول مرة أخرى.';

  @override
  String get aiQuizEmpty => 'لا توجد أسئلة.';

  @override
  String get aiQuizResultTitle => 'نتيجتك';

  @override
  String aiQuizScore(int score, int total) {
    return '$score من $total';
  }

  @override
  String get aiQuizResultExcellent => 'ممتاز! أنت متمكّن من هذه المادة.';

  @override
  String get aiQuizResultGood => 'أحسنت! راجع الأسئلة التي أخطأت فيها.';

  @override
  String get aiQuizResultKeepGoing => 'استمر! اقرأ التوضيحات ثم حاول مرة أخرى.';

  @override
  String get aiQuizCorrect => 'صحيحة';

  @override
  String get aiQuizWrong => 'خاطئة';

  @override
  String get aiQuizSkipped => 'بدون إجابة';

  @override
  String get aiQuizReview => 'راجع إجاباتك';

  @override
  String get aiQuizNotAnswered => 'لم تُجب عن هذا السؤال.';

  @override
  String get aiQuizRetry => 'أعد الاختبار';

  @override
  String get aiQuizDone => 'تم';

  @override
  String get aiQuizMeOnThis => 'اختبرني فيه';

  @override
  String get aiExamShowAnswers => 'إظهار كل الإجابات';

  @override
  String get aiExamHideAnswers => 'إخفاء الإجابات';

  @override
  String get aiExamShowAnswer => 'إظهار الإجابة';

  @override
  String get aiExamHideAnswer => 'إخفاء';

  @override
  String get aiExamModelAnswer => 'الإجابة النموذجية';

  @override
  String get aiExamTypeMcq => 'اختيار من متعدد';

  @override
  String get aiExamTypeTrueFalse => 'صح أم خطأ';

  @override
  String get aiExamTypeShort => 'إجابة قصيرة';

  @override
  String get aiExamTypeEssay => 'سؤال مقالي';

  @override
  String get aiYourQuestion => 'سؤالك';

  @override
  String get aiCopyText => 'نسخ';

  @override
  String get aiCopied => 'تم النسخ';

  @override
  String get aiAnswerTruncated => 'الإجابة طويلة، لذلك قد تنتهي قبل اكتمالها.';

  @override
  String get aiDownloadPdf => 'تحميل PDF';

  @override
  String get aiPdfFailed => 'تعذّر إنشاء ملف PDF. حاول مرة أخرى.';

  @override
  String get aiPdfSummary => 'الملخص';

  @override
  String get aiPdfFlashcards => 'بطاقات المراجعة';

  @override
  String get aiPdfQuestions => 'الأسئلة';

  @override
  String get aiPdfAnswer => 'الإجابة';

  @override
  String get aiPdfAnswerKey => 'نموذج الإجابة';

  @override
  String get aiPdfExplanation => 'التوضيح';

  @override
  String aiPdfPage(int page, int total) {
    return 'صفحة $page من $total';
  }

  @override
  String get homeSkillsBannerTitle => 'تعلّم مهارة جديدة';

  @override
  String get homeSkillsBannerSubtitle => 'اصنع دورتك الخاصة وتابع كل درس فيها.';

  @override
  String get skillsTitle => 'مهاراتي';

  @override
  String get skillsNewSkill => 'مهارة جديدة';

  @override
  String get skillsHeroTitle => 'تعلّم شيئًا جديدًا';

  @override
  String get skillsHeroSubtitle =>
      'حوّل أي مهارة إلى دورة لها دروس وجدول ومساعدة بالذكاء الاصطناعي.';

  @override
  String skillsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهارة',
      many: '$count مهارة',
      few: '$count مهارات',
      two: 'مهارتان',
      one: 'مهارة واحدة',
      zero: 'لا مهارات بعد',
    );
    return '$_temp0';
  }

  @override
  String get skillsEmptyTitle => 'لا توجد مهارات بعد';

  @override
  String get skillsEmptyDescription =>
      'أضف شيئًا تريد تعلّمه مثل الجيتار أو الرسم أو البرمجة، ثم قسّمه إلى دروس.';

  @override
  String get skillsCreateSkill => 'إضافة مهارة';

  @override
  String get skillsEditSkill => 'تعديل المهارة';

  @override
  String get skillsEditorSubtitle => 'سمِّ المهارة وصِف هدفك واختر شكلها.';

  @override
  String get skillsNameLabel => 'اسم المهارة';

  @override
  String get skillsNameHint => 'مثال: الجيتار';

  @override
  String get skillsDescriptionLabel => 'هدفك (اختياري)';

  @override
  String get skillsDescriptionHint => 'أن أعزف خمس أغانٍ قبل الصيف';

  @override
  String get skillsCreateSuccess => 'تمت إضافة المهارة.';

  @override
  String get skillsArchiveTitle => 'أرشفة المهارة؟';

  @override
  String skillsArchiveMessage(String name) {
    return 'ستتم إزالة «$name» من قائمة مهاراتك.';
  }

  @override
  String get skillsIntroTitle => 'تعلّم مهارة جديدة';

  @override
  String get skillsIntroBody =>
      'اختر أي شيء تريد تعلّمه وابنِ حوله دورتك الخاصة.';

  @override
  String get skillsIntroLessons => 'قسّمها إلى دروس وأنجزها درسًا تلو الآخر.';

  @override
  String get skillsIntroSchedule => 'خطّط لجلسات التعلّم واحصل على تذكيرات.';

  @override
  String get skillsIntroAi =>
      'استخدم استوديو الذكاء الاصطناعي للتلخيص والشرح واختبار نفسك.';

  @override
  String get skillsIntroPoints => 'اكسب نقاطًا مع كل درس وجلسة تُنهيها.';

  @override
  String get skillsIntroStart => 'ابدأ الآن';

  @override
  String get skillsLessonsHeader => 'الدروس';

  @override
  String get skillsLessonsSubtitle =>
      'قسّم المهارة إلى دروس صغيرة وأنجزها واحدًا تلو الآخر.';

  @override
  String get skillsAddLesson => 'إضافة درس';

  @override
  String get skillsAddFirstLesson => 'أضف درسك الأول';

  @override
  String get skillsNoLessonsTitle => 'لا توجد دروس بعد';

  @override
  String get skillsNoLessonsDescription => 'أضف أول درس تريد تعلّمه.';

  @override
  String get skillsLessonTitleLabel => 'عنوان الدرس';

  @override
  String get skillsLessonsDone => 'الدروس المنجزة';

  @override
  String get skillsAiToolsTitle => 'تعلّم بالذكاء الاصطناعي';

  @override
  String get skillsAiToolsSubtitle => 'اختر أداة لتستخدمها مع هذه المهارة.';

  @override
  String pointsEarnedToast(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'حصلت على $points نقطة',
      many: 'حصلت على $points نقطة',
      few: 'حصلت على $points نقاط',
      two: 'حصلت على نقطتين',
      one: 'حصلت على نقطة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get homeChildrenBannerTitle => 'تابع أولادك';

  @override
  String get homeChildrenBannerSubtitle => 'مواد وجدول أسبوعي ومتابعة لكل طفل.';

  @override
  String get childrenTitle => 'أولادي';

  @override
  String get childrenHeroTitle => 'تابع مذاكرة أولادك';

  @override
  String get childrenHeroSubtitle =>
      'أضف كل طفل بمواده وجدوله الأسبوعي، وتابع مدى التزامه به.';

  @override
  String childrenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طفل',
      many: '$count طفلًا',
      few: '$count أطفال',
      two: 'طفلان',
      one: 'طفل واحد',
      zero: 'لا يوجد أطفال بعد',
    );
    return '$_temp0';
  }

  @override
  String get childrenAdd => 'إضافة طفل';

  @override
  String get childrenEmptyTitle => 'لم تضف أي طفل بعد';

  @override
  String get childrenEmptyDescription =>
      'أضف طفلك لتنظيم مواده ودروسه ووقت مذاكرته.';

  @override
  String get childrenLoadErrorTitle => 'تعذر تحميل الصفحة';

  @override
  String get childrenEditorAddTitle => 'إضافة طفل';

  @override
  String get childrenEditorEditTitle => 'تعديل بيانات الطفل';

  @override
  String get childrenNameLabel => 'الاسم';

  @override
  String get childrenNameHint => 'مثال: سارة';

  @override
  String get childrenNameRequired => 'اكتب اسم الطفل';

  @override
  String get childrenGradeLabel => 'الصف الدراسي (اختياري)';

  @override
  String get childrenGradeHint => 'مثال: الصف الرابع';

  @override
  String get childrenColorLabel => 'اللون';

  @override
  String childrenCreated(String name) {
    return 'تمت إضافة $name';
  }

  @override
  String get childrenUpdated => 'تم حفظ التعديلات';

  @override
  String childrenRemoveTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get childrenRemoveMessage =>
      'ستتم أرشفة المواد وإيقاف الجلسات وتذكيراتها.';

  @override
  String get childrenRemove => 'حذف';

  @override
  String childrenRemoved(String name) {
    return 'تم حذف $name';
  }

  @override
  String childrenSubjectsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مادة',
      many: '$count مادة',
      few: '$count مواد',
      two: 'مادتان',
      one: 'مادة واحدة',
      zero: 'لا توجد مواد',
    );
    return '$_temp0';
  }

  @override
  String get childTabSubjects => 'المواد';

  @override
  String get childTabSchedule => 'الجدول الأسبوعي';

  @override
  String get childTabProgress => 'المتابعة';

  @override
  String get childSubjectsEmptyTitle => 'لا توجد مواد بعد';

  @override
  String childSubjectsEmptyDescription(String name) {
    return 'أضف مواد $name الدراسية لتنظيم مذاكرته.';
  }

  @override
  String get childAddSubject => 'إضافة مادة';

  @override
  String get childSubjectNameLabel => 'اسم المادة';

  @override
  String get childSubjectNameHint => 'مثال: رياضيات';

  @override
  String get childSubjectAdded => 'تمت إضافة المادة';

  @override
  String get childScheduleEmptyTitle => 'الجدول فارغ';

  @override
  String get childScheduleEmptyDescription =>
      'أضف جلسات المذاكرة والدروس لكل يوم في الأسبوع.';

  @override
  String get childScheduleNeedsSubject => 'أضف مادة أولًا، ثم ابدأ في الجدول.';

  @override
  String get childAddEntry => 'إضافة للجدول';

  @override
  String get childEntryStudy => 'مذاكرة';

  @override
  String get childEntryLesson => 'درس';

  @override
  String get childEntryTypeLabel => 'النوع';

  @override
  String get childEntryLocationLabel => 'المكان (اختياري)';

  @override
  String get childEntryLocationHint => 'مثال: السنتر، أونلاين';

  @override
  String get childEntryTeacherLabel => 'المدرس (اختياري)';

  @override
  String get childEntryTeacherHint => 'اسم المدرس';

  @override
  String get childEntryAdded => 'تمت الإضافة للجدول';

  @override
  String get childEntryUpdated => 'تم تعديل الجدول';

  @override
  String get childEntryDeleteTitle => 'حذف من الجدول؟';

  @override
  String childEntryDeleteMessage(String title) {
    return 'سيتم حذف \"$title\" من كل الأسابيع.';
  }

  @override
  String get childEntryDeleted => 'تم الحذف من الجدول';

  @override
  String get childFreeDay => 'يوم حر';

  @override
  String get childProgressWeekTitle => 'آخر ٧ أيام';

  @override
  String childProgressSummary(int completed, int expected) {
    return 'تم إنجاز $completed من $expected';
  }

  @override
  String get childProgressNoData => 'لم تكن هناك جلسات مستحقة في آخر ٧ أيام.';

  @override
  String get childProgressDone => 'تم';

  @override
  String get childProgressMissed => 'فاتت';

  @override
  String get childTodayTitle => 'اليوم';

  @override
  String get childTodayEmpty => 'لا يوجد شيء في جدول اليوم.';

  @override
  String get childMarkDone => 'تم';

  @override
  String get childMarkedDone => 'تم تسجيل الإنجاز';

  @override
  String get childMarkDoneNotYet => 'يمكنك تسجيله بعد أن يبدأ.';

  @override
  String get aiAnswerDisclaimer =>
      'هذه الإجابة مولّدة بالذكاء الاصطناعي وقد تحتوي على أخطاء. راجع الخطوات والنتيجة النهائية قبل الاعتماد عليها.';
}
