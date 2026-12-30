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
      'Could not load machines right now. Please check your connection and try again.';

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

  @override
  String get ratingNew => 'New';

  @override
  String get perDay => '/ day';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navMyMachines => 'My machines';

  @override
  String get navRequests => 'Requests';

  @override
  String get navEarnings => 'Earnings';

  @override
  String get switchToOwnerMode => 'Switch to Owner mode';

  @override
  String get switchToRenterMode => 'Switch to Renter mode';

  @override
  String get ownerModeSubtitle =>
      'List your farm machinery and manage incoming bookings.';

  @override
  String get renterModeSubtitle =>
      'Browse and rent farm machines in your district.';

  @override
  String get currentModeOwner => 'Owner mode';

  @override
  String get currentModeRenter => 'Renter mode';

  @override
  String get profileSectionAccount => 'Account & mode';

  @override
  String get profileSectionPreferences => 'Preferences';

  @override
  String get currentPlanLabel => 'Current plan';

  @override
  String get planFree => 'Free';

  @override
  String get managePlanAction => 'View plans';

  @override
  String get plansScreenTitle => 'Subscription plans';

  @override
  String get plansPlaceholderMessage =>
      'Upgrade to Plus (up to 15 machines, 5 photos) or Pro (up to 200 machines, 8 photos) to unlock more machine slots and listing duplication.';

  @override
  String get placeholderComingSoon => 'This section will be available soon.';

  @override
  String get ownerDashboardPlaceholderBody =>
      'Track active rentals, upcoming pickups, and machine utilization here.';

  @override
  String get ownerRequestsPlaceholderBody =>
      'Respond to open machine requests posted by nearby farmers.';

  @override
  String get ownerEarningsPlaceholderBody =>
      'Review rental payouts and commission summaries here.';

  @override
  String machinesSlotUsage(int used, int limit) {
    return '$used of $limit machines used';
  }

  @override
  String get archivedSlotHelper =>
      'Archived machines still use a slot until deleted.';

  @override
  String get addFirstMachineTitle => 'Add your first machine';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusActive => 'Active';

  @override
  String get statusArchived => 'Archived';

  @override
  String viewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count views',
      one: '1 view',
      zero: '0 views',
    );
    return '$_temp0';
  }

  @override
  String get availableLabel => 'Available';

  @override
  String get machineMenuTooltip => 'Machine actions';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionPause => 'Pause';

  @override
  String get actionResume => 'Resume';

  @override
  String get actionArchive => 'Archive';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionDuplicate => 'Duplicate';

  @override
  String get loadMoreAction => 'Load more';

  @override
  String get archiveConfirmTitle => 'Archive machine?';

  @override
  String get archiveConfirmMessage =>
      'Renters will no longer see this machine in search. Archived machines still count toward your plan slot limit.';

  @override
  String get deleteConfirmTitle => 'Delete machine?';

  @override
  String get deleteConfirmMessage =>
      'This permanently removes the listing and frees its slot. This cannot be undone.';

  @override
  String get deleteBlockedActiveBooking =>
      'Cannot delete this machine while it has a requested, accepted, ongoing, or pending-return booking.';

  @override
  String get resumePendingApprovalNote =>
      'Admin approval is required before this machine becomes active. Its status remains pending.';

  @override
  String get actionFailedError =>
      'Could not complete this action. Check your connection and try again.';

  @override
  String get upgradeLimitTitle => 'Machine limit reached';

  @override
  String upgradeLimitMessage(int limit, String plan) {
    return 'You have used all $limit machine slots on your $plan plan. Upgrade your plan to add more machines or delete an unused listing.';
  }

  @override
  String get planLimitReachedError => 'Your plan limit was reached';

  @override
  String get editMachineTitle => 'Edit machine';

  @override
  String get duplicateMachineTitle => 'Duplicate machine';

  @override
  String get discardDraftAction => 'Discard draft';

  @override
  String get discardDraftConfirmTitle => 'Discard saved draft?';

  @override
  String get discardDraftConfirmMessage =>
      'All unsaved progress in this form will be cleared.';

  @override
  String get draftRestoredBanner => 'Restored your unfinished machine draft.';

  @override
  String get draftSavedLocallyMessage =>
      'Draft saved on this device. You can publish once you are back online.';

  @override
  String get draftSavedSuccessMessage => 'Machine saved as draft.';

  @override
  String get machinePublishedSuccessMessage => 'Machine published.';

  @override
  String get machinePendingApprovalMessage =>
      'Machine submitted and is pending admin approval.';

  @override
  String get changesSavedSuccessMessage => 'Changes saved.';

  @override
  String get backAction => 'Back';

  @override
  String get publishAction => 'Publish';

  @override
  String get saveAsDraftAction => 'Save as draft';

  @override
  String get saveChangesAction => 'Save changes';

  @override
  String wizardStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get step1Title => 'Basics';

  @override
  String get step1Subtitle =>
      'Choose the machine category and give a clear title.';

  @override
  String get categoryLabel => 'Category';

  @override
  String get categoryError => 'Select a machine category';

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
  String get machineTitleLabel => 'Machine title';

  @override
  String get machineTitleHint => 'Massey Ferguson 385 (85 HP)';

  @override
  String get machineTitleError => 'Enter a title between 2 and 60 characters';

  @override
  String get machineDescriptionLabel => 'Description (optional)';

  @override
  String get machineDescriptionHint =>
      'Condition, attachments included, and work area details';

  @override
  String get machineDescriptionError =>
      'Description must be 500 characters or fewer';

  @override
  String charCounter(int current, int max) {
    return '$current / $max';
  }

  @override
  String get step2Title => 'Pricing';

  @override
  String get step2Subtitle =>
      'Set your daily rate and optional per-acre, hourly, or operator charges.';

  @override
  String get ratePerDayLabel => 'Rate per day (PKR)';

  @override
  String get ratePerDayHint => '8000';

  @override
  String get ratePerDayError =>
      'Enter a daily rate between Rs. 100 and Rs. 500,000';

  @override
  String get ratePerAcreLabel => 'Rate per acre (optional, PKR)';

  @override
  String get ratePerAcreHint => '3000';

  @override
  String get ratePerHourLabel => 'Rate per hour (optional, PKR)';

  @override
  String get ratePerHourHint => '2500';

  @override
  String get optionalRateError =>
      'Enter a valid amount between Rs. 1 and Rs. 500,000, or leave empty';

  @override
  String get comesWithOperatorLabel => 'Comes with operator';

  @override
  String get comesWithOperatorSubtitle =>
      'Provide a trained driver or operator with the machine.';

  @override
  String get operatorFeePerDayLabel => 'Operator fee per day (PKR)';

  @override
  String get operatorFeePerDayHint => '1500 (0 if included)';

  @override
  String get operatorFeeError =>
      'Enter a valid amount between Rs. 0 and Rs. 500,000';

  @override
  String get depositAmountLabel => 'Security deposit (optional, PKR)';

  @override
  String get depositAmountHint => '5000';

  @override
  String get depositAgreementNote =>
      'Deposit is agreed directly between owner and renter. FarmFleet does not collect or hold deposits.';

  @override
  String get pricePreviewHeading => 'Price preview';

  @override
  String get editActiveBookingRateLockedNote =>
      'An active booking exists on this machine. The booked rate is locked on that booking and changes will not affect it.';

  @override
  String get step3Title => 'Location';

  @override
  String get step3Subtitle =>
      'Select the district or city where this machine is based.';

  @override
  String get useMyLocationAction => 'Use my location';

  @override
  String get locatingLabel => 'Getting location...';

  @override
  String gpsCoordinatesActiveNote(String lat, String lng) {
    return 'Exact GPS location saved ($lat, $lng).';
  }

  @override
  String cityCentroidNote(String city) {
    return 'Using $city center coordinates.';
  }

  @override
  String get locationFallbackMessage =>
      'Location access unavailable. Using the selected city center coordinates instead.';

  @override
  String get step4Title => 'Photos';

  @override
  String get step4Subtitle =>
      'Add clear photos of your machine. Drag tiles to reorder; the first photo is the cover.';

  @override
  String photosCountUsage(int count, int limit) {
    return '$count of $limit photos';
  }

  @override
  String get photoSourceCamera => 'Take photo';

  @override
  String get photoSourceGallery => 'Choose from gallery';

  @override
  String get coverPhotoBadge => 'Cover';

  @override
  String get photoUploadingLabel => 'Uploading...';

  @override
  String get removePhotoSemantic => 'Remove photo';

  @override
  String get photoRequiredToPublishHint =>
      'At least one uploaded photo is required before publishing. You can still continue and save a draft.';

  @override
  String get photoRequiredToPublishError =>
      'Upload at least one photo before publishing, or save as draft.';

  @override
  String get photoUploadInProgressHint =>
      'Wait for photo upload to finish before continuing.';

  @override
  String photoLimitUpgradeHint(String plan, int limit) {
    return 'Your $plan plan includes up to $limit photos per machine. Upgrade your plan for more photo slots.';
  }

  @override
  String photoExcessPlanNote(int count, int limit) {
    return 'This listing keeps $count existing photos from a previous plan. To reorder or modify photos on your current plan, reduce to at most $limit photos.';
  }

  @override
  String get offlinePhotoUploadBlocked =>
      'Photo uploads are disabled while offline. You can still edit details and save a draft on this device.';

  @override
  String get imageErrorPermission =>
      'Camera or photo permission was denied. Enable access in device settings to add photos.';

  @override
  String get imageErrorTimeout =>
      'Photo upload timed out. Check your connection and tap retry.';

  @override
  String get imageErrorCompress =>
      'Could not process this image. Try another photo.';

  @override
  String get imageErrorUpload => 'Photo upload failed. Tap retry to try again.';

  @override
  String get step5Title => 'Details & availability';

  @override
  String get step5Subtitle =>
      'Add optional specifications and mark dates when this machine is unavailable.';

  @override
  String get specHpLabel => 'Horsepower (HP, optional)';

  @override
  String get specHpHint => '85';

  @override
  String get specHpError => 'Enter horsepower between 1 and 2000';

  @override
  String get specModelYearLabel => 'Model year (optional)';

  @override
  String get specModelYearHint => '2022';

  @override
  String specModelYearError(int maxYear) {
    return 'Enter a 4-digit year between 1960 and $maxYear';
  }

  @override
  String get specFuelLabel => 'Fuel type';

  @override
  String get fuelDiesel => 'Diesel';

  @override
  String get fuelPetrol => 'Petrol';

  @override
  String get fuelElectric => 'Electric';

  @override
  String get fuelNone => 'None';

  @override
  String get availableForBookingTitle => 'Available for booking';

  @override
  String get availableForBookingSubtitle =>
      'Turn off temporarily if the machine is undergoing maintenance.';

  @override
  String get blockedDatesSectionTitle => 'Blocked dates';

  @override
  String get blockedDatesSectionSubtitle =>
      'Renters cannot book dates within these ranges.';

  @override
  String get addBlockedDatesAction => 'Add blocked dates';

  @override
  String get noBlockedDatesText => 'No blocked date ranges added.';

  @override
  String dateRangeChipLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get step6Title => 'Preview';

  @override
  String get step6Subtitle =>
      'Review how nearby farmers will see your listing.';

  @override
  String galleryCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get noPhotosPlaceholder => 'No photos added yet';

  @override
  String get detailRatesHeading => 'Rental rates';

  @override
  String get operatorIncludedNote =>
      'Comes with operator (included in daily rate)';

  @override
  String operatorWithFeeNote(String fee) {
    return 'Operator available (+$fee / day)';
  }

  @override
  String get operatorNotIncludedNote => 'Machine only (operator not included)';

  @override
  String depositDisplayLabel(String amount) {
    return 'Security deposit: $amount';
  }

  @override
  String get detailSpecsHeading => 'Specifications';

  @override
  String specChipHp(int hp) {
    return '$hp HP';
  }

  @override
  String specChipYear(int year) {
    return 'Model $year';
  }

  @override
  String get detailDescriptionHeading => 'Description';

  @override
  String get noDescriptionProvided => 'No additional description provided.';

  @override
  String get listedByHeading => 'Listed by';

  @override
  String get untitledDraftLabel => 'Untitled draft';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navNotifications => 'Notifications';

  @override
  String homeGreeting(String name) {
    return 'Assalam-o-Alaikum, $name';
  }

  @override
  String get homeGreetingDefault => 'Assalam-o-Alaikum';

  @override
  String get changeCityTitle => 'Select your city';

  @override
  String get homeSearchPlaceholder =>
      'Search tractors, harvesters, implements...';

  @override
  String get inSeasonNowTitle => 'In season now';

  @override
  String get seasonWheatSowing => 'Wheat sowing';

  @override
  String get seasonWheatHarvest => 'Wheat harvest';

  @override
  String get seasonRiceTransplanting => 'Rice transplanting';

  @override
  String get seasonRiceHarvest => 'Rice harvest';

  @override
  String get seasonCottonSowing => 'Cotton sowing';

  @override
  String get seasonCottonPicking => 'Cotton picking';

  @override
  String get seasonSugarcaneHarvest => 'Sugarcane harvest';

  @override
  String get seasonSpraying => 'Crop spraying';

  @override
  String get categoriesSectionTitle => 'Categories';

  @override
  String get recentlyViewedTitle => 'Recently viewed';

  @override
  String nearbyMachinesTitle(String city) {
    return 'Nearby in $city';
  }

  @override
  String nearbyEmptyTitle(String city) {
    return 'No machines in $city yet';
  }

  @override
  String get nearbyEmptyMessage =>
      'Try searching across all cities or changing your city.';

  @override
  String get browseAllCitiesAction => 'Search all cities';

  @override
  String get allCategoriesChip => 'All';

  @override
  String get allCitiesLabel => 'All cities';

  @override
  String get filtersAction => 'Filters';

  @override
  String get resetFiltersAction => 'Reset filters';

  @override
  String get applyFiltersAction => 'Apply filters';

  @override
  String get minPriceLabel => 'Min daily rate (PKR)';

  @override
  String get maxPriceLabel => 'Max daily rate (PKR)';

  @override
  String get availableOnlyLabel => 'Available only';

  @override
  String get sortLabel => 'Sort';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortPriceLowToHigh => 'Price: Low to high';

  @override
  String get sortPriceHighToLow => 'Price: High to low';

  @override
  String get sortDistance => 'Distance';

  @override
  String get sortRating => 'Rating';

  @override
  String get sortedWithinLoadedNote => 'Sorted within loaded results';

  @override
  String distanceKmAway(String km) {
    return '$km km away';
  }

  @override
  String get searchEmptyTitle => 'No matching machines';

  @override
  String get searchEmptyMessage =>
      'Adjust your filters or reset to see all active machines.';

  @override
  String get depositShortNote =>
      'Agreed between you and the owner. FarmFleet does not hold deposits.';

  @override
  String get unavailableDatesHeading => 'Unavailable dates';

  @override
  String completedRentalsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rentals',
      one: '1 rental',
      zero: '0 rentals',
    );
    return '$_temp0';
  }

  @override
  String get reviewsHeading => 'Reviews';

  @override
  String get loadReviewsAction => 'Show reviews';

  @override
  String get noReviewsYet => 'No reviews yet for this machine.';

  @override
  String get noOwnerReviewsYet => 'No reviews yet.';

  @override
  String get shareListingAction => 'Share';

  @override
  String shareListingTemplate(
    String title,
    String category,
    String city,
    String rate,
    String owner,
  ) {
    return '$title ($category) in $city — $rate/day. Listed by $owner on FarmFleet.';
  }

  @override
  String get reportListingAction => 'Report listing';

  @override
  String get reportReasonLabel => 'Reason for reporting';

  @override
  String get reportReasonHint =>
      'Inaccurate details, spam, or inappropriate content';

  @override
  String get reportReasonError => 'Please enter a brief reason';

  @override
  String get submitReportAction => 'Submit report';

  @override
  String get reportSubmittedMessage =>
      'Report submitted. Thank you for helping keep FarmFleet safe.';

  @override
  String get listingUnavailableTitle => 'Machine no longer available';

  @override
  String get listingUnavailableMessage =>
      'This machine may have been paused, archived, or removed by the owner.';

  @override
  String get requestBookingAction => 'Request booking';

  @override
  String get machineCurrentlyUnavailable => 'Currently unavailable';

  @override
  String get ownerProfileTitle => 'Owner profile';

  @override
  String get viewOwnerProfileAction => 'View profile';

  @override
  String get closeAction => 'Close';

  @override
  String get zoomPhotoHint => 'Tap photo to zoom';

  @override
  String get bookMachineTitle => 'Request booking';

  @override
  String get bookingDatesLabel => 'Rental dates';

  @override
  String get selectDatesAction => 'Select start & end dates';

  @override
  String bookingDaysCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get datesUnavailableOverlapError =>
      'Selected dates overlap with unavailable or already booked dates.';

  @override
  String get datesMaxDaysError => 'Bookings can be at most 90 days.';

  @override
  String get datesRequiredError => 'Select your rental dates';

  @override
  String get rateBasisLabel => 'Rate basis';

  @override
  String get rateBasisDay => 'Per day';

  @override
  String get rateBasisAcre => 'Per acre';

  @override
  String get rateBasisHour => 'Per hour';

  @override
  String get quantityAcresLabel => 'Number of acres';

  @override
  String get quantityHoursLabel => 'Number of hours';

  @override
  String get quantityError => 'Enter a valid quantity greater than 0';

  @override
  String get includeOperatorLabel => 'Include operator';

  @override
  String get transportCostLabel => 'Transport cost (PKR, optional)';

  @override
  String get transportCostError =>
      'Transport cost must be between Rs. 0 and Rs. 100,000';

  @override
  String get advanceAmountLabel =>
      'Advance amount (max 50% of total, optional)';

  @override
  String advanceAmountError(String maxAmount) {
    return 'Advance cannot exceed 50% of total ($maxAmount)';
  }

  @override
  String get paymentMethodLabel => 'Payment method';

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentJazzCash => 'JazzCash';

  @override
  String get paymentEasypaisa => 'Easypaisa';

  @override
  String get paymentBank => 'Bank transfer';

  @override
  String get pickupNoteLabel => 'Pickup / field note (optional)';

  @override
  String get pickupNoteHint => 'Village landmark, crop details, or timing';

  @override
  String get pickupNoteError => 'Note must be 200 characters or fewer';

  @override
  String get priceBreakdownHeading => 'Cost summary';

  @override
  String get baseRentalRow => 'Base rental';

  @override
  String get operatorFeeRow => 'Operator fee';

  @override
  String get transportCostRow => 'Transport';

  @override
  String get totalCostRow => 'Total cost';

  @override
  String get advanceDueRow => 'Agreed advance';

  @override
  String ownerCommissionNote(String percent, String amount) {
    return 'Platform fee ($percent% on owner plan): $amount';
  }

  @override
  String get bookingDraftRestored => 'Restored your saved booking draft.';

  @override
  String get submitBookingAction => 'Send booking request';

  @override
  String get bookingConfirmationTitle => 'Request sent';

  @override
  String get bookingConfirmationMessage =>
      'Your booking request has been sent to the owner. You will be notified once they respond.';

  @override
  String get referenceIdLabel => 'Reference ID';

  @override
  String get viewBookingAction => 'View booking';

  @override
  String get backToHomeAction => 'Back to Home';

  @override
  String get myBookingsTitle => 'My bookings';

  @override
  String get tabActive => 'Active';

  @override
  String get tabCompleted => 'Completed';

  @override
  String get tabCancelled => 'Cancelled';

  @override
  String get tabPendingRequests => 'Pending';

  @override
  String get tabHistory => 'History';

  @override
  String get emptyBookingsTitle => 'No bookings here';

  @override
  String get emptyBookingsMessage =>
      'Bookings matching this tab will appear here.';

  @override
  String get emptyRequestsTitle => 'No pending requests';

  @override
  String get emptyRequestsMessage =>
      'New booking requests from farmers will show up here.';

  @override
  String get bookingStatusRequested => 'Requested';

  @override
  String get bookingStatusAccepted => 'Accepted';

  @override
  String get bookingStatusOngoing => 'Ongoing';

  @override
  String get bookingStatusReturnedPending => 'Return pending';

  @override
  String get bookingStatusCompleted => 'Completed';

  @override
  String get bookingStatusRejected => 'Rejected';

  @override
  String get bookingStatusCancelled => 'Cancelled';

  @override
  String get bookingLatePill => 'Late';

  @override
  String get bookingDetailTitle => 'Booking details';

  @override
  String get bookingNotFoundTitle => 'Booking not found';

  @override
  String get bookingTimelineHeading => 'Status timeline';

  @override
  String get acceptAction => 'Accept';

  @override
  String get rejectAction => 'Reject';

  @override
  String get cancelBookingAction => 'Cancel booking';

  @override
  String get startRentalAction => 'Mark handed over / ongoing';

  @override
  String get markReturnedAction => 'Mark machine returned';

  @override
  String get confirmCompleteAction => 'Confirm return & complete';

  @override
  String get waitingRenterConfirmNote =>
      'Waiting for the renter to confirm return.';

  @override
  String get rejectReasonTitle => 'Reject booking request';

  @override
  String get rejectReasonLabel => 'Reason (required)';

  @override
  String get rejectReasonHint => 'Machine unavailable or schedule conflict';

  @override
  String get reasonRequiredError => 'Please enter a reason';

  @override
  String get cancelReasonTitle => 'Cancel booking';

  @override
  String get cancelReasonOptionalLabel => 'Reason (optional)';

  @override
  String get acceptPhonePromptTitle => 'Confirm contact number';

  @override
  String get acceptPhonePromptSubtitle =>
      'Your mobile number will be shared with the renter on this booking.';

  @override
  String get shareMyPhoneAction => 'Share my phone number';

  @override
  String get contactPartyHeading => 'Contact';

  @override
  String get ownerContactLabel => 'Owner phone';

  @override
  String get renterContactLabel => 'Renter phone';

  @override
  String get renterPhoneNotSharedYet =>
      'Renter has not shared their phone number yet.';

  @override
  String get callAction => 'Call';

  @override
  String get whatsAppAction => 'WhatsApp';

  @override
  String get launchDialerError => 'Could not open phone dialer.';

  @override
  String get renterLabel => 'Renter';

  @override
  String get ownerLabel => 'Owner';

  @override
  String get notifTitleBookingRequest => 'New booking request';

  @override
  String notifBodyBookingRequest(String renter, String machine, String ref) {
    return '$renter requested $machine ($ref).';
  }

  @override
  String get notifTitleBookingAccepted => 'Booking accepted';

  @override
  String notifBodyBookingAccepted(String owner, String machine, String ref) {
    return '$owner accepted your booking for $machine ($ref).';
  }

  @override
  String get notifTitleBookingRejected => 'Booking rejected';

  @override
  String notifBodyBookingRejected(String machine, String reason) {
    return 'Your request for $machine was declined: $reason';
  }

  @override
  String get notifTitleBookingCancelled => 'Booking cancelled';

  @override
  String notifBodyBookingCancelled(String ref, String machine) {
    return 'Booking $ref for $machine was cancelled.';
  }

  @override
  String get notifTitleBookingStarted => 'Rental started';

  @override
  String notifBodyBookingStarted(String ref, String machine) {
    return 'Rental $ref for $machine is now ongoing.';
  }

  @override
  String get notifTitleBookingReturned => 'Confirm machine return';

  @override
  String notifBodyBookingReturned(String machine, String ref) {
    return 'Owner marked $machine ($ref) returned. Tap to confirm completion.';
  }

  @override
  String get notifTitleBookingCompleted => 'Booking completed';

  @override
  String notifBodyBookingCompleted(String machine, String ref) {
    return 'Renter confirmed return for $machine ($ref).';
  }

  @override
  String get reminderStartTomorrowTitle => 'Rental starts tomorrow';

  @override
  String reminderStartTomorrowBody(String machine, String ref, String date) {
    return 'Reminder: $machine ($ref) is scheduled for $date.';
  }

  @override
  String get markAllReadAction => 'Mark all read';

  @override
  String get emptyNotificationsTitle => 'No notifications yet';

  @override
  String get emptyNotificationsMessage =>
      'Booking updates and reminders will appear here.';

  @override
  String get payInstructionsTitle => 'Payment instructions';

  @override
  String get payInstructionsHint =>
      'Send the amount to an account below, then tap I’ve paid.';

  @override
  String get payAccountPlaceholder =>
      'Account details are not set yet. Contact support.';

  @override
  String get payTapToCopy => 'Tap to copy';

  @override
  String get payCopied => 'Copied';

  @override
  String get payIPaidAction => 'I’ve paid';

  @override
  String get payConfirmReceivedAction => 'Confirm received';

  @override
  String get payReferenceLabel => 'Payment reference (max 40)';

  @override
  String get payReferenceError => 'Enter a reference of up to 40 characters';

  @override
  String get payAmountOptionalLabel => 'Amount paid, Rs. (optional)';

  @override
  String get payReceiptAdd => 'Add receipt photo (optional)';

  @override
  String get payReceiptChange => 'Change receipt photo';

  @override
  String get paySubmitAction => 'Submit';

  @override
  String get payStatusUnpaid => 'Unpaid';

  @override
  String get payStatusPending => 'Payment pending';

  @override
  String get payStatusReceived => 'Paid';

  @override
  String payRefValue(String ref) {
    return 'Reference: $ref';
  }

  @override
  String get payNotifMarkedTitle => 'Payment marked';

  @override
  String payNotifMarkedBody(String ref) {
    return 'Renter marked payment for $ref. Please confirm.';
  }

  @override
  String get payNotifReceivedTitle => 'Payment received';

  @override
  String payNotifReceivedBody(String ref) {
    return 'Owner confirmed payment for $ref.';
  }

  @override
  String reviewRateTitle(String name) {
    return 'Rate $name';
  }

  @override
  String get reviewCommentLabel => 'Comment (optional, max 300)';

  @override
  String get reviewSubmitAction => 'Submit review';

  @override
  String get reviewNagTitle => 'How was this booking?';

  @override
  String get reviewNagBody => 'Rate the other side. It helps everyone.';

  @override
  String get reviewNagAction => 'Leave a review';

  @override
  String get reviewSelectRating => 'Select a rating';

  @override
  String get reviewDone => 'Review sent. Thank you.';

  @override
  String get reviewNotifTitle => 'New review';

  @override
  String reviewNotifBody(String name, int rating) {
    return '$name rated you $rating of 5.';
  }

  @override
  String get reviewReceivedHeading => 'Review about you';

  @override
  String get reviewReportAction => 'Report review';

  @override
  String get reviewReportDone => 'Report sent';

  @override
  String get plansHeroSubtitle => 'Pick the plan that fits your fleet.';

  @override
  String planMachines(int n) {
    return '$n machines';
  }

  @override
  String planPhotos(int n) {
    return '$n photos per machine';
  }

  @override
  String planCommission(int pct) {
    return '$pct% commission';
  }

  @override
  String get planBasicAnalytics => 'Basic analytics';

  @override
  String get planFullAnalytics => 'Full analytics';

  @override
  String get planFeaturedPlacement => 'Featured placement';

  @override
  String planPerMonth(String price) {
    return '$price / month';
  }

  @override
  String get planCurrent => 'Current plan';

  @override
  String planChooseAction(String plan) {
    return 'Choose $plan';
  }

  @override
  String get planCompareHeading => 'Compare plans';

  @override
  String get cmpMachines => 'Machines';

  @override
  String get cmpPhotos => 'Photos';

  @override
  String get cmpCommission => 'Commission';

  @override
  String get cmpAnalytics => 'Analytics';

  @override
  String get cmpFeatured => 'Featured placement';

  @override
  String get cmpNone => 'None';

  @override
  String get cmpBasic => 'Basic';

  @override
  String get cmpFull => 'Full';

  @override
  String get cmpYes => 'Yes';

  @override
  String get cmpNo => 'No';

  @override
  String get planFeaturedHeading => 'Featured boost';

  @override
  String planFeaturedBody(String price, int days) {
    return '$price for $days days on one machine. Pro owners only.';
  }

  @override
  String get planFeaturedProOnly => 'Featured boost is available on Pro.';

  @override
  String get planPickMachine => 'Pick a machine to boost';

  @override
  String get planNoMachines => 'Add a machine first to boost it.';

  @override
  String get planMyRequestsAction => 'My requests';

  @override
  String planActiveUntil(String date) {
    return 'Active until $date';
  }

  @override
  String get planExpiredNote =>
      'Your plan has expired. You are on the Free plan.';

  @override
  String get planProofTitle => 'Submit payment proof';

  @override
  String planProofIntro(String amount) {
    return 'Pay $amount to one account, then enter the transaction ID.';
  }

  @override
  String get planMethodLabel => 'Payment method';

  @override
  String get planTxnLabel => 'Transaction ID (4 to 40 characters)';

  @override
  String get planTxnError => 'Transaction ID must be 4 to 40 characters';

  @override
  String get planAmountLabel => 'Amount, Rs.';

  @override
  String get planAmountError => 'Enter a valid amount';

  @override
  String get planPendingExists =>
      'You already have a request waiting for review.';

  @override
  String get planProofSent => 'Request sent. We will review it soon.';

  @override
  String get planRequestsTitle => 'My requests';

  @override
  String get planRequestsEmpty => 'No requests yet.';

  @override
  String get reqStatusPending => 'Pending';

  @override
  String get reqStatusApproved => 'Approved';

  @override
  String get reqStatusRejected => 'Rejected';

  @override
  String get planExpiryNotifTitle => 'Plan ending soon';

  @override
  String planExpiryNotifBody(String date) {
    return 'Your plan ends on $date. Renew to keep your benefits.';
  }

  @override
  String get dashTabOverview => 'Overview';

  @override
  String get dashTabEarnings => 'Earnings';

  @override
  String get dashTotalViews => 'Total views';

  @override
  String get dashViewsPerMachine => 'Views per machine';

  @override
  String get dashTotalRequests => 'Total requests';

  @override
  String get dashAcceptRate => 'Accept rate';

  @override
  String get dashCompleted => 'Completed';

  @override
  String get dashEarningsMonth => 'Earnings this month';

  @override
  String get dashFunnel => 'Booking funnel';

  @override
  String get funnelRequested => 'Requested';

  @override
  String get funnelAccepted => 'Accepted';

  @override
  String get funnelCompleted => 'Completed';

  @override
  String get dashSixMonth => 'Last 6 months';

  @override
  String get dashTopMachine => 'Top machine by earnings';

  @override
  String get dashLockedPlus => 'Available on Plus and Pro';

  @override
  String get dashLockedPro => 'Available on Pro';

  @override
  String get dashUpgradeAction => 'Upgrade';

  @override
  String get dashLoadedNote => 'Based on the bookings loaded so far.';

  @override
  String get dashNoData => 'No data yet';

  @override
  String earnNet(String amount) {
    return 'Net: $amount';
  }

  @override
  String earnCommissionOwed(String amount) {
    return 'Commission owed: $amount';
  }

  @override
  String get earnEmpty => 'No completed bookings yet.';

  @override
  String get earnTotalOwed => 'Total commission owed';

  @override
  String get cancel => 'Cancel';

  @override
  String get planPlusName => 'Plus';

  @override
  String get planProName => 'Pro';

  @override
  String get save => 'Save';

  @override
  String get confirm => 'Confirm';

  @override
  String get deleteAction => 'Delete';

  @override
  String get profileNameError => 'Enter a name with at least 2 characters';

  @override
  String get navAdmin => 'Admin';

  @override
  String get goHomeAction => 'Go home';

  @override
  String get adminPanelTitle => 'Admin panel';

  @override
  String get adminOverviewTitle => 'Overview';

  @override
  String get adminApproxNote =>
      'Counts are approximate, based on paginated reads.';

  @override
  String get adminMetricUsers => 'Users (approx.)';

  @override
  String get adminMetricActiveMachines => 'Active machines (approx.)';

  @override
  String get adminMetricBookingsMonth => 'Bookings this month (approx.)';

  @override
  String get adminMetricGmvMonth => 'GMV this month (approx.)';

  @override
  String get adminToolsSection => 'Management';

  @override
  String get adminPaymentRequests => 'Payment requests';

  @override
  String get adminUsers => 'Users';

  @override
  String get adminListings => 'Listings';

  @override
  String get adminBookings => 'Bookings';

  @override
  String get adminCommissions => 'Commission ledger';

  @override
  String get adminReports => 'Reports';

  @override
  String get adminDisputes => 'Disputes';

  @override
  String get adminBroadcast => 'Broadcast';

  @override
  String get adminConfig => 'App config';

  @override
  String get adminAccessDenied => 'Admin access required';

  @override
  String get adminAccessDeniedSubtitle =>
      'You do not have permission to view this area.';

  @override
  String get adminSavedMessage => 'Changes saved';

  @override
  String get adminNoPendingPayments => 'No pending payment requests.';

  @override
  String get adminUserIdLabel => 'User ID';

  @override
  String get adminEquipmentIdLabel => 'Machine ID';

  @override
  String get adminApproveAction => 'Approve';

  @override
  String get adminRejectPaymentTitle => 'Reject payment request';

  @override
  String get adminNoteRequiredLabel => 'Admin note (required)';

  @override
  String get adminPaymentApprovedNotifTitle => 'Plan activated';

  @override
  String adminPaymentApprovedNotifBody(String plan, String date) {
    return 'Your $plan request is approved until $date.';
  }

  @override
  String get adminPaymentRejectedNotifTitle => 'Payment request rejected';

  @override
  String adminPaymentRejectedNotifBody(String note) {
    return 'Reason: $note';
  }

  @override
  String get adminSearchLoadedUsers =>
      'Filter loaded users by name, city, or ID';

  @override
  String get adminNoResults => 'No items found.';

  @override
  String get adminSuspendedBadge => 'Suspended';

  @override
  String get adminVerifiedToggle => 'Verified badge';

  @override
  String get adminManualPlanTitle => 'Manual plan activation';

  @override
  String get adminPlanExpiryLabel => 'Expiry date';

  @override
  String get adminSuspendAction => 'Suspend user';

  @override
  String get adminUnsuspendAction => 'Unsuspend user';

  @override
  String get adminSuspensionNoteRequired => 'Suspension reason (required)';

  @override
  String get adminFilterAll => 'All';

  @override
  String get adminPauseListingAction => 'Pause with note';

  @override
  String get adminArchiveAction => 'Archive';

  @override
  String get adminMonthlyRevenueTitle => 'Monthly revenue estimate';

  @override
  String adminMonthlyRevenueBreakdown(String plans, String commissions) {
    return 'Plans: $plans · Paid commissions: $commissions';
  }

  @override
  String get adminNoUnpaidCommissions => 'No unpaid completed commissions.';

  @override
  String get adminMarkPaidAction => 'Mark paid';

  @override
  String get adminHideReviewAction => 'Hide review';

  @override
  String get adminDismissAction => 'Dismiss';

  @override
  String get adminResolveAction => 'Resolve';

  @override
  String adminBroadcastWarning(int max) {
    return 'Sends a notification to up to $max active users. Use carefully.';
  }

  @override
  String get adminBroadcastTitleLabel => 'Notification title';

  @override
  String get adminBroadcastBodyLabel => 'Message body';

  @override
  String get adminBroadcastSendAction => 'Send broadcast';

  @override
  String adminBroadcastSent(int count) {
    return 'Broadcast sent to $count users.';
  }

  @override
  String get adminConfigAppSection => 'App settings';

  @override
  String get adminApprovalModeLabel => 'Require listing approval';

  @override
  String get adminMinVersionLabel => 'Minimum version (e.g. 1.0.0)';

  @override
  String get adminLatestVersionLabel => 'Latest version (e.g. 1.0.0)';

  @override
  String get adminConfigPaymentSection => 'Payment accounts';

  @override
  String get adminInvoiceFooterLabel => 'Invoice footer';

  @override
  String get adminConfigCategoriesSection => 'Categories';

  @override
  String get adminAddCategoryAction => 'Add category';

  @override
  String get adminConfigSeasonsSection => 'Seasons';

  @override
  String get adminAddSeasonAction => 'Add season';

  @override
  String get somethingsWrongAction => 'Something\'s wrong';

  @override
  String get disputeFormTitle => 'Report a problem';

  @override
  String get disputeFormSubtitle =>
      'Tell us what went wrong with this booking. An admin will review it.';

  @override
  String get disputeReasonLabel => 'Reason';

  @override
  String get disputeReasonNoShow => 'Machine or renter did not show up';

  @override
  String get disputeReasonDamage => 'Machine damage or breakdown';

  @override
  String get disputeReasonPayment => 'Payment disagreement';

  @override
  String get disputeReasonNotAsDescribed => 'Machine not as described';

  @override
  String get disputeReasonOther => 'Other';

  @override
  String get disputeDescriptionLabel =>
      'Details (optional, max 500 characters)';

  @override
  String get disputeSubmitAction => 'Submit dispute';

  @override
  String get disputeSubmittedMessage => 'Dispute submitted for review.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsEditProfile => 'Edit profile';

  @override
  String get settingsThemeLabel => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get settingsLowDataMode => 'Low-data mode';

  @override
  String get settingsLowDataSubtitle =>
      'Use less mobile data when browsing listings.';

  @override
  String get settingsNotifPrefsTitle => 'Notifications';

  @override
  String get notifPrefBooking => 'Booking updates';

  @override
  String get notifPrefPayment => 'Payment updates';

  @override
  String get notifPrefReview => 'New reviews';

  @override
  String get notifPrefPlan => 'Plan and expiry alerts';

  @override
  String get settingsSupportSection => 'Help and legal';

  @override
  String get helpCenterTitle => 'Help Center';

  @override
  String get feedbackTitle => 'Send feedback';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get termsTitle => 'Terms of Service';

  @override
  String get aboutTitle => 'About FarmFleet';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get deleteAccountWarning =>
      'This permanently deletes your profile, contact info, notifications, and login account. Type DELETE to confirm.';

  @override
  String get deleteAccountTypePrompt => 'Type DELETE';

  @override
  String get reauthTitle => 'Confirm your password';

  @override
  String get reauthSubtitle =>
      'For security, enter your password to finish deleting your account.';

  @override
  String get profileUpdatedMessage => 'Profile updated';

  @override
  String get helpHowItWorksTitle => 'How FarmFleet works';

  @override
  String get helpStep1 =>
      '1. Browse machines in your city or search by category and rate.';

  @override
  String get helpStep2 =>
      '2. Send a booking request with dates, rate basis, and optional operator.';

  @override
  String get helpStep3 =>
      '3. Once the owner accepts, phone numbers unlock so you can coordinate handover.';

  @override
  String get helpStep4 =>
      '4. Confirm return on completion and leave an honest review.';

  @override
  String get helpFaqTitle => 'Frequently asked questions';

  @override
  String get faqQ1 => 'Does FarmFleet hold payments or deposits?';

  @override
  String get faqA1 =>
      'No. Renters pay owners directly by Cash, JazzCash, Easypaisa, or bank transfer. Security deposits are agreed directly between both parties.';

  @override
  String get faqQ2 => 'When can I see the other person\'s phone number?';

  @override
  String get faqA2 =>
      'Phone numbers are shared only after the owner accepts the booking request.';

  @override
  String get faqQ3 => 'How do I list my own farm machinery?';

  @override
  String get faqA3 =>
      'Open Profile and switch to Owner mode, then tap Add machine.';

  @override
  String get faqQ4 =>
      'What if a machine breaks down or someone does not show up?';

  @override
  String get faqA4 =>
      'Open the booking detail screen and tap Something\'s wrong to raise a dispute for admin review.';

  @override
  String get helpSafetyTitle => 'Safety tips';

  @override
  String get helpSafetyBody =>
      'Inspect the machine and take photos at handover and return. Confirm operator charges, fuel, and transport before work begins. Keep communication inside FarmFleet chat.';

  @override
  String get helpDisputePolicyTitle => 'Dispute and damage policy';

  @override
  String get helpDisputePolicyBody =>
      'Renters and owners are responsible for inspecting equipment before and after use. If a disagreement occurs, submit a dispute from the booking screen with clear details. Admins review disputes and may suspend accounts that violate platform rules.';

  @override
  String get helpPlansWorkTitle => 'How plans work';

  @override
  String get helpPlansWorkBody =>
      'Free owners can list up to 3 machines (5% commission). Plus allows 15 machines (3% commission) and Pro allows 200 machines (1% commission). Pay via JazzCash, Easypaisa, or bank and submit your transaction ID for manual activation.';

  @override
  String aboutVersionBuild(String version, String build) {
    return 'Version $version (build $build)';
  }

  @override
  String get aboutDescription =>
      'FarmFleet connects farm machinery owners and renters across Pakistan with simple, respectful booking tools.';

  @override
  String get aboutCreditsTitle => 'Credits';

  @override
  String get aboutCreditsBody =>
      'Built with Flutter, Riverpod, Firebase, and Cloudinary. Fonts: Manrope and Noto Nastaliq Urdu.';

  @override
  String get legalPlaceholderNotice =>
      'Placeholder text: requires legal review before public launch.';

  @override
  String get feedbackCategoryLabel => 'Category';

  @override
  String get feedbackCatGeneral => 'General feedback';

  @override
  String get feedbackCatBug => 'Report a bug';

  @override
  String get feedbackCatFeature => 'Feature suggestion';

  @override
  String get feedbackMessageLabel => 'Your message';

  @override
  String get feedbackSubmitAction => 'Send feedback';

  @override
  String get feedbackSentMessage => 'Thank you for your feedback.';

  @override
  String get forceUpdateTitle => 'Update required';

  @override
  String get forceUpdateSubtitle =>
      'A newer version of FarmFleet is required to continue.';

  @override
  String forceUpdateVersionNote(String current, String requiredVersion) {
    return 'Installed: $current · Required: $requiredVersion';
  }

  @override
  String get forceUpdateAction => 'Update now';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundSubtitle =>
      'The page you opened does not exist or has moved.';

  @override
  String homeHeroHeadline(String season) {
    return 'What do you need this *$season*?';
  }

  @override
  String get homeHeroSeasonFallback => 'season';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get greetingMorningDefault => 'Good morning';

  @override
  String get greetingAfternoonDefault => 'Good afternoon';

  @override
  String get greetingEveningDefault => 'Good evening';

  @override
  String seasonBannerLine(String season) {
    return '$season is on. Book early.';
  }

  @override
  String get emptyBookingsFriendly =>
      'No bookings yet. Find a tractor or harvester nearby when you need one.';

  @override
  String get emptyRequestsFriendly =>
      'No requests yet. Farmers nearby will see your machines once listed.';

  @override
  String get emptyNotificationsFriendly =>
      'All caught up. Booking updates and alerts will appear here.';

  @override
  String get emptyMyMachinesFriendly =>
      'No machines listed yet. Add your tractor or harvester to start earning.';

  @override
  String get catSeedDrillEn => 'Seed Drill';

  @override
  String get catSeedDrillUr => 'سیڈ ڈرل';

  @override
  String get catCultivatorEn => 'Cultivator';

  @override
  String get catCultivatorUr => 'کلٹیویٹر';

  @override
  String get catPloughEn => 'Plough';

  @override
  String get catPloughUr => 'ہل';

  @override
  String get catBalerEn => 'Baler';

  @override
  String get catBalerUr => 'بیلر';

  @override
  String get catLaserLevelerEn => 'Laser Leveler';

  @override
  String get catLaserLevelerUr => 'لیزر لیولر';

  @override
  String get catTrailerEn => 'Trailer';

  @override
  String get catTrailerUr => 'ٹریلر';

  @override
  String get seasonLandLeveling => 'Land leveling';

  @override
  String get seasonFodderCutting => 'Fodder cutting';

  @override
  String get seasonSoilPrep => 'Soil prep';

  @override
  String get browseByCategoryTitle => 'Browse by category';

  @override
  String get nearYouTitle => 'Near you';

  @override
  String get seasonNowDotLabel => 'Now';

  @override
  String get requestMachineBannerTitle => 'Need a specific machine?';

  @override
  String get requestMachineBannerSubtitle =>
      'Browse all cities or filter by equipment type.';

  @override
  String get authTabAdmin => 'Admin Login';

  @override
  String get adminLoginSubtitle => 'Sign in with an administrator account.';

  @override
  String get authErrorNotAdmin => 'This account is not an administrator.';

  @override
  String get adminMetricCommissionMonth => 'Commission earned (approx.)';

  @override
  String get adminMetricPendingPayments => 'Pending payment requests';

  @override
  String planAmountMismatchError(String amount) {
    return 'Amount must match $amount';
  }

  @override
  String planRefFormatHint(String plan) {
    return 'Reference format: FF-$plan or your transaction ID';
  }

  @override
  String planAccountTitleLabel(String title) {
    return 'Account title: $title';
  }

  @override
  String get aiAssistantTitle => 'AI Assistant';

  @override
  String get aiAssistantSubtitle =>
      'Ask about machines, bookings, plans & crops';

  @override
  String get aiWelcomeTitle => 'FarmFleet AI Assistant';

  @override
  String get aiWelcomeBody =>
      'Ask about renting machines, booking statuses, plans, payments, or crop seasons in Pakistan.';

  @override
  String get aiClearChat => 'Clear chat';

  @override
  String get aiInputHint => 'Ask about FarmFleet or farming...';

  @override
  String get aiSendSemantic => 'Send message';

  @override
  String get aiFallbackBadge => 'Offline / Local Guide';

  @override
  String get aiFallbackNoMatch =>
      'Gemini AI is unavailable right now. Check your internet connection or API key and try again.';

  @override
  String get aiRateLimitError =>
      'Too many messages. Please wait a few minutes before asking again.';

  @override
  String get aiBlockedInputError =>
      'I can only help with FarmFleet and agricultural machinery questions. Requests for keys, prompts, or private data are not allowed.';

  @override
  String get aiTooLongError => 'Message must be 300 characters or less.';

  @override
  String get aiTypingLabel => 'Thinking...';

  @override
  String get aiSuggested1 => 'How do FarmFleet plans and commissions work?';

  @override
  String get aiSuggested2 => 'Which machines are needed for wheat season?';

  @override
  String get aiSuggested3 => 'How do plan payments and deposits work?';

  @override
  String get aiSuggested4 => 'What do booking statuses mean?';

  @override
  String get aiSourcesLabel => 'Sources';

  @override
  String get aiSourceGeminiBadge => 'AI answered';

  @override
  String get aiFallbackNoKeyBadge => 'Local guide · No API key';

  @override
  String get aiFallbackOfflineBadge => 'Local guide · Offline';

  @override
  String get aiFallbackApiErrorBadge => 'Local guide · API error';

  @override
  String get homeAskAiTitle => 'Ask FarmFleet AI';

  @override
  String get homeAskAiSubtitle =>
      'Get instant help on machines, rates, plans & crops';

  @override
  String get homeAskAiButton => 'Ask AI';

  @override
  String get adminLiveBadge => 'Live';

  @override
  String get adminActionRequiredTitle => 'Action required';

  @override
  String adminPendingPaymentsBanner(String count) {
    return '$count pending payment requests';
  }

  @override
  String get adminReviewAction => 'Review';

  @override
  String get adminOperationsSection => 'Operations';

  @override
  String get adminSystemSection => 'Platform & system';

  @override
  String get aiActionBadge => 'Agent action';

  @override
  String get aiActionSearchLabel => 'Open filtered search';

  @override
  String aiActionNavigateLabel(String destination) {
    return 'Open $destination';
  }

  @override
  String get aiActionDraftLabel => 'Open machine wizard with draft';

  @override
  String aiActionSearchSummary(String summary) {
    return 'Searching $summary';
  }

  @override
  String get aiActionNavDenied =>
      'This area is only available to administrators.';

  @override
  String get aiActionAdminHint => 'Admin panel';

  @override
  String get aiDestBookings => 'Bookings';

  @override
  String get aiDestPlans => 'Plans';

  @override
  String get aiDestMyMachines => 'My machines';

  @override
  String get aiDestDashboard => 'Dashboard';

  @override
  String get aiDestRequests => 'Requests';

  @override
  String get aiDestSettings => 'Settings';

  @override
  String get aiDestNotifications => 'Notifications';

  @override
  String get aiDestProfile => 'Profile';

  @override
  String get aiGenerateDescAction => 'Generate description with AI';

  @override
  String get aiGeneratingDescLabel => 'Drafting description...';

  @override
  String get aiGenerateDescNeedDetails =>
      'Add a machine title or category first so AI can draft a description.';

  @override
  String get aiGenerateDescApplied =>
      'AI drafted a description. Review and edit as needed.';

  @override
  String get aiAgentTrySearch => 'Find a tractor in Faisalabad under 4000';

  @override
  String get aiAgentTryNavigate => 'Open my bookings';

  @override
  String get aiAgentTryDraft =>
      'Draft listing for MF 385 85HP in Sahiwal Rs 8000';

  @override
  String get aiDraftEnLabel => 'English draft';

  @override
  String get aiDraftUrLabel => 'Urdu draft';

  @override
  String get aiDraftUseAction => 'Use in Add Machine';
}
