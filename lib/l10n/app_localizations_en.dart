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

  @override
  String get splashTagline => 'Farm machinery rental across Pakistan';

  @override
  String get splashErrorTitle => 'Could not load your account';

  @override
  String get splashErrorMessage =>
      'Check your internet connection and try again.';

  @override
  String get languagePickSubtitle =>
      'Select your preferred language. You can change this later in settings.';

  @override
  String get languageCardEnglish => 'English';

  @override
  String get languageCardEnglishSubtitle => 'Continue in English';

  @override
  String get languageCardUrdu => 'اردو';

  @override
  String get languageCardUrduSubtitle => 'اردو میں جاری رکھیں';

  @override
  String get continueAction => 'Continue';

  @override
  String get skipAction => 'Skip';

  @override
  String get nextAction => 'Next';

  @override
  String get getStartedAction => 'Get started';

  @override
  String get welcomeSlide1Title => 'Find machines nearby';

  @override
  String get welcomeSlide1Body =>
      'Browse tractors, harvesters, and implements available in your district.';

  @override
  String get welcomeSlide2Title => 'Rent with trust: ratings and history';

  @override
  String get welcomeSlide2Body =>
      'Check verified owner ratings and past rental history before you book.';

  @override
  String get welcomeSlide3Title => 'Earn from your idle machines';

  @override
  String get welcomeSlide3Body =>
      'List your machinery when not in use and receive booking requests from nearby farmers.';

  @override
  String get register => 'Register';

  @override
  String get createAccountTitle => 'Create account';

  @override
  String get loginSubtitle => 'Sign in to book or manage farm machinery.';

  @override
  String get registerSubtitle =>
      'Create an account with your mobile number or email.';

  @override
  String get authTabPhone => 'Phone';

  @override
  String get authTabEmail => 'Email';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get emailError => 'Enter a valid email address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get passwordRequiredError => 'Enter your password';

  @override
  String get passwordRuleHelper =>
      'At least 8 characters with 1 letter and 1 number';

  @override
  String get passwordRuleError =>
      'Use at least 8 characters with at least one letter and one number';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get confirmPasswordHint => 'Re-enter your password';

  @override
  String get confirmPasswordMismatchError => 'Passwords do not match';

  @override
  String get showPasswordSemantic => 'Show password';

  @override
  String get hidePasswordSemantic => 'Hide password';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get noAccountPrompt => 'New to FarmFleet?';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get authErrorWrongPassword => 'Incorrect password. Try again.';

  @override
  String get authErrorPhoneUserNotFound =>
      'No account found with this mobile number.';

  @override
  String get authErrorEmailUserNotFound =>
      'No account found with this email address.';

  @override
  String get authErrorInvalidPhoneCredentials =>
      'Incorrect mobile number or password.';

  @override
  String get authErrorInvalidEmailCredentials => 'Incorrect email or password.';

  @override
  String get authErrorPhoneInUse =>
      'This mobile number is already registered. Log in instead.';

  @override
  String get authErrorEmailInUse =>
      'This email address is already registered. Log in instead.';

  @override
  String get authErrorWeakPassword =>
      'Password is too weak. Use at least 8 characters with a letter and a number.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get authErrorNetwork =>
      'Network error. Check your internet connection and try again.';

  @override
  String get authErrorUserDisabled =>
      'This account has been disabled. Contact support for help.';

  @override
  String get authErrorGeneric => 'Something went wrong. Please try again.';

  @override
  String get forgotPasswordTitle => 'Reset password';

  @override
  String get forgotPasswordEmailSubtitle =>
      'Enter your email address to receive a password reset link.';

  @override
  String get sendResetLinkAction => 'Send reset link';

  @override
  String get resetEmailConfirmationTitle => 'Check your inbox';

  @override
  String get resetEmailConfirmationMessage =>
      'If an account is registered with this email address, we have sent instructions to reset your password.';

  @override
  String get backToLoginAction => 'Back to log in';

  @override
  String get forgotPasswordPhoneTitle => 'Reset mobile account password';

  @override
  String get forgotPasswordPhoneMessage =>
      'Mobile number accounts do not use SMS reset. Message our support team on WhatsApp from your registered number and we will help you regain access.';

  @override
  String get contactWhatsAppSupport => 'Contact support on WhatsApp';

  @override
  String get whatsappLaunchError => 'Could not open WhatsApp on this device.';

  @override
  String get profileSetupTitle => 'Complete your profile';

  @override
  String get profileSetupSubtitle =>
      'Tell farmers and machine owners your name and city.';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNameHint => 'Muhammad Akram';

  @override
  String get fullNameError => 'Enter your name';

  @override
  String get cityLabel => 'City';

  @override
  String get cityHint => 'Select your city';

  @override
  String get cityError => 'Select your city';

  @override
  String get profilePhotoOptional => 'Profile photo (optional)';

  @override
  String get addPhotoAction => 'Add photo';

  @override
  String get changePhotoAction => 'Change photo';

  @override
  String get photoUploadLaterNote =>
      'Photo preview selected. Cloud upload will be enabled in a future update.';

  @override
  String get photoPickError => 'Could not pick image. Please try again.';

  @override
  String get profileSaveError =>
      'Could not save profile. Check your connection and try again.';

  @override
  String get suspendedTitle => 'Account suspended';

  @override
  String get suspendedSubtitle =>
      'Your FarmFleet account is currently inactive and cannot access the marketplace.';

  @override
  String get suspendedReasonLabel => 'Reason';

  @override
  String get suspendedDefaultReason =>
      'Policy review or administrative hold. Contact support for details.';

  @override
  String get logoutAction => 'Log out';

  @override
  String signedInAsSummary(String name, String city) {
    return '$name · $city';
  }
}
