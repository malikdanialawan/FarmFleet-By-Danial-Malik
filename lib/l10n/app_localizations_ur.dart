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

  @override
  String get navHome => 'ہوم';

  @override
  String get navSearch => 'تلاش';

  @override
  String get navNotifications => 'اطلاعات';

  @override
  String homeGreeting(String name) {
    return 'السلام علیکم، $name';
  }

  @override
  String get homeGreetingDefault => 'السلام علیکم';

  @override
  String get changeCityTitle => 'اپنا شہر منتخب کریں';

  @override
  String get homeSearchPlaceholder =>
      'ٹریکٹر، ہارویسٹر یا زرعی آلات تلاش کریں...';

  @override
  String get inSeasonNowTitle => 'موجودہ زرعی سیزن';

  @override
  String get seasonWheatSowing => 'گندم کی بوائی';

  @override
  String get seasonWheatHarvest => 'گندم کی کٹائی';

  @override
  String get seasonRiceTransplanting => 'دھان کی لوانی';

  @override
  String get seasonRiceHarvest => 'دھان کی کٹائی';

  @override
  String get seasonCottonSowing => 'کپاس کی بوائی';

  @override
  String get seasonCottonPicking => 'کپاس کی چنائی';

  @override
  String get seasonSugarcaneHarvest => 'گنے کی کٹائی';

  @override
  String get seasonSpraying => 'فصلوں پر سپرے';

  @override
  String get categoriesSectionTitle => 'اقسام';

  @override
  String get recentlyViewedTitle => 'حال ہی میں دیکھی گئیں';

  @override
  String nearbyMachinesTitle(String city) {
    return '$city میں قریبی مشینیں';
  }

  @override
  String nearbyEmptyTitle(String city) {
    return 'ابھی $city میں کوئی مشین موجود نہیں';
  }

  @override
  String get nearbyEmptyMessage =>
      'تمام شہروں میں تلاش کریں یا اپنا شہر تبدیل کریں۔';

  @override
  String get browseAllCitiesAction => 'تمام شہروں میں تلاش کریں';

  @override
  String get allCategoriesChip => 'سب';

  @override
  String get allCitiesLabel => 'تمام شہر';

  @override
  String get filtersAction => 'فلٹرز';

  @override
  String get resetFiltersAction => 'فلٹرز صاف کریں';

  @override
  String get applyFiltersAction => 'فلٹرز لگائیں';

  @override
  String get minPriceLabel => 'کم از کم یومیہ کرایہ (روپے)';

  @override
  String get maxPriceLabel => 'زیادہ سے زیادہ یومیہ کرایہ (روپے)';

  @override
  String get availableOnlyLabel => 'صرف دستیاب مشینیں';

  @override
  String get sortLabel => 'ترتیب';

  @override
  String get sortNewest => 'تازہ ترین';

  @override
  String get sortPriceLowToHigh => 'کرایہ: کم سے زیادہ';

  @override
  String get sortPriceHighToLow => 'کرایہ: زیادہ سے کم';

  @override
  String get sortDistance => 'فاصلہ';

  @override
  String get sortRating => 'ریٹنگ';

  @override
  String get sortedWithinLoadedNote => 'لوڈ شدہ نتائج کے اندر ترتیب دیا گیا';

  @override
  String distanceKmAway(String km) {
    return '$km کلومیٹر دور';
  }

  @override
  String get searchEmptyTitle => 'کوئی مطابق مشین نہیں ملی';

  @override
  String get searchEmptyMessage =>
      'اپنے فلٹرز تبدیل کریں یا تمام فعال مشینیں دیکھنے کے لیے ری سیٹ کریں۔';

  @override
  String get depositShortNote =>
      'آپ اور مالک کے درمیان باہمی رضامندی سے طے ہوتا ہے۔ فارم فلیٹ ڈپازٹ اپنے پاس نہیں رکھتا۔';

  @override
  String get unavailableDatesHeading => 'غیر دستیاب تاریخیں';

  @override
  String completedRentalsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کرایہ داریاں',
      one: '1 کرایہ داری',
      zero: '0 کرایہ داریاں',
    );
    return '$_temp0';
  }

  @override
  String get reviewsHeading => 'تبصرے';

  @override
  String get loadReviewsAction => 'تبصرے دیکھیں';

  @override
  String get noReviewsYet => 'اس مشین پر ابھی کوئی تبصرہ موجود نہیں۔';

  @override
  String get noOwnerReviewsYet => 'ابھی کوئی تبصرہ موجود نہیں۔';

  @override
  String get shareListingAction => 'شیئر کریں';

  @override
  String shareListingTemplate(
    String title,
    String category,
    String city,
    String rate,
    String owner,
  ) {
    return '$city میں $title ($category) — $rate یومیہ۔ مالک: $owner (فارم فلیٹ)۔';
  }

  @override
  String get reportListingAction => 'لسٹنگ رپورٹ کریں';

  @override
  String get reportReasonLabel => 'رپورٹ کرنے کی وجہ';

  @override
  String get reportReasonHint => 'غلط معلومات، سپیم یا نامناسب مواد';

  @override
  String get reportReasonError => 'براہ کرم مختصر وجہ درج کریں';

  @override
  String get submitReportAction => 'رپورٹ جمع کریں';

  @override
  String get reportSubmittedMessage =>
      'رپورٹ جمع ہو گئی۔ فارم فلیٹ کو محفوظ رکھنے میں مدد کا شکریہ۔';

  @override
  String get listingUnavailableTitle => 'یہ مشین اب دستیاب نہیں';

  @override
  String get listingUnavailableMessage =>
      'ہو سکتا ہے مالک نے اس مشین کو روک دیا ہو، آرکائیو کر دیا ہو یا ہٹا دیا ہو۔';

  @override
  String get requestBookingAction => 'بکنگ کی درخواست دیں';

  @override
  String get machineCurrentlyUnavailable => 'فی الحال غیر دستیاب';

  @override
  String get ownerProfileTitle => 'مالک کی پروفائل';

  @override
  String get viewOwnerProfileAction => 'پروفائل دیکھیں';

  @override
  String get closeAction => 'بند کریں';

  @override
  String get zoomPhotoHint => 'بڑا کر کے دیکھنے کے لیے تصویر کو چھوئیں';

  @override
  String get bookMachineTitle => 'بکنگ کی درخواست';

  @override
  String get bookingDatesLabel => 'کرایہ کی تاریخیں';

  @override
  String get selectDatesAction => 'شروع اور اختتام کی تاریخیں منتخب کریں';

  @override
  String bookingDaysCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن',
      one: '1 دن',
    );
    return '$_temp0';
  }

  @override
  String get datesUnavailableOverlapError =>
      'منتخب کردہ تاریخیں بند یا پہلے سے بک شدہ تاریخوں سے ٹکرا رہی ہیں۔';

  @override
  String get datesMaxDaysError => 'بکنگ زیادہ سے زیادہ 90 دن کی ہو سکتی ہے۔';

  @override
  String get datesRequiredError => 'کرایہ کی تاریخیں منتخب کریں';

  @override
  String get rateBasisLabel => 'کرایہ کی بنیاد';

  @override
  String get rateBasisDay => 'فی دن';

  @override
  String get rateBasisAcre => 'فی ایکڑ';

  @override
  String get rateBasisHour => 'فی گھنٹہ';

  @override
  String get quantityAcresLabel => 'ایکڑ کی تعداد';

  @override
  String get quantityHoursLabel => 'گھنٹوں کی تعداد';

  @override
  String get quantityError => 'صفر سے زیادہ درست مقدار درج کریں';

  @override
  String get includeOperatorLabel => 'ڈرائیور / آپریٹر شامل کریں';

  @override
  String get transportCostLabel => 'ٹرانسپورٹ خرچ (روپے، اختیاری)';

  @override
  String get transportCostError =>
      'ٹرانسپورٹ خرچ 0 سے 100,000 روپے کے درمیان ہونا چاہیے';

  @override
  String get advanceAmountLabel =>
      'ایڈوانس رقم (کل کا زیادہ سے زیادہ 50%، اختیاری)';

  @override
  String advanceAmountError(String maxAmount) {
    return 'ایڈوانس کل رقم کے 50% ($maxAmount) سے زیادہ نہیں ہو سکتا';
  }

  @override
  String get paymentMethodLabel => 'ادائیگی کا طریقہ';

  @override
  String get paymentCash => 'نقد';

  @override
  String get paymentJazzCash => 'جاز کیش';

  @override
  String get paymentEasypaisa => 'ایزی پیسہ';

  @override
  String get paymentBank => 'بینک ٹرانسفر';

  @override
  String get pickupNoteLabel => 'پک اپ یا کھیت کا نوٹ (اختیاری)';

  @override
  String get pickupNoteHint => 'گاؤں کی نشانی، فصل کی تفصیل یا وقت';

  @override
  String get pickupNoteError => 'نوٹ 200 حروف یا اس سے کم ہونا چاہیے';

  @override
  String get priceBreakdownHeading => 'اخراجات کا خلاصہ';

  @override
  String get baseRentalRow => 'بنیادی کرایہ';

  @override
  String get operatorFeeRow => 'آپریٹر فیس';

  @override
  String get transportCostRow => 'ٹرانسپورٹ';

  @override
  String get totalCostRow => 'کل لاگت';

  @override
  String get advanceDueRow => 'طے شدہ ایڈوانس';

  @override
  String ownerCommissionNote(String percent, String amount) {
    return 'پلیٹ فارم فیس (مالک کے پلان پر $percent%): $amount';
  }

  @override
  String get bookingDraftRestored =>
      'آپ کا محفوظ شدہ بکنگ ڈرافٹ بحال کر دیا گیا۔';

  @override
  String get submitBookingAction => 'بکنگ کی درخواست بھیجیں';

  @override
  String get bookingConfirmationTitle => 'درخواست بھیج دی گئی';

  @override
  String get bookingConfirmationMessage =>
      'آپ کی بکنگ کی درخواست مالک کو بھیج دی گئی ہے۔ جواب ملنے پر آپ کو مطلع کیا جائے گا۔';

  @override
  String get referenceIdLabel => 'حوالہ نمبر';

  @override
  String get viewBookingAction => 'بکنگ دیکھیں';

  @override
  String get backToHomeAction => 'واپس ہوم پر';

  @override
  String get myBookingsTitle => 'میری بکنگز';

  @override
  String get tabActive => 'فعال';

  @override
  String get tabCompleted => 'مکمل';

  @override
  String get tabCancelled => 'منسوخ';

  @override
  String get tabPendingRequests => 'زیرِ التواء';

  @override
  String get tabHistory => 'سابقہ';

  @override
  String get emptyBookingsTitle => 'یہاں کوئی بکنگ نہیں';

  @override
  String get emptyBookingsMessage => 'اس حصے سے متعلق بکنگز یہاں نظر آئیں گی۔';

  @override
  String get emptyRequestsTitle => 'کوئی زیرِ التواء درخواست نہیں';

  @override
  String get emptyRequestsMessage =>
      'کسانوں کی جانب سے نئی بکنگ درخواستیں یہاں نظر آئیں گی۔';

  @override
  String get bookingStatusRequested => 'درخواست شدہ';

  @override
  String get bookingStatusAccepted => 'منظور شدہ';

  @override
  String get bookingStatusOngoing => 'جاری';

  @override
  String get bookingStatusReturnedPending => 'واپسی کی تصدیق باقی';

  @override
  String get bookingStatusCompleted => 'مکمل';

  @override
  String get bookingStatusRejected => 'مسترد';

  @override
  String get bookingStatusCancelled => 'منسوخ';

  @override
  String get bookingLatePill => 'تاخیر';

  @override
  String get bookingDetailTitle => 'بکنگ کی تفصیل';

  @override
  String get bookingNotFoundTitle => 'بکنگ نہیں ملی';

  @override
  String get bookingTimelineHeading => 'مراحل کی تفصیل';

  @override
  String get acceptAction => 'منظور کریں';

  @override
  String get rejectAction => 'مسترد کریں';

  @override
  String get cancelBookingAction => 'بکنگ منسوخ کریں';

  @override
  String get startRentalAction => 'حوالگی / کام شروع کریں';

  @override
  String get markReturnedAction => 'واپسی درج کریں';

  @override
  String get confirmCompleteAction => 'واپسی کی تصدیق اور مکمل کریں';

  @override
  String get waitingRenterConfirmNote =>
      'کرایہ دار کی جانب سے واپسی کی تصدیق کا انتظار ہے۔';

  @override
  String get rejectReasonTitle => 'بکنگ کی درخواست مسترد کریں';

  @override
  String get rejectReasonLabel => 'وجہ (لازمی)';

  @override
  String get rejectReasonHint => 'مشین دستیاب نہیں یا وقت کا تصادم';

  @override
  String get reasonRequiredError => 'براہ کرم وجہ درج کریں';

  @override
  String get cancelReasonTitle => 'بکنگ منسوخ کریں';

  @override
  String get cancelReasonOptionalLabel => 'وجہ (اختیاری)';

  @override
  String get acceptPhonePromptTitle => 'رابطہ نمبر کی تصدیق کریں';

  @override
  String get acceptPhonePromptSubtitle =>
      'آپ کا موبائل نمبر اس بکنگ پر کرایہ دار کے ساتھ شیئر کیا جائے گا۔';

  @override
  String get shareMyPhoneAction => 'میرا فون نمبر شیئر کریں';

  @override
  String get contactPartyHeading => 'رابطہ';

  @override
  String get ownerContactLabel => 'مالک کا فون';

  @override
  String get renterContactLabel => 'کرایہ دار کا فون';

  @override
  String get renterPhoneNotSharedYet =>
      'کرایہ دار نے ابھی اپنا فون نمبر شیئر نہیں کیا۔';

  @override
  String get callAction => 'کال کریں';

  @override
  String get whatsAppAction => 'واٹس ایپ';

  @override
  String get launchDialerError => 'فون ڈائلر نہیں کھل سکا۔';

  @override
  String get renterLabel => 'کرایہ دار';

  @override
  String get ownerLabel => 'مالک';

  @override
  String get notifTitleBookingRequest => 'بکنگ کی نئی درخواست';

  @override
  String notifBodyBookingRequest(String renter, String machine, String ref) {
    return '$renter نے $machine ($ref) کے لیے درخواست بھیجی۔';
  }

  @override
  String get notifTitleBookingAccepted => 'بکنگ منظور ہو گئی';

  @override
  String notifBodyBookingAccepted(String owner, String machine, String ref) {
    return '$owner نے $machine ($ref) کی بکنگ منظور کر لی۔';
  }

  @override
  String get notifTitleBookingRejected => 'بکنگ مسترد ہو گئی';

  @override
  String notifBodyBookingRejected(String machine, String reason) {
    return '$machine کی درخواست مسترد کر دی گئی: $reason';
  }

  @override
  String get notifTitleBookingCancelled => 'بکنگ منسوخ ہو گئی';

  @override
  String notifBodyBookingCancelled(String ref, String machine) {
    return '$machine کی بکنگ $ref منسوخ کر دی گئی۔';
  }

  @override
  String get notifTitleBookingStarted => 'کرایہ داری شروع ہو گئی';

  @override
  String notifBodyBookingStarted(String ref, String machine) {
    return '$machine کی بکنگ $ref اب جاری ہے۔';
  }

  @override
  String get notifTitleBookingReturned => 'مشین کی واپسی کی تصدیق کریں';

  @override
  String notifBodyBookingReturned(String machine, String ref) {
    return 'مالک نے $machine ($ref) کی واپسی درج کی ہے۔ مکمل کرنے کے لیے تصدیق کریں۔';
  }

  @override
  String get notifTitleBookingCompleted => 'بکنگ مکمل ہو گئی';

  @override
  String notifBodyBookingCompleted(String machine, String ref) {
    return 'کرایہ دار نے $machine ($ref) کی واپسی کی تصدیق کر دی۔';
  }

  @override
  String get reminderStartTomorrowTitle => 'کل بکنگ شروع ہو رہی ہے';

  @override
  String reminderStartTomorrowBody(String machine, String ref, String date) {
    return 'یاد دہانی: $machine ($ref) کل $date کو شیڈول ہے۔';
  }

  @override
  String get markAllReadAction => 'سب پڑھا ہوا نشان زد کریں';

  @override
  String get emptyNotificationsTitle => 'ابھی کوئی اطلاع نہیں';

  @override
  String get emptyNotificationsMessage =>
      'بکنگ کی اپ ڈیٹس اور یاد دہانیاں یہاں نظر آئیں گی۔';

  @override
  String get payInstructionsTitle => 'ادائیگی کی ہدایات';

  @override
  String get payInstructionsHint =>
      'نیچے دیے گئے اکاؤنٹ میں رقم بھیجیں، پھر \"میں نے ادا کر دیا\" دبائیں۔';

  @override
  String get payAccountPlaceholder =>
      'اکاؤنٹ کی تفصیل ابھی درج نہیں۔ سپورٹ سے رابطہ کریں۔';

  @override
  String get payTapToCopy => 'کاپی کرنے کے لیے دبائیں';

  @override
  String get payCopied => 'کاپی ہو گیا';

  @override
  String get payIPaidAction => 'میں نے ادا کر دیا';

  @override
  String get payConfirmReceivedAction => 'وصولی کی تصدیق کریں';

  @override
  String get payReferenceLabel => 'ادائیگی کا حوالہ (زیادہ سے زیادہ 40)';

  @override
  String get payReferenceError => 'زیادہ سے زیادہ 40 حروف کا حوالہ درج کریں';

  @override
  String get payAmountOptionalLabel => 'ادا شدہ رقم، روپے (اختیاری)';

  @override
  String get payReceiptAdd => 'رسید کی تصویر شامل کریں (اختیاری)';

  @override
  String get payReceiptChange => 'رسید کی تصویر بدلیں';

  @override
  String get paySubmitAction => 'جمع کریں';

  @override
  String get payStatusUnpaid => 'غیر ادا شدہ';

  @override
  String get payStatusPending => 'ادائیگی زیر تصدیق';

  @override
  String get payStatusReceived => 'ادا شدہ';

  @override
  String payRefValue(String ref) {
    return 'حوالہ: $ref';
  }

  @override
  String get payNotifMarkedTitle => 'ادائیگی درج ہوئی';

  @override
  String payNotifMarkedBody(String ref) {
    return 'کرایہ دار نے $ref کی ادائیگی درج کی۔ براہ کرم تصدیق کریں۔';
  }

  @override
  String get payNotifReceivedTitle => 'ادائیگی موصول ہوئی';

  @override
  String payNotifReceivedBody(String ref) {
    return 'مالک نے $ref کی ادائیگی کی تصدیق کی۔';
  }

  @override
  String reviewRateTitle(String name) {
    return '$name کو ریٹ کریں';
  }

  @override
  String get reviewCommentLabel => 'تبصرہ (اختیاری، زیادہ سے زیادہ 300)';

  @override
  String get reviewSubmitAction => 'جائزہ جمع کریں';

  @override
  String get reviewNagTitle => 'یہ بکنگ کیسی رہی؟';

  @override
  String get reviewNagBody => 'دوسری طرف کو ریٹ کریں۔ اس سے سب کو مدد ملتی ہے۔';

  @override
  String get reviewNagAction => 'جائزہ دیں';

  @override
  String get reviewSelectRating => 'ریٹنگ منتخب کریں';

  @override
  String get reviewDone => 'جائزہ بھیج دیا گیا۔ شکریہ۔';

  @override
  String get reviewNotifTitle => 'نیا جائزہ';

  @override
  String reviewNotifBody(String name, int rating) {
    return '$name نے آپ کو 5 میں سے $rating ریٹنگ دی۔';
  }

  @override
  String get reviewReceivedHeading => 'آپ کے بارے میں جائزہ';

  @override
  String get reviewReportAction => 'جائزے کی رپورٹ کریں';

  @override
  String get reviewReportDone => 'رپورٹ بھیج دی گئی';

  @override
  String get plansHeroSubtitle => 'اپنے بیڑے کے مطابق پلان چنیں۔';

  @override
  String planMachines(int n) {
    return '$n مشینیں';
  }

  @override
  String planPhotos(int n) {
    return 'ہر مشین پر $n تصاویر';
  }

  @override
  String planCommission(int pct) {
    return '$pct% کمیشن';
  }

  @override
  String get planBasicAnalytics => 'بنیادی اینالیٹکس';

  @override
  String get planFullAnalytics => 'مکمل اینالیٹکس';

  @override
  String get planFeaturedPlacement => 'نمایاں جگہ';

  @override
  String planPerMonth(String price) {
    return '$price / ماہ';
  }

  @override
  String get planCurrent => 'موجودہ پلان';

  @override
  String planChooseAction(String plan) {
    return '$plan منتخب کریں';
  }

  @override
  String get planCompareHeading => 'پلانز کا موازنہ';

  @override
  String get cmpMachines => 'مشینیں';

  @override
  String get cmpPhotos => 'تصاویر';

  @override
  String get cmpCommission => 'کمیشن';

  @override
  String get cmpAnalytics => 'اینالیٹکس';

  @override
  String get cmpFeatured => 'نمایاں جگہ';

  @override
  String get cmpNone => 'کوئی نہیں';

  @override
  String get cmpBasic => 'بنیادی';

  @override
  String get cmpFull => 'مکمل';

  @override
  String get cmpYes => 'ہاں';

  @override
  String get cmpNo => 'نہیں';

  @override
  String get planFeaturedHeading => 'نمایاں بوسٹ';

  @override
  String planFeaturedBody(String price, int days) {
    return 'ایک مشین کے لیے $days دن کے $price۔ صرف پرو مالکان کے لیے۔';
  }

  @override
  String get planFeaturedProOnly => 'نمایاں بوسٹ صرف پرو پلان میں دستیاب ہے۔';

  @override
  String get planPickMachine => 'بوسٹ کے لیے مشین چنیں';

  @override
  String get planNoMachines => 'بوسٹ کے لیے پہلے مشین شامل کریں۔';

  @override
  String get planMyRequestsAction => 'میری درخواستیں';

  @override
  String planActiveUntil(String date) {
    return '$date تک فعال';
  }

  @override
  String get planExpiredNote => 'آپ کا پلان ختم ہو گیا ہے۔ آپ فری پلان پر ہیں۔';

  @override
  String get planProofTitle => 'ادائیگی کا ثبوت جمع کریں';

  @override
  String planProofIntro(String amount) {
    return '$amount کسی ایک اکاؤنٹ میں ادا کریں، پھر ٹرانزیکشن آئی ڈی درج کریں۔';
  }

  @override
  String get planMethodLabel => 'ادائیگی کا طریقہ';

  @override
  String get planTxnLabel => 'ٹرانزیکشن آئی ڈی (4 سے 40 حروف)';

  @override
  String get planTxnError => 'ٹرانزیکشن آئی ڈی 4 سے 40 حروف کی ہونی چاہیے';

  @override
  String get planAmountLabel => 'رقم، روپے';

  @override
  String get planAmountError => 'درست رقم درج کریں';

  @override
  String get planPendingExists => 'آپ کی ایک درخواست پہلے سے زیر جائزہ ہے۔';

  @override
  String get planProofSent => 'درخواست بھیج دی گئی۔ ہم جلد جائزہ لیں گے۔';

  @override
  String get planRequestsTitle => 'میری درخواستیں';

  @override
  String get planRequestsEmpty => 'ابھی کوئی درخواست نہیں۔';

  @override
  String get reqStatusPending => 'زیر جائزہ';

  @override
  String get reqStatusApproved => 'منظور';

  @override
  String get reqStatusRejected => 'مسترد';

  @override
  String get planExpiryNotifTitle => 'پلان جلد ختم ہو رہا ہے';

  @override
  String planExpiryNotifBody(String date) {
    return 'آپ کا پلان $date کو ختم ہو گا۔ فوائد جاری رکھنے کے لیے تجدید کریں۔';
  }

  @override
  String get dashTabOverview => 'جائزہ';

  @override
  String get dashTabEarnings => 'آمدنی';

  @override
  String get dashTotalViews => 'کل مشاہدات';

  @override
  String get dashViewsPerMachine => 'فی مشین مشاہدات';

  @override
  String get dashTotalRequests => 'کل درخواستیں';

  @override
  String get dashAcceptRate => 'قبولیت کی شرح';

  @override
  String get dashCompleted => 'مکمل';

  @override
  String get dashEarningsMonth => 'اس ماہ کی آمدنی';

  @override
  String get dashFunnel => 'بکنگ کا سلسلہ';

  @override
  String get funnelRequested => 'درخواست شدہ';

  @override
  String get funnelAccepted => 'قبول شدہ';

  @override
  String get funnelCompleted => 'مکمل شدہ';

  @override
  String get dashSixMonth => 'پچھلے 6 ماہ';

  @override
  String get dashTopMachine => 'آمدنی میں سرفہرست مشین';

  @override
  String get dashLockedPlus => 'پلس اور پرو میں دستیاب';

  @override
  String get dashLockedPro => 'پرو میں دستیاب';

  @override
  String get dashUpgradeAction => 'اپگریڈ کریں';

  @override
  String get dashLoadedNote => 'اب تک لوڈ شدہ بکنگز کی بنیاد پر۔';

  @override
  String get dashNoData => 'ابھی کوئی ڈیٹا نہیں';

  @override
  String earnNet(String amount) {
    return 'خالص: $amount';
  }

  @override
  String earnCommissionOwed(String amount) {
    return 'واجب الادا کمیشن: $amount';
  }

  @override
  String get earnEmpty => 'ابھی کوئی مکمل بکنگ نہیں۔';

  @override
  String get earnTotalOwed => 'کل واجب الادا کمیشن';
}
