// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'FarmFleet';

  @override
  String get welcome => 'Welcome to FarmFleet';

  @override
  String get login => 'Log in';

  @override
  String get retry => 'Retry';

  @override
  String get offline => 'You are offline';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get urdu => 'Urdu';

  @override
  String get splashTitle => 'Loading';

  @override
  String get languagePickTitle => 'Choose language';

  @override
  String get renterHomeTitle => 'Renter home';

  @override
  String get ownerHomeTitle => 'Owner home';

  @override
  String get adminHomeTitle => 'Admin home';

  @override
  String get loading => 'Loading';

  @override
  String get badgeVerified => 'Verified';

  @override
  String get badgeTopLender => 'Top Lender';

  @override
  String get badgeFeatured => 'Featured';

  @override
  String get badgePro => 'Pro';

  @override
  String get badgePlus => 'Plus';

  @override
  String ratingStarSemantic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String unreadNotificationsCount(int count) {
    return '$count unread';
  }

  @override
  String get devComponentsTitle => 'Design System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get devSectionTypography => 'Typography & Prices';

  @override
  String get devHeadlineSample => 'Rent reliable farm machinery';

  @override
  String get devBodySample =>
      'Tractors, harvesters, and laser levelers available across Punjab and Sindh.';

  @override
  String get devSectionButtons => 'Buttons';

  @override
  String get addMachine => 'Add machine';

  @override
  String get viewDetails => 'View details';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get toggleLoading => 'Toggle loading';

  @override
  String get devSectionInputs => 'Text Fields';

  @override
  String get searchMachinesLabel => 'Machine or district';

  @override
  String get searchMachinesHint => 'Massey Ferguson 385, Sahiwal';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get phoneHint => '0300 1234567';

  @override
  String get phoneError => 'Enter a valid 11-digit mobile number';

  @override
  String get devSectionPills => 'Status & Badge Pills';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusInField => 'In field';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusPeakSeason => 'Peak season';

  @override
  String get devSectionCardsAvatars => 'Cards, Avatars & Ratings';

  @override
  String get seeAll => 'See all';

  @override
  String get sampleOwnerName => 'Tariq Mahmood';

  @override
  String get sampleFarmerName => 'Bilal Ahmed';

  @override
  String get sampleMachineTitle => 'Massey Ferguson 385 (85 HP)';

  @override
  String get sampleDistrict => 'Sahiwal, Punjab';

  @override
  String get perHour => '/ hour';

  @override
  String get perAcre => '/ acre';

  @override
  String get rateExperienceLabel => 'Tap stars to rate';

  @override
  String get devSectionStates => 'Empty, Error & Offline States';

  @override
  String get simulateOffline => 'Preview offline banner';

  @override
  String get emptyMachinesTitle => 'No machines added yet';

  @override
  String get emptyMachinesMessage =>
      'Add your tractor or harvester so nearby farmers can book it.';

  @override
  String get errorLoadMachines =>
      'Could not load machines. Check your connection and try again.';

  @override
  String get devSectionSkeletons => 'Skeleton Loaders';

  @override
  String get devSectionBottomNav => 'Bottom Navigation';

  @override
  String get navExplore => 'Explore';

  @override
  String get navBookings => 'Bookings';

  @override
  String get navMachines => 'Machines';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navProfile => 'Profile';
}
