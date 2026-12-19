// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Hayalo';

  @override
  String get next => 'التالي';

  @override
  String get back => 'رجوع';

  @override
  String get cancel => 'إلغاء';

  @override
  String get ok => 'حسنًا';

  @override
  String get save => 'حفظ';

  @override
  String get close => 'إغلاق';

  @override
  String get onboardingLanguageTitle => 'اختر لغتك';

  @override
  String get onboardingPaperTitle => 'أحضر ورقة وقلم رصاص!';

  @override
  String get onboardingPaperBody =>
      'يُستخدم Hayalo مع ورق حقيقي وقلم رصاص حقيقي. يشاهد طفلك كل خطوة على الشاشة ثم يرسمها على الورق.';

  @override
  String get onboardingProfileTitle => 'من سيرسم؟';

  @override
  String get onboardingInterestsTitle => 'ماذا تحب أن ترسم؟';

  @override
  String get onboardingInterestsHint => 'اختر ما تشاء.';

  @override
  String get onboardingStart => 'لنبدأ الرسم';

  @override
  String get interestSea => 'البحر';

  @override
  String get interestAnimals => 'الحيوانات';

  @override
  String get interestCute => 'أشياء لطيفة';

  @override
  String get interestDinosaurs => 'الديناصورات';

  @override
  String get interestSpace => 'الفضاء';

  @override
  String get interestFairy => 'الحكايات';

  @override
  String get profileName => 'الاسم';

  @override
  String get profileAvatar => 'اختر صديقًا';

  @override
  String get profileAge => 'العمر';

  @override
  String get profileLeftHanded => 'أعسر';

  @override
  String get profileLeftHandedHint =>
      'تُعرض الرسوم معكوسة حتى لا تغطي اليد التي ترسم الخطوط.';

  @override
  String get profilePickTitle => 'من سيرسم اليوم؟';

  @override
  String get profileAdd => 'إضافة';

  @override
  String get profileEdit => 'تعديل الملف';

  @override
  String get profileNew => 'ملف جديد';

  @override
  String get profileDelete => 'حذف الملف';

  @override
  String get profileDeleteTitle => 'هل تريد حذف هذا الملف؟';

  @override
  String profileDeleteBody(String name) {
    return 'ستُحذف رسوم $name وتقدّمه وعالمه من هذا الجهاز. لا يمكن التراجع عن ذلك.';
  }

  @override
  String get profileDeleteConfirm => 'حذف';

  @override
  String get mapGallery => 'رسوماتي';

  @override
  String get mapSwitchProfile => 'تغيير الملف';

  @override
  String get mapLessonLocked => 'أنهِ الرسمة السابقة أولًا.';

  @override
  String get mapComingSoon => 'رسوم جديدة قريبًا!';

  @override
  String get mapEmpty => 'لا توجد رسوم لتعلّمها بعد.';

  @override
  String playerStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get playerPrevious => 'الخطوة السابقة';

  @override
  String get playerNext => 'الخطوة التالية';

  @override
  String get playerReplay => 'أعد العرض';

  @override
  String get playerDone => 'انتهيت!';

  @override
  String get playerSoundOn => 'الصوت مفعّل';

  @override
  String get playerSoundOff => 'الصوت متوقف';

  @override
  String get playerSpeed => 'السرعة';

  @override
  String get playerLessonMissing => 'هذه الرسمة غير متاحة.';

  @override
  String doneTitle(String name) {
    return 'أحسنت يا $name!';
  }

  @override
  String get doneBody => 'أنهيت رسمتك. التقط صورة لها وشاهدها تتحرك!';

  @override
  String get doneTakePhoto => 'التقط صورة';

  @override
  String get doneBackToMap => 'العودة إلى الخريطة';

  @override
  String get galleryTitle => 'رسوماتي';

  @override
  String get galleryEmpty => 'هنا ستعيش رسوماتك. التقط صورة لإحداها!';

  @override
  String get galleryAdd => 'إضافة صورة';

  @override
  String get galleryFreeDrawing => 'رسمتي الخاصة';

  @override
  String get gateTitle => 'للكبار فقط';

  @override
  String get gateBody => 'اطلب من شخص كبير أن يحل هذا.';

  @override
  String gateQuestion(int a, int b) {
    return '$a × $b = ?';
  }

  @override
  String get gateAnswer => 'الإجابة';

  @override
  String get gateWrong => 'هذا غير صحيح. جرّب هذه.';

  @override
  String get cameraExplainTitle => 'الوصول إلى الكاميرا';

  @override
  String get cameraExplainBody =>
      'يستخدم Hayalo الكاميرا فقط لتصوير رسوم طفلك. تبقى الصور على هذا الجهاز، ولا يرسلها Hayalo إلى أي مكان أبدًا.';

  @override
  String get cameraExplainContinue => 'متابعة';

  @override
  String get cameraUnavailable =>
      'تعذّر فتح الكاميرا. تحقّق من إذن الكاميرا في إعدادات الجهاز.';

  @override
  String get cameraHint => 'اجعل الورقة كلها داخل الإطار.';

  @override
  String get cameraShutter => 'التقط صورة';

  @override
  String get processingTitle => 'رسمتك تدبّ فيها الحياة…';

  @override
  String get aliveTitle => 'رسمتك صارت حيّة!';

  @override
  String alivePraise(String name) {
    return 'يا لها من رسمة رائعة يا $name!';
  }

  @override
  String get aliveAgain => 'ارسم مرة أخرى';

  @override
  String get aliveContinue => 'متابعة';

  @override
  String get cornersHint => 'لم أجد الورقة. اسحب النقاط الأربع إلى زواياها.';

  @override
  String get cornersSkip => 'اتركها هكذا';

  @override
  String get playerTrace => 'شفّ على الورق بالكاميرا';

  @override
  String get traceHint =>
      'أسند الهاتف إلى كوب لتنظر الكاميرا إلى ورقتك. اسحب الخطوط وكبّرها لتطابق الورقة.';

  @override
  String get traceOpacity => 'وضوح الخطوط';

  @override
  String get traceLock => 'قفل الشاشة';

  @override
  String get traceUnlock => 'اضغط مطوّلًا لفتح القفل';

  @override
  String get mapWorld => 'عالمي';

  @override
  String get worldEmpty =>
      'أحضر رسوماتك إلى هنا! اضغط «أضف إلى عالمي» عندما تصبح رسمتك حيّة.';

  @override
  String get sceneOcean => 'المحيط';

  @override
  String get sceneForest => 'الغابة';

  @override
  String get sceneSky => 'السماء';

  @override
  String get sceneRoom => 'الغرفة';

  @override
  String get sceneValley => 'وادي الديناصورات';

  @override
  String get sceneSpace => 'الفضاء';

  @override
  String get sceneFairyland => 'أرض الحكايات';

  @override
  String get aliveAddWorld => 'أضف إلى عالمي';

  @override
  String get aliveSeeWorld => 'شاهدها في عالمي';

  @override
  String get parentTitle => 'الوالدان';

  @override
  String get parentMinutesThisWeek => 'دقائق رسم هذا الأسبوع';

  @override
  String get parentLessonsDone => 'رسوم تم تعلّمها';

  @override
  String get parentSkills => 'المهارات';

  @override
  String get parentNothingYet => 'لا شيء بعد.';

  @override
  String get parentThenNow => 'قبل / الآن';

  @override
  String get parentThenNowHint =>
      'عندما تُرسم الرسمة نفسها مرة أخرى بعد 30 يومًا على الأقل، تظهر الأولى والأحدث هنا جنبًا إلى جنب.';

  @override
  String get parentThen => 'قبل';

  @override
  String get parentNow => 'الآن';

  @override
  String get parentRecent => 'أحدث الرسوم';

  @override
  String get parentUnlockAll => 'افتح كل الرسوم';

  @override
  String get parentSubscribed => 'كل الرسوم مفتوحة. شكرًا لك!';

  @override
  String get skillOval => 'الأشكال البيضوية';

  @override
  String get skillTriangle => 'المثلثات';

  @override
  String get skillCircle => 'الدوائر';

  @override
  String get skillLine => 'الخطوط';

  @override
  String get skillCurve => 'المنحنيات';

  @override
  String get skillPattern => 'الزخارف';

  @override
  String get skillSymmetry => 'التماثل';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsSound => 'التعليق الصوتي والأصوات';

  @override
  String get settingsNotifications => 'تذكير يومي بالرسم';

  @override
  String get settingsNotificationsHint => 'قادم في إصدار لاحق.';

  @override
  String get settingsProfiles => 'الأطفال';

  @override
  String get settingsRestore => 'استعادة المشتريات';

  @override
  String get settingsRestoreAsked => 'طلبنا من المتجر المشتريات السابقة.';

  @override
  String get settingsRedeem => 'استخدام رمز عرض';

  @override
  String get settingsAccessCode => 'رمز الدخول';

  @override
  String get settingsAccessCodeWrong => 'هذا الرمز غير صالح.';

  @override
  String get settingsPrivacy => 'الخصوصية';

  @override
  String get settingsPrivacyBody =>
      'لا يجمع Hayalo أي بيانات. لا حسابات ولا تحليلات ولا إعلانات. تبقى الرسوم على هذا الجهاز، ولا تخرج منه إلا إذا شاركها أحد الوالدين من قائمة المشاركة في الهاتف. حركة الشبكة الوحيدة هي عمليات الشراء عبر App Store أو Google Play.';

  @override
  String get paywallTitle => 'كل Hayalo لعائلتك';

  @override
  String get paywallFirstTitle => 'أنهى طفلك رسمته الأولى!';

  @override
  String get paywallThanks => 'شكرًا لك! كل الرسوم مفتوحة الآن.';

  @override
  String get paywallPointLessons =>
      'كل مسارات الرسم، والرسوم الجديدة عند صدورها';

  @override
  String get paywallPointProfiles => 'حتى 5 أطفال على هذا الجهاز';

  @override
  String get paywallPointNoAds => 'بلا إعلانات أبدًا';

  @override
  String get paywallPointOffline => 'يعمل دون إنترنت، وتبقى الرسوم على الجهاز';

  @override
  String get paywallStoreUnavailable =>
      'لا يمكن الوصول إلى المتجر الآن. تبقى الرسوم المجانية مفتوحة.';

  @override
  String get paywallYearly => 'سنوي';

  @override
  String get paywallMonthly => 'شهري';

  @override
  String get paywallLifetime => 'للأبد (دفعة واحدة)';

  @override
  String get paywallTrial => '7 أيام مجانًا، ثم سنويًا';

  @override
  String get paywallLegal =>
      'تتجدد الاشتراكات تلقائيًا ويمكن إلغاؤها في أي وقت من إعدادات الحساب في المتجر.';

  @override
  String gateWords(String words) {
    return 'اكتب هذا العدد بالأرقام: $words';
  }

  @override
  String get gateHundreds => '';

  @override
  String get gateTens => '';

  @override
  String get gateTeens => '';

  @override
  String get gateOnes => '';

  @override
  String get gateTensJoin => '';

  @override
  String get reviewTitle => 'هل يعجبك Hayalo؟';

  @override
  String get reviewBody =>
      'أعاد طفلك الحياة إلى ثلاث رسوم. تقييم قصير يساعد عائلات أخرى على اكتشاف Hayalo.';

  @override
  String get reviewYes => 'قيّم Hayalo';

  @override
  String get reviewLater => 'ليس الآن';

  @override
  String get share => 'مشاركة';

  @override
  String get clipMaking => 'جارٍ إعداد الفيديو…';

  @override
  String get clipTagline => 'ارسمها وشاهدها تتحرك.';

  @override
  String get shareText => 'رُسمت على الورق، ودبّت فيها الحياة مع Hayalo.';

  @override
  String get clipFailed => 'تعذّر إعداد الفيديو.';

  @override
  String get skillSquare => 'المربعات';

  @override
  String get skillArc => 'الأقواس';

  @override
  String get skillWavyLine => 'الخطوط المتموجة';

  @override
  String get skillZigzag => 'الخطوط المتعرجة';

  @override
  String get skillSpiral => 'الحلزونات';

  @override
  String get skillStar => 'النجوم';

  @override
  String get questTitle => 'مهمة اليوم';

  @override
  String questLesson(String title) {
    return 'رسمة اليوم: $title';
  }

  @override
  String get questOwn => 'ارسم ما تحب، ثم التقط صورة له!';

  @override
  String get questHint => 'تكتمل المهمة عندما تصبح رسمتك حيّة.';

  @override
  String get questStart => 'ابدأ';

  @override
  String get questDone => 'تمّت!';

  @override
  String questStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم متتالٍ',
      many: '$count يومًا متتاليًا',
      few: '$count أيام متتالية',
      two: 'يومان متتاليان',
      one: 'يوم واحد متتالٍ',
    );
    return '$_temp0';
  }

  @override
  String get aliveQuestDone => 'أنجزت مهمة اليوم!';

  @override
  String aliveNewBadge(String name) {
    return 'شارة جديدة: $name';
  }

  @override
  String get badgesTitle => 'شاراتي';

  @override
  String get mapBadges => 'شاراتي';

  @override
  String get badgeLocked => 'ليس بعد';

  @override
  String get badgeFirstDrawing => 'الرسمة الأولى';

  @override
  String get badgeFirstDrawingHow => 'صارت رسمتك الأولى حيّة.';

  @override
  String get badgeDrawings5 => 'خمس رسوم';

  @override
  String get badgeDrawings5How => 'صارت خمس من رسومك حيّة.';

  @override
  String get badgeDrawings20 => 'عشرون رسمة';

  @override
  String get badgeDrawings20How => 'صارت عشرون من رسومك حيّة.';

  @override
  String get badgeOwn3 => 'خيال واسع';

  @override
  String get badgeOwn3How => 'صارت ثلاث رسوم من خيالك حيّة.';

  @override
  String get badgeQuests3 => 'نجم المهام';

  @override
  String get badgeQuests3How => 'أنجزت مهمة اليوم ثلاث مرات.';

  @override
  String get badgeQuests10 => 'بطل المهام';

  @override
  String get badgeQuests10How => 'أنجزت مهمة اليوم عشر مرات.';

  @override
  String get badgeWorld10 => 'بانِي العالم';

  @override
  String get badgeWorld10How => 'تعيش عشر رسوم في عالمك.';

  @override
  String badgePath(String path) {
    return 'خبير $path';
  }

  @override
  String badgePathHow(String path) {
    return 'أنهيت كل دروس $path.';
  }

  @override
  String artBookButton(String year) {
    return 'كتاب فن $year (PDF)';
  }

  @override
  String get artBookHint => 'كل رسوم السنة في كتاب تطبعه وتحتفظ به.';

  @override
  String artBookYear(String year) {
    return 'رسوم $year';
  }

  @override
  String get artBookOwn => 'رسمتي الخاصة';

  @override
  String artBookSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رسمة',
      many: '$count رسمة',
      few: '$count رسوم',
      two: 'رسمتان',
      one: 'رسمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get artBookClosing => 'واصل الرسم!';

  @override
  String get artBookMaking => 'جارٍ إعداد الكتاب…';

  @override
  String get artBookFailed => 'تعذّر إعداد الكتاب.';

  @override
  String get artBookShareText => 'سنة من الرسوم مع Hayalo.';

  @override
  String get linkPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get linkTerms => 'شروط الاستخدام';

  @override
  String get paywallFailed => 'تعذّر إتمام عملية الشراء.';

  @override
  String get paywallPending =>
      'عملية الشراء بانتظار الموافقة. ستُفتح الرسوم فور الموافقة عليها.';

  @override
  String get photoSaveFailed => 'تعذّر حفظ الرسم. قد تكون ذاكرة الجهاز ممتلئة.';

  @override
  String get artworkDelete => 'حذف الرسم';

  @override
  String get artworkDeleteTitle => 'هل تريد حذف هذا الرسم؟';

  @override
  String get artworkDeleteBody =>
      'سيُحذف من هذا الجهاز ومن «عالمي». لا يمكن التراجع عن ذلك.';
}
