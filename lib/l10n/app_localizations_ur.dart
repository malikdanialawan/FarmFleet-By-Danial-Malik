// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'فارم فلیٹ';

  @override
  String get welcome => 'فارم فلیٹ میں خوش آمدید';

  @override
  String get login => 'لاگ ان کریں';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get offline => 'آپ آف لائن ہیں';

  @override
  String get language => 'زبان';

  @override
  String get english => 'انگریزی';

  @override
  String get urdu => 'اردو';

  @override
  String get splashTitle => 'لوڈ ہو رہا ہے';

  @override
  String get languagePickTitle => 'زبان منتخب کریں';

  @override
  String get renterHomeTitle => 'کرایہ دار ہوم';

  @override
  String get ownerHomeTitle => 'مالک ہوم';

  @override
  String get adminHomeTitle => 'ایڈمن ہوم';

  @override
  String get loading => 'لوڈ ہو رہا ہے';

  @override
  String get badgeVerified => 'تصدیق شدہ';

  @override
  String get badgeTopLender => 'بہترین مالک';

  @override
  String get badgeFeatured => 'نمایاں';

  @override
  String get badgePro => 'پرو';

  @override
  String get badgePlus => 'پلس';

  @override
  String ratingStarSemantic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ستارے',
      one: '1 ستارہ',
    );
    return '$_temp0';
  }

  @override
  String unreadNotificationsCount(int count) {
    return '$count غیر پڑھی اطلاعات';
  }

  @override
  String get devComponentsTitle => 'ڈیزائن سسٹم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تاریک';

  @override
  String get devSectionTypography => 'ٹائپوگرافی اور قیمتیں';

  @override
  String get devHeadlineSample => 'قابلِ اعتماد زرعی مشینری کرایہ پر لیں';

  @override
  String get devBodySample =>
      'پنجاب اور سندھ بھر میں ٹریکٹر، ہارویسٹر اور لیزر لیولر دستیاب ہیں۔';

  @override
  String get devSectionButtons => 'بٹن';

  @override
  String get addMachine => 'مشین شامل کریں';

  @override
  String get viewDetails => 'تفصیلات دیکھیں';

  @override
  String get cancelAction => 'منسوخ کریں';

  @override
  String get toggleLoading => 'لوڈنگ دکھائیں';

  @override
  String get devSectionInputs => 'ٹیکسٹ فیلڈز';

  @override
  String get searchMachinesLabel => 'مشین یا ضلع';

  @override
  String get searchMachinesHint => 'میسی فرگوسن 385، ساہیوال';

  @override
  String get phoneLabel => 'موبائل نمبر';

  @override
  String get phoneHint => '0300 1234567';

  @override
  String get phoneError => 'درست 11 ہندسوں کا موبائل نمبر درج کریں';

  @override
  String get devSectionPills => 'اسٹیٹس اور بیج پلز';

  @override
  String get statusConfirmed => 'پکی بکنگ';

  @override
  String get statusPending => 'زیرِ التواء';

  @override
  String get statusInField => 'کھیت میں مصروف';

  @override
  String get statusPaused => 'روکا گیا';

  @override
  String get statusPeakSeason => 'کٹائی کا سیزن';

  @override
  String get devSectionCardsAvatars => 'کارڈز، اوتار اور ریٹنگ';

  @override
  String get seeAll => 'سب دیکھیں';

  @override
  String get sampleOwnerName => 'طارق محمود';

  @override
  String get sampleFarmerName => 'بلال احمد';

  @override
  String get sampleMachineTitle => 'میسی فرگوسن 385 (85 ہارس پاور)';

  @override
  String get sampleDistrict => 'ساہیوال، پنجاب';

  @override
  String get perHour => '/ گھنٹہ';

  @override
  String get perAcre => '/ ایکڑ';

  @override
  String get rateExperienceLabel => 'ریٹنگ دینے کے لیے ستاروں کو چھوئیں';

  @override
  String get devSectionStates => 'خالی، خرابی اور آف لائن حالتیں';

  @override
  String get simulateOffline => 'آف لائن بینر دکھائیں';

  @override
  String get emptyMachinesTitle => 'ابھی کوئی مشین شامل نہیں کی گئی';

  @override
  String get emptyMachinesMessage =>
      'اپنا ٹریکٹر یا ہارویسٹر شامل کریں تاکہ قریبی کسان بکنگ کر سکیں۔';

  @override
  String get errorLoadMachines =>
      'مشینیں لوڈ نہیں ہو سکیں۔ اپنا انٹرنیٹ چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get devSectionSkeletons => 'اسکیلیٹن لوڈر';

  @override
  String get devSectionBottomNav => 'نیچے کی نیویگیشن';

  @override
  String get navExplore => 'تلاش';

  @override
  String get navBookings => 'بکنگز';

  @override
  String get navMachines => 'مشینیں';

  @override
  String get navAlerts => 'اطلاعات';

  @override
  String get navProfile => 'پروفائل';

  @override
  String get splashTagline => 'پاکستان بھر میں زرعی مشینری کرایہ پر';

  @override
  String get splashErrorTitle => 'آپ کا اکاؤنٹ لوڈ نہیں ہو سکا';

  @override
  String get splashErrorMessage =>
      'اپنا انٹرنیٹ کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get languagePickSubtitle =>
      'اپنی پسندیدہ زبان منتخب کریں۔ آپ اسے بعد میں سیٹنگز سے تبدیل کر سکتے ہیں۔';

  @override
  String get languageCardEnglish => 'English';

  @override
  String get languageCardEnglishSubtitle => 'انگریزی میں جاری رکھیں';

  @override
  String get languageCardUrdu => 'اردو';

  @override
  String get languageCardUrduSubtitle => 'اردو میں جاری رکھیں';

  @override
  String get continueAction => 'آگے بڑھیں';

  @override
  String get skipAction => 'چھوڑیں';

  @override
  String get nextAction => 'اگلا';

  @override
  String get getStartedAction => 'شروع کریں';

  @override
  String get welcomeSlide1Title => 'قریبی مشینیں تلاش کریں';

  @override
  String get welcomeSlide1Body =>
      'اپنے ضلع میں دستیاب ٹریکٹر، ہارویسٹر اور زرعی آلات دیکھیں۔';

  @override
  String get welcomeSlide2Title =>
      'اعتماد کے ساتھ کرایہ پر لیں: ریٹنگ اور ریکارڈ';

  @override
  String get welcomeSlide2Body =>
      'بکنگ سے پہلے مالکان کی ریٹنگ اور پچھلا ریکارڈ دیکھیں۔';

  @override
  String get welcomeSlide3Title => 'اپنی فارغ مشینوں سے کمائیں';

  @override
  String get welcomeSlide3Body =>
      'جب مشین استعمال میں نہ ہو تو اسے شامل کریں اور قریبی کسانوں سے بکنگ حاصل کریں۔';

  @override
  String get register => 'رجسٹر کریں';

  @override
  String get createAccountTitle => 'نیا اکاؤنٹ بنائیں';

  @override
  String get loginSubtitle =>
      'زرعی مشینری بک کرنے یا سنبھالنے کے لیے لاگ ان کریں۔';

  @override
  String get registerSubtitle => 'اپنے موبائل نمبر یا ای میل سے اکاؤنٹ بنائیں۔';

  @override
  String get authTabPhone => 'فون';

  @override
  String get authTabEmail => 'ای میل';

  @override
  String get emailLabel => 'ای میل ایڈریس';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get emailError => 'درست ای میل ایڈریس درج کریں';

  @override
  String get passwordLabel => 'پاس ورڈ';

  @override
  String get passwordHint => 'اپنا پاس ورڈ درج کریں';

  @override
  String get passwordRequiredError => 'اپنا پاس ورڈ درج کریں';

  @override
  String get passwordRuleHelper =>
      'کم از کم 8 حروف جن میں ایک حرف اور ایک عدد شامل ہو';

  @override
  String get passwordRuleError =>
      'کم از کم 8 حروف استعمال کریں جن میں کم از کم ایک حرف اور ایک عدد ہو';

  @override
  String get confirmPasswordLabel => 'پاس ورڈ کی تصدیق کریں';

  @override
  String get confirmPasswordHint => 'پاس ورڈ دوبارہ درج کریں';

  @override
  String get confirmPasswordMismatchError =>
      'پاس ورڈ آپس میں مطابقت نہیں رکھتے';

  @override
  String get showPasswordSemantic => 'پاس ورڈ دکھائیں';

  @override
  String get hidePasswordSemantic => 'پاس ورڈ چھپائیں';

  @override
  String get forgotPasswordLink => 'پاس ورڈ بھول گئے؟';

  @override
  String get noAccountPrompt => 'فارم فلیٹ پر نئے ہیں؟';

  @override
  String get haveAccountPrompt => 'پہلے سے اکاؤنٹ موجود ہے؟';

  @override
  String get authErrorWrongPassword => 'غلط پاس ورڈ۔ دوبارہ کوشش کریں۔';

  @override
  String get authErrorPhoneUserNotFound =>
      'اس موبائل نمبر پر کوئی اکاؤنٹ نہیں ملا۔';

  @override
  String get authErrorEmailUserNotFound =>
      'اس ای میل ایڈریس پر کوئی اکاؤنٹ نہیں ملا۔';

  @override
  String get authErrorInvalidPhoneCredentials =>
      'موبائل نمبر یا پاس ورڈ غلط ہے۔';

  @override
  String get authErrorInvalidEmailCredentials => 'ای میل یا پاس ورڈ غلط ہے۔';

  @override
  String get authErrorPhoneInUse =>
      'یہ موبائل نمبر پہلے سے رجسٹرڈ ہے۔ لاگ ان کریں۔';

  @override
  String get authErrorEmailInUse =>
      'یہ ای میل ایڈریس پہلے سے رجسٹرڈ ہے۔ لاگ ان کریں۔';

  @override
  String get authErrorWeakPassword =>
      'پاس ورڈ کمزور ہے۔ کم از کم 8 حروف استعمال کریں جن میں ایک حرف اور ایک عدد ہو۔';

  @override
  String get authErrorTooManyRequests =>
      'بہت زیادہ کوششیں کی گئیں۔ کچھ منٹ انتظار کریں اور دوبارہ کوشش کریں۔';

  @override
  String get authErrorNetwork =>
      'نیٹ ورک کی خرابی۔ اپنا انٹرنیٹ چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get authErrorUserDisabled =>
      'یہ اکاؤنٹ غیر فعال کر دیا گیا ہے۔ مدد کے لیے سپورٹ سے رابطہ کریں۔';

  @override
  String get authErrorGeneric => 'کچھ غلط ہو گیا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get forgotPasswordTitle => 'پاس ورڈ ری سیٹ کریں';

  @override
  String get forgotPasswordEmailSubtitle =>
      'پاس ورڈ ری سیٹ لنک حاصل کرنے کے لیے اپنا ای میل ایڈریس درج کریں۔';

  @override
  String get sendResetLinkAction => 'ری سیٹ لنک بھیجیں';

  @override
  String get resetEmailConfirmationTitle => 'اپنا ای میل چیک کریں';

  @override
  String get resetEmailConfirmationMessage =>
      'اگر اس ای میل ایڈریس پر کوئی اکاؤنٹ موجود ہے تو ہم نے پاس ورڈ ری سیٹ کرنے کی ہدایات بھیج دی ہیں۔';

  @override
  String get backToLoginAction => 'واپس لاگ ان پر جائیں';

  @override
  String get forgotPasswordPhoneTitle => 'موبائل اکاؤنٹ کا پاس ورڈ ری سیٹ کریں';

  @override
  String get forgotPasswordPhoneMessage =>
      'موبائل نمبر والے اکاؤنٹس میں ایس ایم ایس کے ذریعے ری سیٹ استعمال نہیں ہوتا۔ اپنے رجسٹرڈ نمبر سے واٹس ایپ پر ہماری سپورٹ ٹیم کو پیغام بھیجیں تاکہ ہم آپ کی مدد کر سکیں۔';

  @override
  String get contactWhatsAppSupport => 'واٹس ایپ پر سپورٹ سے رابطہ کریں';

  @override
  String get whatsappLaunchError => 'اس ڈیوائس پر واٹس ایپ نہیں کھل سکا۔';

  @override
  String get profileSetupTitle => 'اپنی پروفائل مکمل کریں';

  @override
  String get profileSetupSubtitle =>
      'کسانوں اور مشین مالکان کے لیے اپنا نام اور شہر درج کریں۔';

  @override
  String get fullNameLabel => 'پورا نام';

  @override
  String get fullNameHint => 'محمد اکرم';

  @override
  String get fullNameError => 'اپنا نام درج کریں';

  @override
  String get cityLabel => 'شہر';

  @override
  String get cityHint => 'اپنا شہر منتخب کریں';

  @override
  String get cityError => 'اپنا شہر منتخب کریں';

  @override
  String get profilePhotoOptional => 'پروفائل تصویر (اختیاری)';

  @override
  String get addPhotoAction => 'تصویر لگائیں';

  @override
  String get changePhotoAction => 'تصویر تبدیل کریں';

  @override
  String get photoUploadLaterNote =>
      'تصویر کا پیش نظارہ منتخب ہو گیا۔ کلاؤڈ اپ لوڈ اگلی اپ ڈیٹ میں فعال ہو گا۔';

  @override
  String get photoPickError => 'تصویر منتخب نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get profileSaveError =>
      'پروفائل محفوظ نہیں ہو سکی۔ اپنا انٹرنیٹ چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get suspendedTitle => 'اکاؤنٹ معطل ہے';

  @override
  String get suspendedSubtitle =>
      'آپ کا فارم فلیٹ اکاؤنٹ اس وقت غیر فعال ہے اور مارکیٹ پلیس استعمال نہیں کر سکتا۔';

  @override
  String get suspendedReasonLabel => 'وجہ';

  @override
  String get suspendedDefaultReason =>
      'پالیسی جائزہ یا انتظامی کارروائی۔ تفصیل کے لیے سپورٹ سے رابطہ کریں۔';

  @override
  String get logoutAction => 'لاگ آؤٹ کریں';

  @override
  String signedInAsSummary(String name, String city) {
    return '$name · $city';
  }

  @override
  String get ratingNew => 'نیا';

  @override
  String get perDay => '/ دن';

  @override
  String get navDashboard => 'ڈیش بورڈ';

  @override
  String get navMyMachines => 'میری مشینیں';

  @override
  String get navRequests => 'درخواستیں';

  @override
  String get navEarnings => 'آمدنی';

  @override
  String get switchToOwnerMode => 'مالک موڈ پر جائیں';

  @override
  String get switchToRenterMode => 'کرایہ دار موڈ پر جائیں';

  @override
  String get ownerModeSubtitle =>
      'اپنی زرعی مشینری شامل کریں اور بکنگز سنبھالیں۔';

  @override
  String get renterModeSubtitle =>
      'اپنے ضلع میں زرعی مشینیں تلاش کریں اور کرایہ پر لیں۔';

  @override
  String get currentModeOwner => 'مالک موڈ';

  @override
  String get currentModeRenter => 'کرایہ دار موڈ';

  @override
  String get profileSectionAccount => 'اکاؤنٹ اور موڈ';

  @override
  String get profileSectionPreferences => 'ترجیحات';

  @override
  String get currentPlanLabel => 'موجودہ پلان';

  @override
  String get planFree => 'فری';

  @override
  String get managePlanAction => 'پلان دیکھیں';

  @override
  String get plansScreenTitle => 'سبسکرپشن پلانز';

  @override
  String get plansPlaceholderMessage =>
      'مزید مشین سلاٹس اور ڈپلیکیٹ سہولت حاصل کرنے کے لیے پلس (15 مشینیں، 5 تصاویر) یا پرو (200 مشینیں، 8 تصاویر) پلان پر اپ گریڈ کریں۔';

  @override
  String get placeholderComingSoon => 'یہ حصہ جلد دستیاب ہو گا۔';

  @override
  String get ownerDashboardPlaceholderBody =>
      'یہاں فعال بکنگز، آئندہ پک اپ اور مشینوں کے استعمال کی تفصیل دیکھیں۔';

  @override
  String get ownerRequestsPlaceholderBody =>
      'قریبی کسانوں کی جانب سے پوسٹ کردہ مشین کی درخواستوں کا جواب دیں۔';

  @override
  String get ownerEarningsPlaceholderBody =>
      'کرایہ کی ادائیگیوں اور کمیشن کا خلاصہ یہاں دیکھیں۔';

  @override
  String machinesSlotUsage(int used, int limit) {
    return '$limit میں سے $used مشینیں استعمال میں';
  }

  @override
  String get archivedSlotHelper =>
      'آرکائیو شدہ مشینیں حذف ہونے تک سلاٹ استعمال کرتی رہتی ہیں۔';

  @override
  String get addFirstMachineTitle => 'اپنی پہلی مشین شامل کریں';

  @override
  String get statusDraft => 'ڈرافٹ';

  @override
  String get statusActive => 'فعال';

  @override
  String get statusArchived => 'آرکائیو شدہ';

  @override
  String viewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مشاہدات',
      one: '1 مشاہدہ',
      zero: '0 مشاہدات',
    );
    return '$_temp0';
  }

  @override
  String get availableLabel => 'دستیاب';

  @override
  String get machineMenuTooltip => 'مشین کے اختیارات';

  @override
  String get actionEdit => 'ترمیم کریں';

  @override
  String get actionPause => 'روکیں';

  @override
  String get actionResume => 'دوبارہ فعال کریں';

  @override
  String get actionArchive => 'آرکائیو کریں';

  @override
  String get actionDelete => 'حذف کریں';

  @override
  String get actionDuplicate => 'نقل بنائیں';

  @override
  String get loadMoreAction => 'مزید لوڈ کریں';

  @override
  String get archiveConfirmTitle => 'مشین آرکائیو کریں؟';

  @override
  String get archiveConfirmMessage =>
      'کرایہ دار اس مشین کو تلاش میں نہیں دیکھ سکیں گے۔ آرکائیو شدہ مشینیں بھی آپ کے پلان کی حد میں شمار ہوتی ہیں۔';

  @override
  String get deleteConfirmTitle => 'مشین حذف کریں؟';

  @override
  String get deleteConfirmMessage =>
      'یہ لسٹنگ مستقل طور پر حذف ہو جائے گی اور سلاٹ خالی ہو جائے گا۔ یہ عمل واپس نہیں ہو سکتا۔';

  @override
  String get deleteBlockedActiveBooking =>
      'جب تک اس مشین پر کوئی درخواست شدہ، منظور شدہ، جاری یا واپسی کی منتظر بکنگ موجود ہے اسے حذف نہیں کیا جا سکتا۔';

  @override
  String get resumePendingApprovalNote =>
      'اس مشین کے فعال ہونے سے پہلے ایڈمن کی منظوری ضروری ہے۔ اس کی حالت زیرِ التواء رہے گی۔';

  @override
  String get actionFailedError =>
      'یہ عمل مکمل نہیں ہو سکا۔ اپنا انٹرنیٹ چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get upgradeLimitTitle => 'مشینوں کی حد مکمل ہو گئی';

  @override
  String upgradeLimitMessage(int limit, String plan) {
    return 'آپ نے اپنے $plan پلان کی تمام $limit مشین سلاٹس استعمال کر لی ہیں۔ مزید مشینیں شامل کرنے کے لیے پلان اپ گریڈ کریں یا غیر استعمال شدہ لسٹنگ حذف کریں۔';
  }

  @override
  String get planLimitReachedError => 'آپ کے پلان کی حد مکمل ہو چکی ہے';

  @override
  String get editMachineTitle => 'مشین میں ترمیم کریں';

  @override
  String get duplicateMachineTitle => 'مشین کی نقل بنائیں';

  @override
  String get discardDraftAction => 'ڈرافٹ ختم کریں';

  @override
  String get discardDraftConfirmTitle => 'محفوظ ڈرافٹ ختم کریں؟';

  @override
  String get discardDraftConfirmMessage =>
      'اس فارم میں غیر محفوظ شدہ تمام معلومات صاف ہو جائیں گی۔';

  @override
  String get draftRestoredBanner =>
      'آپ کا نامکمل مشین ڈرافٹ بحال کر دیا گیا ہے۔';

  @override
  String get draftSavedLocallyMessage =>
      'ڈرافٹ اس ڈیوائس پر محفوظ کر لیا گیا ہے۔ آن لائن ہونے پر آپ اسے شائع کر سکتے ہیں۔';

  @override
  String get draftSavedSuccessMessage => 'مشین بطور ڈرافٹ محفوظ ہو گئی۔';

  @override
  String get machinePublishedSuccessMessage => 'مشین شائع ہو گئی۔';

  @override
  String get machinePendingApprovalMessage =>
      'مشین جمع ہو گئی ہے اور ایڈمن کی منظوری کی منتظر ہے۔';

  @override
  String get changesSavedSuccessMessage => 'تبدیلیاں محفوظ ہو گئیں۔';

  @override
  String get backAction => 'واپس';

  @override
  String get publishAction => 'شائع کریں';

  @override
  String get saveAsDraftAction => 'بطور ڈرافٹ محفوظ کریں';

  @override
  String get saveChangesAction => 'تبدیلیاں محفوظ کریں';

  @override
  String wizardStepProgress(int current, int total) {
    return 'مرحلہ $current از $total';
  }

  @override
  String get step1Title => 'بنیادی معلومات';

  @override
  String get step1Subtitle => 'مشین کی قسم منتخب کریں اور واضح عنوان دیں۔';

  @override
  String get categoryLabel => 'قسم';

  @override
  String get categoryError => 'مشین کی قسم منتخب کریں';

  @override
  String get catTractorEn => 'Tractor';

  @override
  String get catTractorUr => 'ٹریکٹر';

  @override
  String get catHarvesterEn => 'Harvester';

  @override
  String get catHarvesterUr => 'ہارویسٹر';

  @override
  String get catTrolleyEn => 'Trolley';

  @override
  String get catTrolleyUr => 'ٹرالی';

  @override
  String get catRotavatorEn => 'Rotavator';

  @override
  String get catRotavatorUr => 'روٹاویٹر';

  @override
  String get catThresherEn => 'Thresher';

  @override
  String get catThresherUr => 'تھریشر';

  @override
  String get catSprayerEn => 'Sprayer';

  @override
  String get catSprayerUr => 'سپرے مشین';

  @override
  String get catOtherEn => 'Other';

  @override
  String get catOtherUr => 'دیگر';

  @override
  String get machineTitleLabel => 'مشین کا عنوان';

  @override
  String get machineTitleHint => 'میسی فرگوسن 385 (85 ہارس پاور)';

  @override
  String get machineTitleError => '2 سے 60 حروف کے درمیان عنوان درج کریں';

  @override
  String get machineDescriptionLabel => 'تفصیل (اختیاری)';

  @override
  String get machineDescriptionHint =>
      'مشین کی حالت، شامل اوزار اور کام کے علاقے کی تفصیل';

  @override
  String get machineDescriptionError => 'تفصیل 500 حروف یا اس سے کم ہونی چاہیے';

  @override
  String charCounter(int current, int max) {
    return '$current / $max';
  }

  @override
  String get step2Title => 'کرایہ اور قیمت';

  @override
  String get step2Subtitle =>
      'یومیہ کرایہ اور اختیاری فی ایکڑ، فی گھنٹہ یا ڈرائیور کی فیس مقرر کریں۔';

  @override
  String get ratePerDayLabel => 'یومیہ کرایہ (روپے)';

  @override
  String get ratePerDayHint => '8000';

  @override
  String get ratePerDayError =>
      '100 سے 500,000 روپے کے درمیان یومیہ کرایہ درج کریں';

  @override
  String get ratePerAcreLabel => 'فی ایکڑ کرایہ (اختیاری، روپے)';

  @override
  String get ratePerAcreHint => '3000';

  @override
  String get ratePerHourLabel => 'فی گھنٹہ کرایہ (اختیاری، روپے)';

  @override
  String get ratePerHourHint => '2500';

  @override
  String get optionalRateError =>
      '1 سے 500,000 روپے کے درمیان درست رقم درج کریں یا خالی چھوڑ دیں';

  @override
  String get comesWithOperatorLabel => 'ڈرائیور / آپریٹر کے ساتھ';

  @override
  String get comesWithOperatorSubtitle =>
      'مشین کے ساتھ تجربہ کار آپریٹر فراہم کریں۔';

  @override
  String get operatorFeePerDayLabel => 'آپریٹر کی یومیہ فیس (روپے)';

  @override
  String get operatorFeePerDayHint => '1500 (شامل ہونے پر 0)';

  @override
  String get operatorFeeError =>
      '0 سے 500,000 روپے کے درمیان درست رقم درج کریں';

  @override
  String get depositAmountLabel => 'سیکیورٹی ڈپازٹ (اختیاری، روپے)';

  @override
  String get depositAmountHint => '5000';

  @override
  String get depositAgreementNote =>
      'سیکیورٹی ڈپازٹ مالک اور کرایہ دار کے درمیان باہمی رضامندی سے طے ہوتا ہے۔ فارم فلیٹ ڈپازٹ وصول یا محفوظ نہیں کرتا۔';

  @override
  String get pricePreviewHeading => 'قیمت کا پیش نظارہ';

  @override
  String get editActiveBookingRateLockedNote =>
      'اس مشین پر ایک فعال بکنگ موجود ہے۔ اس بکنگ کا کرایہ محفوظ ہے اور نئی تبدیلی اس پر اثر انداز نہیں ہو گی۔';

  @override
  String get step3Title => 'مقام';

  @override
  String get step3Subtitle => 'وہ شہر یا ضلع منتخب کریں جہاں یہ مشین موجود ہے۔';

  @override
  String get useMyLocationAction => 'میرا موجودہ مقام استعمال کریں';

  @override
  String get locatingLabel => 'مقام حاصل کیا جا رہا ہے...';

  @override
  String gpsCoordinatesActiveNote(String lat, String lng) {
    return 'درست جی پی ایس مقام محفوظ ہو گیا ($lat, $lng)۔';
  }

  @override
  String cityCentroidNote(String city) {
    return '$city کے مرکزی مقام کے کوآرڈینیٹس استعمال ہو رہے ہیں۔';
  }

  @override
  String get locationFallbackMessage =>
      'مقام تک رسائی دستیاب نہیں۔ منتخب شہر کے مرکزی کوآرڈینیٹس استعمال کیے جا رہے ہیں۔';

  @override
  String get step4Title => 'تصاویر';

  @override
  String get step4Subtitle =>
      'اپنی مشین کی واضح تصاویر لگائیں۔ ترتیب بدلنے کے لیے تصویر کو دبا کر کھینچیں؛ پہلی تصویر سرورق ہو گی۔';

  @override
  String photosCountUsage(int count, int limit) {
    return '$limit میں سے $count تصاویر';
  }

  @override
  String get photoSourceCamera => 'کیمرے سے تصویر لیں';

  @override
  String get photoSourceGallery => 'گیلری سے منتخب کریں';

  @override
  String get coverPhotoBadge => 'سرورق';

  @override
  String get photoUploadingLabel => 'اپ لوڈ ہو رہی ہے...';

  @override
  String get removePhotoSemantic => 'تصویر ہٹائیں';

  @override
  String get photoRequiredToPublishHint =>
      'شائع کرنے سے پہلے کم از کم ایک تصویر اپ لوڈ کرنا ضروری ہے۔ آپ آگے بڑھ کر ڈرافٹ محفوظ کر سکتے ہیں۔';

  @override
  String get photoRequiredToPublishError =>
      'شائع کرنے سے پہلے کم از کم ایک تصویر اپ لوڈ کریں، یا بطور ڈرافٹ محفوظ کریں۔';

  @override
  String get photoUploadInProgressHint =>
      'آگے بڑھنے سے پہلے تصویر اپ لوڈ مکمل ہونے کا انتظار کریں۔';

  @override
  String photoLimitUpgradeHint(String plan, int limit) {
    return 'آپ کے $plan پلان میں فی مشین $limit تصاویر کی اجازت ہے۔ مزید تصاویر کے لیے پلان اپ گریڈ کریں۔';
  }

  @override
  String photoExcessPlanNote(int count, int limit) {
    return 'اس لسٹنگ میں پچھلے پلان کی $count تصاویر موجود ہیں۔ موجودہ پلان پر تصاویر کی ترتیب بدلنے کے لیے انہیں کم کر کے زیادہ سے زیادہ $limit رکھیں۔';
  }

  @override
  String get offlinePhotoUploadBlocked =>
      'آف لائن ہونے کے دوران تصاویر اپ لوڈ نہیں ہو سکتیں۔ آپ تفصیلات میں ترمیم کر کے اس ڈیوائس پر ڈرافٹ محفوظ کر سکتے ہیں۔';

  @override
  String get imageErrorPermission =>
      'کیمرے یا گیلری کی اجازت نہیں ملی۔ تصاویر لگانے کے لیے ڈیوائس سیٹنگز سے اجازت دیں۔';

  @override
  String get imageErrorTimeout =>
      'تصویر اپ لوڈ کا وقت ختم ہو گیا۔ انٹرنیٹ چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get imageErrorCompress =>
      'اس تصویر کو پراسیس نہیں کیا جا سکا۔ کوئی دوسری تصویر آزمائیں۔';

  @override
  String get imageErrorUpload =>
      'تصویر اپ لوڈ نہیں ہو سکی۔ دوبارہ کوشش کریں پر کلک کریں۔';

  @override
  String get step5Title => 'تفصیلات اور دستیابی';

  @override
  String get step5Subtitle =>
      'اختیاری خصوصیات درج کریں اور وہ تاریخیں منتخب کریں جن میں مشین دستیاب نہیں۔';

  @override
  String get specHpLabel => 'ہارس پاور (HP، اختیاری)';

  @override
  String get specHpHint => '85';

  @override
  String get specHpError => '1 سے 2000 کے درمیان ہارس پاور درج کریں';

  @override
  String get specModelYearLabel => 'ماڈل سال (اختیاری)';

  @override
  String get specModelYearHint => '2022';

  @override
  String specModelYearError(int maxYear) {
    return '1960 سے $maxYear کے درمیان 4 ہندسوں کا سال درج کریں';
  }

  @override
  String get specFuelLabel => 'ایندھن کی قسم';

  @override
  String get fuelDiesel => 'ڈیزل';

  @override
  String get fuelPetrol => 'پیٹرول';

  @override
  String get fuelElectric => 'الیکٹرک';

  @override
  String get fuelNone => 'کوئی نہیں';

  @override
  String get availableForBookingTitle => 'بکنگ کے لیے دستیاب';

  @override
  String get availableForBookingSubtitle =>
      'اگر مشین مرمت میں ہو تو عارضی طور پر بند کر دیں۔';

  @override
  String get blockedDatesSectionTitle => 'بند تاریخیں';

  @override
  String get blockedDatesSectionSubtitle =>
      'کرایہ دار ان تاریخوں کے دوران بکنگ نہیں کر سکیں گے۔';

  @override
  String get addBlockedDatesAction => 'بند تاریخیں شامل کریں';

  @override
  String get noBlockedDatesText => 'کوئی بند تاریخ شامل نہیں کی گئی۔';

  @override
  String dateRangeChipLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get step6Title => 'پیش نظارہ';

  @override
  String get step6Subtitle =>
      'دیکھیں کہ قریبی کسانوں کو آپ کی لسٹنگ کیسی نظر آئے گی۔';

  @override
  String galleryCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get noPhotosPlaceholder => 'ابھی کوئی تصویر شامل نہیں کی گئی';

  @override
  String get detailRatesHeading => 'کرایہ کی تفصیل';

  @override
  String get operatorIncludedNote =>
      'ڈرائیور / آپریٹر شامل ہے (یومیہ کرایہ میں شامل)';

  @override
  String operatorWithFeeNote(String fee) {
    return 'آپریٹر دستیاب ہے (+$fee / دن)';
  }

  @override
  String get operatorNotIncludedNote => 'صرف مشین (آپریٹر شامل نہیں)';

  @override
  String depositDisplayLabel(String amount) {
    return 'سیکیورٹی ڈپازٹ: $amount';
  }

  @override
  String get detailSpecsHeading => 'خصوصیات';

  @override
  String specChipHp(int hp) {
    return '$hp ہارس پاور';
  }

  @override
  String specChipYear(int year) {
    return 'ماڈل $year';
  }

  @override
  String get detailDescriptionHeading => 'تفصیل';

  @override
  String get noDescriptionProvided => 'مزید کوئی تفصیل درج نہیں کی گئی۔';

  @override
  String get listedByHeading => 'مالک';

  @override
  String get untitledDraftLabel => 'بلا عنوان ڈرافٹ';
}
