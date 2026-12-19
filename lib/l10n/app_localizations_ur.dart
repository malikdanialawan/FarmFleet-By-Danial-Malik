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
}
