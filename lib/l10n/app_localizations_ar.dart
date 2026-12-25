// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'سهرة';

  @override
  String get appTagline => 'سهراتك وتذاكرك في مكان واحد';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonContinue => 'متابعة';

  @override
  String get commonSeeAll => 'عرض الكل';

  @override
  String get commonUndo => 'تراجع';

  @override
  String get commonLoading => 'جارٍ التحميل…';

  @override
  String get commonOr => 'أو';

  @override
  String get commonBack => 'رجوع';

  @override
  String get offlineBanner => 'أنت غير متصل: تذاكرك ومفضلاتك ما زالت متاحة';

  @override
  String get errorGeneric => 'حدث خطأ. أعد المحاولة بعد قليل.';

  @override
  String get errorNetwork => 'تعذّر الاتصال. تحقّق من الشبكة ثم أعد المحاولة.';

  @override
  String get errorTimeout => 'الخادم يستغرق وقتًا طويلًا للرد. أعد المحاولة.';

  @override
  String get errorServer => 'واجه الخادم مشكلة. أعد المحاولة لاحقًا.';

  @override
  String get errorUnauthorized => 'انتهت صلاحية الجلسة. سجّل الدخول من جديد.';

  @override
  String get errorNotFound => 'العنصر غير موجود.';

  @override
  String get errorLoadEvents => 'تعذّر تحميل الفعاليات.';

  @override
  String get errorPaymentService =>
      'تعذّر الوصول إلى خدمة الدفع. تحقّق من نشر Cloud Functions.';

  @override
  String get errorNotificationService =>
      'تعذّر الوصول إلى خدمة الإشعارات. تحقّق من نشر Cloud Functions.';

  @override
  String get errorForbidden => 'هذا الإجراء غير مسموح به لهذا الحساب.';

  @override
  String get authErrorInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authErrorUserDisabled => 'تم تعطيل هذا الحساب.';

  @override
  String get authErrorTooManyRequests =>
      'محاولات كثيرة. أعد المحاولة بعد بضع دقائق.';

  @override
  String get authErrorEmailInUse => 'يوجد حساب مسجّل بهذا البريد الإلكتروني.';

  @override
  String get authErrorWeakPassword => 'كلمة المرور ضعيفة جدًا.';

  @override
  String get authErrorOperationNotAllowed =>
      'طريقة تسجيل الدخول هذه غير مفعّلة في لوحة Firebase.';

  @override
  String get authErrorAccountExists =>
      'هذا البريد مرتبط بطريقة تسجيل دخول أخرى.';

  @override
  String get authErrorGoogleCancelled => 'تم إلغاء تسجيل الدخول عبر Google.';

  @override
  String get authErrorGoogleConfig =>
      'تسجيل الدخول عبر Google غير مهيّأ: أضف بصمة SHA-1 وفعّل Google في Firebase.';

  @override
  String get validationRequired => 'هذا الحقل إلزامي.';

  @override
  String get validationEmailRequired => 'أدخل بريدك الإلكتروني.';

  @override
  String get validationEmailInvalid =>
      'بريد إلكتروني غير صالح (مثال: name@example.com).';

  @override
  String get validationPasswordRequired => 'أدخل كلمة المرور.';

  @override
  String validationPasswordLength(int min) {
    return '$min أحرف على الأقل.';
  }

  @override
  String get validationPasswordUppercase =>
      'أضف حرفًا كبيرًا واحدًا على الأقل.';

  @override
  String get validationPasswordDigit => 'أضف رقمًا واحدًا على الأقل.';

  @override
  String get validationPasswordMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get validationNameShort => 'يجب أن يتكوّن الاسم من 3 أحرف على الأقل.';

  @override
  String get validationNameInvalid => 'لا يمكن أن يحتوي الاسم على أرقام.';

  @override
  String get validationPhoneInvalid =>
      'رقم تونسي غير صالح: 8 أرقام، مثال ⁦22 123 456⁩.';

  @override
  String get validationTermsRequired => 'وافق على الشروط للمتابعة.';

  @override
  String get validationTierRequired => 'اختر نوع التذكرة.';

  @override
  String validationQuantityRange(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'اختر بين 1 و$max تذكرة.',
      many: 'اختر بين 1 و$max تذكرة.',
      few: 'اختر بين 1 و$max تذاكر.',
      two: 'اختر تذكرة واحدة أو تذكرتين.',
      one: 'يمكنك اختيار تذكرة واحدة فقط.',
      zero: 'لا توجد تذاكر متاحة.',
    );
    return '$_temp0';
  }

  @override
  String get validationPriceInvalid =>
      'السعر بين 1 و10000، بمنزلتين عشريتين على الأكثر (مثال: 35.5).';

  @override
  String get validationIntInvalid =>
      'عدد صحيح بين 1 و100000، دون فاصل الآلاف (مثال: 1500).';

  @override
  String validationCapacityBelowSold(int sold) {
    String _temp0 = intl.Intl.pluralLogic(
      sold,
      locale: localeName,
      other: 'لا يمكن أن تقل السعة عن $sold تذكرة مبيعة.',
      many: 'لا يمكن أن تقل السعة عن $sold تذكرة مبيعة.',
      few: 'لا يمكن أن تقل السعة عن $sold تذاكر مبيعة.',
      two: 'لا يمكن أن تقل السعة عن تذكرتين مبيعتين.',
      one: 'لا يمكن أن تقل السعة عن تذكرة واحدة مبيعة.',
      zero: 'لا يمكن أن تقل السعة عن عدد التذاكر المبيعة.',
    );
    return '$_temp0';
  }

  @override
  String get validationUrlInvalid => 'رابط غير صالح: يجب أن يبدأ بـ ⁦https://⁩';

  @override
  String get validationDateRequired => 'اختر تاريخًا.';

  @override
  String get validationDateFuture => 'يجب أن يكون التاريخ في المستقبل.';

  @override
  String validationMaxLength(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max حرف كحد أقصى.',
      many: '$max حرفًا كحد أقصى.',
      few: '$max أحرف كحد أقصى.',
      two: 'حرفان كحد أقصى.',
      one: 'حرف واحد كحد أقصى.',
      zero: 'لا يُسمح بأي حرف.',
    );
    return '$_temp0';
  }

  @override
  String get validationLatitude => 'خط العرض بين ⁦-90⁩ و90.';

  @override
  String get validationLongitude => 'خط الطول بين ⁦-180⁩ و180.';

  @override
  String get validationVipCapacity => 'أدخل عدد مقاعد VIP.';

  @override
  String get validationCityRequired => 'اختر مدينة.';

  @override
  String get validationCategoryRequired => 'اختر فئة.';

  @override
  String get onboardingTitle1 => 'كل سهراتك في مكان واحد';

  @override
  String get onboardingBody1 =>
      'حفلات ومهرجانات ومسرح ومباريات: اكتشف ما يحدث بالقرب منك.';

  @override
  String get onboardingTitle2 => 'احجز في ثوانٍ';

  @override
  String get onboardingBody2 =>
      'ادفع بالبطاقة أو عبر Konnect واستلم التأكيد فورًا.';

  @override
  String get onboardingTitle3 => 'تذاكرك متاحة حتى دون شبكة';

  @override
  String get onboardingBody3 =>
      'رمز QR الخاص بك يبقى متاحًا دون اتصال حتى باب الدخول.';

  @override
  String get onboardingSkip => 'تخطٍّ';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingStart => 'لنبدأ';

  @override
  String get loginTitle => 'مرحبًا بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول لتجد تذاكرك.';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get loginForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get loginWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get loginNoAccount => 'ليس لديك حساب؟';

  @override
  String get loginCreateAccount => 'إنشاء حساب';

  @override
  String get registerTitle => 'إنشاء حساب';

  @override
  String get registerSubtitle =>
      'بعض المعلومات وتصبح سهرتك القادمة في متناول يدك.';

  @override
  String get fullNameLabel => 'الاسم الكامل';

  @override
  String get phoneLabel => 'الهاتف';

  @override
  String get phoneHint => '22 123 456';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get passwordStrengthWeak => 'ضعيفة';

  @override
  String get passwordStrengthMedium => 'متوسطة';

  @override
  String get passwordStrengthStrong => 'قوية';

  @override
  String passwordStrengthLabel(String level) {
    return 'قوة كلمة المرور: $level';
  }

  @override
  String get registerTerms => 'أوافق على شروط الاستخدام وسياسة الخصوصية';

  @override
  String get registerButton => 'إنشاء حسابي';

  @override
  String get registerHaveAccount => 'لديك حساب؟';

  @override
  String get registerLogin => 'تسجيل الدخول';

  @override
  String registerSuccess(String name) {
    return 'مرحبًا $name! أرسلنا إليك رسالة للتحقق من بريدك.';
  }

  @override
  String get forgotTitle => 'نسيت كلمة المرور';

  @override
  String get forgotSubtitle =>
      'أدخل بريدك الإلكتروني وستصلك رسالة لاختيار كلمة مرور جديدة.';

  @override
  String get forgotButton => 'إرسال الرابط';

  @override
  String get forgotSentTitle => 'تفقّد بريدك';

  @override
  String forgotSentBody(String email) {
    return 'أرسلنا رابط إعادة التعيين إلى $email.';
  }

  @override
  String get forgotBackToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get navExplore => 'استكشاف';

  @override
  String get navTickets => 'التذاكر';

  @override
  String get navAssistant => 'المساعد';

  @override
  String get navProfile => 'حسابي';

  @override
  String get menuOpen => 'فتح القائمة';

  @override
  String get drawerFavorites => 'مفضلاتي';

  @override
  String get drawerNotifications => 'الإشعارات';

  @override
  String get drawerPayments => 'مدفوعاتي';

  @override
  String get drawerSettings => 'الإعدادات';

  @override
  String get drawerOrganizer => 'فضاء المنظّم';

  @override
  String get drawerLogout => 'تسجيل الخروج';

  @override
  String get drawerDarkMode => 'الوضع الداكن';

  @override
  String get logoutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get logoutConfirmBody => 'تبقى تذاكرك محفوظة في حسابك.';

  @override
  String get themeToggleTooltip => 'تغيير المظهر';

  @override
  String get languageTooltip => 'تغيير اللغة';

  @override
  String greetingMorning(String name) {
    return 'صباح الخير $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'طاب يومك $name';
  }

  @override
  String greetingEvening(String name) {
    return 'مساء الخير $name';
  }

  @override
  String get exploreSubtitle => 'اعثر على سهرتك القادمة.';

  @override
  String get searchHint => 'حفلة، مدينة، فنان…';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get categoryAll => 'الكل';

  @override
  String get categoryConcert => 'حفلات';

  @override
  String get categoryFestival => 'مهرجانات';

  @override
  String get categoryTheatre => 'مسرح';

  @override
  String get categorySport => 'رياضة';

  @override
  String get categoryConference => 'محاضرات';

  @override
  String get categoryComedy => 'كوميديا';

  @override
  String get exploreFeatured => 'أبرز الفعاليات';

  @override
  String get exploreForYou => 'مقترحة لك';

  @override
  String get exploreForYouHint => 'محسوبة على هاتفك حسب مفضلاتك وحجوزاتك';

  @override
  String get exploreUpcoming => 'الفعاليات القادمة';

  @override
  String exploreResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
      zero: 'لا توجد نتائج',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoResultsTitle => 'لم نجد أي فعالية';

  @override
  String get exploreNoResultsBody => 'جرّب كلمة أو فئة أخرى.';

  @override
  String get exploreClearFilters => 'مسح عوامل التصفية';

  @override
  String get exploreEmptyTitle => 'لا توجد فعاليات حاليًا';

  @override
  String get exploreEmptyBody =>
      'الكتالوج فارغ. يمكن للمنظّم استيراد فعاليات العرض من فضاء المنظّم.';

  @override
  String exploreCachedData(String date) {
    return 'دون اتصال: كتالوج محفوظ بتاريخ $date';
  }

  @override
  String priceFrom(String price) {
    return 'ابتداءً من $price';
  }

  @override
  String get soldOut => 'نفدت التذاكر';

  @override
  String seatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $count مقعد',
      many: 'بقي $count مقعدًا',
      few: 'بقيت $count مقاعد',
      two: 'بقي مقعدان',
      one: 'بقي مقعد واحد',
      zero: 'لم يبقَ أي مقعد',
    );
    return '$_temp0';
  }

  @override
  String get notificationsTooltip => 'الإشعارات';

  @override
  String get eventDetailsAbout => 'عن الفعالية';

  @override
  String get eventReadMore => 'قراءة المزيد';

  @override
  String get eventReadLess => 'عرض أقل';

  @override
  String eventOrganizer(String name) {
    return 'من تنظيم ⁨$name⁩';
  }

  @override
  String get eventOpenMap => 'عرض الاتجاهات';

  @override
  String get eventTickets => 'التذاكر';

  @override
  String get eventBook => 'احجز';

  @override
  String get eventPast => 'انتهت الفعالية';

  @override
  String get eventArtistTitle => 'الفنان';

  @override
  String get eventArtistCta => 'اكتشف الفنان';

  @override
  String get eventAddFavorite => 'إضافة إلى المفضلة';

  @override
  String get eventRemoveFavorite => 'إزالة من المفضلة';

  @override
  String get favoriteAdded => 'أُضيفت إلى مفضلاتك.';

  @override
  String get favoriteRemoved => 'أُزيلت من مفضلاتك.';

  @override
  String get weatherTitle => 'الطقس المتوقع';

  @override
  String get weatherUnavailable => 'تظهر التوقعات قبل 16 يومًا من الفعالية.';

  @override
  String get weatherNoLocation => 'المكان دون إحداثيات: الطقس غير متاح.';

  @override
  String get weatherError => 'الطقس غير متاح حاليًا.';

  @override
  String weatherRain(int percent) {
    return 'احتمال المطر: $percent٪';
  }

  @override
  String get weatherClear => 'سماء صافية';

  @override
  String get weatherPartlyCloudy => 'غائم جزئيًا';

  @override
  String get weatherCloudy => 'غائم';

  @override
  String get weatherFog => 'ضباب';

  @override
  String get weatherDrizzle => 'رذاذ';

  @override
  String get weatherRainLabel => 'مطر';

  @override
  String get weatherSnow => 'ثلج';

  @override
  String get weatherStorm => 'عاصفة رعدية';

  @override
  String get tierStandard => 'عادية';

  @override
  String get tierVip => 'VIP';

  @override
  String tierAvailability(int available, int capacity) {
    return '$available من $capacity متاحة';
  }

  @override
  String get artistTitle => 'الفنان';

  @override
  String artistFans(String count) {
    return '$count معجب';
  }

  @override
  String artistAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ألبوم',
      many: '$count ألبومًا',
      few: '$count ألبومات',
      two: 'ألبومان',
      one: 'ألبوم واحد',
      zero: 'لا توجد ألبومات',
    );
    return '$_temp0';
  }

  @override
  String get artistTopTracks => 'الأغاني الأكثر استماعًا';

  @override
  String get artistOpenDeezer => 'فتح في Deezer';

  @override
  String get artistNotFoundTitle => 'الفنان غير موجود';

  @override
  String artistNotFoundBody(String name) {
    return 'لم يجد Deezer ‏«⁨$name⁩».';
  }

  @override
  String get artistPlayPreview => 'استمع إلى مقتطف';

  @override
  String get artistStopPreview => 'إيقاف المقتطف';

  @override
  String get artistSource => 'البيانات والمقتطفات: واجهة Deezer';

  @override
  String get artistNoTracks => 'لا توجد أغانٍ متاحة.';

  @override
  String get bookingTitle => 'الحجز';

  @override
  String get bookingStepTickets => 'التذاكر';

  @override
  String get bookingStepPayment => 'الدفع';

  @override
  String get bookingStepDone => 'التأكيد';

  @override
  String get bookingChooseTier => 'نوع التذكرة';

  @override
  String get bookingQuantity => 'عدد التذاكر';

  @override
  String get bookingDecrease => 'حذف تذكرة';

  @override
  String get bookingIncrease => 'إضافة تذكرة';

  @override
  String get bookingAttendee => 'صاحب التذاكر';

  @override
  String get bookingTotal => 'المجموع';

  @override
  String get bookingContinue => 'المتابعة إلى الدفع';

  @override
  String get bookingMaxPerOrder => '10 تذاكر كحد أقصى في الطلب الواحد.';

  @override
  String get checkoutTitle => 'الدفع';

  @override
  String get checkoutSummary => 'الملخّص';

  @override
  String get checkoutMethod => 'طريقة الدفع';

  @override
  String get checkoutStripe => 'بطاقة بنكية';

  @override
  String checkoutStripeHint(String amount) {
    return 'Stripe في الوضع التجريبي، المبلغ المقتطع: $amount';
  }

  @override
  String get checkoutKonnect => 'Konnect';

  @override
  String get checkoutKonnectHint =>
      'محفظة أو بطاقة أو e-DINAR، بالدينار (وضع تجريبي)';

  @override
  String get checkoutTestModeStripe =>
      'وضع تجريبي: البطاقة 4242 4242 4242 4242 وتاريخ مستقبلي ورمز CVC 123.';

  @override
  String get checkoutTestModeKonnect =>
      'وضع تجريبي: لا يتم اقتطاع أي مبلغ حقيقي. اتبع التعليمات في صفحة Konnect.';

  @override
  String checkoutPay(String amount) {
    return 'ادفع $amount';
  }

  @override
  String get checkoutPreparing => 'جارٍ تجهيز الدفع…';

  @override
  String get checkoutConfirming => 'جارٍ التحقق من الدفع…';

  @override
  String get checkoutCancelled => 'أُلغي الدفع. لم يُقتطع أي مبلغ.';

  @override
  String get checkoutFailed => 'فشل الدفع. لم تُصدر أي تذكرة.';

  @override
  String get checkoutNotCompleted => 'لم يكتمل الدفع: لم يتم تأكيد الحجز.';

  @override
  String get checkoutSoldOut => 'لم تعد هناك مقاعد كافية. تم استرجاع المبلغ.';

  @override
  String get checkoutSoldOutNoCharge =>
      'لم تعد هناك مقاعد كافية. لم يُقتطع أي مبلغ.';

  @override
  String get checkoutSoldOutRefundPending =>
      'لم تعد هناك مقاعد كافية. استرجاع المبلغ قيد المعالجة.';

  @override
  String get checkoutBookingClosed =>
      'لم يعد هذا الحجز صالحًا. إذا اقتُطع منك أي مبلغ، فقد تم استرجاعه.';

  @override
  String get checkoutBookingClosedRefunded =>
      'لم يعد هذا الحجز صالحًا: تم استرجاع المبلغ المدفوع.';

  @override
  String get checkoutBookingClosedRefundPending =>
      'لم يعد هذا الحجز صالحًا: استرجاع المبلغ قيد المعالجة.';

  @override
  String get checkoutVerificationUnavailable =>
      'يتعذّر التحقق من الدفع حاليًا. إذا اقتُطع منك المبلغ، فسيتم تأكيد تذكرتك تلقائيًا.';

  @override
  String get checkoutVerifyPayment => 'التحقق من الدفع';

  @override
  String get checkoutPaymentUnverified =>
      'ربما تمّ الدفع، لكن تعذّر التحقق منه حتى الآن. لا تدفع مرة ثانية: اضغط على «التحقق من الدفع». إذا اقتُطع منك المبلغ، فسيتم تأكيد تذكرتك تلقائيًا.';

  @override
  String get checkoutKonnectPending =>
      'لم تؤكّد Konnect هذا الدفع بعد. إذا كنت قد دفعت، فتحقّق منه بعد لحظات، وإلا فاستأنفه.';

  @override
  String get checkoutResumePayment => 'استئناف الدفع';

  @override
  String get checkoutPreviousPending =>
      'هناك عملية دفع جارية لهذه الفعالية. أكملها أو تحقّق منها قبل بدء عملية أخرى.';

  @override
  String get checkoutAlreadyPaid =>
      'تمّ دفعك السابق بنجاح: هذه تذكرتك. لم يُقتطع أي مبلغ إضافي.';

  @override
  String get checkoutEventPast =>
      'لقد بدأت هذه الفعالية، ولم يعد حجزها ممكنًا.';

  @override
  String get checkoutEventUnavailable => 'لا يمكن حجز هذه الفعالية حاليًا.';

  @override
  String get checkoutInvalidOrder =>
      'رُفض الطلب: تحقّق من نوع التذكرة والكمية وبيانات صاحب التذكرة.';

  @override
  String get checkoutStripeMissing =>
      'مفتاح Stripe التجريبي غير موجود: تحقّق من STRIPE_PUBLISHABLE_KEY.';

  @override
  String get checkoutGatewayNotConfigured =>
      'وسيلة الدفع هذه غير مهيّأة بعد. اختر الوسيلة الأخرى: لم يُقتطع أي مبلغ.';

  @override
  String get checkoutSecure =>
      'تُدخل بيانات بطاقتك لدى Stripe أو Konnect، ولا تمر أبدًا عبر سهرة.';

  @override
  String get konnectTitle => 'الدفع عبر Konnect';

  @override
  String get konnectVerify => 'دفعت';

  @override
  String get konnectAbandonTitle => 'التخلي عن الدفع؟';

  @override
  String get konnectAbandonBody => 'سيتم إلغاء حجزك.';

  @override
  String get konnectAbandon => 'التخلي';

  @override
  String get konnectStay => 'مواصلة الدفع';

  @override
  String get konnectLoadError => 'تعذّر عرض صفحة الدفع.';

  @override
  String get konnectRefused =>
      'رُفض الدفع. يمكنك إعادة المحاولة، ببطاقة أخرى مثلًا.';

  @override
  String get confirmationTitle => 'تم الحجز!';

  @override
  String get confirmationBody =>
      'تذكرتك جاهزة. إشعار التأكيد في طريقه إلى هاتفك.';

  @override
  String get confirmationPending => 'تم استلام الدفع، جارٍ إصدار التذكرة…';

  @override
  String get confirmationViewTickets => 'عرض تذاكري';

  @override
  String get confirmationBackHome => 'العودة إلى الرئيسية';

  @override
  String bookingReference(String ref) {
    return 'المرجع $ref';
  }

  @override
  String get ticketsTitle => 'تذاكري';

  @override
  String get ticketsUpcoming => 'القادمة';

  @override
  String get ticketsPast => 'السابقة';

  @override
  String get ticketsCancelled => 'الملغاة';

  @override
  String get ticketsEmptyUpcomingTitle => 'لا توجد تذاكر قادمة';

  @override
  String get ticketsEmptyUpcomingBody => 'سهرتك القادمة في انتظارك.';

  @override
  String get ticketsEmptyPastTitle => 'لا ذكريات بعد';

  @override
  String get ticketsEmptyPastBody => 'ستظهر هنا الفعاليات التي حضرتها.';

  @override
  String get ticketsEmptyCancelledTitle => 'لا توجد إلغاءات';

  @override
  String get ticketsEmptyCancelledBody =>
      'ستظهر هنا الحجوزات الملغاة أو غير المدفوعة.';

  @override
  String get ticketsExplore => 'استكشاف الفعاليات';

  @override
  String get ticketsOfflineNote => 'دون اتصال: تذاكر محفوظة على هذا الهاتف';

  @override
  String ticketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تذكرة',
      many: '$count تذكرة',
      few: '$count تذاكر',
      two: 'تذكرتان',
      one: 'تذكرة واحدة',
      zero: 'لا توجد تذاكر',
    );
    return '$_temp0';
  }

  @override
  String get ticketDetailsTitle => 'تذكرتي';

  @override
  String get ticketShowAtEntrance => 'قدّم رمز QR هذا عند الدخول';

  @override
  String get ticketQrLabel => 'رمز QR الخاص بالتذكرة';

  @override
  String get ticketHolder => 'صاحب التذكرة';

  @override
  String get ticketTier => 'الفئة';

  @override
  String get ticketQuantity => 'الكمية';

  @override
  String ticketPaidWith(String gateway) {
    return 'دُفعت عبر $gateway';
  }

  @override
  String get ticketCancel => 'إلغاء الحجز';

  @override
  String get ticketCancelTitle => 'إلغاء هذا الحجز؟';

  @override
  String get ticketCancelBody =>
      'ستُحرَّر مقاعدك. تُسترجع مدفوعات Stripe تلقائيًا.';

  @override
  String get ticketCancelled => 'تم إلغاء الحجز.';

  @override
  String get ticketCancelTooLate =>
      'لا يمكن الإلغاء قبل أقل من 24 ساعة من الفعالية.';

  @override
  String get ticketCancelUnavailable =>
      'لم يعد هذا الحجز ساريًا، لذا لا يمكن إلغاؤه.';

  @override
  String get ticketPaymentConfirmed => 'تم التحقق من الدفع: تذكرتك مؤكَّدة.';

  @override
  String get ticketNotFound => 'التذكرة غير موجودة. اتصل بالإنترنت لتحميلها.';

  @override
  String get ticketNotOnAccount => 'هذه التذكرة غير موجودة أو تخصّ حسابًا آخر.';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusConfirmed => 'مؤكَّد';

  @override
  String get statusCancelled => 'ملغى';

  @override
  String get statusFailed => 'فشل الدفع';

  @override
  String get statusExpired => 'منتهي الصلاحية';

  @override
  String get assistantTitle => 'مساعد سهرة';

  @override
  String get assistantIntroTitle => 'ماذا تريد أن تفعل؟';

  @override
  String get assistantIntroBody =>
      'صِف ما ترغب فيه، وسأقترح عليك فعاليات من الكتالوج.';

  @override
  String get assistantSuggestion1 => 'خرجة في تونس نهاية هذا الأسبوع؟';

  @override
  String get assistantSuggestion2 => 'حفلة بأقل من 50 د.ت';

  @override
  String get assistantSuggestion3 => 'فكرة لسهرة عائلية';

  @override
  String get assistantInputHint => 'اكتب رسالتك…';

  @override
  String get assistantSend => 'إرسال';

  @override
  String get assistantReset => 'محادثة جديدة';

  @override
  String get assistantThinking => 'المساعد يفكّر…';

  @override
  String get assistantOffline => 'يحتاج المساعد إلى اتصال بالإنترنت.';

  @override
  String get assistantErrorNotEnabled =>
      'المساعد غير مهيّأ على الخادم: مفتاح Gemini غير موجود أو مرفوض.';

  @override
  String get assistantErrorQuota => 'بلغت حد الاستخدام. أعد المحاولة لاحقًا.';

  @override
  String get assistantError => 'تعذّر على المساعد الرد.';

  @override
  String get assistantPoweredBy =>
      'إجابات مولّدة بواسطة Gemini: تحقّق من التفاصيل قبل الحجز.';

  @override
  String get profileTitle => 'حسابي';

  @override
  String get profileEdit => 'تعديل الحساب';

  @override
  String get profileUpcoming => 'القادمة';

  @override
  String get profileFavorites => 'المفضلة';

  @override
  String get profileSpent => 'المصروف';

  @override
  String get profileOrganizer => 'منظّم';

  @override
  String get editProfileTitle => 'تعديل الحساب';

  @override
  String get cityLabel => 'المدينة';

  @override
  String get profileSaved => 'تم حفظ الحساب.';

  @override
  String get emailReadOnly => 'لا يمكن تغيير البريد الإلكتروني.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get settingsTestNotification => 'إرسال إشعار تجريبي';

  @override
  String get settingsTestNotificationHint =>
      'يصل بعد 5 ثوانٍ: ضع التطبيق في الخلفية للتجربة.';

  @override
  String get settingsTestNotificationScheduled =>
      'تمت جدولة الإشعار: سيصل بعد 5 ثوانٍ.';

  @override
  String get settingsTestNotificationNotDelivered =>
      'لم يصل الإشعار إلى أي جهاز: اسمح لتطبيق سهرة بإرسال الإشعارات، ثم أعد تسجيل الدخول.';

  @override
  String get settingsTestNotificationTooSoon =>
      'انتظر 30 ثانية بين إشعارين تجريبيين.';

  @override
  String get settingsAds => 'الإعلانات';

  @override
  String get settingsTestAd => 'عرض إعلان بيني تجريبي';

  @override
  String get settingsTestAdHint =>
      'إعلان تجريبي من Google (AdMob)، دون حجز أو دفع.';

  @override
  String get settingsTestAdNotReady =>
      'الإعلان قيد التحميل، أعد المحاولة بعد بضع ثوانٍ.';

  @override
  String get settingsOfflineData => 'البيانات دون اتصال';

  @override
  String settingsLastSync(String date) {
    return 'تمت مزامنة الكتالوج في $date';
  }

  @override
  String get settingsNeverSynced => 'لم تتم مزامنة الكتالوج بعد';

  @override
  String get settingsClearCache => 'مسح ذاكرة الكتالوج';

  @override
  String get settingsCacheCleared => 'تم مسح ذاكرة الكتالوج.';

  @override
  String get settingsAbout => 'حول التطبيق';

  @override
  String settingsVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get notificationsEmptyTitle => 'لا جديد';

  @override
  String get notificationsEmptyBody => 'ستظهر هنا تأكيدات تذاكرك والتذكيرات.';

  @override
  String get notificationChannelName => 'الحجوزات';

  @override
  String get notificationChannelDescription =>
      'تأكيدات الحجز وتذكيرات بفعالياتك القادمة';

  @override
  String get favoritesTitle => 'مفضلاتي';

  @override
  String get favoritesEmptyTitle => 'لا توجد مفضلات';

  @override
  String get favoritesEmptyBody =>
      'المس قلب أي فعالية لتجدها هنا حتى دون اتصال.';

  @override
  String get transactionsTitle => 'مدفوعاتي';

  @override
  String get transactionsTotal => 'إجمالي المدفوع';

  @override
  String get transactionsEmptyTitle => 'لا توجد مدفوعات';

  @override
  String get transactionsEmptyBody =>
      'تُسجَّل هنا كل عملية دفع، ناجحة كانت أو لا.';

  @override
  String get txSucceeded => 'ناجحة';

  @override
  String get txFailed => 'فاشلة';

  @override
  String get txPending => 'قيد المعالجة';

  @override
  String get txRefunded => 'مسترجعة';

  @override
  String get txRefundPending => 'الاسترجاع قيد المعالجة';

  @override
  String get adminTitle => 'فضاء المنظّم';

  @override
  String get adminEvents => 'الفعاليات';

  @override
  String get adminBookings => 'الحجوزات';

  @override
  String get adminNewEvent => 'فعالية جديدة';

  @override
  String get adminImportDemo => 'استيراد فعاليات العرض';

  @override
  String get adminImportTitle => 'استيراد فعاليات العرض؟';

  @override
  String get adminImportBody =>
      'تُنشأ فعاليات العرض غير الموجودة في الكتالوج.\n\nأما فعاليات العرض التي انتهت فيُحدَّد لها تاريخ جديد قادم، مع الاحتفاظ بعدد المقاعد المبيعة، وتنتقل التذاكر المشتراة إلى التاريخ الجديد.\n\nلا تتغيّر الفعاليات القادمة ولا الفعاليات التي أنشأتها.';

  @override
  String get adminImportConfirm => 'استيراد';

  @override
  String adminImportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم إنشاء $count فعالية أو إعادة جدولتها.',
      many: 'تم إنشاء $count فعالية أو إعادة جدولتها.',
      few: 'تم إنشاء $count فعاليات أو إعادة جدولتها.',
      two: 'تم إنشاء فعاليتين أو إعادة جدولتهما.',
      one: 'تم إنشاء فعالية واحدة أو إعادة جدولتها.',
      zero: 'لا شيء للاستيراد: كل فعاليات العرض ما زالت قادمة.',
    );
    return '$_temp0';
  }

  @override
  String get adminDeleteTitle => 'حذف هذه الفعالية؟';

  @override
  String get adminDeleteBody => 'تبقى التذاكر المبيعة صالحة.';

  @override
  String get adminDeleted => 'تم حذف الفعالية.';

  @override
  String adminSold(int sold, int capacity) {
    return 'بيعت $sold من $capacity';
  }

  @override
  String get adminEmptyTitle => 'لا توجد فعاليات';

  @override
  String get adminEmptyBody =>
      'أنشئ فعالية أو استورد فعاليات العرض لملء الكتالوج.';

  @override
  String get adminNoBookings => 'لا توجد حجوزات بعد.';

  @override
  String get adminForbidden => 'الدخول مخصص للمنظّمين.';

  @override
  String get eventFormCreateTitle => 'فعالية جديدة';

  @override
  String get eventFormEditTitle => 'تعديل الفعالية';

  @override
  String get eventFormTitleLabel => 'العنوان';

  @override
  String get eventFormDescriptionLabel => 'الوصف';

  @override
  String get eventFormTranslationsHint =>
      'الفرنسية إلزامية، والإنجليزية والعربية اختياريتان.';

  @override
  String get eventFormCategory => 'الفئة';

  @override
  String get eventFormVenue => 'المكان';

  @override
  String get eventFormDate => 'التاريخ';

  @override
  String get eventFormTime => 'الساعة';

  @override
  String get eventFormImageUrl => 'الصورة (رابط https)';

  @override
  String get eventFormArtist => 'الفنان (اختياري)';

  @override
  String get eventFormArtistHint => 'الاسم كما يظهر في Deezer';

  @override
  String get eventFormLatitude => 'خط العرض';

  @override
  String get eventFormLongitude => 'خط الطول';

  @override
  String get eventFormStandardPrice => 'السعر العادي (د.ت)';

  @override
  String get eventFormStandardCapacity => 'المقاعد العادية';

  @override
  String get eventFormVipPrice => 'سعر VIP (د.ت، اختياري)';

  @override
  String get eventFormVipCapacity => 'مقاعد VIP';

  @override
  String get eventFormFeatured => 'إبراز الفعالية';

  @override
  String get eventFormOrganizer => 'المنظّم';

  @override
  String get eventFormSaved => 'تم حفظ الفعالية.';

  @override
  String get eventFormPricing => 'التذاكر';

  @override
  String get eventFormLocation => 'المكان والتاريخ';

  @override
  String get eventFormMedia => 'الصورة والفنان';

  @override
  String eventFormLanguageError(String language, String error) {
    return 'تبويب ⁨$language⁩: $error';
  }

  @override
  String get langFr => 'Français';

  @override
  String get langEn => 'English';

  @override
  String get langAr => 'العربية';

  @override
  String get currencySuffix => 'د.ت';

  @override
  String get listSeparator => '، ';
}
