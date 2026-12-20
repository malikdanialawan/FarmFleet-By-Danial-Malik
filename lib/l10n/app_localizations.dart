import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// Application display name
  ///
  /// In en, this message translates to:
  /// **'FarmFleet'**
  String get appName;

  /// Welcome heading text
  ///
  /// In en, this message translates to:
  /// **'Welcome to FarmFleet'**
  String get welcome;

  /// Log in button or screen title
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// Retry action button label
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Banner or status message when there is no internet connection
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get offline;

  /// Language label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// English language name
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Urdu language name
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get urdu;

  /// Placeholder title for the splash screen
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get splashTitle;

  /// Title for the language selection screen
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get languagePickTitle;

  /// Placeholder title for the renter home screen
  ///
  /// In en, this message translates to:
  /// **'Renter home'**
  String get renterHomeTitle;

  /// Placeholder title for the owner home screen
  ///
  /// In en, this message translates to:
  /// **'Owner home'**
  String get ownerHomeTitle;

  /// Placeholder title for the admin home screen
  ///
  /// In en, this message translates to:
  /// **'Admin home'**
  String get adminHomeTitle;

  /// Accessibility label for loading indicators
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// Verified badge label
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get badgeVerified;

  /// Top Lender badge label
  ///
  /// In en, this message translates to:
  /// **'Top Lender'**
  String get badgeTopLender;

  /// Featured listing badge label
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get badgeFeatured;

  /// Pro plan badge label
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get badgePro;

  /// Plus plan badge label
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get badgePlus;

  /// Accessibility label for star rating buttons
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String ratingStarSemantic(int count);

  /// Accessibility label for navigation item badge count
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String unreadNotificationsCount(int count);

  /// Title for the /dev/components catalog screen
  ///
  /// In en, this message translates to:
  /// **'Design System'**
  String get devComponentsTitle;

  /// Light theme toggle label
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Dark theme toggle label
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Section title for typography and price text previews
  ///
  /// In en, this message translates to:
  /// **'Typography & Prices'**
  String get devSectionTypography;

  /// Sample headline in design system preview
  ///
  /// In en, this message translates to:
  /// **'Rent reliable farm machinery'**
  String get devHeadlineSample;

  /// Sample 16sp body copy in design system preview
  ///
  /// In en, this message translates to:
  /// **'Tractors, harvesters, and laser levelers available across Punjab and Sindh.'**
  String get devBodySample;

  /// Section title for button previews
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get devSectionButtons;

  /// Primary action label to add farm machinery
  ///
  /// In en, this message translates to:
  /// **'Add machine'**
  String get addMachine;

  /// Secondary action label to view item details
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// Cancel text action label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// Control label to preview loading button states
  ///
  /// In en, this message translates to:
  /// **'Toggle loading'**
  String get toggleLoading;

  /// Section title for text input previews
  ///
  /// In en, this message translates to:
  /// **'Text Fields'**
  String get devSectionInputs;

  /// Label above machine search text field
  ///
  /// In en, this message translates to:
  /// **'Machine or district'**
  String get searchMachinesLabel;

  /// Hint text inside machine search text field
  ///
  /// In en, this message translates to:
  /// **'Massey Ferguson 385, Sahiwal'**
  String get searchMachinesHint;

  /// Label above mobile number text field
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneLabel;

  /// Hint text for Pakistan mobile number
  ///
  /// In en, this message translates to:
  /// **'0300 1234567'**
  String get phoneHint;

  /// Validation error message for mobile number field
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 11-digit mobile number'**
  String get phoneError;

  /// Section title for status and badge pill previews
  ///
  /// In en, this message translates to:
  /// **'Status & Badge Pills'**
  String get devSectionPills;

  /// Confirmed booking status label
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// Pending booking status label
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// Active booking status label
  ///
  /// In en, this message translates to:
  /// **'In field'**
  String get statusInField;

  /// Neutral/paused machine status label
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// Ochre highlight status label
  ///
  /// In en, this message translates to:
  /// **'Peak season'**
  String get statusPeakSeason;

  /// Section title for cards, avatars and rating stars previews
  ///
  /// In en, this message translates to:
  /// **'Cards, Avatars & Ratings'**
  String get devSectionCardsAvatars;

  /// Section header action button label
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// Sample machine owner name for avatar and card preview
  ///
  /// In en, this message translates to:
  /// **'Tariq Mahmood'**
  String get sampleOwnerName;

  /// Second sample name for initials fallback preview
  ///
  /// In en, this message translates to:
  /// **'Bilal Ahmed'**
  String get sampleFarmerName;

  /// Sample tractor listing title
  ///
  /// In en, this message translates to:
  /// **'Massey Ferguson 385 (85 HP)'**
  String get sampleMachineTitle;

  /// Sample district subtitle
  ///
  /// In en, this message translates to:
  /// **'Sahiwal, Punjab'**
  String get sampleDistrict;

  /// Hourly rate unit suffix
  ///
  /// In en, this message translates to:
  /// **'/ hour'**
  String get perHour;

  /// Per-acre rate unit suffix
  ///
  /// In en, this message translates to:
  /// **'/ acre'**
  String get perAcre;

  /// Prompt above interactive rating stars
  ///
  /// In en, this message translates to:
  /// **'Tap stars to rate'**
  String get rateExperienceLabel;

  /// Section title for state feedback components
  ///
  /// In en, this message translates to:
  /// **'Empty, Error & Offline States'**
  String get devSectionStates;

  /// Toggle label to preview offline connectivity banner
  ///
  /// In en, this message translates to:
  /// **'Preview offline banner'**
  String get simulateOffline;

  /// Empty state heading when list has no machines
  ///
  /// In en, this message translates to:
  /// **'No machines added yet'**
  String get emptyMachinesTitle;

  /// Empty state description message
  ///
  /// In en, this message translates to:
  /// **'Add your tractor or harvester so nearby farmers can book it.'**
  String get emptyMachinesMessage;

  /// Error state message when loading fails
  ///
  /// In en, this message translates to:
  /// **'Could not load machines. Check your connection and try again.'**
  String get errorLoadMachines;

  /// Section title for skeleton loader cards
  ///
  /// In en, this message translates to:
  /// **'Skeleton Loaders'**
  String get devSectionSkeletons;

  /// Section title for bottom navigation preview
  ///
  /// In en, this message translates to:
  /// **'Bottom Navigation'**
  String get devSectionBottomNav;

  /// Bottom navigation label for explore tab
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// Bottom navigation label for bookings tab
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get navBookings;

  /// Bottom navigation label for machines tab
  ///
  /// In en, this message translates to:
  /// **'Machines'**
  String get navMachines;

  /// Bottom navigation label for notifications tab
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navAlerts;

  /// Bottom navigation label for profile tab
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// Brand subtitle shown on the splash screen
  ///
  /// In en, this message translates to:
  /// **'Farm machinery rental across Pakistan'**
  String get splashTagline;

  /// Error heading when initial account loading fails on splash
  ///
  /// In en, this message translates to:
  /// **'Could not load your account'**
  String get splashErrorTitle;

  /// Error description when initial account loading fails on splash
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get splashErrorMessage;

  /// Subtitle on the first-launch language picker screen
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language. You can change this later in settings.'**
  String get languagePickSubtitle;

  /// Native script title on the English language card
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageCardEnglish;

  /// Subtitle on the English language card
  ///
  /// In en, this message translates to:
  /// **'Continue in English'**
  String get languageCardEnglishSubtitle;

  /// Native script title on the Urdu language card
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get languageCardUrdu;

  /// Subtitle on the Urdu language card
  ///
  /// In en, this message translates to:
  /// **'اردو میں جاری رکھیں'**
  String get languageCardUrduSubtitle;

  /// Primary continue button label
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// Skip action label on onboarding carousel
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipAction;

  /// Next slide button label on onboarding carousel
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextAction;

  /// Final slide action button label on onboarding carousel
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStartedAction;

  /// Welcome carousel slide 1 title
  ///
  /// In en, this message translates to:
  /// **'Find machines nearby'**
  String get welcomeSlide1Title;

  /// Welcome carousel slide 1 body copy
  ///
  /// In en, this message translates to:
  /// **'Browse tractors, harvesters, and implements available in your district.'**
  String get welcomeSlide1Body;

  /// Welcome carousel slide 2 title
  ///
  /// In en, this message translates to:
  /// **'Rent with trust: ratings and history'**
  String get welcomeSlide2Title;

  /// Welcome carousel slide 2 body copy
  ///
  /// In en, this message translates to:
  /// **'Check verified owner ratings and past rental history before you book.'**
  String get welcomeSlide2Body;

  /// Welcome carousel slide 3 title
  ///
  /// In en, this message translates to:
  /// **'Earn from your idle machines'**
  String get welcomeSlide3Title;

  /// Welcome carousel slide 3 body copy
  ///
  /// In en, this message translates to:
  /// **'List your machinery when not in use and receive booking requests from nearby farmers.'**
  String get welcomeSlide3Body;

  /// Register action or mode toggle label
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// Screen title and button label when registering a new account
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountTitle;

  /// Subtitle on login mode of auth screen
  ///
  /// In en, this message translates to:
  /// **'Sign in to book or manage farm machinery.'**
  String get loginSubtitle;

  /// Subtitle on register mode of auth screen
  ///
  /// In en, this message translates to:
  /// **'Create an account with your mobile number or email.'**
  String get registerSubtitle;

  /// Phone tab in Phone/Email segmented control
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get authTabPhone;

  /// Email tab in Phone/Email segmented control
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authTabEmail;

  /// Label above email input field
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// Hint text inside email input field
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailHint;

  /// Validation error for email input field
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get emailError;

  /// Label above password input field
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// Hint text inside password input field
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// Validation error when password is empty on login
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordRequiredError;

  /// Helper copy describing password requirements
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters with 1 letter and 1 number'**
  String get passwordRuleHelper;

  /// Validation error when password fails complexity rule
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters with at least one letter and one number'**
  String get passwordRuleError;

  /// Label above confirm password input field
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// Hint text inside confirm password input field
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get confirmPasswordHint;

  /// Validation error when confirm password differs from password
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get confirmPasswordMismatchError;

  /// Accessibility label for show password icon button
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPasswordSemantic;

  /// Accessibility label for hide password icon button
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePasswordSemantic;

  /// Link button to forgot password screen
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// Prompt leading to register toggle
  ///
  /// In en, this message translates to:
  /// **'New to FarmFleet?'**
  String get noAccountPrompt;

  /// Prompt leading to login toggle
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccountPrompt;

  /// Friendly error for wrong-password
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Try again.'**
  String get authErrorWrongPassword;

  /// Friendly error for user-not-found on phone login
  ///
  /// In en, this message translates to:
  /// **'No account found with this mobile number.'**
  String get authErrorPhoneUserNotFound;

  /// Friendly error for user-not-found on email login
  ///
  /// In en, this message translates to:
  /// **'No account found with this email address.'**
  String get authErrorEmailUserNotFound;

  /// Friendly error for invalid-credential on phone login
  ///
  /// In en, this message translates to:
  /// **'Incorrect mobile number or password.'**
  String get authErrorInvalidPhoneCredentials;

  /// Friendly error for invalid-credential on email login
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get authErrorInvalidEmailCredentials;

  /// Friendly error when registering with an already registered phone number
  ///
  /// In en, this message translates to:
  /// **'This mobile number is already registered. Log in instead.'**
  String get authErrorPhoneInUse;

  /// Friendly error for email-already-in-use
  ///
  /// In en, this message translates to:
  /// **'This email address is already registered. Log in instead.'**
  String get authErrorEmailInUse;

  /// Friendly error for weak-password
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Use at least 8 characters with a letter and a number.'**
  String get authErrorWeakPassword;

  /// Friendly error for too-many-requests
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes and try again.'**
  String get authErrorTooManyRequests;

  /// Friendly error for network-request-failed
  ///
  /// In en, this message translates to:
  /// **'Network error. Check your internet connection and try again.'**
  String get authErrorNetwork;

  /// Friendly error for user-disabled
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled. Contact support for help.'**
  String get authErrorUserDisabled;

  /// Fallback friendly authentication error
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authErrorGeneric;

  /// Title of forgot password screen
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get forgotPasswordTitle;

  /// Instructions for email password reset
  ///
  /// In en, this message translates to:
  /// **'Enter your email address to receive a password reset link.'**
  String get forgotPasswordEmailSubtitle;

  /// Primary button to send password reset email
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLinkAction;

  /// Neutral confirmation heading after requesting password reset email
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get resetEmailConfirmationTitle;

  /// Neutral confirmation body that does not reveal account existence
  ///
  /// In en, this message translates to:
  /// **'If an account is registered with this email address, we have sent instructions to reset your password.'**
  String get resetEmailConfirmationMessage;

  /// Button to return to login screen
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get backToLoginAction;

  /// Heading for phone password reset support box
  ///
  /// In en, this message translates to:
  /// **'Reset mobile account password'**
  String get forgotPasswordPhoneTitle;

  /// Explanation for resetting phone account password via WhatsApp support
  ///
  /// In en, this message translates to:
  /// **'Mobile number accounts do not use SMS reset. Message our support team on WhatsApp from your registered number and we will help you regain access.'**
  String get forgotPasswordPhoneMessage;

  /// Button label to launch WhatsApp support chat
  ///
  /// In en, this message translates to:
  /// **'Contact support on WhatsApp'**
  String get contactWhatsAppSupport;

  /// Error message when WhatsApp URL cannot be launched
  ///
  /// In en, this message translates to:
  /// **'Could not open WhatsApp on this device.'**
  String get whatsappLaunchError;

  /// Title of profile setup screen
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get profileSetupTitle;

  /// Subtitle on profile setup screen
  ///
  /// In en, this message translates to:
  /// **'Tell farmers and machine owners your name and city.'**
  String get profileSetupSubtitle;

  /// Label above full name text field
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// Hint text inside full name text field
  ///
  /// In en, this message translates to:
  /// **'Muhammad Akram'**
  String get fullNameHint;

  /// Validation error when full name is empty
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get fullNameError;

  /// Label above city dropdown
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// Placeholder text inside city dropdown
  ///
  /// In en, this message translates to:
  /// **'Select your city'**
  String get cityHint;

  /// Validation error when no city is chosen
  ///
  /// In en, this message translates to:
  /// **'Select your city'**
  String get cityError;

  /// Label next to optional profile photo picker
  ///
  /// In en, this message translates to:
  /// **'Profile photo (optional)'**
  String get profilePhotoOptional;

  /// Button label to pick a profile photo
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhotoAction;

  /// Button label to replace a picked profile photo
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhotoAction;

  /// Helper note after picking local photo preview
  ///
  /// In en, this message translates to:
  /// **'Photo preview selected. Cloud upload will be enabled in a future update.'**
  String get photoUploadLaterNote;

  /// Error shown when image picker fails
  ///
  /// In en, this message translates to:
  /// **'Could not pick image. Please try again.'**
  String get photoPickError;

  /// Error shown when saving profile setup to Firestore fails
  ///
  /// In en, this message translates to:
  /// **'Could not save profile. Check your connection and try again.'**
  String get profileSaveError;

  /// Heading on suspended account screen
  ///
  /// In en, this message translates to:
  /// **'Account suspended'**
  String get suspendedTitle;

  /// Subtitle explaining suspended account lock
  ///
  /// In en, this message translates to:
  /// **'Your FarmFleet account is currently inactive and cannot access the marketplace.'**
  String get suspendedSubtitle;

  /// Label above suspensionNote text
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get suspendedReasonLabel;

  /// Fallback reason when suspensionNote is empty
  ///
  /// In en, this message translates to:
  /// **'Policy review or administrative hold. Contact support for details.'**
  String get suspendedDefaultReason;

  /// Log out button label
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutAction;

  /// Summary of signed-in user name and city on placeholder home
  ///
  /// In en, this message translates to:
  /// **'{name} · {city}'**
  String signedInAsSummary(String name, String city);

  /// Label shown instead of a numeric rating when ratingCount is 0
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get ratingNew;

  /// Daily rate unit suffix
  ///
  /// In en, this message translates to:
  /// **'/ day'**
  String get perDay;

  /// Owner bottom navigation label for dashboard tab
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// Owner bottom navigation label for my machines tab
  ///
  /// In en, this message translates to:
  /// **'My machines'**
  String get navMyMachines;

  /// Bottom navigation label for requests tab
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get navRequests;

  /// Owner bottom navigation label for earnings tab
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get navEarnings;

  /// Action label on profile screen to switch into Owner mode
  ///
  /// In en, this message translates to:
  /// **'Switch to Owner mode'**
  String get switchToOwnerMode;

  /// Action label on profile screen to switch into Renter mode
  ///
  /// In en, this message translates to:
  /// **'Switch to Renter mode'**
  String get switchToRenterMode;

  /// Helper description under Switch to Owner mode
  ///
  /// In en, this message translates to:
  /// **'List your farm machinery and manage incoming bookings.'**
  String get ownerModeSubtitle;

  /// Helper description under Switch to Renter mode
  ///
  /// In en, this message translates to:
  /// **'Browse and rent farm machines in your district.'**
  String get renterModeSubtitle;

  /// Label showing current mode is Owner mode
  ///
  /// In en, this message translates to:
  /// **'Owner mode'**
  String get currentModeOwner;

  /// Label showing current mode is Renter mode
  ///
  /// In en, this message translates to:
  /// **'Renter mode'**
  String get currentModeRenter;

  /// Section title on profile screen for mode and plan
  ///
  /// In en, this message translates to:
  /// **'Account & mode'**
  String get profileSectionAccount;

  /// Section title on profile screen for language and theme
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profileSectionPreferences;

  /// Label for current subscription plan on profile
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get currentPlanLabel;

  /// Free subscription plan display name
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get planFree;

  /// Button label to open plans screen
  ///
  /// In en, this message translates to:
  /// **'View plans'**
  String get managePlanAction;

  /// Title of placeholder plans screen
  ///
  /// In en, this message translates to:
  /// **'Subscription plans'**
  String get plansScreenTitle;

  /// Informational message on placeholder plans screen
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Plus (up to 15 machines, 5 photos) or Pro (up to 200 machines, 8 photos) to unlock more machine slots and listing duplication.'**
  String get plansPlaceholderMessage;

  /// Generic placeholder subtitle for upcoming tabs
  ///
  /// In en, this message translates to:
  /// **'This section will be available soon.'**
  String get placeholderComingSoon;

  /// Placeholder description on Owner Dashboard tab
  ///
  /// In en, this message translates to:
  /// **'Track active rentals, upcoming pickups, and machine utilization here.'**
  String get ownerDashboardPlaceholderBody;

  /// Placeholder description on Owner Requests tab
  ///
  /// In en, this message translates to:
  /// **'Respond to open machine requests posted by nearby farmers.'**
  String get ownerRequestsPlaceholderBody;

  /// Placeholder description on Owner Earnings tab
  ///
  /// In en, this message translates to:
  /// **'Review rental payouts and commission summaries here.'**
  String get ownerEarningsPlaceholderBody;

  /// Header strip showing machine slots used out of plan limit
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} machines used'**
  String machinesSlotUsage(int used, int limit);

  /// Helper text explaining archived machines count toward plan limit
  ///
  /// In en, this message translates to:
  /// **'Archived machines still use a slot until deleted.'**
  String get archivedSlotHelper;

  /// Empty state title on My machines screen
  ///
  /// In en, this message translates to:
  /// **'Add your first machine'**
  String get addFirstMachineTitle;

  /// Draft machine status pill label
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// Active machine status pill label
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// Archived machine status pill label
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get statusArchived;

  /// View count label on machine card
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 views} =1{1 view} other{{count} views}}'**
  String viewsCount(int count);

  /// Short label next to availability switch on machine card
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get availableLabel;

  /// Accessibility tooltip for the three-dots menu on machine card
  ///
  /// In en, this message translates to:
  /// **'Machine actions'**
  String get machineMenuTooltip;

  /// Menu action to edit a machine
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// Menu action to pause an active machine
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get actionPause;

  /// Menu action to resume a paused machine
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get actionResume;

  /// Menu action to archive a machine
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get actionArchive;

  /// Menu action to delete a machine
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// Menu action to duplicate a machine
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get actionDuplicate;

  /// Button label to load next paginated page
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMoreAction;

  /// Confirmation dialog title when archiving a machine
  ///
  /// In en, this message translates to:
  /// **'Archive machine?'**
  String get archiveConfirmTitle;

  /// Confirmation dialog body when archiving a machine
  ///
  /// In en, this message translates to:
  /// **'Renters will no longer see this machine in search. Archived machines still count toward your plan slot limit.'**
  String get archiveConfirmMessage;

  /// Confirmation dialog title when deleting a machine
  ///
  /// In en, this message translates to:
  /// **'Delete machine?'**
  String get deleteConfirmTitle;

  /// Confirmation dialog body when deleting a machine
  ///
  /// In en, this message translates to:
  /// **'This permanently removes the listing and frees its slot. This cannot be undone.'**
  String get deleteConfirmMessage;

  /// Message shown when deletion is blocked by an active booking
  ///
  /// In en, this message translates to:
  /// **'Cannot delete this machine while it has a requested, accepted, ongoing, or pending-return booking.'**
  String get deleteBlockedActiveBooking;

  /// Message when trying to activate an unapproved machine under approvalMode
  ///
  /// In en, this message translates to:
  /// **'Admin approval is required before this machine becomes active. Its status remains pending.'**
  String get resumePendingApprovalNote;

  /// Generic error message when a listing action fails
  ///
  /// In en, this message translates to:
  /// **'Could not complete this action. Check your connection and try again.'**
  String get actionFailedError;

  /// Title of upgrade prompt bottom sheet when slot limit is reached
  ///
  /// In en, this message translates to:
  /// **'Machine limit reached'**
  String get upgradeLimitTitle;

  /// Body of upgrade prompt bottom sheet
  ///
  /// In en, this message translates to:
  /// **'You have used all {limit} machine slots on your {plan} plan. Upgrade your plan to add more machines or delete an unused listing.'**
  String upgradeLimitMessage(int limit, String plan);

  /// Clear error message when Firestore rejects create/update due to plan limit
  ///
  /// In en, this message translates to:
  /// **'Your plan limit was reached'**
  String get planLimitReachedError;

  /// AppBar title when editing an existing machine
  ///
  /// In en, this message translates to:
  /// **'Edit machine'**
  String get editMachineTitle;

  /// AppBar title when duplicating a machine
  ///
  /// In en, this message translates to:
  /// **'Duplicate machine'**
  String get duplicateMachineTitle;

  /// Action label to discard saved wizard draft
  ///
  /// In en, this message translates to:
  /// **'Discard draft'**
  String get discardDraftAction;

  /// Confirmation dialog title when discarding wizard draft
  ///
  /// In en, this message translates to:
  /// **'Discard saved draft?'**
  String get discardDraftConfirmTitle;

  /// Confirmation dialog body when discarding wizard draft
  ///
  /// In en, this message translates to:
  /// **'All unsaved progress in this form will be cleared.'**
  String get discardDraftConfirmMessage;

  /// Info banner when wizard restores a saved draft from shared_preferences
  ///
  /// In en, this message translates to:
  /// **'Restored your unfinished machine draft.'**
  String get draftRestoredBanner;

  /// Feedback message when saving a draft locally while offline
  ///
  /// In en, this message translates to:
  /// **'Draft saved on this device. You can publish once you are back online.'**
  String get draftSavedLocallyMessage;

  /// Feedback message when draft is saved to Firestore
  ///
  /// In en, this message translates to:
  /// **'Machine saved as draft.'**
  String get draftSavedSuccessMessage;

  /// Feedback message when machine is published
  ///
  /// In en, this message translates to:
  /// **'Machine published.'**
  String get machinePublishedSuccessMessage;

  /// Feedback message when machine is published under approvalMode
  ///
  /// In en, this message translates to:
  /// **'Machine submitted and is pending admin approval.'**
  String get machinePendingApprovalMessage;

  /// Feedback message when edits to an existing machine are saved
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get changesSavedSuccessMessage;

  /// Back button label in stepped wizard
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backAction;

  /// Primary button label to publish listing
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publishAction;

  /// Secondary button label to save listing as draft
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get saveAsDraftAction;

  /// Primary button label when saving edits on an existing machine
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChangesAction;

  /// Progress counter in wizard header
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String wizardStepProgress(int current, int total);

  /// Wizard step 1 title
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get step1Title;

  /// Wizard step 1 subtitle
  ///
  /// In en, this message translates to:
  /// **'Choose the machine category and give a clear title.'**
  String get step1Subtitle;

  /// Label above category selector
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// Validation error when no category is chosen
  ///
  /// In en, this message translates to:
  /// **'Select a machine category'**
  String get categoryError;

  /// Fallback category Tractor English label
  ///
  /// In en, this message translates to:
  /// **'Tractor'**
  String get catTractorEn;

  /// Fallback category Tractor Urdu label
  ///
  /// In en, this message translates to:
  /// **'ٹریکٹر'**
  String get catTractorUr;

  /// Fallback category Harvester English label
  ///
  /// In en, this message translates to:
  /// **'Harvester'**
  String get catHarvesterEn;

  /// Fallback category Harvester Urdu label
  ///
  /// In en, this message translates to:
  /// **'ہارویسٹر'**
  String get catHarvesterUr;

  /// Fallback category Trolley English label
  ///
  /// In en, this message translates to:
  /// **'Trolley'**
  String get catTrolleyEn;

  /// Fallback category Trolley Urdu label
  ///
  /// In en, this message translates to:
  /// **'ٹرالی'**
  String get catTrolleyUr;

  /// Fallback category Rotavator English label
  ///
  /// In en, this message translates to:
  /// **'Rotavator'**
  String get catRotavatorEn;

  /// Fallback category Rotavator Urdu label
  ///
  /// In en, this message translates to:
  /// **'روٹاویٹر'**
  String get catRotavatorUr;

  /// Fallback category Thresher English label
  ///
  /// In en, this message translates to:
  /// **'Thresher'**
  String get catThresherEn;

  /// Fallback category Thresher Urdu label
  ///
  /// In en, this message translates to:
  /// **'تھریشر'**
  String get catThresherUr;

  /// Fallback category Sprayer English label
  ///
  /// In en, this message translates to:
  /// **'Sprayer'**
  String get catSprayerEn;

  /// Fallback category Sprayer Urdu label
  ///
  /// In en, this message translates to:
  /// **'سپرے مشین'**
  String get catSprayerUr;

  /// Fallback category Other English label
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOtherEn;

  /// Fallback category Other Urdu label
  ///
  /// In en, this message translates to:
  /// **'دیگر'**
  String get catOtherUr;

  /// Label above machine title field
  ///
  /// In en, this message translates to:
  /// **'Machine title'**
  String get machineTitleLabel;

  /// Hint inside machine title field
  ///
  /// In en, this message translates to:
  /// **'Massey Ferguson 385 (85 HP)'**
  String get machineTitleHint;

  /// Validation error for machine title length
  ///
  /// In en, this message translates to:
  /// **'Enter a title between 2 and 60 characters'**
  String get machineTitleError;

  /// Label above optional description field
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get machineDescriptionLabel;

  /// Hint inside description field
  ///
  /// In en, this message translates to:
  /// **'Condition, attachments included, and work area details'**
  String get machineDescriptionHint;

  /// Validation error for description exceeding 500 characters
  ///
  /// In en, this message translates to:
  /// **'Description must be 500 characters or fewer'**
  String get machineDescriptionError;

  /// Character count indicator
  ///
  /// In en, this message translates to:
  /// **'{current} / {max}'**
  String charCounter(int current, int max);

  /// Wizard step 2 title
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get step2Title;

  /// Wizard step 2 subtitle
  ///
  /// In en, this message translates to:
  /// **'Set your daily rate and optional per-acre, hourly, or operator charges.'**
  String get step2Subtitle;

  /// Label for required daily rental rate
  ///
  /// In en, this message translates to:
  /// **'Rate per day (PKR)'**
  String get ratePerDayLabel;

  /// Hint for daily rental rate
  ///
  /// In en, this message translates to:
  /// **'8000'**
  String get ratePerDayHint;

  /// Validation error when daily rate is out of 100..500000 range
  ///
  /// In en, this message translates to:
  /// **'Enter a daily rate between Rs. 100 and Rs. 500,000'**
  String get ratePerDayError;

  /// Label for optional per-acre rate
  ///
  /// In en, this message translates to:
  /// **'Rate per acre (optional, PKR)'**
  String get ratePerAcreLabel;

  /// Hint for per-acre rate
  ///
  /// In en, this message translates to:
  /// **'3000'**
  String get ratePerAcreHint;

  /// Label for optional hourly rate
  ///
  /// In en, this message translates to:
  /// **'Rate per hour (optional, PKR)'**
  String get ratePerHourLabel;

  /// Hint for hourly rate
  ///
  /// In en, this message translates to:
  /// **'2500'**
  String get ratePerHourHint;

  /// Validation error for optional rates
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount between Rs. 1 and Rs. 500,000, or leave empty'**
  String get optionalRateError;

  /// Switch label for operator availability
  ///
  /// In en, this message translates to:
  /// **'Comes with operator'**
  String get comesWithOperatorLabel;

  /// Subtitle under Comes with operator switch
  ///
  /// In en, this message translates to:
  /// **'Provide a trained driver or operator with the machine.'**
  String get comesWithOperatorSubtitle;

  /// Label for daily operator fee input
  ///
  /// In en, this message translates to:
  /// **'Operator fee per day (PKR)'**
  String get operatorFeePerDayLabel;

  /// Hint for daily operator fee input
  ///
  /// In en, this message translates to:
  /// **'1500 (0 if included)'**
  String get operatorFeePerDayHint;

  /// Validation error for operator fee
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount between Rs. 0 and Rs. 500,000'**
  String get operatorFeeError;

  /// Label for informational deposit input
  ///
  /// In en, this message translates to:
  /// **'Security deposit (optional, PKR)'**
  String get depositAmountLabel;

  /// Hint for deposit input
  ///
  /// In en, this message translates to:
  /// **'5000'**
  String get depositAmountHint;

  /// Informational disclaimer about security deposit
  ///
  /// In en, this message translates to:
  /// **'Deposit is agreed directly between owner and renter. FarmFleet does not collect or hold deposits.'**
  String get depositAgreementNote;

  /// Heading for live PriceText preview card in wizard step 2
  ///
  /// In en, this message translates to:
  /// **'Price preview'**
  String get pricePreviewHeading;

  /// Info banner in edit wizard when machine has accepted or ongoing booking
  ///
  /// In en, this message translates to:
  /// **'An active booking exists on this machine. The booked rate is locked on that booking and changes will not affect it.'**
  String get editActiveBookingRateLockedNote;

  /// Wizard step 3 title
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get step3Title;

  /// Wizard step 3 subtitle
  ///
  /// In en, this message translates to:
  /// **'Select the district or city where this machine is based.'**
  String get step3Subtitle;

  /// Button label to fetch GPS location via Geolocator
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocationAction;

  /// Loading label while fetching GPS coordinates
  ///
  /// In en, this message translates to:
  /// **'Getting location...'**
  String get locatingLabel;

  /// Note confirming custom GPS coordinates are active
  ///
  /// In en, this message translates to:
  /// **'Exact GPS location saved ({lat}, {lng}).'**
  String gpsCoordinatesActiveNote(String lat, String lng);

  /// Note explaining city centroid coordinates are used
  ///
  /// In en, this message translates to:
  /// **'Using {city} center coordinates.'**
  String cityCentroidNote(String city);

  /// Graceful message when location permission is denied or GPS unavailable
  ///
  /// In en, this message translates to:
  /// **'Location access unavailable. Using the selected city center coordinates instead.'**
  String get locationFallbackMessage;

  /// Wizard step 4 title
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get step4Title;

  /// Wizard step 4 subtitle
  ///
  /// In en, this message translates to:
  /// **'Add clear photos of your machine. Drag tiles to reorder; the first photo is the cover.'**
  String get step4Subtitle;

  /// Counter showing uploaded photos vs plan limit
  ///
  /// In en, this message translates to:
  /// **'{count} of {limit} photos'**
  String photosCountUsage(int count, int limit);

  /// Bottom sheet option to capture photo with camera
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get photoSourceCamera;

  /// Bottom sheet option to choose photo from gallery
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get photoSourceGallery;

  /// Badge shown on the first photo in the grid
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get coverPhotoBadge;

  /// Status text on photo tile during upload
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get photoUploadingLabel;

  /// Accessibility tooltip for removing a photo
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhotoSemantic;

  /// Info hint when no photo is uploaded yet
  ///
  /// In en, this message translates to:
  /// **'At least one uploaded photo is required before publishing. You can still continue and save a draft.'**
  String get photoRequiredToPublishHint;

  /// Validation error if user taps Publish with 0 uploaded photos
  ///
  /// In en, this message translates to:
  /// **'Upload at least one photo before publishing, or save as draft.'**
  String get photoRequiredToPublishError;

  /// Helper text when Next is disabled during active upload
  ///
  /// In en, this message translates to:
  /// **'Wait for photo upload to finish before continuing.'**
  String get photoUploadInProgressHint;

  /// Upgrade hint shown when user reaches plan photo limit
  ///
  /// In en, this message translates to:
  /// **'Your {plan} plan includes up to {limit} photos per machine. Upgrade your plan for more photo slots.'**
  String photoLimitUpgradeHint(String plan, int limit);

  /// Notice when editing a listing that has more photos than current plan allows
  ///
  /// In en, this message translates to:
  /// **'This listing keeps {count} existing photos from a previous plan. To reorder or modify photos on your current plan, reduce to at most {limit} photos.'**
  String photoExcessPlanNote(int count, int limit);

  /// Message shown when attempting to upload photos while offline
  ///
  /// In en, this message translates to:
  /// **'Photo uploads are disabled while offline. You can still edit details and save a draft on this device.'**
  String get offlinePhotoUploadBlocked;

  /// Localized error when camera/gallery permission is denied
  ///
  /// In en, this message translates to:
  /// **'Camera or photo permission was denied. Enable access in device settings to add photos.'**
  String get imageErrorPermission;

  /// Localized error when Cloudinary upload times out
  ///
  /// In en, this message translates to:
  /// **'Photo upload timed out. Check your connection and tap retry.'**
  String get imageErrorTimeout;

  /// Localized error when image compression fails
  ///
  /// In en, this message translates to:
  /// **'Could not process this image. Try another photo.'**
  String get imageErrorCompress;

  /// Localized error when Cloudinary upload fails
  ///
  /// In en, this message translates to:
  /// **'Photo upload failed. Tap retry to try again.'**
  String get imageErrorUpload;

  /// Wizard step 5 title
  ///
  /// In en, this message translates to:
  /// **'Details & availability'**
  String get step5Title;

  /// Wizard step 5 subtitle
  ///
  /// In en, this message translates to:
  /// **'Add optional specifications and mark dates when this machine is unavailable.'**
  String get step5Subtitle;

  /// Label for optional horsepower field
  ///
  /// In en, this message translates to:
  /// **'Horsepower (HP, optional)'**
  String get specHpLabel;

  /// Hint for horsepower field
  ///
  /// In en, this message translates to:
  /// **'85'**
  String get specHpHint;

  /// Validation error for horsepower field
  ///
  /// In en, this message translates to:
  /// **'Enter horsepower between 1 and 2000'**
  String get specHpError;

  /// Label for optional model year field
  ///
  /// In en, this message translates to:
  /// **'Model year (optional)'**
  String get specModelYearLabel;

  /// Hint for model year field
  ///
  /// In en, this message translates to:
  /// **'2022'**
  String get specModelYearHint;

  /// Validation error for model year field
  ///
  /// In en, this message translates to:
  /// **'Enter a 4-digit year between 1960 and {maxYear}'**
  String specModelYearError(int maxYear);

  /// Label for fuel type selector
  ///
  /// In en, this message translates to:
  /// **'Fuel type'**
  String get specFuelLabel;

  /// Diesel fuel option
  ///
  /// In en, this message translates to:
  /// **'Diesel'**
  String get fuelDiesel;

  /// Petrol fuel option
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get fuelPetrol;

  /// Electric fuel option
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get fuelElectric;

  /// No fuel / implement option
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get fuelNone;

  /// Switch title for isAvailable in step 5
  ///
  /// In en, this message translates to:
  /// **'Available for booking'**
  String get availableForBookingTitle;

  /// Switch subtitle for isAvailable in step 5
  ///
  /// In en, this message translates to:
  /// **'Turn off temporarily if the machine is undergoing maintenance.'**
  String get availableForBookingSubtitle;

  /// Section title for blocked date ranges
  ///
  /// In en, this message translates to:
  /// **'Blocked dates'**
  String get blockedDatesSectionTitle;

  /// Helper subtitle for blocked date ranges
  ///
  /// In en, this message translates to:
  /// **'Renters cannot book dates within these ranges.'**
  String get blockedDatesSectionSubtitle;

  /// Button label to pick a blocked date range
  ///
  /// In en, this message translates to:
  /// **'Add blocked dates'**
  String get addBlockedDatesAction;

  /// Empty text when blockedRanges is empty
  ///
  /// In en, this message translates to:
  /// **'No blocked date ranges added.'**
  String get noBlockedDatesText;

  /// Formatted date range chip text
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String dateRangeChipLabel(String start, String end);

  /// Wizard step 6 title
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get step6Title;

  /// Wizard step 6 subtitle
  ///
  /// In en, this message translates to:
  /// **'Review how nearby farmers will see your listing.'**
  String get step6Subtitle;

  /// Photo gallery counter badge
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String galleryCounter(int current, int total);

  /// Placeholder text in gallery when photos list is empty
  ///
  /// In en, this message translates to:
  /// **'No photos added yet'**
  String get noPhotosPlaceholder;

  /// Heading for rental rates card in EquipmentDetailView
  ///
  /// In en, this message translates to:
  /// **'Rental rates'**
  String get detailRatesHeading;

  /// Operator note when operatorAvailable is true and fee is 0
  ///
  /// In en, this message translates to:
  /// **'Comes with operator (included in daily rate)'**
  String get operatorIncludedNote;

  /// Operator note when operatorAvailable is true with daily fee
  ///
  /// In en, this message translates to:
  /// **'Operator available (+{fee} / day)'**
  String operatorWithFeeNote(String fee);

  /// Operator note when operatorAvailable is false
  ///
  /// In en, this message translates to:
  /// **'Machine only (operator not included)'**
  String get operatorNotIncludedNote;

  /// Formatted security deposit line in EquipmentDetailView
  ///
  /// In en, this message translates to:
  /// **'Security deposit: {amount}'**
  String depositDisplayLabel(String amount);

  /// Heading for specs section in EquipmentDetailView
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get detailSpecsHeading;

  /// Horsepower spec chip label
  ///
  /// In en, this message translates to:
  /// **'{hp} HP'**
  String specChipHp(int hp);

  /// Model year spec chip label
  ///
  /// In en, this message translates to:
  /// **'Model {year}'**
  String specChipYear(int year);

  /// Heading for description section in EquipmentDetailView
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get detailDescriptionHeading;

  /// Fallback text when listing description is empty
  ///
  /// In en, this message translates to:
  /// **'No additional description provided.'**
  String get noDescriptionProvided;

  /// Heading for owner row in EquipmentDetailView
  ///
  /// In en, this message translates to:
  /// **'Listed by'**
  String get listedByHeading;

  /// Fallback title if a draft has an empty title
  ///
  /// In en, this message translates to:
  /// **'Untitled draft'**
  String get untitledDraftLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
