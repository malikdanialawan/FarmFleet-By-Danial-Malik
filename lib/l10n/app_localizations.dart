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
