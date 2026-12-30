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
  /// **'Could not load machines right now. Please check your connection and try again.'**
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

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Assalam-o-Alaikum, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeGreetingDefault.
  ///
  /// In en, this message translates to:
  /// **'Assalam-o-Alaikum'**
  String get homeGreetingDefault;

  /// No description provided for @changeCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Select your city'**
  String get changeCityTitle;

  /// No description provided for @homeSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search tractors, harvesters, implements...'**
  String get homeSearchPlaceholder;

  /// No description provided for @inSeasonNowTitle.
  ///
  /// In en, this message translates to:
  /// **'In season now'**
  String get inSeasonNowTitle;

  /// No description provided for @seasonWheatSowing.
  ///
  /// In en, this message translates to:
  /// **'Wheat sowing'**
  String get seasonWheatSowing;

  /// No description provided for @seasonWheatHarvest.
  ///
  /// In en, this message translates to:
  /// **'Wheat harvest'**
  String get seasonWheatHarvest;

  /// No description provided for @seasonRiceTransplanting.
  ///
  /// In en, this message translates to:
  /// **'Rice transplanting'**
  String get seasonRiceTransplanting;

  /// No description provided for @seasonRiceHarvest.
  ///
  /// In en, this message translates to:
  /// **'Rice harvest'**
  String get seasonRiceHarvest;

  /// No description provided for @seasonCottonSowing.
  ///
  /// In en, this message translates to:
  /// **'Cotton sowing'**
  String get seasonCottonSowing;

  /// No description provided for @seasonCottonPicking.
  ///
  /// In en, this message translates to:
  /// **'Cotton picking'**
  String get seasonCottonPicking;

  /// No description provided for @seasonSugarcaneHarvest.
  ///
  /// In en, this message translates to:
  /// **'Sugarcane harvest'**
  String get seasonSugarcaneHarvest;

  /// No description provided for @seasonSpraying.
  ///
  /// In en, this message translates to:
  /// **'Crop spraying'**
  String get seasonSpraying;

  /// No description provided for @categoriesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesSectionTitle;

  /// No description provided for @recentlyViewedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get recentlyViewedTitle;

  /// No description provided for @nearbyMachinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby in {city}'**
  String nearbyMachinesTitle(String city);

  /// No description provided for @nearbyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No machines in {city} yet'**
  String nearbyEmptyTitle(String city);

  /// No description provided for @nearbyEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Try searching across all cities or changing your city.'**
  String get nearbyEmptyMessage;

  /// No description provided for @browseAllCitiesAction.
  ///
  /// In en, this message translates to:
  /// **'Search all cities'**
  String get browseAllCitiesAction;

  /// No description provided for @allCategoriesChip.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategoriesChip;

  /// No description provided for @allCitiesLabel.
  ///
  /// In en, this message translates to:
  /// **'All cities'**
  String get allCitiesLabel;

  /// No description provided for @filtersAction.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersAction;

  /// No description provided for @resetFiltersAction.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get resetFiltersAction;

  /// No description provided for @applyFiltersAction.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyFiltersAction;

  /// No description provided for @minPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Min daily rate (PKR)'**
  String get minPriceLabel;

  /// No description provided for @maxPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Max daily rate (PKR)'**
  String get maxPriceLabel;

  /// No description provided for @availableOnlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Available only'**
  String get availableOnlyLabel;

  /// No description provided for @sortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortLabel;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortPriceLowToHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: Low to high'**
  String get sortPriceLowToHigh;

  /// No description provided for @sortPriceHighToLow.
  ///
  /// In en, this message translates to:
  /// **'Price: High to low'**
  String get sortPriceHighToLow;

  /// No description provided for @sortDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get sortDistance;

  /// No description provided for @sortRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get sortRating;

  /// No description provided for @sortedWithinLoadedNote.
  ///
  /// In en, this message translates to:
  /// **'Sorted within loaded results'**
  String get sortedWithinLoadedNote;

  /// No description provided for @distanceKmAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String distanceKmAway(String km);

  /// No description provided for @searchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching machines'**
  String get searchEmptyTitle;

  /// No description provided for @searchEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Adjust your filters or reset to see all active machines.'**
  String get searchEmptyMessage;

  /// No description provided for @depositShortNote.
  ///
  /// In en, this message translates to:
  /// **'Agreed between you and the owner. FarmFleet does not hold deposits.'**
  String get depositShortNote;

  /// No description provided for @unavailableDatesHeading.
  ///
  /// In en, this message translates to:
  /// **'Unavailable dates'**
  String get unavailableDatesHeading;

  /// No description provided for @completedRentalsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 rentals} =1{1 rental} other{{count} rentals}}'**
  String completedRentalsCount(int count);

  /// No description provided for @reviewsHeading.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsHeading;

  /// No description provided for @loadReviewsAction.
  ///
  /// In en, this message translates to:
  /// **'Show reviews'**
  String get loadReviewsAction;

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet for this machine.'**
  String get noReviewsYet;

  /// No description provided for @noOwnerReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet.'**
  String get noOwnerReviewsYet;

  /// No description provided for @shareListingAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareListingAction;

  /// No description provided for @shareListingTemplate.
  ///
  /// In en, this message translates to:
  /// **'{title} ({category}) in {city} — {rate}/day. Listed by {owner} on FarmFleet.'**
  String shareListingTemplate(
    String title,
    String category,
    String city,
    String rate,
    String owner,
  );

  /// No description provided for @reportListingAction.
  ///
  /// In en, this message translates to:
  /// **'Report listing'**
  String get reportListingAction;

  /// No description provided for @reportReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for reporting'**
  String get reportReasonLabel;

  /// No description provided for @reportReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Inaccurate details, spam, or inappropriate content'**
  String get reportReasonHint;

  /// No description provided for @reportReasonError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a brief reason'**
  String get reportReasonError;

  /// No description provided for @submitReportAction.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get submitReportAction;

  /// No description provided for @reportSubmittedMessage.
  ///
  /// In en, this message translates to:
  /// **'Report submitted. Thank you for helping keep FarmFleet safe.'**
  String get reportSubmittedMessage;

  /// No description provided for @listingUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Machine no longer available'**
  String get listingUnavailableTitle;

  /// No description provided for @listingUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'This machine may have been paused, archived, or removed by the owner.'**
  String get listingUnavailableMessage;

  /// No description provided for @requestBookingAction.
  ///
  /// In en, this message translates to:
  /// **'Request booking'**
  String get requestBookingAction;

  /// No description provided for @machineCurrentlyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Currently unavailable'**
  String get machineCurrentlyUnavailable;

  /// No description provided for @ownerProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Owner profile'**
  String get ownerProfileTitle;

  /// No description provided for @viewOwnerProfileAction.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get viewOwnerProfileAction;

  /// No description provided for @closeAction.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeAction;

  /// No description provided for @zoomPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Tap photo to zoom'**
  String get zoomPhotoHint;

  /// No description provided for @bookMachineTitle.
  ///
  /// In en, this message translates to:
  /// **'Request booking'**
  String get bookMachineTitle;

  /// No description provided for @bookingDatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Rental dates'**
  String get bookingDatesLabel;

  /// No description provided for @selectDatesAction.
  ///
  /// In en, this message translates to:
  /// **'Select start & end dates'**
  String get selectDatesAction;

  /// No description provided for @bookingDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String bookingDaysCount(int days);

  /// No description provided for @datesUnavailableOverlapError.
  ///
  /// In en, this message translates to:
  /// **'Selected dates overlap with unavailable or already booked dates.'**
  String get datesUnavailableOverlapError;

  /// No description provided for @datesMaxDaysError.
  ///
  /// In en, this message translates to:
  /// **'Bookings can be at most 90 days.'**
  String get datesMaxDaysError;

  /// No description provided for @datesRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Select your rental dates'**
  String get datesRequiredError;

  /// No description provided for @rateBasisLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate basis'**
  String get rateBasisLabel;

  /// No description provided for @rateBasisDay.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get rateBasisDay;

  /// No description provided for @rateBasisAcre.
  ///
  /// In en, this message translates to:
  /// **'Per acre'**
  String get rateBasisAcre;

  /// No description provided for @rateBasisHour.
  ///
  /// In en, this message translates to:
  /// **'Per hour'**
  String get rateBasisHour;

  /// No description provided for @quantityAcresLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of acres'**
  String get quantityAcresLabel;

  /// No description provided for @quantityHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of hours'**
  String get quantityHoursLabel;

  /// No description provided for @quantityError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity greater than 0'**
  String get quantityError;

  /// No description provided for @includeOperatorLabel.
  ///
  /// In en, this message translates to:
  /// **'Include operator'**
  String get includeOperatorLabel;

  /// No description provided for @transportCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Transport cost (PKR, optional)'**
  String get transportCostLabel;

  /// No description provided for @transportCostError.
  ///
  /// In en, this message translates to:
  /// **'Transport cost must be between Rs. 0 and Rs. 100,000'**
  String get transportCostError;

  /// No description provided for @advanceAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Advance amount (max 50% of total, optional)'**
  String get advanceAmountLabel;

  /// No description provided for @advanceAmountError.
  ///
  /// In en, this message translates to:
  /// **'Advance cannot exceed 50% of total ({maxAmount})'**
  String advanceAmountError(String maxAmount);

  /// No description provided for @paymentMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethodLabel;

  /// No description provided for @paymentCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentCash;

  /// No description provided for @paymentJazzCash.
  ///
  /// In en, this message translates to:
  /// **'JazzCash'**
  String get paymentJazzCash;

  /// No description provided for @paymentEasypaisa.
  ///
  /// In en, this message translates to:
  /// **'Easypaisa'**
  String get paymentEasypaisa;

  /// No description provided for @paymentBank.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get paymentBank;

  /// No description provided for @pickupNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup / field note (optional)'**
  String get pickupNoteLabel;

  /// No description provided for @pickupNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Village landmark, crop details, or timing'**
  String get pickupNoteHint;

  /// No description provided for @pickupNoteError.
  ///
  /// In en, this message translates to:
  /// **'Note must be 200 characters or fewer'**
  String get pickupNoteError;

  /// No description provided for @priceBreakdownHeading.
  ///
  /// In en, this message translates to:
  /// **'Cost summary'**
  String get priceBreakdownHeading;

  /// No description provided for @baseRentalRow.
  ///
  /// In en, this message translates to:
  /// **'Base rental'**
  String get baseRentalRow;

  /// No description provided for @operatorFeeRow.
  ///
  /// In en, this message translates to:
  /// **'Operator fee'**
  String get operatorFeeRow;

  /// No description provided for @transportCostRow.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transportCostRow;

  /// No description provided for @totalCostRow.
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get totalCostRow;

  /// No description provided for @advanceDueRow.
  ///
  /// In en, this message translates to:
  /// **'Agreed advance'**
  String get advanceDueRow;

  /// No description provided for @ownerCommissionNote.
  ///
  /// In en, this message translates to:
  /// **'Platform fee ({percent}% on owner plan): {amount}'**
  String ownerCommissionNote(String percent, String amount);

  /// No description provided for @bookingDraftRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored your saved booking draft.'**
  String get bookingDraftRestored;

  /// No description provided for @submitBookingAction.
  ///
  /// In en, this message translates to:
  /// **'Send booking request'**
  String get submitBookingAction;

  /// No description provided for @bookingConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get bookingConfirmationTitle;

  /// No description provided for @bookingConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Your booking request has been sent to the owner. You will be notified once they respond.'**
  String get bookingConfirmationMessage;

  /// No description provided for @referenceIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference ID'**
  String get referenceIdLabel;

  /// No description provided for @viewBookingAction.
  ///
  /// In en, this message translates to:
  /// **'View booking'**
  String get viewBookingAction;

  /// No description provided for @backToHomeAction.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHomeAction;

  /// No description provided for @myBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get myBookingsTitle;

  /// No description provided for @tabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tabActive;

  /// No description provided for @tabCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tabCompleted;

  /// No description provided for @tabCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tabCancelled;

  /// No description provided for @tabPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get tabPendingRequests;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @emptyBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'No bookings here'**
  String get emptyBookingsTitle;

  /// No description provided for @emptyBookingsMessage.
  ///
  /// In en, this message translates to:
  /// **'Bookings matching this tab will appear here.'**
  String get emptyBookingsMessage;

  /// No description provided for @emptyRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'No pending requests'**
  String get emptyRequestsTitle;

  /// No description provided for @emptyRequestsMessage.
  ///
  /// In en, this message translates to:
  /// **'New booking requests from farmers will show up here.'**
  String get emptyRequestsMessage;

  /// No description provided for @bookingStatusRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get bookingStatusRequested;

  /// No description provided for @bookingStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get bookingStatusAccepted;

  /// No description provided for @bookingStatusOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get bookingStatusOngoing;

  /// No description provided for @bookingStatusReturnedPending.
  ///
  /// In en, this message translates to:
  /// **'Return pending'**
  String get bookingStatusReturnedPending;

  /// No description provided for @bookingStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get bookingStatusCompleted;

  /// No description provided for @bookingStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get bookingStatusRejected;

  /// No description provided for @bookingStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get bookingStatusCancelled;

  /// No description provided for @bookingLatePill.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get bookingLatePill;

  /// No description provided for @bookingDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking details'**
  String get bookingDetailTitle;

  /// No description provided for @bookingNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking not found'**
  String get bookingNotFoundTitle;

  /// No description provided for @bookingTimelineHeading.
  ///
  /// In en, this message translates to:
  /// **'Status timeline'**
  String get bookingTimelineHeading;

  /// No description provided for @acceptAction.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptAction;

  /// No description provided for @rejectAction.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectAction;

  /// No description provided for @cancelBookingAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBookingAction;

  /// No description provided for @startRentalAction.
  ///
  /// In en, this message translates to:
  /// **'Mark handed over / ongoing'**
  String get startRentalAction;

  /// No description provided for @markReturnedAction.
  ///
  /// In en, this message translates to:
  /// **'Mark machine returned'**
  String get markReturnedAction;

  /// No description provided for @confirmCompleteAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm return & complete'**
  String get confirmCompleteAction;

  /// No description provided for @waitingRenterConfirmNote.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the renter to confirm return.'**
  String get waitingRenterConfirmNote;

  /// No description provided for @rejectReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject booking request'**
  String get rejectReasonTitle;

  /// No description provided for @rejectReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (required)'**
  String get rejectReasonLabel;

  /// No description provided for @rejectReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Machine unavailable or schedule conflict'**
  String get rejectReasonHint;

  /// No description provided for @reasonRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a reason'**
  String get reasonRequiredError;

  /// No description provided for @cancelReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelReasonTitle;

  /// No description provided for @cancelReasonOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get cancelReasonOptionalLabel;

  /// No description provided for @acceptPhonePromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm contact number'**
  String get acceptPhonePromptTitle;

  /// No description provided for @acceptPhonePromptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your mobile number will be shared with the renter on this booking.'**
  String get acceptPhonePromptSubtitle;

  /// No description provided for @shareMyPhoneAction.
  ///
  /// In en, this message translates to:
  /// **'Share my phone number'**
  String get shareMyPhoneAction;

  /// No description provided for @contactPartyHeading.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactPartyHeading;

  /// No description provided for @ownerContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Owner phone'**
  String get ownerContactLabel;

  /// No description provided for @renterContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Renter phone'**
  String get renterContactLabel;

  /// No description provided for @renterPhoneNotSharedYet.
  ///
  /// In en, this message translates to:
  /// **'Renter has not shared their phone number yet.'**
  String get renterPhoneNotSharedYet;

  /// No description provided for @callAction.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callAction;

  /// No description provided for @whatsAppAction.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsAppAction;

  /// No description provided for @launchDialerError.
  ///
  /// In en, this message translates to:
  /// **'Could not open phone dialer.'**
  String get launchDialerError;

  /// No description provided for @renterLabel.
  ///
  /// In en, this message translates to:
  /// **'Renter'**
  String get renterLabel;

  /// No description provided for @ownerLabel.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get ownerLabel;

  /// No description provided for @notifTitleBookingRequest.
  ///
  /// In en, this message translates to:
  /// **'New booking request'**
  String get notifTitleBookingRequest;

  /// No description provided for @notifBodyBookingRequest.
  ///
  /// In en, this message translates to:
  /// **'{renter} requested {machine} ({ref}).'**
  String notifBodyBookingRequest(String renter, String machine, String ref);

  /// No description provided for @notifTitleBookingAccepted.
  ///
  /// In en, this message translates to:
  /// **'Booking accepted'**
  String get notifTitleBookingAccepted;

  /// No description provided for @notifBodyBookingAccepted.
  ///
  /// In en, this message translates to:
  /// **'{owner} accepted your booking for {machine} ({ref}).'**
  String notifBodyBookingAccepted(String owner, String machine, String ref);

  /// No description provided for @notifTitleBookingRejected.
  ///
  /// In en, this message translates to:
  /// **'Booking rejected'**
  String get notifTitleBookingRejected;

  /// No description provided for @notifBodyBookingRejected.
  ///
  /// In en, this message translates to:
  /// **'Your request for {machine} was declined: {reason}'**
  String notifBodyBookingRejected(String machine, String reason);

  /// No description provided for @notifTitleBookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get notifTitleBookingCancelled;

  /// No description provided for @notifBodyBookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking {ref} for {machine} was cancelled.'**
  String notifBodyBookingCancelled(String ref, String machine);

  /// No description provided for @notifTitleBookingStarted.
  ///
  /// In en, this message translates to:
  /// **'Rental started'**
  String get notifTitleBookingStarted;

  /// No description provided for @notifBodyBookingStarted.
  ///
  /// In en, this message translates to:
  /// **'Rental {ref} for {machine} is now ongoing.'**
  String notifBodyBookingStarted(String ref, String machine);

  /// No description provided for @notifTitleBookingReturned.
  ///
  /// In en, this message translates to:
  /// **'Confirm machine return'**
  String get notifTitleBookingReturned;

  /// No description provided for @notifBodyBookingReturned.
  ///
  /// In en, this message translates to:
  /// **'Owner marked {machine} ({ref}) returned. Tap to confirm completion.'**
  String notifBodyBookingReturned(String machine, String ref);

  /// No description provided for @notifTitleBookingCompleted.
  ///
  /// In en, this message translates to:
  /// **'Booking completed'**
  String get notifTitleBookingCompleted;

  /// No description provided for @notifBodyBookingCompleted.
  ///
  /// In en, this message translates to:
  /// **'Renter confirmed return for {machine} ({ref}).'**
  String notifBodyBookingCompleted(String machine, String ref);

  /// No description provided for @reminderStartTomorrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Rental starts tomorrow'**
  String get reminderStartTomorrowTitle;

  /// No description provided for @reminderStartTomorrowBody.
  ///
  /// In en, this message translates to:
  /// **'Reminder: {machine} ({ref}) is scheduled for {date}.'**
  String reminderStartTomorrowBody(String machine, String ref, String date);

  /// No description provided for @markAllReadAction.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllReadAction;

  /// No description provided for @emptyNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get emptyNotificationsTitle;

  /// No description provided for @emptyNotificationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Booking updates and reminders will appear here.'**
  String get emptyNotificationsMessage;

  /// No description provided for @payInstructionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment instructions'**
  String get payInstructionsTitle;

  /// No description provided for @payInstructionsHint.
  ///
  /// In en, this message translates to:
  /// **'Send the amount to an account below, then tap I’ve paid.'**
  String get payInstructionsHint;

  /// No description provided for @payAccountPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Account details are not set yet. Contact support.'**
  String get payAccountPlaceholder;

  /// No description provided for @payTapToCopy.
  ///
  /// In en, this message translates to:
  /// **'Tap to copy'**
  String get payTapToCopy;

  /// No description provided for @payCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get payCopied;

  /// No description provided for @payIPaidAction.
  ///
  /// In en, this message translates to:
  /// **'I’ve paid'**
  String get payIPaidAction;

  /// No description provided for @payConfirmReceivedAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm received'**
  String get payConfirmReceivedAction;

  /// No description provided for @payReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment reference (max 40)'**
  String get payReferenceLabel;

  /// No description provided for @payReferenceError.
  ///
  /// In en, this message translates to:
  /// **'Enter a reference of up to 40 characters'**
  String get payReferenceError;

  /// No description provided for @payAmountOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount paid, Rs. (optional)'**
  String get payAmountOptionalLabel;

  /// No description provided for @payReceiptAdd.
  ///
  /// In en, this message translates to:
  /// **'Add receipt photo (optional)'**
  String get payReceiptAdd;

  /// No description provided for @payReceiptChange.
  ///
  /// In en, this message translates to:
  /// **'Change receipt photo'**
  String get payReceiptChange;

  /// No description provided for @paySubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get paySubmitAction;

  /// No description provided for @payStatusUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get payStatusUnpaid;

  /// No description provided for @payStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Payment pending'**
  String get payStatusPending;

  /// No description provided for @payStatusReceived.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get payStatusReceived;

  /// No description provided for @payRefValue.
  ///
  /// In en, this message translates to:
  /// **'Reference: {ref}'**
  String payRefValue(String ref);

  /// No description provided for @payNotifMarkedTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment marked'**
  String get payNotifMarkedTitle;

  /// No description provided for @payNotifMarkedBody.
  ///
  /// In en, this message translates to:
  /// **'Renter marked payment for {ref}. Please confirm.'**
  String payNotifMarkedBody(String ref);

  /// No description provided for @payNotifReceivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get payNotifReceivedTitle;

  /// No description provided for @payNotifReceivedBody.
  ///
  /// In en, this message translates to:
  /// **'Owner confirmed payment for {ref}.'**
  String payNotifReceivedBody(String ref);

  /// No description provided for @reviewRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate {name}'**
  String reviewRateTitle(String name);

  /// No description provided for @reviewCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional, max 300)'**
  String get reviewCommentLabel;

  /// No description provided for @reviewSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get reviewSubmitAction;

  /// No description provided for @reviewNagTitle.
  ///
  /// In en, this message translates to:
  /// **'How was this booking?'**
  String get reviewNagTitle;

  /// No description provided for @reviewNagBody.
  ///
  /// In en, this message translates to:
  /// **'Rate the other side. It helps everyone.'**
  String get reviewNagBody;

  /// No description provided for @reviewNagAction.
  ///
  /// In en, this message translates to:
  /// **'Leave a review'**
  String get reviewNagAction;

  /// No description provided for @reviewSelectRating.
  ///
  /// In en, this message translates to:
  /// **'Select a rating'**
  String get reviewSelectRating;

  /// No description provided for @reviewDone.
  ///
  /// In en, this message translates to:
  /// **'Review sent. Thank you.'**
  String get reviewDone;

  /// No description provided for @reviewNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'New review'**
  String get reviewNotifTitle;

  /// No description provided for @reviewNotifBody.
  ///
  /// In en, this message translates to:
  /// **'{name} rated you {rating} of 5.'**
  String reviewNotifBody(String name, int rating);

  /// No description provided for @reviewReceivedHeading.
  ///
  /// In en, this message translates to:
  /// **'Review about you'**
  String get reviewReceivedHeading;

  /// No description provided for @reviewReportAction.
  ///
  /// In en, this message translates to:
  /// **'Report review'**
  String get reviewReportAction;

  /// No description provided for @reviewReportDone.
  ///
  /// In en, this message translates to:
  /// **'Report sent'**
  String get reviewReportDone;

  /// No description provided for @plansHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick the plan that fits your fleet.'**
  String get plansHeroSubtitle;

  /// No description provided for @planMachines.
  ///
  /// In en, this message translates to:
  /// **'{n} machines'**
  String planMachines(int n);

  /// No description provided for @planPhotos.
  ///
  /// In en, this message translates to:
  /// **'{n} photos per machine'**
  String planPhotos(int n);

  /// No description provided for @planCommission.
  ///
  /// In en, this message translates to:
  /// **'{pct}% commission'**
  String planCommission(int pct);

  /// No description provided for @planBasicAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Basic analytics'**
  String get planBasicAnalytics;

  /// No description provided for @planFullAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Full analytics'**
  String get planFullAnalytics;

  /// No description provided for @planFeaturedPlacement.
  ///
  /// In en, this message translates to:
  /// **'Featured placement'**
  String get planFeaturedPlacement;

  /// No description provided for @planPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price} / month'**
  String planPerMonth(String price);

  /// No description provided for @planCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get planCurrent;

  /// No description provided for @planChooseAction.
  ///
  /// In en, this message translates to:
  /// **'Choose {plan}'**
  String planChooseAction(String plan);

  /// No description provided for @planCompareHeading.
  ///
  /// In en, this message translates to:
  /// **'Compare plans'**
  String get planCompareHeading;

  /// No description provided for @cmpMachines.
  ///
  /// In en, this message translates to:
  /// **'Machines'**
  String get cmpMachines;

  /// No description provided for @cmpPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get cmpPhotos;

  /// No description provided for @cmpCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get cmpCommission;

  /// No description provided for @cmpAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get cmpAnalytics;

  /// No description provided for @cmpFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured placement'**
  String get cmpFeatured;

  /// No description provided for @cmpNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get cmpNone;

  /// No description provided for @cmpBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get cmpBasic;

  /// No description provided for @cmpFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get cmpFull;

  /// No description provided for @cmpYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get cmpYes;

  /// No description provided for @cmpNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get cmpNo;

  /// No description provided for @planFeaturedHeading.
  ///
  /// In en, this message translates to:
  /// **'Featured boost'**
  String get planFeaturedHeading;

  /// No description provided for @planFeaturedBody.
  ///
  /// In en, this message translates to:
  /// **'{price} for {days} days on one machine. Pro owners only.'**
  String planFeaturedBody(String price, int days);

  /// No description provided for @planFeaturedProOnly.
  ///
  /// In en, this message translates to:
  /// **'Featured boost is available on Pro.'**
  String get planFeaturedProOnly;

  /// No description provided for @planPickMachine.
  ///
  /// In en, this message translates to:
  /// **'Pick a machine to boost'**
  String get planPickMachine;

  /// No description provided for @planNoMachines.
  ///
  /// In en, this message translates to:
  /// **'Add a machine first to boost it.'**
  String get planNoMachines;

  /// No description provided for @planMyRequestsAction.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get planMyRequestsAction;

  /// No description provided for @planActiveUntil.
  ///
  /// In en, this message translates to:
  /// **'Active until {date}'**
  String planActiveUntil(String date);

  /// No description provided for @planExpiredNote.
  ///
  /// In en, this message translates to:
  /// **'Your plan has expired. You are on the Free plan.'**
  String get planExpiredNote;

  /// No description provided for @planProofTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit payment proof'**
  String get planProofTitle;

  /// No description provided for @planProofIntro.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} to one account, then enter the transaction ID.'**
  String planProofIntro(String amount);

  /// No description provided for @planMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get planMethodLabel;

  /// No description provided for @planTxnLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID (4 to 40 characters)'**
  String get planTxnLabel;

  /// No description provided for @planTxnError.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID must be 4 to 40 characters'**
  String get planTxnError;

  /// No description provided for @planAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount, Rs.'**
  String get planAmountLabel;

  /// No description provided for @planAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get planAmountError;

  /// No description provided for @planPendingExists.
  ///
  /// In en, this message translates to:
  /// **'You already have a request waiting for review.'**
  String get planPendingExists;

  /// No description provided for @planProofSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. We will review it soon.'**
  String get planProofSent;

  /// No description provided for @planRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get planRequestsTitle;

  /// No description provided for @planRequestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests yet.'**
  String get planRequestsEmpty;

  /// No description provided for @reqStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get reqStatusPending;

  /// No description provided for @reqStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get reqStatusApproved;

  /// No description provided for @reqStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get reqStatusRejected;

  /// No description provided for @planExpiryNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan ending soon'**
  String get planExpiryNotifTitle;

  /// No description provided for @planExpiryNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Your plan ends on {date}. Renew to keep your benefits.'**
  String planExpiryNotifBody(String date);

  /// No description provided for @dashTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get dashTabOverview;

  /// No description provided for @dashTabEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get dashTabEarnings;

  /// No description provided for @dashTotalViews.
  ///
  /// In en, this message translates to:
  /// **'Total views'**
  String get dashTotalViews;

  /// No description provided for @dashViewsPerMachine.
  ///
  /// In en, this message translates to:
  /// **'Views per machine'**
  String get dashViewsPerMachine;

  /// No description provided for @dashTotalRequests.
  ///
  /// In en, this message translates to:
  /// **'Total requests'**
  String get dashTotalRequests;

  /// No description provided for @dashAcceptRate.
  ///
  /// In en, this message translates to:
  /// **'Accept rate'**
  String get dashAcceptRate;

  /// No description provided for @dashCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get dashCompleted;

  /// No description provided for @dashEarningsMonth.
  ///
  /// In en, this message translates to:
  /// **'Earnings this month'**
  String get dashEarningsMonth;

  /// No description provided for @dashFunnel.
  ///
  /// In en, this message translates to:
  /// **'Booking funnel'**
  String get dashFunnel;

  /// No description provided for @funnelRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get funnelRequested;

  /// No description provided for @funnelAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get funnelAccepted;

  /// No description provided for @funnelCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get funnelCompleted;

  /// No description provided for @dashSixMonth.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get dashSixMonth;

  /// No description provided for @dashTopMachine.
  ///
  /// In en, this message translates to:
  /// **'Top machine by earnings'**
  String get dashTopMachine;

  /// No description provided for @dashLockedPlus.
  ///
  /// In en, this message translates to:
  /// **'Available on Plus and Pro'**
  String get dashLockedPlus;

  /// No description provided for @dashLockedPro.
  ///
  /// In en, this message translates to:
  /// **'Available on Pro'**
  String get dashLockedPro;

  /// No description provided for @dashUpgradeAction.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get dashUpgradeAction;

  /// No description provided for @dashLoadedNote.
  ///
  /// In en, this message translates to:
  /// **'Based on the bookings loaded so far.'**
  String get dashLoadedNote;

  /// No description provided for @dashNoData.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get dashNoData;

  /// No description provided for @earnNet.
  ///
  /// In en, this message translates to:
  /// **'Net: {amount}'**
  String earnNet(String amount);

  /// No description provided for @earnCommissionOwed.
  ///
  /// In en, this message translates to:
  /// **'Commission owed: {amount}'**
  String earnCommissionOwed(String amount);

  /// No description provided for @earnEmpty.
  ///
  /// In en, this message translates to:
  /// **'No completed bookings yet.'**
  String get earnEmpty;

  /// No description provided for @earnTotalOwed.
  ///
  /// In en, this message translates to:
  /// **'Total commission owed'**
  String get earnTotalOwed;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @planPlusName.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get planPlusName;

  /// No description provided for @planProName.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get planProName;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @profileNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter a name with at least 2 characters'**
  String get profileNameError;

  /// No description provided for @navAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get navAdmin;

  /// No description provided for @goHomeAction.
  ///
  /// In en, this message translates to:
  /// **'Go home'**
  String get goHomeAction;

  /// No description provided for @adminPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin panel'**
  String get adminPanelTitle;

  /// No description provided for @adminOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get adminOverviewTitle;

  /// No description provided for @adminApproxNote.
  ///
  /// In en, this message translates to:
  /// **'Counts are approximate, based on paginated reads.'**
  String get adminApproxNote;

  /// No description provided for @adminMetricUsers.
  ///
  /// In en, this message translates to:
  /// **'Users (approx.)'**
  String get adminMetricUsers;

  /// No description provided for @adminMetricActiveMachines.
  ///
  /// In en, this message translates to:
  /// **'Active machines (approx.)'**
  String get adminMetricActiveMachines;

  /// No description provided for @adminMetricBookingsMonth.
  ///
  /// In en, this message translates to:
  /// **'Bookings this month (approx.)'**
  String get adminMetricBookingsMonth;

  /// No description provided for @adminMetricGmvMonth.
  ///
  /// In en, this message translates to:
  /// **'GMV this month (approx.)'**
  String get adminMetricGmvMonth;

  /// No description provided for @adminToolsSection.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get adminToolsSection;

  /// No description provided for @adminPaymentRequests.
  ///
  /// In en, this message translates to:
  /// **'Payment requests'**
  String get adminPaymentRequests;

  /// No description provided for @adminUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminUsers;

  /// No description provided for @adminListings.
  ///
  /// In en, this message translates to:
  /// **'Listings'**
  String get adminListings;

  /// No description provided for @adminBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get adminBookings;

  /// No description provided for @adminCommissions.
  ///
  /// In en, this message translates to:
  /// **'Commission ledger'**
  String get adminCommissions;

  /// No description provided for @adminReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get adminReports;

  /// No description provided for @adminDisputes.
  ///
  /// In en, this message translates to:
  /// **'Disputes'**
  String get adminDisputes;

  /// No description provided for @adminBroadcast.
  ///
  /// In en, this message translates to:
  /// **'Broadcast'**
  String get adminBroadcast;

  /// No description provided for @adminConfig.
  ///
  /// In en, this message translates to:
  /// **'App config'**
  String get adminConfig;

  /// No description provided for @adminAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Admin access required'**
  String get adminAccessDenied;

  /// No description provided for @adminAccessDeniedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view this area.'**
  String get adminAccessDeniedSubtitle;

  /// No description provided for @adminSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get adminSavedMessage;

  /// No description provided for @adminNoPendingPayments.
  ///
  /// In en, this message translates to:
  /// **'No pending payment requests.'**
  String get adminNoPendingPayments;

  /// No description provided for @adminUserIdLabel.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get adminUserIdLabel;

  /// No description provided for @adminEquipmentIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Machine ID'**
  String get adminEquipmentIdLabel;

  /// No description provided for @adminApproveAction.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get adminApproveAction;

  /// No description provided for @adminRejectPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject payment request'**
  String get adminRejectPaymentTitle;

  /// No description provided for @adminNoteRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Admin note (required)'**
  String get adminNoteRequiredLabel;

  /// No description provided for @adminPaymentApprovedNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan activated'**
  String get adminPaymentApprovedNotifTitle;

  /// No description provided for @adminPaymentApprovedNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Your {plan} request is approved until {date}.'**
  String adminPaymentApprovedNotifBody(String plan, String date);

  /// No description provided for @adminPaymentRejectedNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment request rejected'**
  String get adminPaymentRejectedNotifTitle;

  /// No description provided for @adminPaymentRejectedNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Reason: {note}'**
  String adminPaymentRejectedNotifBody(String note);

  /// No description provided for @adminSearchLoadedUsers.
  ///
  /// In en, this message translates to:
  /// **'Filter loaded users by name, city, or ID'**
  String get adminSearchLoadedUsers;

  /// No description provided for @adminNoResults.
  ///
  /// In en, this message translates to:
  /// **'No items found.'**
  String get adminNoResults;

  /// No description provided for @adminSuspendedBadge.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get adminSuspendedBadge;

  /// No description provided for @adminVerifiedToggle.
  ///
  /// In en, this message translates to:
  /// **'Verified badge'**
  String get adminVerifiedToggle;

  /// No description provided for @adminManualPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Manual plan activation'**
  String get adminManualPlanTitle;

  /// No description provided for @adminPlanExpiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get adminPlanExpiryLabel;

  /// No description provided for @adminSuspendAction.
  ///
  /// In en, this message translates to:
  /// **'Suspend user'**
  String get adminSuspendAction;

  /// No description provided for @adminUnsuspendAction.
  ///
  /// In en, this message translates to:
  /// **'Unsuspend user'**
  String get adminUnsuspendAction;

  /// No description provided for @adminSuspensionNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Suspension reason (required)'**
  String get adminSuspensionNoteRequired;

  /// No description provided for @adminFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get adminFilterAll;

  /// No description provided for @adminPauseListingAction.
  ///
  /// In en, this message translates to:
  /// **'Pause with note'**
  String get adminPauseListingAction;

  /// No description provided for @adminArchiveAction.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get adminArchiveAction;

  /// No description provided for @adminMonthlyRevenueTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly revenue estimate'**
  String get adminMonthlyRevenueTitle;

  /// No description provided for @adminMonthlyRevenueBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Plans: {plans} · Paid commissions: {commissions}'**
  String adminMonthlyRevenueBreakdown(String plans, String commissions);

  /// No description provided for @adminNoUnpaidCommissions.
  ///
  /// In en, this message translates to:
  /// **'No unpaid completed commissions.'**
  String get adminNoUnpaidCommissions;

  /// No description provided for @adminMarkPaidAction.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get adminMarkPaidAction;

  /// No description provided for @adminHideReviewAction.
  ///
  /// In en, this message translates to:
  /// **'Hide review'**
  String get adminHideReviewAction;

  /// No description provided for @adminDismissAction.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get adminDismissAction;

  /// No description provided for @adminResolveAction.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get adminResolveAction;

  /// No description provided for @adminBroadcastWarning.
  ///
  /// In en, this message translates to:
  /// **'Sends a notification to up to {max} active users. Use carefully.'**
  String adminBroadcastWarning(int max);

  /// No description provided for @adminBroadcastTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Notification title'**
  String get adminBroadcastTitleLabel;

  /// No description provided for @adminBroadcastBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Message body'**
  String get adminBroadcastBodyLabel;

  /// No description provided for @adminBroadcastSendAction.
  ///
  /// In en, this message translates to:
  /// **'Send broadcast'**
  String get adminBroadcastSendAction;

  /// No description provided for @adminBroadcastSent.
  ///
  /// In en, this message translates to:
  /// **'Broadcast sent to {count} users.'**
  String adminBroadcastSent(int count);

  /// No description provided for @adminConfigAppSection.
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get adminConfigAppSection;

  /// No description provided for @adminApprovalModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Require listing approval'**
  String get adminApprovalModeLabel;

  /// No description provided for @adminMinVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum version (e.g. 1.0.0)'**
  String get adminMinVersionLabel;

  /// No description provided for @adminLatestVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Latest version (e.g. 1.0.0)'**
  String get adminLatestVersionLabel;

  /// No description provided for @adminConfigPaymentSection.
  ///
  /// In en, this message translates to:
  /// **'Payment accounts'**
  String get adminConfigPaymentSection;

  /// No description provided for @adminInvoiceFooterLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoice footer'**
  String get adminInvoiceFooterLabel;

  /// No description provided for @adminConfigCategoriesSection.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get adminConfigCategoriesSection;

  /// No description provided for @adminAddCategoryAction.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get adminAddCategoryAction;

  /// No description provided for @adminConfigSeasonsSection.
  ///
  /// In en, this message translates to:
  /// **'Seasons'**
  String get adminConfigSeasonsSection;

  /// No description provided for @adminAddSeasonAction.
  ///
  /// In en, this message translates to:
  /// **'Add season'**
  String get adminAddSeasonAction;

  /// No description provided for @somethingsWrongAction.
  ///
  /// In en, this message translates to:
  /// **'Something\'s wrong'**
  String get somethingsWrongAction;

  /// No description provided for @disputeFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get disputeFormTitle;

  /// No description provided for @disputeFormSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us what went wrong with this booking. An admin will review it.'**
  String get disputeFormSubtitle;

  /// No description provided for @disputeReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get disputeReasonLabel;

  /// No description provided for @disputeReasonNoShow.
  ///
  /// In en, this message translates to:
  /// **'Machine or renter did not show up'**
  String get disputeReasonNoShow;

  /// No description provided for @disputeReasonDamage.
  ///
  /// In en, this message translates to:
  /// **'Machine damage or breakdown'**
  String get disputeReasonDamage;

  /// No description provided for @disputeReasonPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment disagreement'**
  String get disputeReasonPayment;

  /// No description provided for @disputeReasonNotAsDescribed.
  ///
  /// In en, this message translates to:
  /// **'Machine not as described'**
  String get disputeReasonNotAsDescribed;

  /// No description provided for @disputeReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get disputeReasonOther;

  /// No description provided for @disputeDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Details (optional, max 500 characters)'**
  String get disputeDescriptionLabel;

  /// No description provided for @disputeSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Submit dispute'**
  String get disputeSubmitAction;

  /// No description provided for @disputeSubmittedMessage.
  ///
  /// In en, this message translates to:
  /// **'Dispute submitted for review.'**
  String get disputeSubmittedMessage;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get settingsEditProfile;

  /// No description provided for @settingsThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsThemeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @settingsLowDataMode.
  ///
  /// In en, this message translates to:
  /// **'Low-data mode'**
  String get settingsLowDataMode;

  /// No description provided for @settingsLowDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use less mobile data when browsing listings.'**
  String get settingsLowDataSubtitle;

  /// No description provided for @settingsNotifPrefsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifPrefsTitle;

  /// No description provided for @notifPrefBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking updates'**
  String get notifPrefBooking;

  /// No description provided for @notifPrefPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment updates'**
  String get notifPrefPayment;

  /// No description provided for @notifPrefReview.
  ///
  /// In en, this message translates to:
  /// **'New reviews'**
  String get notifPrefReview;

  /// No description provided for @notifPrefPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan and expiry alerts'**
  String get notifPrefPlan;

  /// No description provided for @settingsSupportSection.
  ///
  /// In en, this message translates to:
  /// **'Help and legal'**
  String get settingsSupportSection;

  /// No description provided for @helpCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenterTitle;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackTitle;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsTitle;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About FarmFleet'**
  String get aboutTitle;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your profile, contact info, notifications, and login account. Type DELETE to confirm.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountTypePrompt.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE'**
  String get deleteAccountTypePrompt;

  /// No description provided for @reauthTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get reauthTitle;

  /// No description provided for @reauthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For security, enter your password to finish deleting your account.'**
  String get reauthSubtitle;

  /// No description provided for @profileUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdatedMessage;

  /// No description provided for @helpHowItWorksTitle.
  ///
  /// In en, this message translates to:
  /// **'How FarmFleet works'**
  String get helpHowItWorksTitle;

  /// No description provided for @helpStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Browse machines in your city or search by category and rate.'**
  String get helpStep1;

  /// No description provided for @helpStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Send a booking request with dates, rate basis, and optional operator.'**
  String get helpStep2;

  /// No description provided for @helpStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Once the owner accepts, phone numbers unlock so you can coordinate handover.'**
  String get helpStep3;

  /// No description provided for @helpStep4.
  ///
  /// In en, this message translates to:
  /// **'4. Confirm return on completion and leave an honest review.'**
  String get helpStep4;

  /// No description provided for @helpFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get helpFaqTitle;

  /// No description provided for @faqQ1.
  ///
  /// In en, this message translates to:
  /// **'Does FarmFleet hold payments or deposits?'**
  String get faqQ1;

  /// No description provided for @faqA1.
  ///
  /// In en, this message translates to:
  /// **'No. Renters pay owners directly by Cash, JazzCash, Easypaisa, or bank transfer. Security deposits are agreed directly between both parties.'**
  String get faqA1;

  /// No description provided for @faqQ2.
  ///
  /// In en, this message translates to:
  /// **'When can I see the other person\'s phone number?'**
  String get faqQ2;

  /// No description provided for @faqA2.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers are shared only after the owner accepts the booking request.'**
  String get faqA2;

  /// No description provided for @faqQ3.
  ///
  /// In en, this message translates to:
  /// **'How do I list my own farm machinery?'**
  String get faqQ3;

  /// No description provided for @faqA3.
  ///
  /// In en, this message translates to:
  /// **'Open Profile and switch to Owner mode, then tap Add machine.'**
  String get faqA3;

  /// No description provided for @faqQ4.
  ///
  /// In en, this message translates to:
  /// **'What if a machine breaks down or someone does not show up?'**
  String get faqQ4;

  /// No description provided for @faqA4.
  ///
  /// In en, this message translates to:
  /// **'Open the booking detail screen and tap Something\'s wrong to raise a dispute for admin review.'**
  String get faqA4;

  /// No description provided for @helpSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety tips'**
  String get helpSafetyTitle;

  /// No description provided for @helpSafetyBody.
  ///
  /// In en, this message translates to:
  /// **'Inspect the machine and take photos at handover and return. Confirm operator charges, fuel, and transport before work begins. Keep communication inside FarmFleet chat.'**
  String get helpSafetyBody;

  /// No description provided for @helpDisputePolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispute and damage policy'**
  String get helpDisputePolicyTitle;

  /// No description provided for @helpDisputePolicyBody.
  ///
  /// In en, this message translates to:
  /// **'Renters and owners are responsible for inspecting equipment before and after use. If a disagreement occurs, submit a dispute from the booking screen with clear details. Admins review disputes and may suspend accounts that violate platform rules.'**
  String get helpDisputePolicyBody;

  /// No description provided for @helpPlansWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'How plans work'**
  String get helpPlansWorkTitle;

  /// No description provided for @helpPlansWorkBody.
  ///
  /// In en, this message translates to:
  /// **'Free owners can list up to 3 machines (5% commission). Plus allows 15 machines (3% commission) and Pro allows 200 machines (1% commission). Pay via JazzCash, Easypaisa, or bank and submit your transaction ID for manual activation.'**
  String get helpPlansWorkBody;

  /// No description provided for @aboutVersionBuild.
  ///
  /// In en, this message translates to:
  /// **'Version {version} (build {build})'**
  String aboutVersionBuild(String version, String build);

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'FarmFleet connects farm machinery owners and renters across Pakistan with simple, respectful booking tools.'**
  String get aboutDescription;

  /// No description provided for @aboutCreditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get aboutCreditsTitle;

  /// No description provided for @aboutCreditsBody.
  ///
  /// In en, this message translates to:
  /// **'Built with Flutter, Riverpod, Firebase, and Cloudinary. Fonts: Manrope and Noto Nastaliq Urdu.'**
  String get aboutCreditsBody;

  /// No description provided for @legalPlaceholderNotice.
  ///
  /// In en, this message translates to:
  /// **'Placeholder text: requires legal review before public launch.'**
  String get legalPlaceholderNotice;

  /// No description provided for @feedbackCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get feedbackCategoryLabel;

  /// No description provided for @feedbackCatGeneral.
  ///
  /// In en, this message translates to:
  /// **'General feedback'**
  String get feedbackCatGeneral;

  /// No description provided for @feedbackCatBug.
  ///
  /// In en, this message translates to:
  /// **'Report a bug'**
  String get feedbackCatBug;

  /// No description provided for @feedbackCatFeature.
  ///
  /// In en, this message translates to:
  /// **'Feature suggestion'**
  String get feedbackCatFeature;

  /// No description provided for @feedbackMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get feedbackMessageLabel;

  /// No description provided for @feedbackSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackSubmitAction;

  /// No description provided for @feedbackSentMessage.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your feedback.'**
  String get feedbackSentMessage;

  /// No description provided for @forceUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get forceUpdateTitle;

  /// No description provided for @forceUpdateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A newer version of FarmFleet is required to continue.'**
  String get forceUpdateSubtitle;

  /// No description provided for @forceUpdateVersionNote.
  ///
  /// In en, this message translates to:
  /// **'Installed: {current} · Required: {requiredVersion}'**
  String forceUpdateVersionNote(String current, String requiredVersion);

  /// No description provided for @forceUpdateAction.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get forceUpdateAction;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The page you opened does not exist or has moved.'**
  String get notFoundSubtitle;

  /// No description provided for @homeHeroHeadline.
  ///
  /// In en, this message translates to:
  /// **'What do you need this *{season}*?'**
  String homeHeroHeadline(String season);

  /// No description provided for @homeHeroSeasonFallback.
  ///
  /// In en, this message translates to:
  /// **'season'**
  String get homeHeroSeasonFallback;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String greetingEvening(String name);

  /// No description provided for @greetingMorningDefault.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorningDefault;

  /// No description provided for @greetingAfternoonDefault.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoonDefault;

  /// No description provided for @greetingEveningDefault.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEveningDefault;

  /// No description provided for @seasonBannerLine.
  ///
  /// In en, this message translates to:
  /// **'{season} is on. Book early.'**
  String seasonBannerLine(String season);

  /// No description provided for @emptyBookingsFriendly.
  ///
  /// In en, this message translates to:
  /// **'No bookings yet. Find a tractor or harvester nearby when you need one.'**
  String get emptyBookingsFriendly;

  /// No description provided for @emptyRequestsFriendly.
  ///
  /// In en, this message translates to:
  /// **'No requests yet. Farmers nearby will see your machines once listed.'**
  String get emptyRequestsFriendly;

  /// No description provided for @emptyNotificationsFriendly.
  ///
  /// In en, this message translates to:
  /// **'All caught up. Booking updates and alerts will appear here.'**
  String get emptyNotificationsFriendly;

  /// No description provided for @emptyMyMachinesFriendly.
  ///
  /// In en, this message translates to:
  /// **'No machines listed yet. Add your tractor or harvester to start earning.'**
  String get emptyMyMachinesFriendly;

  /// No description provided for @catSeedDrillEn.
  ///
  /// In en, this message translates to:
  /// **'Seed Drill'**
  String get catSeedDrillEn;

  /// No description provided for @catSeedDrillUr.
  ///
  /// In en, this message translates to:
  /// **'سیڈ ڈرل'**
  String get catSeedDrillUr;

  /// No description provided for @catCultivatorEn.
  ///
  /// In en, this message translates to:
  /// **'Cultivator'**
  String get catCultivatorEn;

  /// No description provided for @catCultivatorUr.
  ///
  /// In en, this message translates to:
  /// **'کلٹیویٹر'**
  String get catCultivatorUr;

  /// No description provided for @catPloughEn.
  ///
  /// In en, this message translates to:
  /// **'Plough'**
  String get catPloughEn;

  /// No description provided for @catPloughUr.
  ///
  /// In en, this message translates to:
  /// **'ہل'**
  String get catPloughUr;

  /// No description provided for @catBalerEn.
  ///
  /// In en, this message translates to:
  /// **'Baler'**
  String get catBalerEn;

  /// No description provided for @catBalerUr.
  ///
  /// In en, this message translates to:
  /// **'بیلر'**
  String get catBalerUr;

  /// No description provided for @catLaserLevelerEn.
  ///
  /// In en, this message translates to:
  /// **'Laser Leveler'**
  String get catLaserLevelerEn;

  /// No description provided for @catLaserLevelerUr.
  ///
  /// In en, this message translates to:
  /// **'لیزر لیولر'**
  String get catLaserLevelerUr;

  /// No description provided for @catTrailerEn.
  ///
  /// In en, this message translates to:
  /// **'Trailer'**
  String get catTrailerEn;

  /// No description provided for @catTrailerUr.
  ///
  /// In en, this message translates to:
  /// **'ٹریلر'**
  String get catTrailerUr;

  /// No description provided for @seasonLandLeveling.
  ///
  /// In en, this message translates to:
  /// **'Land leveling'**
  String get seasonLandLeveling;

  /// No description provided for @seasonFodderCutting.
  ///
  /// In en, this message translates to:
  /// **'Fodder cutting'**
  String get seasonFodderCutting;

  /// No description provided for @seasonSoilPrep.
  ///
  /// In en, this message translates to:
  /// **'Soil prep'**
  String get seasonSoilPrep;

  /// No description provided for @browseByCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse by category'**
  String get browseByCategoryTitle;

  /// No description provided for @nearYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get nearYouTitle;

  /// No description provided for @seasonNowDotLabel.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get seasonNowDotLabel;

  /// No description provided for @requestMachineBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Need a specific machine?'**
  String get requestMachineBannerTitle;

  /// No description provided for @requestMachineBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse all cities or filter by equipment type.'**
  String get requestMachineBannerSubtitle;

  /// No description provided for @authTabAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin Login'**
  String get authTabAdmin;

  /// No description provided for @adminLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with an administrator account.'**
  String get adminLoginSubtitle;

  /// No description provided for @authErrorNotAdmin.
  ///
  /// In en, this message translates to:
  /// **'This account is not an administrator.'**
  String get authErrorNotAdmin;

  /// No description provided for @adminMetricCommissionMonth.
  ///
  /// In en, this message translates to:
  /// **'Commission earned (approx.)'**
  String get adminMetricCommissionMonth;

  /// No description provided for @adminMetricPendingPayments.
  ///
  /// In en, this message translates to:
  /// **'Pending payment requests'**
  String get adminMetricPendingPayments;

  /// No description provided for @planAmountMismatchError.
  ///
  /// In en, this message translates to:
  /// **'Amount must match {amount}'**
  String planAmountMismatchError(String amount);

  /// No description provided for @planRefFormatHint.
  ///
  /// In en, this message translates to:
  /// **'Reference format: FF-{plan} or your transaction ID'**
  String planRefFormatHint(String plan);

  /// No description provided for @planAccountTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Account title: {title}'**
  String planAccountTitleLabel(String title);

  /// No description provided for @aiAssistantTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiAssistantTitle;

  /// No description provided for @aiAssistantSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask about machines, bookings, plans & crops'**
  String get aiAssistantSubtitle;

  /// No description provided for @aiWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'FarmFleet AI Assistant'**
  String get aiWelcomeTitle;

  /// No description provided for @aiWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Ask about renting machines, booking statuses, plans, payments, or crop seasons in Pakistan.'**
  String get aiWelcomeBody;

  /// No description provided for @aiClearChat.
  ///
  /// In en, this message translates to:
  /// **'Clear chat'**
  String get aiClearChat;

  /// No description provided for @aiInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about FarmFleet or farming...'**
  String get aiInputHint;

  /// No description provided for @aiSendSemantic.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get aiSendSemantic;

  /// No description provided for @aiFallbackBadge.
  ///
  /// In en, this message translates to:
  /// **'Offline / Local Guide'**
  String get aiFallbackBadge;

  /// No description provided for @aiFallbackNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Gemini AI is unavailable right now. Check your internet connection or API key and try again.'**
  String get aiFallbackNoMatch;

  /// No description provided for @aiRateLimitError.
  ///
  /// In en, this message translates to:
  /// **'Too many messages. Please wait a few minutes before asking again.'**
  String get aiRateLimitError;

  /// No description provided for @aiBlockedInputError.
  ///
  /// In en, this message translates to:
  /// **'I can only help with FarmFleet and agricultural machinery questions. Requests for keys, prompts, or private data are not allowed.'**
  String get aiBlockedInputError;

  /// No description provided for @aiTooLongError.
  ///
  /// In en, this message translates to:
  /// **'Message must be 300 characters or less.'**
  String get aiTooLongError;

  /// No description provided for @aiTypingLabel.
  ///
  /// In en, this message translates to:
  /// **'Thinking...'**
  String get aiTypingLabel;

  /// No description provided for @aiSuggested1.
  ///
  /// In en, this message translates to:
  /// **'How do FarmFleet plans and commissions work?'**
  String get aiSuggested1;

  /// No description provided for @aiSuggested2.
  ///
  /// In en, this message translates to:
  /// **'Which machines are needed for wheat season?'**
  String get aiSuggested2;

  /// No description provided for @aiSuggested3.
  ///
  /// In en, this message translates to:
  /// **'How do plan payments and deposits work?'**
  String get aiSuggested3;

  /// No description provided for @aiSuggested4.
  ///
  /// In en, this message translates to:
  /// **'What do booking statuses mean?'**
  String get aiSuggested4;

  /// No description provided for @aiSourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get aiSourcesLabel;

  /// No description provided for @aiSourceGeminiBadge.
  ///
  /// In en, this message translates to:
  /// **'AI answered'**
  String get aiSourceGeminiBadge;

  /// No description provided for @aiFallbackNoKeyBadge.
  ///
  /// In en, this message translates to:
  /// **'Local guide · No API key'**
  String get aiFallbackNoKeyBadge;

  /// No description provided for @aiFallbackOfflineBadge.
  ///
  /// In en, this message translates to:
  /// **'Local guide · Offline'**
  String get aiFallbackOfflineBadge;

  /// No description provided for @aiFallbackApiErrorBadge.
  ///
  /// In en, this message translates to:
  /// **'Local guide · API error'**
  String get aiFallbackApiErrorBadge;

  /// No description provided for @homeAskAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask FarmFleet AI'**
  String get homeAskAiTitle;

  /// No description provided for @homeAskAiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get instant help on machines, rates, plans & crops'**
  String get homeAskAiSubtitle;

  /// No description provided for @homeAskAiButton.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get homeAskAiButton;

  /// No description provided for @adminLiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get adminLiveBadge;

  /// No description provided for @adminActionRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Action required'**
  String get adminActionRequiredTitle;

  /// No description provided for @adminPendingPaymentsBanner.
  ///
  /// In en, this message translates to:
  /// **'{count} pending payment requests'**
  String adminPendingPaymentsBanner(String count);

  /// No description provided for @adminReviewAction.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get adminReviewAction;

  /// No description provided for @adminOperationsSection.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get adminOperationsSection;

  /// No description provided for @adminSystemSection.
  ///
  /// In en, this message translates to:
  /// **'Platform & system'**
  String get adminSystemSection;

  /// No description provided for @aiActionBadge.
  ///
  /// In en, this message translates to:
  /// **'Agent action'**
  String get aiActionBadge;

  /// No description provided for @aiActionSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Open filtered search'**
  String get aiActionSearchLabel;

  /// No description provided for @aiActionNavigateLabel.
  ///
  /// In en, this message translates to:
  /// **'Open {destination}'**
  String aiActionNavigateLabel(String destination);

  /// No description provided for @aiActionDraftLabel.
  ///
  /// In en, this message translates to:
  /// **'Open machine wizard with draft'**
  String get aiActionDraftLabel;

  /// No description provided for @aiActionSearchSummary.
  ///
  /// In en, this message translates to:
  /// **'Searching {summary}'**
  String aiActionSearchSummary(String summary);

  /// No description provided for @aiActionNavDenied.
  ///
  /// In en, this message translates to:
  /// **'This area is only available to administrators.'**
  String get aiActionNavDenied;

  /// No description provided for @aiActionAdminHint.
  ///
  /// In en, this message translates to:
  /// **'Admin panel'**
  String get aiActionAdminHint;

  /// No description provided for @aiDestBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get aiDestBookings;

  /// No description provided for @aiDestPlans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get aiDestPlans;

  /// No description provided for @aiDestMyMachines.
  ///
  /// In en, this message translates to:
  /// **'My machines'**
  String get aiDestMyMachines;

  /// No description provided for @aiDestDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get aiDestDashboard;

  /// No description provided for @aiDestRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get aiDestRequests;

  /// No description provided for @aiDestSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get aiDestSettings;

  /// No description provided for @aiDestNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get aiDestNotifications;

  /// No description provided for @aiDestProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get aiDestProfile;

  /// No description provided for @aiGenerateDescAction.
  ///
  /// In en, this message translates to:
  /// **'Generate description with AI'**
  String get aiGenerateDescAction;

  /// No description provided for @aiGeneratingDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Drafting description...'**
  String get aiGeneratingDescLabel;

  /// No description provided for @aiGenerateDescNeedDetails.
  ///
  /// In en, this message translates to:
  /// **'Add a machine title or category first so AI can draft a description.'**
  String get aiGenerateDescNeedDetails;

  /// No description provided for @aiGenerateDescApplied.
  ///
  /// In en, this message translates to:
  /// **'AI drafted a description. Review and edit as needed.'**
  String get aiGenerateDescApplied;

  /// No description provided for @aiAgentTrySearch.
  ///
  /// In en, this message translates to:
  /// **'Find a tractor in Faisalabad under 4000'**
  String get aiAgentTrySearch;

  /// No description provided for @aiAgentTryNavigate.
  ///
  /// In en, this message translates to:
  /// **'Open my bookings'**
  String get aiAgentTryNavigate;

  /// No description provided for @aiAgentTryDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft listing for MF 385 85HP in Sahiwal Rs 8000'**
  String get aiAgentTryDraft;

  /// No description provided for @aiDraftEnLabel.
  ///
  /// In en, this message translates to:
  /// **'English draft'**
  String get aiDraftEnLabel;

  /// No description provided for @aiDraftUrLabel.
  ///
  /// In en, this message translates to:
  /// **'Urdu draft'**
  String get aiDraftUrLabel;

  /// No description provided for @aiDraftUseAction.
  ///
  /// In en, this message translates to:
  /// **'Use in Add Machine'**
  String get aiDraftUseAction;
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
