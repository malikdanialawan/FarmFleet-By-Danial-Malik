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
}
