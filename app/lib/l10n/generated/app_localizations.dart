import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('it'),
  ];

  /// No description provided for @navRides.
  ///
  /// In en, this message translates to:
  /// **'Logbook'**
  String get navRides;

  /// No description provided for @navActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get navActivities;

  /// No description provided for @navRoutes.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get navRoutes;

  /// No description provided for @routeRideThis.
  ///
  /// In en, this message translates to:
  /// **'Ride this'**
  String get routeRideThis;

  /// No description provided for @actionLoadNext.
  ///
  /// In en, this message translates to:
  /// **'load what you can ride today'**
  String get actionLoadNext;

  /// No description provided for @actionPickRoute.
  ///
  /// In en, this message translates to:
  /// **'choose this route for Next'**
  String get actionPickRoute;

  /// No description provided for @actionUnpickRoute.
  ///
  /// In en, this message translates to:
  /// **'take this route off Next'**
  String get actionUnpickRoute;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navCondition.
  ///
  /// In en, this message translates to:
  /// **'My Condition'**
  String get navCondition;

  /// No description provided for @conditionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every number Velomine uses. Changes save automatically.'**
  String get conditionSubtitle;

  /// No description provided for @conditionHeartTitle.
  ///
  /// In en, this message translates to:
  /// **'Heart'**
  String get conditionHeartTitle;

  /// No description provided for @conditionBodyTitle.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get conditionBodyTitle;

  /// No description provided for @conditionHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get conditionHistory;

  /// No description provided for @conditionFtpPerKilo.
  ///
  /// In en, this message translates to:
  /// **'{perKilo} W/kg at {weight}'**
  String conditionFtpPerKilo(String perKilo, String weight);

  /// No description provided for @conditionNoPowerRides.
  ///
  /// In en, this message translates to:
  /// **'No rides with power yet. Add your FTP if you know it.'**
  String get conditionNoPowerRides;

  /// No description provided for @conditionOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional · add if you know it'**
  String get conditionOptional;

  /// No description provided for @conditionSetByYou.
  ///
  /// In en, this message translates to:
  /// **'Set by you'**
  String get conditionSetByYou;

  /// No description provided for @conditionMaxHeartEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated from your age: {bpm}'**
  String conditionMaxHeartEstimate(int bpm);

  /// No description provided for @conditionSuggests.
  ///
  /// In en, this message translates to:
  /// **'Velomine suggests {value} from your ride on {date}'**
  String conditionSuggests(String value, String date);

  /// No description provided for @zonesPowerHeading.
  ///
  /// In en, this message translates to:
  /// **'Power · {count} zones from FTP {ftp} W'**
  String zonesPowerHeading(int count, String ftp);

  /// No description provided for @zonesHeartThresholdHeading.
  ///
  /// In en, this message translates to:
  /// **'Heart rate · {count} zones from threshold {bpm} bpm'**
  String zonesHeartThresholdHeading(int count, String bpm);

  /// No description provided for @zonesHeartMaxHeading.
  ///
  /// In en, this message translates to:
  /// **'Heart rate · {count} zones from maximum {bpm} bpm'**
  String zonesHeartMaxHeading(int count, String bpm);

  /// No description provided for @zoneBelow.
  ///
  /// In en, this message translates to:
  /// **'< {to} {unit}'**
  String zoneBelow(int to, String unit);

  /// No description provided for @zoneAbove.
  ///
  /// In en, this message translates to:
  /// **'> {from} {unit}'**
  String zoneAbove(int from, String unit);

  /// No description provided for @workshopRowHelp.
  ///
  /// In en, this message translates to:
  /// **'Every bike you ride and what it needs.'**
  String get workshopRowHelp;

  /// No description provided for @navGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get navGoals;

  /// No description provided for @navClubRides.
  ///
  /// In en, this message translates to:
  /// **'Club activities'**
  String get navClubRides;

  /// No description provided for @navSharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing'**
  String get navSharing;

  /// No description provided for @navTotals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get navTotals;

  /// No description provided for @nextEvent.
  ///
  /// In en, this message translates to:
  /// **'Next event'**
  String get nextEvent;

  /// No description provided for @dayUnit.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get dayUnit;

  /// No description provided for @daysUnit.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get daysUnit;

  /// No description provided for @privacyCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data is yours.'**
  String get privacyCardTitle;

  /// No description provided for @privacyCardBody.
  ///
  /// In en, this message translates to:
  /// **'Private unless you share it.'**
  String get privacyCardBody;

  /// No description provided for @ridesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your activities and races.'**
  String get ridesSubtitle;

  /// No description provided for @rideDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get rideDetailTitle;

  /// No description provided for @navRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get navRecord;

  /// No description provided for @navRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get navRecording;

  /// No description provided for @navRecordingPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get navRecordingPaused;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @navWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get navWorkshop;

  /// No description provided for @navAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get navAdmin;

  /// No description provided for @accountMenu.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountMenu;

  /// No description provided for @recordPermissionHelp.
  ///
  /// In en, this message translates to:
  /// **'Starting asks for your position and shows a notification while the activity records, even with the screen off.'**
  String get recordPermissionHelp;

  /// No description provided for @rideNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get rideNoData;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {count} unread'**
  String notificationsUnread(int count);

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get sendFeedback;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @themeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Theme: {name}'**
  String themeTooltip(String name);

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow this device'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get themeDark;

  /// No description provided for @appearanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceLabel;

  /// No description provided for @appearanceHelp.
  ///
  /// In en, this message translates to:
  /// **'Available in every color theme.'**
  String get appearanceHelp;

  /// No description provided for @paletteLabel.
  ///
  /// In en, this message translates to:
  /// **'Color theme'**
  String get paletteLabel;

  /// No description provided for @paletteHelp.
  ///
  /// In en, this message translates to:
  /// **'Sets your accent and surface palette.'**
  String get paletteHelp;

  /// No description provided for @paletteVolt.
  ///
  /// In en, this message translates to:
  /// **'Volt'**
  String get paletteVolt;

  /// No description provided for @paletteRoad.
  ///
  /// In en, this message translates to:
  /// **'Road'**
  String get paletteRoad;

  /// No description provided for @paletteGravel.
  ///
  /// In en, this message translates to:
  /// **'Gravel'**
  String get paletteGravel;

  /// No description provided for @paletteMtb.
  ///
  /// In en, this message translates to:
  /// **'MTB'**
  String get paletteMtb;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageItalian.
  ///
  /// In en, this message translates to:
  /// **'Italiano'**
  String get languageItalian;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @unitsMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric (km, kg)'**
  String get unitsMetric;

  /// No description provided for @unitsImperial.
  ///
  /// In en, this message translates to:
  /// **'Imperial (miles, lb)'**
  String get unitsImperial;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get passwordConfirmHint;

  /// No description provided for @passwordNewHint.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters'**
  String get passwordNewHint;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Alex Rivera'**
  String get nameHint;

  /// No description provided for @passwordSignInHint.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get passwordSignInHint;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @staySignedIn.
  ///
  /// In en, this message translates to:
  /// **'Stay signed in'**
  String get staySignedIn;

  /// No description provided for @pressBackAgain.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgain;

  /// No description provided for @signInHelp.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your activities and fitness.'**
  String get signInHelp;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get signInTitle;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @continueWith.
  ///
  /// In en, this message translates to:
  /// **'Continue with {provider}'**
  String continueWith(String provider);

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccount;

  /// No description provided for @registerCaption.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get registerCaption;

  /// No description provided for @createAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountAction;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account'**
  String get haveAccount;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters, with an uppercase letter, a lowercase letter, and a number.'**
  String get passwordHint;

  /// No description provided for @registeredReady.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready. Sign in to start riding.'**
  String get registeredReady;

  /// No description provided for @registeredPending.
  ///
  /// In en, this message translates to:
  /// **'An admin needs to approve your access.'**
  String get registeredPending;

  /// No description provided for @registeredCheckEmail.
  ///
  /// In en, this message translates to:
  /// **'Link sent to {email}.'**
  String registeredCheckEmail(String email);

  /// No description provided for @resendShort.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get resendShort;

  /// No description provided for @resendVerification.
  ///
  /// In en, this message translates to:
  /// **'Send the link again'**
  String get resendVerification;

  /// No description provided for @resendVerificationSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. It may take a minute to arrive.'**
  String get resendVerificationSent;

  /// No description provided for @resendVerificationTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again in 15 minutes.'**
  String get resendVerificationTooMany;

  /// No description provided for @resendVerificationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This server does not send email, so there is nothing to resend.'**
  String get resendVerificationUnavailable;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue to sign in'**
  String get verifyEmailContinue;

  /// No description provided for @verifyEmailReadyDetail.
  ///
  /// In en, this message translates to:
  /// **'Sign in to start riding, view team plans, and log sessions.'**
  String get verifyEmailReadyDetail;

  /// No description provided for @verifyEmailReadyHeading.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready'**
  String get verifyEmailReadyHeading;

  /// No description provided for @verifyEmailReadySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your Velomine account is active.'**
  String get verifyEmailReadySubtitle;

  /// No description provided for @verifyEmailReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Account ready'**
  String get verifyEmailReadyTitle;

  /// No description provided for @verifyEmailWorking.
  ///
  /// In en, this message translates to:
  /// **'Confirming your address…'**
  String get verifyEmailWorking;

  /// No description provided for @verifyEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'This link is not valid or has expired. Sign in to ask for a new one.'**
  String get verifyEmailInvalid;

  /// No description provided for @verifyEmailSendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send a new link'**
  String get verifyEmailSendAgain;

  /// No description provided for @verifyEmailResent.
  ///
  /// In en, this message translates to:
  /// **'A new link is on its way.'**
  String get verifyEmailResent;

  /// No description provided for @soloTrialActive.
  ///
  /// In en, this message translates to:
  /// **'Solo trial · {days} days left'**
  String soloTrialActive(int days);

  /// No description provided for @soloTrialLastDay.
  ///
  /// In en, this message translates to:
  /// **'Solo trial · last day'**
  String get soloTrialLastDay;

  /// No description provided for @soloTrialEnded.
  ///
  /// In en, this message translates to:
  /// **'Solo trial · ended'**
  String get soloTrialEnded;

  /// No description provided for @authEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email before signing in.'**
  String get authEmailNotConfirmed;

  /// No description provided for @authWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get authWrongPassword;

  /// No description provided for @authNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Your account is waiting for an admin to approve it.'**
  String get authNotApproved;

  /// No description provided for @authLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Try again in 5 minutes.'**
  String get authLockedOut;

  /// No description provided for @authSignUpClosed.
  ///
  /// In en, this message translates to:
  /// **'New registrations are closed on this server.'**
  String get authSignUpClosed;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password needs at least 10 characters, with an uppercase letter, a lowercase letter, and a number.'**
  String get authWeakPassword;

  /// No description provided for @authEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get authEmailTaken;

  /// No description provided for @authUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Try again.'**
  String get authUnavailable;

  /// No description provided for @authWrongCode.
  ///
  /// In en, this message translates to:
  /// **'That code didn’t match. Check your app and try again.'**
  String get authWrongCode;

  /// No description provided for @twoFactorTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-factor sign-in'**
  String get twoFactorTitle;

  /// No description provided for @twoFactorStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your code'**
  String get twoFactorStepTitle;

  /// No description provided for @twoFactorHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your authenticator app for {email}.'**
  String twoFactorHelp(String email);

  /// No description provided for @twoFactorCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get twoFactorCode;

  /// No description provided for @twoFactorRecoveryHint.
  ///
  /// In en, this message translates to:
  /// **'Or enter an 8-character recovery code.'**
  String get twoFactorRecoveryHint;

  /// No description provided for @twoFactorCodeHint.
  ///
  /// In en, this message translates to:
  /// **'000 000'**
  String get twoFactorCodeHint;

  /// No description provided for @twoFactorVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get twoFactorVerify;

  /// No description provided for @twoFactorStateOn.
  ///
  /// In en, this message translates to:
  /// **'Two-factor sign-in is on.'**
  String get twoFactorStateOn;

  /// No description provided for @twoFactorIntro.
  ///
  /// In en, this message translates to:
  /// **'After your password, you enter a code from your authenticator app. It is optional, and you can turn it off again.'**
  String get twoFactorIntro;

  /// No description provided for @twoFactorNoPassword.
  ///
  /// In en, this message translates to:
  /// **'This account signs in with single sign-on, so it already has a second step.'**
  String get twoFactorNoPassword;

  /// No description provided for @twoFactorStartSetup.
  ///
  /// In en, this message translates to:
  /// **'Start setup'**
  String get twoFactorStartSetup;

  /// No description provided for @twoFactorKeyHelp.
  ///
  /// In en, this message translates to:
  /// **'Type this key into your authenticator app, then enter the code it shows.'**
  String get twoFactorKeyHelp;

  /// No description provided for @twoFactorKey.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get twoFactorKey;

  /// No description provided for @twoFactorPassword.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get twoFactorPassword;

  /// No description provided for @twoFactorCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code from the app'**
  String get twoFactorCodeLabel;

  /// No description provided for @twoFactorEnable.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get twoFactorEnable;

  /// No description provided for @twoFactorDisable.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get twoFactorDisable;

  /// No description provided for @twoFactorRegenerate.
  ///
  /// In en, this message translates to:
  /// **'New recovery codes'**
  String get twoFactorRegenerate;

  /// No description provided for @twoFactorRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery codes'**
  String get twoFactorRecoveryTitle;

  /// No description provided for @twoFactorRecoveryHelp.
  ///
  /// In en, this message translates to:
  /// **'Save them somewhere safe. Each works once, in place of the app code.'**
  String get twoFactorRecoveryHelp;

  /// No description provided for @twoFactorSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up an authenticator'**
  String get twoFactorSetupTitle;

  /// No description provided for @ssoEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in provider has not verified your email address.'**
  String get ssoEmailNotVerified;

  /// No description provided for @ssoNoAccount.
  ///
  /// In en, this message translates to:
  /// **'There is no account for you here yet. Ask an admin.'**
  String get ssoNoAccount;

  /// No description provided for @ssoLockedOut.
  ///
  /// In en, this message translates to:
  /// **'This account is locked. Try again in a few minutes.'**
  String get ssoLockedOut;

  /// No description provided for @ssoNoEmail.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in provider did not share an email address.'**
  String get ssoNoEmail;

  /// No description provided for @ssoFailed.
  ///
  /// In en, this message translates to:
  /// **'Single sign-on did not work. Try again.'**
  String get ssoFailed;

  /// No description provided for @ssoGeneric.
  ///
  /// In en, this message translates to:
  /// **'single sign-on'**
  String get ssoGeneric;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to a server'**
  String get setupTitle;

  /// No description provided for @setupCaption.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get setupCaption;

  /// No description provided for @setupServerAddress.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get setupServerAddress;

  /// No description provided for @setupServerHint.
  ///
  /// In en, this message translates to:
  /// **'https://club.velomine.eu'**
  String get setupServerHint;

  /// No description provided for @setupHttpsHint.
  ///
  /// In en, this message translates to:
  /// **'HTTPS is recommended for sign-in and activity sync.'**
  String get setupHttpsHint;

  /// No description provided for @setupInsecure.
  ///
  /// In en, this message translates to:
  /// **'This address is not encrypted. Use it only on a network you trust, or ask your admin for an https address.'**
  String get setupInsecure;

  /// No description provided for @setupConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get setupConnect;

  /// No description provided for @setupHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter your club or self-hosted Velomine server address.'**
  String get setupHelp;

  /// No description provided for @setupInvalidAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid server address, for example https://club.velomine.eu.'**
  String get setupInvalidAddress;

  /// No description provided for @setupUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach this server. Check the address and try again.'**
  String get setupUnreachable;

  /// No description provided for @setupSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the address. Try again.'**
  String get setupSaveFailed;

  /// No description provided for @failureRejected.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept that. Check the values.'**
  String get failureRejected;

  /// No description provided for @failureMissing.
  ///
  /// In en, this message translates to:
  /// **'It no longer exists.'**
  String get failureMissing;

  /// No description provided for @failureConflict.
  ///
  /// In en, this message translates to:
  /// **'That is not allowed.'**
  String get failureConflict;

  /// No description provided for @failureMail.
  ///
  /// In en, this message translates to:
  /// **'The mail server did not accept it. Check the email settings.'**
  String get failureMail;

  /// No description provided for @failureWrongConfirmation.
  ///
  /// In en, this message translates to:
  /// **'That does not match. Nothing was deleted.'**
  String get failureWrongConfirmation;

  /// No description provided for @failureLastAdmin.
  ///
  /// In en, this message translates to:
  /// **'You are the only admin. Make someone else an admin first.'**
  String get failureLastAdmin;

  /// No description provided for @failureSoleClubOwner.
  ///
  /// In en, this message translates to:
  /// **'This account owns a club with other members. The server admin must make another member the owner first.'**
  String get failureSoleClubOwner;

  /// No description provided for @failureSessionEnded.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Sign in again.'**
  String get failureSessionEnded;

  /// No description provided for @failureForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your account may not do that.'**
  String get failureForbidden;

  /// No description provided for @failureDemoLocked.
  ///
  /// In en, this message translates to:
  /// **'This is switched off in the demo, because everyone shares these accounts.'**
  String get failureDemoLocked;

  /// No description provided for @failureTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Wait a moment and try again.'**
  String get failureTooMany;

  /// No description provided for @failureUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Try again.'**
  String get failureUnreachable;

  /// No description provided for @failureFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not {action} ({code}). Try again.'**
  String failureFailed(String action, int code);

  /// No description provided for @actionGeneral.
  ///
  /// In en, this message translates to:
  /// **'do that'**
  String get actionGeneral;

  /// No description provided for @actionLoadRides.
  ///
  /// In en, this message translates to:
  /// **'load your activities'**
  String get actionLoadRides;

  /// No description provided for @actionUploadRide.
  ///
  /// In en, this message translates to:
  /// **'upload this file'**
  String get actionUploadRide;

  /// No description provided for @actionLoadRide.
  ///
  /// In en, this message translates to:
  /// **'load this activity'**
  String get actionLoadRide;

  /// No description provided for @actionChangeRideBike.
  ///
  /// In en, this message translates to:
  /// **'change the bike'**
  String get actionChangeRideBike;

  /// No description provided for @actionDeleteRide.
  ///
  /// In en, this message translates to:
  /// **'delete the activity'**
  String get actionDeleteRide;

  /// No description provided for @actionLoadBikes.
  ///
  /// In en, this message translates to:
  /// **'load your bikes'**
  String get actionLoadBikes;

  /// No description provided for @actionAddBike.
  ///
  /// In en, this message translates to:
  /// **'add the bike'**
  String get actionAddBike;

  /// No description provided for @actionLoadBike.
  ///
  /// In en, this message translates to:
  /// **'load this bike'**
  String get actionLoadBike;

  /// No description provided for @actionSaveBike.
  ///
  /// In en, this message translates to:
  /// **'save the bike'**
  String get actionSaveBike;

  /// No description provided for @actionSetDefaultBike.
  ///
  /// In en, this message translates to:
  /// **'set the default'**
  String get actionSetDefaultBike;

  /// No description provided for @actionDeleteBike.
  ///
  /// In en, this message translates to:
  /// **'delete the bike'**
  String get actionDeleteBike;

  /// No description provided for @actionAddPart.
  ///
  /// In en, this message translates to:
  /// **'add the part'**
  String get actionAddPart;

  /// No description provided for @actionSavePart.
  ///
  /// In en, this message translates to:
  /// **'save the part'**
  String get actionSavePart;

  /// No description provided for @actionRemovePart.
  ///
  /// In en, this message translates to:
  /// **'remove the part'**
  String get actionRemovePart;

  /// No description provided for @actionLoadProgress.
  ///
  /// In en, this message translates to:
  /// **'load your progress'**
  String get actionLoadProgress;

  /// No description provided for @actionAddGoal.
  ///
  /// In en, this message translates to:
  /// **'add the goal'**
  String get actionAddGoal;

  /// No description provided for @actionChangeGoal.
  ///
  /// In en, this message translates to:
  /// **'change the goal'**
  String get actionChangeGoal;

  /// No description provided for @actionDeleteGoal.
  ///
  /// In en, this message translates to:
  /// **'delete the goal'**
  String get actionDeleteGoal;

  /// No description provided for @actionSaveWellbeing.
  ///
  /// In en, this message translates to:
  /// **'save how you feel'**
  String get actionSaveWellbeing;

  /// No description provided for @actionSetFtp.
  ///
  /// In en, this message translates to:
  /// **'set your FTP'**
  String get actionSetFtp;

  /// No description provided for @actionLoadAdmin.
  ///
  /// In en, this message translates to:
  /// **'load the admin pages'**
  String get actionLoadAdmin;

  /// No description provided for @actionReloadAccounts.
  ///
  /// In en, this message translates to:
  /// **'reload the accounts'**
  String get actionReloadAccounts;

  /// No description provided for @actionApproveAccount.
  ///
  /// In en, this message translates to:
  /// **'approve the account'**
  String get actionApproveAccount;

  /// No description provided for @actionChangeRoles.
  ///
  /// In en, this message translates to:
  /// **'change the roles'**
  String get actionChangeRoles;

  /// No description provided for @actionLockAccount.
  ///
  /// In en, this message translates to:
  /// **'lock the account'**
  String get actionLockAccount;

  /// No description provided for @actionUnlockAccount.
  ///
  /// In en, this message translates to:
  /// **'unlock the account'**
  String get actionUnlockAccount;

  /// No description provided for @actionDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'delete the account'**
  String get actionDeleteAccount;

  /// No description provided for @actionSendTestEmail.
  ///
  /// In en, this message translates to:
  /// **'send the test email'**
  String get actionSendTestEmail;

  /// No description provided for @actionSaveSettings.
  ///
  /// In en, this message translates to:
  /// **'save the settings'**
  String get actionSaveSettings;

  /// No description provided for @actionLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'load your profile'**
  String get actionLoadProfile;

  /// No description provided for @actionPrepareData.
  ///
  /// In en, this message translates to:
  /// **'prepare your data'**
  String get actionPrepareData;

  /// No description provided for @actionSaveProfile.
  ///
  /// In en, this message translates to:
  /// **'save your profile'**
  String get actionSaveProfile;

  /// No description provided for @actionLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'load your notifications'**
  String get actionLoadNotifications;

  /// No description provided for @actionMarkRead.
  ///
  /// In en, this message translates to:
  /// **'mark it read'**
  String get actionMarkRead;

  /// No description provided for @actionMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'mark them read'**
  String get actionMarkAllRead;

  /// No description provided for @actionLoadClub.
  ///
  /// In en, this message translates to:
  /// **'load your club'**
  String get actionLoadClub;

  /// No description provided for @actionJoinClub.
  ///
  /// In en, this message translates to:
  /// **'join the club'**
  String get actionJoinClub;

  /// No description provided for @actionLeaveClub.
  ///
  /// In en, this message translates to:
  /// **'leave the club'**
  String get actionLeaveClub;

  /// No description provided for @actionRotateJoinCode.
  ///
  /// In en, this message translates to:
  /// **'make a new join code'**
  String get actionRotateJoinCode;

  /// No description provided for @actionChangeClubRole.
  ///
  /// In en, this message translates to:
  /// **'change the member\'s role'**
  String get actionChangeClubRole;

  /// No description provided for @actionLoadAdminClubs.
  ///
  /// In en, this message translates to:
  /// **'load the clubs'**
  String get actionLoadAdminClubs;

  /// No description provided for @actionCreateClub.
  ///
  /// In en, this message translates to:
  /// **'create the club'**
  String get actionCreateClub;

  /// No description provided for @actionUpdateClub.
  ///
  /// In en, this message translates to:
  /// **'change the club'**
  String get actionUpdateClub;

  /// No description provided for @actionSetClubOwner.
  ///
  /// In en, this message translates to:
  /// **'name the owner'**
  String get actionSetClubOwner;

  /// No description provided for @actionLoadSharing.
  ///
  /// In en, this message translates to:
  /// **'load your sharing choices'**
  String get actionLoadSharing;

  /// No description provided for @actionSaveSharing.
  ///
  /// In en, this message translates to:
  /// **'save your sharing choices'**
  String get actionSaveSharing;

  /// No description provided for @actionLoadPrivacy.
  ///
  /// In en, this message translates to:
  /// **'load your privacy choices'**
  String get actionLoadPrivacy;

  /// No description provided for @actionSavePrivacy.
  ///
  /// In en, this message translates to:
  /// **'save your privacy choices'**
  String get actionSavePrivacy;

  /// No description provided for @actionLoadConnections.
  ///
  /// In en, this message translates to:
  /// **'load your connected services'**
  String get actionLoadConnections;

  /// No description provided for @actionChangeConnection.
  ///
  /// In en, this message translates to:
  /// **'change this connection'**
  String get actionChangeConnection;

  /// No description provided for @actionLoadAthletes.
  ///
  /// In en, this message translates to:
  /// **'load the athletes'**
  String get actionLoadAthletes;

  /// No description provided for @actionLoadAthlete.
  ///
  /// In en, this message translates to:
  /// **'load the athlete'**
  String get actionLoadAthlete;

  /// No description provided for @actionLoadCoachRide.
  ///
  /// In en, this message translates to:
  /// **'load this activity'**
  String get actionLoadCoachRide;

  /// No description provided for @navClub.
  ///
  /// In en, this message translates to:
  /// **'Club'**
  String get navClub;

  /// No description provided for @joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a club'**
  String get joinTitle;

  /// No description provided for @joinCode.
  ///
  /// In en, this message translates to:
  /// **'Join code'**
  String get joinCode;

  /// No description provided for @joinAction.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinAction;

  /// No description provided for @joinSkip.
  ///
  /// In en, this message translates to:
  /// **'Continue without a club'**
  String get joinSkip;

  /// No description provided for @joinInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is not right, or the club is not taking new members.'**
  String get joinInvalid;

  /// No description provided for @joinAlready.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in a club.'**
  String get joinAlready;

  /// No description provided for @clubJoinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get clubJoinWithCode;

  /// No description provided for @clubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your club, its activities and the people in it.'**
  String get clubSubtitle;

  /// No description provided for @clubInactive.
  ///
  /// In en, this message translates to:
  /// **'This club is not active. Joining is closed.'**
  String get clubInactive;

  /// No description provided for @clubOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get clubOwner;

  /// No description provided for @clubCoach.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get clubCoach;

  /// No description provided for @clubMemberRole.
  ///
  /// In en, this message translates to:
  /// **'Rider'**
  String get clubMemberRole;

  /// No description provided for @clubMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get clubMembers;

  /// No description provided for @clubMemberCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String clubMemberCount(int count);

  /// No description provided for @clubJoinCode.
  ///
  /// In en, this message translates to:
  /// **'Join code'**
  String get clubJoinCode;

  /// No description provided for @clubJoinCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'Share this code or the link with the people who should join.'**
  String get clubJoinCodeHelp;

  /// No description provided for @clubNewCode.
  ///
  /// In en, this message translates to:
  /// **'Regenerate join code'**
  String get clubNewCode;

  /// No description provided for @clubNewCodeConfirm.
  ///
  /// In en, this message translates to:
  /// **'The old code stops working at once. Continue?'**
  String get clubNewCodeConfirm;

  /// No description provided for @clubAthletesHelp.
  ///
  /// In en, this message translates to:
  /// **'View shared activities, readiness, and training load for club athletes.'**
  String get clubAthletesHelp;

  /// No description provided for @clubLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave club'**
  String get clubLeave;

  /// No description provided for @clubLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this club?'**
  String get clubLeaveTitle;

  /// No description provided for @clubLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'You can join again with a new code. Your activities stay yours.'**
  String get clubLeaveBody;

  /// No description provided for @clubOwnerCannotLeave.
  ///
  /// In en, this message translates to:
  /// **'The owner cannot leave. Ask the server admin to name another owner first.'**
  String get clubOwnerCannotLeave;

  /// No description provided for @clubMakeCoach.
  ///
  /// In en, this message translates to:
  /// **'Make coach'**
  String get clubMakeCoach;

  /// No description provided for @clubMakeMember.
  ///
  /// In en, this message translates to:
  /// **'Make rider'**
  String get clubMakeMember;

  /// No description provided for @clubMemberJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String clubMemberJoined(String date);

  /// No description provided for @clubCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get clubCopy;

  /// No description provided for @sharingTitle.
  ///
  /// In en, this message translates to:
  /// **'What you share'**
  String get sharingTitle;

  /// No description provided for @sharingHelp.
  ///
  /// In en, this message translates to:
  /// **'Only what you turn on leaves your account. Your club always sees your name and place in the roster.'**
  String get sharingHelp;

  /// No description provided for @shareRides.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get shareRides;

  /// No description provided for @shareAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get shareAnalytics;

  /// No description provided for @shareRoutes.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get shareRoutes;

  /// No description provided for @routesNeedRides.
  ///
  /// In en, this message translates to:
  /// **'Turn on activities first; routes add the map to them.'**
  String get routesNeedRides;

  /// No description provided for @shareStatsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Share with your coaches?'**
  String get shareStatsConfirmTitle;

  /// No description provided for @shareStatsConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your coaches will see every number of your activities: power, heart rate, speed, cadence, elevation, temperature, and the training built from them. They only read; your activities stay yours to change or delete. The map needs Routes, and even then the start, the end and your saved places stay hidden.'**
  String get shareStatsConfirmBody;

  /// No description provided for @shareWellbeingConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your wellbeing with your coaches?'**
  String get shareWellbeingConfirmTitle;

  /// No description provided for @shareWellbeingConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your coaches will see your daily check-in scores and how hard each activity felt. This is health data, so we ask you first. Your notes stay private, and you can stop sharing at any time.'**
  String get shareWellbeingConfirmBody;

  /// No description provided for @shareConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareConfirmAction;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity privacy'**
  String get privacyTitle;

  /// No description provided for @privacyHelp.
  ///
  /// In en, this message translates to:
  /// **'What your club and coaches never see of your routes. You always see everything.'**
  String get privacyHelp;

  /// No description provided for @privacyTrimTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide the start and end'**
  String get privacyTrimTitle;

  /// No description provided for @privacyTrimStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get privacyTrimStart;

  /// No description provided for @privacyTrimEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get privacyTrimEnd;

  /// No description provided for @privacyTrimHelp.
  ///
  /// In en, this message translates to:
  /// **'Metres hidden at the start and end of every activity. 0 keeps everything.'**
  String get privacyTrimHelp;

  /// No description provided for @privacyZonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get privacyZonesTitle;

  /// No description provided for @privacyZonesHelp.
  ///
  /// In en, this message translates to:
  /// **'Every activity hides up to a mile around these places, and the route line breaks there. At most ten places.'**
  String get privacyZonesHelp;

  /// No description provided for @privacyZonesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved places yet.'**
  String get privacyZonesEmpty;

  /// No description provided for @privacyAddZone.
  ///
  /// In en, this message translates to:
  /// **'Add a place'**
  String get privacyAddZone;

  /// No description provided for @privacyZoneName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get privacyZoneName;

  /// No description provided for @privacyZoneRadius.
  ///
  /// In en, this message translates to:
  /// **'Radius'**
  String get privacyZoneRadius;

  /// No description provided for @privacyZoneRadiusHelp.
  ///
  /// In en, this message translates to:
  /// **'200 to 1609 metres, that is 0.1 to 1.0 miles.'**
  String get privacyZoneRadiusHelp;

  /// No description provided for @privacyZoneDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String privacyZoneDelete(String name);

  /// No description provided for @privacyErrorRadius.
  ///
  /// In en, this message translates to:
  /// **'Choose a radius from 200 to 1609 metres (0.1 to 1.0 miles).'**
  String get privacyErrorRadius;

  /// No description provided for @privacyErrorName.
  ///
  /// In en, this message translates to:
  /// **'Give the place a name.'**
  String get privacyErrorName;

  /// No description provided for @privacyErrorTrim.
  ///
  /// In en, this message translates to:
  /// **'Choose 0 to 5000 metres for each end (0 to 3.1 miles).'**
  String get privacyErrorTrim;

  /// No description provided for @privacyRidePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Activity privacy'**
  String get privacyRidePrivacy;

  /// No description provided for @privacyRidePrivacyHelp.
  ///
  /// In en, this message translates to:
  /// **'What your coach and shared links see.'**
  String get privacyRidePrivacyHelp;

  /// No description provided for @viewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Who looked'**
  String get viewsTitle;

  /// No description provided for @viewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody has looked yet.'**
  String get viewsEmpty;

  /// No description provided for @athletesTitle.
  ///
  /// In en, this message translates to:
  /// **'Athletes'**
  String get athletesTitle;

  /// No description provided for @athletesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The members who share their activities or training with you.'**
  String get athletesSubtitle;

  /// No description provided for @athletesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No athletes are sharing with you yet. Members turn sharing on in their Club tab.'**
  String get athletesEmpty;

  /// No description provided for @lastRideOn.
  ///
  /// In en, this message translates to:
  /// **'Last activity {date}'**
  String lastRideOn(String date);

  /// No description provided for @days7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get days7;

  /// No description provided for @days42.
  ///
  /// In en, this message translates to:
  /// **'42 days'**
  String get days42;

  /// No description provided for @sharesRides.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get sharesRides;

  /// No description provided for @sharesTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get sharesTraining;

  /// No description provided for @sharesRoutes.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get sharesRoutes;

  /// No description provided for @coachAthleteNotFound.
  ///
  /// In en, this message translates to:
  /// **'This athlete is not sharing with you.'**
  String get coachAthleteNotFound;

  /// No description provided for @coachRideNotFound.
  ///
  /// In en, this message translates to:
  /// **'This activity is not shared with you.'**
  String get coachRideNotFound;

  /// No description provided for @coachReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Shared by the athlete, read-only.'**
  String get coachReadOnly;

  /// No description provided for @coachNoRides.
  ///
  /// In en, this message translates to:
  /// **'No activities shared yet.'**
  String get coachNoRides;

  /// No description provided for @coachPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get coachPlan;

  /// No description provided for @coachPlanPlannedRidden.
  ///
  /// In en, this message translates to:
  /// **'{planned} planned · {ridden} ridden'**
  String coachPlanPlannedRidden(String planned, String ridden);

  /// No description provided for @routeNotShared.
  ///
  /// In en, this message translates to:
  /// **'The athlete has not shared the route.'**
  String get routeNotShared;

  /// No description provided for @adminClubs.
  ///
  /// In en, this message translates to:
  /// **'Clubs'**
  String get adminClubs;

  /// No description provided for @adminCreateClub.
  ///
  /// In en, this message translates to:
  /// **'Create club'**
  String get adminCreateClub;

  /// No description provided for @adminClubName.
  ///
  /// In en, this message translates to:
  /// **'Club name'**
  String get adminClubName;

  /// No description provided for @adminClubOwnerEmail.
  ///
  /// In en, this message translates to:
  /// **'Owner\'s email'**
  String get adminClubOwnerEmail;

  /// No description provided for @adminClubOwnerHelp.
  ///
  /// In en, this message translates to:
  /// **'An existing account, which becomes the club\'s owner.'**
  String get adminClubOwnerHelp;

  /// No description provided for @adminClubActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminClubActive;

  /// No description provided for @adminClubInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get adminClubInactive;

  /// No description provided for @adminClubPlanEnded.
  ///
  /// In en, this message translates to:
  /// **'Plan ended'**
  String get adminClubPlanEnded;

  /// No description provided for @adminClubActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate club'**
  String get adminClubActivate;

  /// No description provided for @adminClubDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate club'**
  String get adminClubDeactivate;

  /// No description provided for @adminClubActiveHelp.
  ///
  /// In en, this message translates to:
  /// **'An inactive club keeps its members and activities, but nobody can join it until it is turned back on.'**
  String get adminClubActiveHelp;

  /// No description provided for @adminPeopleAndRides.
  ///
  /// In en, this message translates to:
  /// **'People and activities'**
  String get adminPeopleAndRides;

  /// No description provided for @adminServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get adminServer;

  /// No description provided for @adminClubJoinCode.
  ///
  /// In en, this message translates to:
  /// **'Join code'**
  String get adminClubJoinCode;

  /// No description provided for @adminNoClubs.
  ///
  /// In en, this message translates to:
  /// **'No clubs yet. Create the first one.'**
  String get adminNoClubs;

  /// No description provided for @changeOwner.
  ///
  /// In en, this message translates to:
  /// **'Change owner'**
  String get changeOwner;

  /// No description provided for @chooseOwner.
  ///
  /// In en, this message translates to:
  /// **'Choose the new owner'**
  String get chooseOwner;

  /// No description provided for @errorClubName.
  ///
  /// In en, this message translates to:
  /// **'Give the club a name.'**
  String get errorClubName;

  /// No description provided for @errorClubOwner.
  ///
  /// In en, this message translates to:
  /// **'Enter the owner\'s email.'**
  String get errorClubOwner;

  /// No description provided for @notificationRideReady.
  ///
  /// In en, this message translates to:
  /// **'Your activity {subject} is ready.'**
  String notificationRideReady(String subject);

  /// No description provided for @notificationRideFailed.
  ///
  /// In en, this message translates to:
  /// **'{subject} could not be read.'**
  String notificationRideFailed(String subject);

  /// No description provided for @notificationRideDuplicate.
  ///
  /// In en, this message translates to:
  /// **'{subject} was already uploaded, so it is hidden.'**
  String notificationRideDuplicate(String subject);

  /// No description provided for @notificationSignupWaiting.
  ///
  /// In en, this message translates to:
  /// **'{subject} signed up and is waiting for approval.'**
  String notificationSignupWaiting(String subject);

  /// No description provided for @notificationPartSoon.
  ///
  /// In en, this message translates to:
  /// **'{subject} is nearly worn.'**
  String notificationPartSoon(String subject);

  /// No description provided for @notificationPartWorn.
  ///
  /// In en, this message translates to:
  /// **'{subject} is worn out. Time to replace it.'**
  String notificationPartWorn(String subject);

  /// No description provided for @rideErrorCorrupt.
  ///
  /// In en, this message translates to:
  /// **'The file is damaged or incomplete.'**
  String get rideErrorCorrupt;

  /// No description provided for @rideErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not an activity file.'**
  String get rideErrorInvalid;

  /// No description provided for @rideErrorUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Only FIT, GPX and TCX files are supported.'**
  String get rideErrorUnsupported;

  /// No description provided for @rideErrorNotCycling.
  ///
  /// In en, this message translates to:
  /// **'This is not a cycling activity.'**
  String get rideErrorNotCycling;

  /// No description provided for @rideErrorNoTimestamps.
  ///
  /// In en, this message translates to:
  /// **'The file has no timestamps.'**
  String get rideErrorNoTimestamps;

  /// No description provided for @rideErrorNoRecords.
  ///
  /// In en, this message translates to:
  /// **'The file has no usable activity data.'**
  String get rideErrorNoRecords;

  /// No description provided for @rideErrorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is too large.'**
  String get rideErrorTooLarge;

  /// No description provided for @rideErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'The server could not read this file.'**
  String get rideErrorUnknown;

  /// No description provided for @uploadRide.
  ///
  /// In en, this message translates to:
  /// **'Upload activity'**
  String get uploadRide;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get uploading;

  /// No description provided for @bulkDropTitle.
  ///
  /// In en, this message translates to:
  /// **'Drop to add your activities'**
  String get bulkDropTitle;

  /// No description provided for @bulkDropHint.
  ///
  /// In en, this message translates to:
  /// **'Files or a whole folder: .fit, .gpx and .tcx files are read, also zipped (.gz).'**
  String get bulkDropHint;

  /// No description provided for @bulkTitle.
  ///
  /// In en, this message translates to:
  /// **'Adding activities from files'**
  String get bulkTitle;

  /// No description provided for @bulkScanning.
  ///
  /// In en, this message translates to:
  /// **'Looking through the files…'**
  String get bulkScanning;

  /// No description provided for @bulkProgress.
  ///
  /// In en, this message translates to:
  /// **'Reading {done} of {total}'**
  String bulkProgress(int done, int total);

  /// No description provided for @bulkCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get bulkCancel;

  /// No description provided for @bulkStopping.
  ///
  /// In en, this message translates to:
  /// **'Stopping…'**
  String get bulkStopping;

  /// No description provided for @bulkDone.
  ///
  /// In en, this message translates to:
  /// **'All files read'**
  String get bulkDone;

  /// No description provided for @bulkStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped before the end'**
  String get bulkStopped;

  /// No description provided for @bulkAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No new activities} =1{1 new activity} other{{count} new activities}}'**
  String bulkAdded(int count);

  /// No description provided for @bulkAlreadyHere.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity was already here} other{{count} activities were already here}}'**
  String bulkAlreadyHere(int count);

  /// No description provided for @bulkUnreadable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file could not be read} other{{count} files could not be read}}'**
  String bulkUnreadable(int count);

  /// No description provided for @bulkSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file skipped: not an activity file} other{{count} files skipped: not activity files}}'**
  String bulkSkipped(int count);

  /// No description provided for @bulkNotRead.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file was not read} other{{count} files were not read}}'**
  String bulkNotRead(int count);

  /// No description provided for @bulkAndMore.
  ///
  /// In en, this message translates to:
  /// **'and {count} more'**
  String bulkAndMore(int count);

  /// No description provided for @bulkClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get bulkClose;

  /// No description provided for @bulkSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Sign in first, then add your activities again.'**
  String get bulkSignedOut;

  /// No description provided for @bulkNothing.
  ///
  /// In en, this message translates to:
  /// **'No activity files found. Velomine reads .fit, .gpx and .tcx files, also zipped (.gz).'**
  String get bulkNothing;

  /// No description provided for @bulkWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting a moment, the server is busy…'**
  String get bulkWaiting;

  /// No description provided for @incomingAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity added. It will upload in the background.} other{{count} activities added. They will upload in the background.}}'**
  String incomingAdded(int count);

  /// No description provided for @incomingAlreadyHere.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity was already here.} other{{count} activities were already here.}}'**
  String incomingAlreadyHere(int count);

  /// No description provided for @incomingRejectedOne.
  ///
  /// In en, this message translates to:
  /// **'{name} is not an activity file and was skipped.'**
  String incomingRejectedOne(String name);

  /// No description provided for @incomingRejectedMany.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file is not an activity file and was skipped.} other{{count} files are not activity files and were skipped.}}'**
  String incomingRejectedMany(int count);

  /// No description provided for @incomingSignedOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity is kept. Sign in and it will upload.} other{{count} activities are kept. Sign in and they will upload.}}'**
  String incomingSignedOut(int count);

  /// No description provided for @incomingOpen.
  ///
  /// In en, this message translates to:
  /// **'Activity list'**
  String get incomingOpen;

  /// No description provided for @noRides.
  ///
  /// In en, this message translates to:
  /// **'No activities yet. Upload a FIT, GPX or TCX file.'**
  String get noRides;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @readingFile.
  ///
  /// In en, this message translates to:
  /// **'Reading the file…'**
  String get readingFile;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteRideTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete activity?'**
  String get deleteRideTitle;

  /// No description provided for @deleteRideBody.
  ///
  /// In en, this message translates to:
  /// **'The activity, its charts and the file you uploaded are removed. This cannot be undone.'**
  String get deleteRideBody;

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @rideNotFound.
  ///
  /// In en, this message translates to:
  /// **'This activity does not exist, or it is not yours.'**
  String get rideNotFound;

  /// No description provided for @couldNotLoadRide.
  ///
  /// In en, this message translates to:
  /// **'Could not load this activity.'**
  String get couldNotLoadRide;

  /// No description provided for @trainingHint.
  ///
  /// In en, this message translates to:
  /// **'Set your maximum heart rate and FTP in My Condition to see zones and training load.'**
  String get trainingHint;

  /// No description provided for @heartRateZones.
  ///
  /// In en, this message translates to:
  /// **'Heart rate zones'**
  String get heartRateZones;

  /// No description provided for @heartRateZonesFromThreshold.
  ///
  /// In en, this message translates to:
  /// **'Zones from your threshold heart rate ({bpm} bpm)'**
  String heartRateZonesFromThreshold(String bpm);

  /// No description provided for @heartRateZonesFromMax.
  ///
  /// In en, this message translates to:
  /// **'Zones from your maximum heart rate ({bpm} bpm)'**
  String heartRateZonesFromMax(String bpm);

  /// No description provided for @heartRateZonesFromMaxEstimated.
  ///
  /// In en, this message translates to:
  /// **'Zones from your maximum heart rate ({bpm} bpm, estimated)'**
  String heartRateZonesFromMaxEstimated(String bpm);

  /// No description provided for @powerZones.
  ///
  /// In en, this message translates to:
  /// **'Power zones'**
  String get powerZones;

  /// No description provided for @zonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Zones'**
  String get zonesTitle;

  /// No description provided for @zonesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get zonesEdit;

  /// No description provided for @zonesEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Your zones'**
  String get zonesEditTitle;

  /// No description provided for @zonesEditHelp.
  ///
  /// In en, this message translates to:
  /// **'Upper limit of each zone (W or bpm), scaled from your FTP and max HR.'**
  String get zonesEditHelp;

  /// No description provided for @zonesLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Zone {zone} up to'**
  String zonesLimitLabel(int zone);

  /// No description provided for @zonesInvalidLimit.
  ///
  /// In en, this message translates to:
  /// **'Type a whole number above zero for every zone.'**
  String get zonesInvalidLimit;

  /// No description provided for @zonesNotRising.
  ///
  /// In en, this message translates to:
  /// **'Each zone\'s limit must be higher than the one before it.'**
  String get zonesNotRising;

  /// No description provided for @zonesBackToAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Back to automatic'**
  String get zonesBackToAutomatic;

  /// No description provided for @zonesResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Use the standard zones?'**
  String get zonesResetTitle;

  /// No description provided for @zonesResetBody.
  ///
  /// In en, this message translates to:
  /// **'Your own limits are removed for every zone, and the standard ones apply again.'**
  String get zonesResetBody;

  /// No description provided for @zonesResetAction.
  ///
  /// In en, this message translates to:
  /// **'Use the standard zones'**
  String get zonesResetAction;

  /// No description provided for @zonesCustom.
  ///
  /// In en, this message translates to:
  /// **'Your own limits'**
  String get zonesCustom;

  /// No description provided for @momentHint.
  ///
  /// In en, this message translates to:
  /// **'Move over a chart, or touch and drag, to see the values along the activity.'**
  String get momentHint;

  /// No description provided for @momentAt.
  ///
  /// In en, this message translates to:
  /// **'At {time}{distance}'**
  String momentAt(String time, String distance);

  /// No description provided for @rideNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get rideNumbers;

  /// No description provided for @statDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get statDistance;

  /// No description provided for @statMovingTime.
  ///
  /// In en, this message translates to:
  /// **'Moving time'**
  String get statMovingTime;

  /// No description provided for @statElapsedTime.
  ///
  /// In en, this message translates to:
  /// **'Elapsed time'**
  String get statElapsedTime;

  /// No description provided for @statClimbing.
  ///
  /// In en, this message translates to:
  /// **'Climbing'**
  String get statClimbing;

  /// No description provided for @statDescending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get statDescending;

  /// No description provided for @statAverageSpeed.
  ///
  /// In en, this message translates to:
  /// **'Average speed'**
  String get statAverageSpeed;

  /// No description provided for @statTopSpeed.
  ///
  /// In en, this message translates to:
  /// **'Top speed'**
  String get statTopSpeed;

  /// No description provided for @statAveragePower.
  ///
  /// In en, this message translates to:
  /// **'Average power'**
  String get statAveragePower;

  /// No description provided for @statNormalizedPower.
  ///
  /// In en, this message translates to:
  /// **'Normalized power'**
  String get statNormalizedPower;

  /// No description provided for @statMaxPower.
  ///
  /// In en, this message translates to:
  /// **'Max power'**
  String get statMaxPower;

  /// No description provided for @statIntensity.
  ///
  /// In en, this message translates to:
  /// **'Intensity'**
  String get statIntensity;

  /// No description provided for @statTss.
  ///
  /// In en, this message translates to:
  /// **'TSS'**
  String get statTss;

  /// No description provided for @statTrimp.
  ///
  /// In en, this message translates to:
  /// **'TRIMP'**
  String get statTrimp;

  /// No description provided for @statEffortScore.
  ///
  /// In en, this message translates to:
  /// **'Effort score'**
  String get statEffortScore;

  /// No description provided for @effortFromPower.
  ///
  /// In en, this message translates to:
  /// **'From your power'**
  String get effortFromPower;

  /// No description provided for @effortFromHeartRate.
  ///
  /// In en, this message translates to:
  /// **'From your heart rate'**
  String get effortFromHeartRate;

  /// No description provided for @effortFromFeel.
  ///
  /// In en, this message translates to:
  /// **'From how hard it felt'**
  String get effortFromFeel;

  /// No description provided for @effortFromEstimated.
  ///
  /// In en, this message translates to:
  /// **'From estimated watts'**
  String get effortFromEstimated;

  /// No description provided for @statEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Efficiency factor'**
  String get statEfficiency;

  /// No description provided for @statDecoupling.
  ///
  /// In en, this message translates to:
  /// **'Decoupling'**
  String get statDecoupling;

  /// No description provided for @statAverageHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Average heart rate'**
  String get statAverageHeartRate;

  /// No description provided for @statMaxHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Max heart rate'**
  String get statMaxHeartRate;

  /// No description provided for @statAverageCadence.
  ///
  /// In en, this message translates to:
  /// **'Average cadence'**
  String get statAverageCadence;

  /// No description provided for @speedFromGps.
  ///
  /// In en, this message translates to:
  /// **'Speed is worked out from GPS positions.'**
  String get speedFromGps;

  /// No description provided for @loadHint.
  ///
  /// In en, this message translates to:
  /// **'TSS uses your FTP. TRIMP is Edwards\' zone-weighted score: the minutes in each heart-rate zone, weighted from 1 to 5.'**
  String get loadHint;

  /// No description provided for @zoneSemantics.
  ///
  /// In en, this message translates to:
  /// **'Zone {zone}, {range}, {duration}'**
  String zoneSemantics(int zone, String range, String duration);

  /// No description provided for @zoneRange.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to} {unit}'**
  String zoneRange(int from, int to, String unit);

  /// No description provided for @zoneRangeOpen.
  ///
  /// In en, this message translates to:
  /// **'≥ {from} {unit}'**
  String zoneRangeOpen(int from, String unit);

  /// No description provided for @zoneName.
  ///
  /// In en, this message translates to:
  /// **'{zone, select, 1{Z1 Recovery} 2{Z2 Endurance} 3{Z3 Tempo} 4{Z4 Threshold} 5{Z5 VO2max} 6{Z6 Anaerobic} 7{Z7 Neuromuscular} other{Zone}}'**
  String zoneName(String zone);

  /// No description provided for @bike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get bike;

  /// No description provided for @noBike.
  ///
  /// In en, this message translates to:
  /// **'No bike'**
  String get noBike;

  /// No description provided for @mapOfRoute.
  ///
  /// In en, this message translates to:
  /// **'Map of the route'**
  String get mapOfRoute;

  /// No description provided for @mapVirtualWorld.
  ///
  /// In en, this message translates to:
  /// **'Virtual world: the line is drawn without a map.'**
  String get mapVirtualWorld;

  /// No description provided for @heartRateOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show heart rate on the map'**
  String get heartRateOnMap;

  /// No description provided for @mapHeartRateHint.
  ///
  /// In en, this message translates to:
  /// **'Route colour shows heart rate from {min} to {max} bpm'**
  String mapHeartRateHint(int min, int max);

  /// No description provided for @mapHeartRateLegend.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} bpm'**
  String mapHeartRateLegend(int min, int max);

  /// No description provided for @seriesElevation.
  ///
  /// In en, this message translates to:
  /// **'Elevation'**
  String get seriesElevation;

  /// No description provided for @seriesSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get seriesSpeed;

  /// No description provided for @seriesPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get seriesPower;

  /// No description provided for @seriesHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get seriesHeartRate;

  /// No description provided for @seriesCadence.
  ///
  /// In en, this message translates to:
  /// **'Cadence'**
  String get seriesCadence;

  /// No description provided for @chartSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name} chart: lowest {low}, average {average}, highest {high}'**
  String chartSemantics(String name, String low, String average, String high);

  /// No description provided for @chartAverageMax.
  ///
  /// In en, this message translates to:
  /// **'avg {average} · max {max}'**
  String chartAverageMax(String average, String max);

  /// No description provided for @addBike.
  ///
  /// In en, this message translates to:
  /// **'Add bike'**
  String get addBike;

  /// No description provided for @noBikes.
  ///
  /// In en, this message translates to:
  /// **'No bikes yet. Add one to keep track of its distance and the wear on its parts. New activities are given your default bike.'**
  String get noBikes;

  /// No description provided for @defaultBike.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultBike;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @deleteBikeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this bike?'**
  String get deleteBikeTitle;

  /// No description provided for @deleteBikeBody.
  ///
  /// In en, this message translates to:
  /// **'The bike and its parts are removed. Your activities stay, but they will no longer say which bike you rode. To keep the history, archive the bike instead.'**
  String get deleteBikeBody;

  /// No description provided for @removePartTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the list?'**
  String removePartTitle(String name);

  /// No description provided for @removePartBody.
  ///
  /// In en, this message translates to:
  /// **'Its history is deleted. To keep it, use Replace, which retires the part but keeps its wear.'**
  String get removePartBody;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @bikeNotFound.
  ///
  /// In en, this message translates to:
  /// **'This bike does not exist, or it is not yours.'**
  String get bikeNotFound;

  /// No description provided for @wheelLabel.
  ///
  /// In en, this message translates to:
  /// **'wheel {mm} mm'**
  String wheelLabel(int mm);

  /// No description provided for @metricPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get metricPower;

  /// No description provided for @statRides.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get statRides;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @makeDefault.
  ///
  /// In en, this message translates to:
  /// **'Make default'**
  String get makeDefault;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @parts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get parts;

  /// No description provided for @totals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get totals;

  /// No description provided for @addPartAction.
  ///
  /// In en, this message translates to:
  /// **'Add part'**
  String get addPartAction;

  /// No description provided for @noParts.
  ///
  /// In en, this message translates to:
  /// **'No parts yet. Add the chain, tyres or brake pads to see how worn they are.'**
  String get noParts;

  /// No description provided for @wearReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace it'**
  String get wearReplace;

  /// No description provided for @wearSoon.
  ///
  /// In en, this message translates to:
  /// **'Getting worn'**
  String get wearSoon;

  /// No description provided for @wearReplaced.
  ///
  /// In en, this message translates to:
  /// **'Replaced'**
  String get wearReplaced;

  /// No description provided for @wearGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get wearGood;

  /// No description provided for @wearDistance.
  ///
  /// In en, this message translates to:
  /// **'{used} of {expected}'**
  String wearDistance(String used, String expected);

  /// No description provided for @wearHours.
  ///
  /// In en, this message translates to:
  /// **'{used} of {expected} h'**
  String wearHours(String used, String expected);

  /// No description provided for @wearMonths.
  ///
  /// In en, this message translates to:
  /// **'{used} of {expected} months'**
  String wearMonths(String used, int expected);

  /// No description provided for @wearNoLimit.
  ///
  /// In en, this message translates to:
  /// **'{distance} · {hours} h, no limit set'**
  String wearNoLimit(String distance, String hours);

  /// No description provided for @wearPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% worn'**
  String wearPercent(int percent);

  /// No description provided for @installedOn.
  ///
  /// In en, this message translates to:
  /// **'Installed {date}'**
  String installedOn(String date);

  /// No description provided for @installedAndRemoved.
  ///
  /// In en, this message translates to:
  /// **'Installed {installed} · removed {removed}'**
  String installedAndRemoved(String installed, String removed);

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @addBikeTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a bike'**
  String get addBikeTitle;

  /// No description provided for @editBikeTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit bike'**
  String get editBikeTitle;

  /// No description provided for @kind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get kind;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @modelYear.
  ///
  /// In en, this message translates to:
  /// **'Model year'**
  String get modelYear;

  /// No description provided for @buildSpec.
  ///
  /// In en, this message translates to:
  /// **'Build or spec'**
  String get buildSpec;

  /// No description provided for @frameSize.
  ///
  /// In en, this message translates to:
  /// **'Frame size'**
  String get frameSize;

  /// No description provided for @modelYearHelper.
  ///
  /// In en, this message translates to:
  /// **'Such as 2023. Optional.'**
  String get modelYearHelper;

  /// No description provided for @buildSpecHelper.
  ///
  /// In en, this message translates to:
  /// **'Such as SL 7, Comp or the groupset name. Optional.'**
  String get buildSpecHelper;

  /// No description provided for @frameSizeHelper.
  ///
  /// In en, this message translates to:
  /// **'56, M or 17.5\".'**
  String get frameSizeHelper;

  /// No description provided for @wheelCircumference.
  ///
  /// In en, this message translates to:
  /// **'Wheel circumference (mm)'**
  String get wheelCircumference;

  /// No description provided for @wheelHelper.
  ///
  /// In en, this message translates to:
  /// **'Typical values below; measure one roll of your own wheel for the exact number.'**
  String get wheelHelper;

  /// No description provided for @initialDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance before Velomine (km)'**
  String get initialDistance;

  /// No description provided for @initialHelper.
  ///
  /// In en, this message translates to:
  /// **'For a bike you already rode. Leave empty for a new one.'**
  String get initialHelper;

  /// No description provided for @purchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Purchase date (optional)'**
  String get purchaseDate;

  /// No description provided for @errorBikeName.
  ///
  /// In en, this message translates to:
  /// **'Give the bike a name.'**
  String get errorBikeName;

  /// No description provided for @errorModelYear.
  ///
  /// In en, this message translates to:
  /// **'The model year is 1900 to 2100, or empty.'**
  String get errorModelYear;

  /// No description provided for @errorWheelRange.
  ///
  /// In en, this message translates to:
  /// **'The wheel circumference is 1000 to 2600 mm.'**
  String get errorWheelRange;

  /// No description provided for @errorInitialDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance before Velomine must be 0 or more.'**
  String get errorInitialDistance;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @replacePartTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace {name}'**
  String replacePartTitle(String name);

  /// No description provided for @editPartTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit part'**
  String get editPartTitle;

  /// No description provided for @addPartTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a part'**
  String get addPartTitle;

  /// No description provided for @partLabel.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get partLabel;

  /// No description provided for @findPart.
  ///
  /// In en, this message translates to:
  /// **'Find a known part'**
  String get findPart;

  /// No description provided for @findPartHint.
  ///
  /// In en, this message translates to:
  /// **'Brand, model or part number'**
  String get findPartHint;

  /// No description provided for @mpn.
  ///
  /// In en, this message translates to:
  /// **'Part number (MPN)'**
  String get mpn;

  /// No description provided for @gtin.
  ///
  /// In en, this message translates to:
  /// **'Barcode (GTIN)'**
  String get gtin;

  /// No description provided for @mpnHelper.
  ///
  /// In en, this message translates to:
  /// **'The code on the part, such as CN-M8100. Optional.'**
  String get mpnHelper;

  /// No description provided for @gtinHelper.
  ///
  /// In en, this message translates to:
  /// **'The number under the barcode on the box. Optional.'**
  String get gtinHelper;

  /// No description provided for @stillOnBike.
  ///
  /// In en, this message translates to:
  /// **'Still on the bike'**
  String get stillOnBike;

  /// No description provided for @removedOn.
  ///
  /// In en, this message translates to:
  /// **'Removed {date}'**
  String removedOn(String date);

  /// No description provided for @putBackOnBike.
  ///
  /// In en, this message translates to:
  /// **'Put it back on the bike'**
  String get putBackOnBike;

  /// No description provided for @partLimitsHelp.
  ///
  /// In en, this message translates to:
  /// **'Replace it when it reaches the first of these limits. Typical values are only a starting point; leave a field empty for no limit.'**
  String get partLimitsHelp;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get hours;

  /// No description provided for @months.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get months;

  /// No description provided for @errorChoosePart.
  ///
  /// In en, this message translates to:
  /// **'Choose what kind of part it is.'**
  String get errorChoosePart;

  /// No description provided for @errorLimits.
  ///
  /// In en, this message translates to:
  /// **'Limits must be numbers above 0, or empty.'**
  String get errorLimits;

  /// No description provided for @errorRemovedBeforeInstalled.
  ///
  /// In en, this message translates to:
  /// **'It cannot be removed before it was installed.'**
  String get errorRemovedBeforeInstalled;

  /// No description provided for @errorGtin.
  ///
  /// In en, this message translates to:
  /// **'A GTIN is 8, 12, 13 or 14 digits with a valid check digit.'**
  String get errorGtin;

  /// No description provided for @bikeKindRoad.
  ///
  /// In en, this message translates to:
  /// **'Road'**
  String get bikeKindRoad;

  /// No description provided for @bikeKindGravel.
  ///
  /// In en, this message translates to:
  /// **'Gravel'**
  String get bikeKindGravel;

  /// No description provided for @bikeKindMountain.
  ///
  /// In en, this message translates to:
  /// **'Mountain'**
  String get bikeKindMountain;

  /// No description provided for @bikeKindEbike.
  ///
  /// In en, this message translates to:
  /// **'E-bike'**
  String get bikeKindEbike;

  /// No description provided for @bikeKindTimeTrial.
  ///
  /// In en, this message translates to:
  /// **'Time trial'**
  String get bikeKindTimeTrial;

  /// No description provided for @bikeKindTrack.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get bikeKindTrack;

  /// No description provided for @bikeKindCity.
  ///
  /// In en, this message translates to:
  /// **'Commuter'**
  String get bikeKindCity;

  /// No description provided for @bikeKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get bikeKindOther;

  /// No description provided for @partChain.
  ///
  /// In en, this message translates to:
  /// **'Chain'**
  String get partChain;

  /// No description provided for @partCassette.
  ///
  /// In en, this message translates to:
  /// **'Cassette'**
  String get partCassette;

  /// No description provided for @partChainring.
  ///
  /// In en, this message translates to:
  /// **'Chainring'**
  String get partChainring;

  /// No description provided for @partCrankset.
  ///
  /// In en, this message translates to:
  /// **'Crankset'**
  String get partCrankset;

  /// No description provided for @partBottomBracket.
  ///
  /// In en, this message translates to:
  /// **'Bottom bracket'**
  String get partBottomBracket;

  /// No description provided for @partFrontDerailleur.
  ///
  /// In en, this message translates to:
  /// **'Front derailleur'**
  String get partFrontDerailleur;

  /// No description provided for @partRearDerailleur.
  ///
  /// In en, this message translates to:
  /// **'Rear derailleur'**
  String get partRearDerailleur;

  /// No description provided for @partDerailleurHanger.
  ///
  /// In en, this message translates to:
  /// **'Derailleur hanger'**
  String get partDerailleurHanger;

  /// No description provided for @partShifters.
  ///
  /// In en, this message translates to:
  /// **'Shifters'**
  String get partShifters;

  /// No description provided for @partShiftCables.
  ///
  /// In en, this message translates to:
  /// **'Shift cables'**
  String get partShiftCables;

  /// No description provided for @partPedals.
  ///
  /// In en, this message translates to:
  /// **'Pedals'**
  String get partPedals;

  /// No description provided for @partFrontTire.
  ///
  /// In en, this message translates to:
  /// **'Front tire'**
  String get partFrontTire;

  /// No description provided for @partRearTire.
  ///
  /// In en, this message translates to:
  /// **'Rear tire'**
  String get partRearTire;

  /// No description provided for @partTubelessSealant.
  ///
  /// In en, this message translates to:
  /// **'Tubeless sealant'**
  String get partTubelessSealant;

  /// No description provided for @partInnerTubes.
  ///
  /// In en, this message translates to:
  /// **'Inner tubes'**
  String get partInnerTubes;

  /// No description provided for @partWheelset.
  ///
  /// In en, this message translates to:
  /// **'Wheelset'**
  String get partWheelset;

  /// No description provided for @partHubService.
  ///
  /// In en, this message translates to:
  /// **'Hub service'**
  String get partHubService;

  /// No description provided for @partFrontBrakePads.
  ///
  /// In en, this message translates to:
  /// **'Front brake pads'**
  String get partFrontBrakePads;

  /// No description provided for @partRearBrakePads.
  ///
  /// In en, this message translates to:
  /// **'Rear brake pads'**
  String get partRearBrakePads;

  /// No description provided for @partFrontRotor.
  ///
  /// In en, this message translates to:
  /// **'Front rotor'**
  String get partFrontRotor;

  /// No description provided for @partRearRotor.
  ///
  /// In en, this message translates to:
  /// **'Rear rotor'**
  String get partRearRotor;

  /// No description provided for @partBrakeFluid.
  ///
  /// In en, this message translates to:
  /// **'Brake fluid'**
  String get partBrakeFluid;

  /// No description provided for @partBrakeCables.
  ///
  /// In en, this message translates to:
  /// **'Brake cables'**
  String get partBrakeCables;

  /// No description provided for @partHandlebarTape.
  ///
  /// In en, this message translates to:
  /// **'Handlebar tape or grips'**
  String get partHandlebarTape;

  /// No description provided for @partHandlebar.
  ///
  /// In en, this message translates to:
  /// **'Handlebar'**
  String get partHandlebar;

  /// No description provided for @partStem.
  ///
  /// In en, this message translates to:
  /// **'Stem'**
  String get partStem;

  /// No description provided for @partHeadset.
  ///
  /// In en, this message translates to:
  /// **'Headset'**
  String get partHeadset;

  /// No description provided for @partSaddle.
  ///
  /// In en, this message translates to:
  /// **'Saddle'**
  String get partSaddle;

  /// No description provided for @partSeatpost.
  ///
  /// In en, this message translates to:
  /// **'Seatpost'**
  String get partSeatpost;

  /// No description provided for @partForkService.
  ///
  /// In en, this message translates to:
  /// **'Fork service'**
  String get partForkService;

  /// No description provided for @partShockService.
  ///
  /// In en, this message translates to:
  /// **'Rear shock service'**
  String get partShockService;

  /// No description provided for @partDropperPostService.
  ///
  /// In en, this message translates to:
  /// **'Dropper post service'**
  String get partDropperPostService;

  /// No description provided for @partEBattery.
  ///
  /// In en, this message translates to:
  /// **'E-bike battery'**
  String get partEBattery;

  /// No description provided for @partEMotor.
  ///
  /// In en, this message translates to:
  /// **'E-bike motor'**
  String get partEMotor;

  /// No description provided for @partOther.
  ///
  /// In en, this message translates to:
  /// **'Other part'**
  String get partOther;

  /// No description provided for @partGroupDrivetrain.
  ///
  /// In en, this message translates to:
  /// **'Drivetrain'**
  String get partGroupDrivetrain;

  /// No description provided for @partGroupWheels.
  ///
  /// In en, this message translates to:
  /// **'Wheels'**
  String get partGroupWheels;

  /// No description provided for @partGroupBrakes.
  ///
  /// In en, this message translates to:
  /// **'Brakes'**
  String get partGroupBrakes;

  /// No description provided for @partGroupCockpit.
  ///
  /// In en, this message translates to:
  /// **'Cockpit'**
  String get partGroupCockpit;

  /// No description provided for @partGroupSuspension.
  ///
  /// In en, this message translates to:
  /// **'Suspension'**
  String get partGroupSuspension;

  /// No description provided for @partGroupElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get partGroupElectric;

  /// No description provided for @partGroupOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get partGroupOther;

  /// No description provided for @periodWeeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get periodWeeks;

  /// No description provided for @periodMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get periodMonths;

  /// No description provided for @periodYears.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get periodYears;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get thisYear;

  /// No description provided for @periodWordWeek.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get periodWordWeek;

  /// No description provided for @periodWordMonth.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get periodWordMonth;

  /// No description provided for @periodWordYear.
  ///
  /// In en, this message translates to:
  /// **'year'**
  String get periodWordYear;

  /// No description provided for @goals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goals;

  /// No description provided for @goalMetricDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get goalMetricDistance;

  /// No description provided for @goalMetricElevation.
  ///
  /// In en, this message translates to:
  /// **'Climbing'**
  String get goalMetricElevation;

  /// No description provided for @goalMetricTime.
  ///
  /// In en, this message translates to:
  /// **'Riding time'**
  String get goalMetricTime;

  /// No description provided for @goalMetricRides.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get goalMetricRides;

  /// No description provided for @goalUnitRides.
  ///
  /// In en, this message translates to:
  /// **'activities'**
  String get goalUnitRides;

  /// No description provided for @goalRideCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No activities} =1{1 activity} other{{count} activities}}'**
  String goalRideCount(int count);

  /// No description provided for @goalTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get goalTarget;

  /// No description provided for @errorGoalTarget.
  ///
  /// In en, this message translates to:
  /// **'Enter a target above 0.'**
  String get errorGoalTarget;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Reached'**
  String get goalReached;

  /// The share of a goal reached, in the middle of its gauge.
  ///
  /// In en, this message translates to:
  /// **'{percent} %'**
  String goalPercent(int percent);

  /// No description provided for @goalLeft.
  ///
  /// In en, this message translates to:
  /// **'{value} to go'**
  String goalLeft(Object value);

  /// No description provided for @chartAverage.
  ///
  /// In en, this message translates to:
  /// **'Average {value}'**
  String chartAverage(String value);

  /// No description provided for @totalsSemanticsMeasure.
  ///
  /// In en, this message translates to:
  /// **'{measure} per {period}. This {period}: {value}.'**
  String totalsSemanticsMeasure(String measure, String period, String value);

  /// No description provided for @fitnessTrendRising.
  ///
  /// In en, this message translates to:
  /// **'Your fitness is rising.'**
  String get fitnessTrendRising;

  /// No description provided for @fitnessTrendFalling.
  ///
  /// In en, this message translates to:
  /// **'Your fitness is falling.'**
  String get fitnessTrendFalling;

  /// No description provided for @noEventPlanned.
  ///
  /// In en, this message translates to:
  /// **'No event planned. Add one to see the days to go.'**
  String get noEventPlanned;

  /// No description provided for @totalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activities yet. Upload or record an activity to see your totals.'**
  String get totalsEmpty;

  /// No description provided for @progressFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter progress'**
  String get progressFilterTitle;

  /// No description provided for @totalsTitleWeekly.
  ///
  /// In en, this message translates to:
  /// **'Distance per week'**
  String get totalsTitleWeekly;

  /// No description provided for @totalsTitleMonthly.
  ///
  /// In en, this message translates to:
  /// **'Distance per month'**
  String get totalsTitleMonthly;

  /// No description provided for @totalsTitleYearly.
  ///
  /// In en, this message translates to:
  /// **'Distance per year'**
  String get totalsTitleYearly;

  /// No description provided for @totalsShowEarlier.
  ///
  /// In en, this message translates to:
  /// **'Show earlier'**
  String get totalsShowEarlier;

  /// No description provided for @loadZones.
  ///
  /// In en, this message translates to:
  /// **'Zones'**
  String get loadZones;

  /// No description provided for @loadDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get loadDaily;

  /// No description provided for @loadIntensityTitle.
  ///
  /// In en, this message translates to:
  /// **'Load & intensity'**
  String get loadIntensityTitle;

  /// No description provided for @loadTssRange.
  ///
  /// In en, this message translates to:
  /// **'{days}d TSS'**
  String loadTssRange(int days);

  /// No description provided for @loadNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'How the load is counted'**
  String get loadNotesTitle;

  /// No description provided for @range30Days.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get range30Days;

  /// No description provided for @range90Days.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get range90Days;

  /// No description provided for @rangeOneYear.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get rangeOneYear;

  /// No description provided for @trainingLoadHint.
  ///
  /// In en, this message translates to:
  /// **'Set your FTP or wear a heart-rate strap, then upload an activity to see training load.'**
  String get trainingLoadHint;

  /// No description provided for @fitnessHeartRateLoad.
  ///
  /// In en, this message translates to:
  /// **'Includes activities scored from heart rate.'**
  String get fitnessHeartRateLoad;

  /// No description provided for @trimpHelp.
  ///
  /// In en, this message translates to:
  /// **'TRIMP weights each heart-rate zone from 1 to 5 (Edwards).'**
  String get trimpHelp;

  /// No description provided for @fitnessFatigueForm.
  ///
  /// In en, this message translates to:
  /// **'Fitness, fatigue and form'**
  String get fitnessFatigueForm;

  /// No description provided for @fitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get fitness;

  /// No description provided for @fatigue.
  ///
  /// In en, this message translates to:
  /// **'Fatigue'**
  String get fatigue;

  /// No description provided for @form.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get form;

  /// No description provided for @fitnessSemantics.
  ///
  /// In en, this message translates to:
  /// **'Fitness {fitness}, fatigue {fatigue}, form {form}.'**
  String fitnessSemantics(int fitness, int fatigue, int form);

  /// No description provided for @dailyLoad.
  ///
  /// In en, this message translates to:
  /// **'Daily load'**
  String get dailyLoad;

  /// No description provided for @dailyLoadSemantics.
  ///
  /// In en, this message translates to:
  /// **'Effort score of each day for the last {days} days.'**
  String dailyLoadSemantics(int days);

  /// No description provided for @dailyLoadEmpty.
  ///
  /// In en, this message translates to:
  /// **'No training load in this range. Activities with power or heart rate add to it.'**
  String get dailyLoadEmpty;

  /// No description provided for @trainingLoadHelp.
  ///
  /// In en, this message translates to:
  /// **'Fitness averages the last 42 days of load, fatigue the last 7. Form is fitness minus fatigue.'**
  String get trainingLoadHelp;

  /// No description provided for @trainingMonotonous.
  ///
  /// In en, this message translates to:
  /// **'Every day was about as hard this week. An easy day helps you adapt.'**
  String get trainingMonotonous;

  /// No description provided for @trainingHeavyWeek.
  ///
  /// In en, this message translates to:
  /// **'This week was much heavier than usual.'**
  String get trainingHeavyWeek;

  /// No description provided for @trainingStrain.
  ///
  /// In en, this message translates to:
  /// **'Monotony {monotony} · Strain {strain}'**
  String trainingStrain(String monotony, String strain);

  /// No description provided for @accountSearch.
  ///
  /// In en, this message translates to:
  /// **'Find an account'**
  String get accountSearch;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear the search'**
  String get clearSearch;

  /// No description provided for @adminAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get adminAccounts;

  /// No description provided for @adminSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get adminSettings;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @adminOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get adminOverview;

  /// No description provided for @adminOverviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This server at a glance.'**
  String get adminOverviewSubtitle;

  /// No description provided for @adminAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts on this server.'**
  String get adminAccountsSubtitle;

  /// No description provided for @adminClubsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clubs on this server.'**
  String get adminClubsSubtitle;

  /// No description provided for @adminSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How this server works.'**
  String get adminSettingsSubtitle;

  /// No description provided for @deleteUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteUserTitle(String name);

  /// No description provided for @deleteUserBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes the account of {email} for good: their activities, bikes, goals and the activity files. If they are their club\'s only member, the club is deleted too. It cannot be undone.'**
  String deleteUserBody(String email);

  /// No description provided for @waitingForApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get waitingForApproval;

  /// No description provided for @nonePending.
  ///
  /// In en, this message translates to:
  /// **'No accounts are waiting for approval.'**
  String get nonePending;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get locked;

  /// No description provided for @roleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get roleMember;

  /// No description provided for @roleCoach.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get roleCoach;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @changeRoles.
  ///
  /// In en, this message translates to:
  /// **'Change roles'**
  String get changeRoles;

  /// No description provided for @unlockAccount.
  ///
  /// In en, this message translates to:
  /// **'Unlock account'**
  String get unlockAccount;

  /// No description provided for @lockAccount.
  ///
  /// In en, this message translates to:
  /// **'Lock account'**
  String get lockAccount;

  /// No description provided for @deleteAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountAction;

  /// No description provided for @resetTwoFactor.
  ///
  /// In en, this message translates to:
  /// **'Reset two-factor sign-in'**
  String get resetTwoFactor;

  /// No description provided for @resetTwoFactorBody.
  ///
  /// In en, this message translates to:
  /// **'The member signs in again with the password and sets up the authenticator app from scratch.'**
  String get resetTwoFactorBody;

  /// No description provided for @rolesFor.
  ///
  /// In en, this message translates to:
  /// **'Roles for {name}'**
  String rolesFor(String name);

  /// No description provided for @everyAccountMember.
  ///
  /// In en, this message translates to:
  /// **'Every account is a member.'**
  String get everyAccountMember;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get saved;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign-up'**
  String get signUp;

  /// No description provided for @peopleCanCreate.
  ///
  /// In en, this message translates to:
  /// **'People can create accounts'**
  String get peopleCanCreate;

  /// No description provided for @newAccountsApproval.
  ///
  /// In en, this message translates to:
  /// **'New accounts need an admin to approve them'**
  String get newAccountsApproval;

  /// No description provided for @envVariables.
  ///
  /// In en, this message translates to:
  /// **'Set with environment variables'**
  String get envVariables;

  /// No description provided for @secretsHelp.
  ///
  /// In en, this message translates to:
  /// **'These hold passwords and secrets, so they are never stored in the database or changed from here. Edit the server\'s environment and restart it.'**
  String get secretsHelp;

  /// No description provided for @sendTestEmail.
  ///
  /// In en, this message translates to:
  /// **'Send a test email to me'**
  String get sendTestEmail;

  /// No description provided for @testEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Test email sent to your own address.'**
  String get testEmailSent;

  /// No description provided for @emailSmtp.
  ///
  /// In en, this message translates to:
  /// **'Email (SMTP)'**
  String get emailSmtp;

  /// No description provided for @smtpDetail.
  ///
  /// In en, this message translates to:
  /// **'{host}:{port} · {security} · from {from}'**
  String smtpDetail(String host, int port, String security, String from);

  /// No description provided for @smtpNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not set up. Set VELOMINE__SMTP__HOST and VELOMINE__SMTP__FROM.'**
  String get smtpNotConfigured;

  /// No description provided for @singleSignOn.
  ///
  /// In en, this message translates to:
  /// **'Single sign-on'**
  String get singleSignOn;

  /// No description provided for @ssoDetail.
  ///
  /// In en, this message translates to:
  /// **'{name} · {authority}'**
  String ssoDetail(String name, String authority);

  /// No description provided for @ssoNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not set up. Set VELOMINE__SSO__AUTHORITY, VELOMINE__SSO__CLIENTID and VELOMINE__SSO__CLIENTSECRET.'**
  String get ssoNotConfigured;

  /// No description provided for @noOverview.
  ///
  /// In en, this message translates to:
  /// **'No overview.'**
  String get noOverview;

  /// No description provided for @noSettings.
  ///
  /// In en, this message translates to:
  /// **'No settings.'**
  String get noSettings;

  /// No description provided for @rideFilesOnDisk.
  ///
  /// In en, this message translates to:
  /// **'Activity files on disk'**
  String get rideFilesOnDisk;

  /// No description provided for @serverVersion.
  ///
  /// In en, this message translates to:
  /// **'Server version'**
  String get serverVersion;

  /// No description provided for @rideReaderVersion.
  ///
  /// In en, this message translates to:
  /// **'Activity reader version'**
  String get rideReaderVersion;

  /// No description provided for @ridesToReread.
  ///
  /// In en, this message translates to:
  /// **'Activities waiting to be read again'**
  String get ridesToReread;

  /// No description provided for @ridesNotReread.
  ///
  /// In en, this message translates to:
  /// **'Activities that could not be read again'**
  String get ridesNotReread;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @riding.
  ///
  /// In en, this message translates to:
  /// **'Riding'**
  String get riding;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @birthYear.
  ///
  /// In en, this message translates to:
  /// **'Year of birth'**
  String get birthYear;

  /// No description provided for @birthYearHelper.
  ///
  /// In en, this message translates to:
  /// **'Used to estimate maximum heart rate'**
  String get birthYearHelper;

  /// No description provided for @heartRateSourceManual.
  ///
  /// In en, this message translates to:
  /// **'Set by you on {date}'**
  String heartRateSourceManual(String date);

  /// No description provided for @heartRateSourceMeasured.
  ///
  /// In en, this message translates to:
  /// **'Measured on your activity of {date}'**
  String heartRateSourceMeasured(String date);

  /// No description provided for @heartRateSourceMeasuredDeleted.
  ///
  /// In en, this message translates to:
  /// **'Measured on an activity you deleted'**
  String get heartRateSourceMeasuredDeleted;

  /// No description provided for @maxHeartRateField.
  ///
  /// In en, this message translates to:
  /// **'Maximum heart rate'**
  String get maxHeartRateField;

  /// No description provided for @thresholdHeartRateField.
  ///
  /// In en, this message translates to:
  /// **'Threshold heart rate'**
  String get thresholdHeartRateField;

  /// No description provided for @thresholdAboveMax.
  ///
  /// In en, this message translates to:
  /// **'Above the maximum in use ({max} bpm). Your zones still follow the maximum.'**
  String thresholdAboveMax(int max);

  /// No description provided for @heartRateSourceMaxEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated from your age (208 − 0.7 × age)'**
  String get heartRateSourceMaxEstimate;

  /// No description provided for @heartRateSourceThresholdEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated as 89 % of your maximum'**
  String get heartRateSourceThresholdEstimate;

  /// No description provided for @heartRateMaxMeasured.
  ///
  /// In en, this message translates to:
  /// **'New maximum heart rate: {bpm} bpm. Your zones now use it.'**
  String heartRateMaxMeasured(int bpm);

  /// No description provided for @heartRateMaxMeasuredOnly.
  ///
  /// In en, this message translates to:
  /// **'New maximum heart rate: {bpm} bpm.'**
  String heartRateMaxMeasuredOnly(int bpm);

  /// No description provided for @heartRateThresholdMeasured.
  ///
  /// In en, this message translates to:
  /// **'New threshold heart rate: {bpm} bpm. Your zones now use it.'**
  String heartRateThresholdMeasured(int bpm);

  /// No description provided for @heartRateSuggested.
  ///
  /// In en, this message translates to:
  /// **'This activity reached {bpm} bpm, above the {current} you set. Use {bpm}?'**
  String heartRateSuggested(int bpm, int current);

  /// No description provided for @heartRateSuggestionUse.
  ///
  /// In en, this message translates to:
  /// **'Use {bpm}'**
  String heartRateSuggestionUse(int bpm);

  /// No description provided for @heartRateSuggestionKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep {current}'**
  String heartRateSuggestionKeep(int current);

  /// No description provided for @timeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get timeZone;

  /// No description provided for @timeZoneHelper.
  ///
  /// In en, this message translates to:
  /// **'Decides which day an activity counts on when its file does not say. Empty means UTC.'**
  String get timeZoneHelper;

  /// No description provided for @firstDayOfWeek.
  ///
  /// In en, this message translates to:
  /// **'Weeks start on'**
  String get firstDayOfWeek;

  /// No description provided for @emailNotifications.
  ///
  /// In en, this message translates to:
  /// **'Email me my notifications'**
  String get emailNotifications;

  /// No description provided for @emailAvailableHelp.
  ///
  /// In en, this message translates to:
  /// **'An activity that was read, a part that is worn, and so on.'**
  String get emailAvailableHelp;

  /// No description provided for @emailUnavailableHelp.
  ///
  /// In en, this message translates to:
  /// **'This server is not set up to send email, so nothing is sent yet.'**
  String get emailUnavailableHelp;

  /// No description provided for @emailAccountNotifications.
  ///
  /// In en, this message translates to:
  /// **'Account and club emails'**
  String get emailAccountNotifications;

  /// No description provided for @emailAccountNotificationsHelp.
  ///
  /// In en, this message translates to:
  /// **'Join requests and approvals, and sign-ups waiting for approval.'**
  String get emailAccountNotificationsHelp;

  /// No description provided for @emailTrainingNotifications.
  ///
  /// In en, this message translates to:
  /// **'Activity and gear emails'**
  String get emailTrainingNotifications;

  /// No description provided for @emailTrainingNotificationsHelp.
  ///
  /// In en, this message translates to:
  /// **'Activities finishing or failing, and parts wearing out. Grouped into one email.'**
  String get emailTrainingNotificationsHelp;

  /// No description provided for @yourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get yourData;

  /// No description provided for @yourDataHelp.
  ///
  /// In en, this message translates to:
  /// **'It is yours. Download everything Velomine keeps about you: your details, bikes, goals and activities, with every activity file exactly as you uploaded it.'**
  String get yourDataHelp;

  /// No description provided for @downloadMyData.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get downloadMyData;

  /// No description provided for @exportStarted.
  ///
  /// In en, this message translates to:
  /// **'Your download has started in your browser. The link works for two minutes.'**
  String get exportStarted;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// No description provided for @errorEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get errorEnterName;

  /// No description provided for @errorFtp.
  ///
  /// In en, this message translates to:
  /// **'FTP is 30 to 1000 watts.'**
  String get errorFtp;

  /// No description provided for @errorWeight.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight the server accepts: 20 to 300 kg (44 to 661 lb).'**
  String get errorWeight;

  /// No description provided for @errorBirthYear.
  ///
  /// In en, this message translates to:
  /// **'Enter a year of birth between 1900 and ten years ago.'**
  String get errorBirthYear;

  /// No description provided for @errorHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Enter a maximum of 120–230 bpm or a threshold of 90–220 bpm, below your maximum.'**
  String get errorHeartRate;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes your account and everything in it for good: your activities and the activity files, bikes, goals and notifications. If you are your club\'s only member, the club is deleted too. Download your data first if you want to keep it. It cannot be undone.'**
  String get deleteAccountBody;

  /// No description provided for @yourPassword.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get yourPassword;

  /// No description provided for @confirmEmail.
  ///
  /// In en, this message translates to:
  /// **'Type your email address to confirm'**
  String get confirmEmail;

  /// No description provided for @deleteEverything.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteEverything;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @notificationGroupRides.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get notificationGroupRides;

  /// No description provided for @notificationGroupUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationGroupUnread;

  /// No description provided for @notificationGroupClub.
  ///
  /// In en, this message translates to:
  /// **'Club'**
  String get notificationGroupClub;

  /// No description provided for @notificationGroupBikes.
  ///
  /// In en, this message translates to:
  /// **'Bikes'**
  String get notificationGroupBikes;

  /// No description provided for @notificationGroupAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get notificationGroupAccount;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. You will hear here when an activity has been read, or a part on your bike is nearly worn.'**
  String get noNotifications;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @starting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get starting;

  /// No description provided for @startRecording.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get startRecording;

  /// No description provided for @pauseWhenStopped.
  ///
  /// In en, this message translates to:
  /// **'Pause when stopped'**
  String get pauseWhenStopped;

  /// No description provided for @pauseWhenStoppedHelp.
  ///
  /// In en, this message translates to:
  /// **'After 3 seconds at 0.1 km/h or slower; resumes above it.'**
  String get pauseWhenStoppedHelp;

  /// No description provided for @heartRateStrap.
  ///
  /// In en, this message translates to:
  /// **'Heart-rate strap'**
  String get heartRateStrap;

  /// No description provided for @nonePaired.
  ///
  /// In en, this message translates to:
  /// **'None paired. Optional: heart rate is saved with the activity.'**
  String get nonePaired;

  /// No description provided for @forget.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get forget;

  /// No description provided for @pair.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get pair;

  /// No description provided for @sensorConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get sensorConnected;

  /// No description provided for @sensorConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get sensorConnecting;

  /// No description provided for @bluetoothOffState.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off'**
  String get bluetoothOffState;

  /// No description provided for @sensorDeniedState.
  ///
  /// In en, this message translates to:
  /// **'Nearby devices not allowed'**
  String get sensorDeniedState;

  /// No description provided for @sensorConnectsOnStart.
  ///
  /// In en, this message translates to:
  /// **'Connects when you start an activity'**
  String get sensorConnectsOnStart;

  /// No description provided for @autoPaused.
  ///
  /// In en, this message translates to:
  /// **'Auto-paused'**
  String get autoPaused;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get recording;

  /// No description provided for @moving.
  ///
  /// In en, this message translates to:
  /// **'Moving'**
  String get moving;

  /// No description provided for @gps.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get gps;

  /// No description provided for @heartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get heartRate;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @stopAndSave.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get stopAndSave;

  /// No description provided for @onThisPhone.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get onThisPhone;

  /// No description provided for @noLocalRides.
  ///
  /// In en, this message translates to:
  /// **'No activities recorded on this phone yet.'**
  String get noLocalRides;

  /// No description provided for @recorderBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep recording with the screen off'**
  String get recorderBatteryTitle;

  /// No description provided for @recorderBatteryBody.
  ///
  /// In en, this message translates to:
  /// **'Your phone may stop the GPS when the screen goes off, and the activity loses part of its route. In the settings, open Battery and choose Unrestricted.'**
  String get recorderBatteryBody;

  /// No description provided for @recorderBatteryOpen.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get recorderBatteryOpen;

  /// No description provided for @uploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get uploaded;

  /// No description provided for @serverReading.
  ///
  /// In en, this message translates to:
  /// **'Server is reading it…'**
  String get serverReading;

  /// No description provided for @waitingToUpload.
  ///
  /// In en, this message translates to:
  /// **'Waiting to upload'**
  String get waitingToUpload;

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed'**
  String get uploadFailed;

  /// No description provided for @readyToUpload.
  ///
  /// In en, this message translates to:
  /// **'Ready to upload'**
  String get readyToUpload;

  /// No description provided for @recordingOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Recording on this phone'**
  String get recordingOnPhone;

  /// No description provided for @interrupted.
  ///
  /// In en, this message translates to:
  /// **'Interrupted'**
  String get interrupted;

  /// No description provided for @couldNotBeSaved.
  ///
  /// In en, this message translates to:
  /// **'Could not be saved'**
  String get couldNotBeSaved;

  /// No description provided for @interruptedHelp.
  ///
  /// In en, this message translates to:
  /// **'The recording stopped unexpectedly. Finish it to keep the activity.'**
  String get interruptedHelp;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @errorStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorStateTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @deleteFromPhone.
  ///
  /// In en, this message translates to:
  /// **'Delete this activity from the phone'**
  String get deleteFromPhone;

  /// No description provided for @deleteLocalRideTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this activity from the phone?'**
  String get deleteLocalRideTitle;

  /// No description provided for @deleteLocalRideBodyUploaded.
  ///
  /// In en, this message translates to:
  /// **'The activity is already on the server. Only the copy on this phone is removed.'**
  String get deleteLocalRideBodyUploaded;

  /// No description provided for @deleteLocalRideBodyNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'This activity has not been uploaded. If you delete it from the phone it is lost for good.'**
  String get deleteLocalRideBodyNotUploaded;

  /// No description provided for @pairStrapTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair a heart-rate strap'**
  String get pairStrapTitle;

  /// No description provided for @pairStrapHelp.
  ///
  /// In en, this message translates to:
  /// **'Wear the strap so it wakes up, then pick it below. It is remembered for your next activities.'**
  String get pairStrapHelp;

  /// No description provided for @searchingStraps.
  ///
  /// In en, this message translates to:
  /// **'Searching for straps…'**
  String get searchingStraps;

  /// No description provided for @noStraps.
  ///
  /// In en, this message translates to:
  /// **'No straps found. Make sure the strap is worn and Bluetooth is on.'**
  String get noStraps;

  /// No description provided for @searchAgain.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get searchAgain;

  /// No description provided for @sensorSignalStrength.
  ///
  /// In en, this message translates to:
  /// **'{rssi} dBm'**
  String sensorSignalStrength(int rssi);

  /// No description provided for @recorderPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow precise location, and notifications if asked, so the activity can keep recording.'**
  String get recorderPermission;

  /// No description provided for @recorderGpsOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on location (GPS) to record an activity.'**
  String get recorderGpsOff;

  /// No description provided for @recorderLocationFailed.
  ///
  /// In en, this message translates to:
  /// **'The phone could not start location updates.'**
  String get recorderLocationFailed;

  /// No description provided for @recorderUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Recording is only available on the phone.'**
  String get recorderUnsupported;

  /// No description provided for @recorderTooShort.
  ///
  /// In en, this message translates to:
  /// **'The activity was too short to save.'**
  String get recorderTooShort;

  /// No description provided for @recorderFitFailed.
  ///
  /// In en, this message translates to:
  /// **'The activity could not be saved.'**
  String get recorderFitFailed;

  /// No description provided for @recorderStillRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop the activity before finishing it.'**
  String get recorderStillRecording;

  /// No description provided for @recorderRideNotFound.
  ///
  /// In en, this message translates to:
  /// **'That activity is no longer on this phone.'**
  String get recorderRideNotFound;

  /// No description provided for @recorderBluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on Bluetooth to use a heart-rate strap.'**
  String get recorderBluetoothOff;

  /// No description provided for @recorderBluetoothDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow nearby devices so the app can find your heart-rate strap.'**
  String get recorderBluetoothDenied;

  /// No description provided for @recorderSensorNotFound.
  ///
  /// In en, this message translates to:
  /// **'That strap is no longer nearby.'**
  String get recorderSensorNotFound;

  /// No description provided for @recorderFailed.
  ///
  /// In en, this message translates to:
  /// **'The recorder could not do that. Try again.'**
  String get recorderFailed;

  /// No description provided for @recorderUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Could not read the recorder.'**
  String get recorderUnreadable;

  /// No description provided for @uploadNoFile.
  ///
  /// In en, this message translates to:
  /// **'The FIT file is missing on this phone.'**
  String get uploadNoFile;

  /// No description provided for @uploadOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Try again.'**
  String get uploadOffline;

  /// No description provided for @uploadSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to upload.'**
  String get uploadSignIn;

  /// No description provided for @uploadTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to read the activity.'**
  String get uploadTimeout;

  /// No description provided for @uploadServerFailed.
  ///
  /// In en, this message translates to:
  /// **'The server could not read this activity.'**
  String get uploadServerFailed;

  /// No description provided for @uploadHttpRefused.
  ///
  /// In en, this message translates to:
  /// **'The server refused the upload ({code}).'**
  String uploadHttpRefused(String code);

  /// No description provided for @uploadFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Upload failed. Try again.'**
  String get uploadFailedGeneric;

  /// No description provided for @readiness.
  ///
  /// In en, this message translates to:
  /// **'Readiness'**
  String get readiness;

  /// No description provided for @readinessHard.
  ///
  /// In en, this message translates to:
  /// **'Ready for a hard activity'**
  String get readinessHard;

  /// No description provided for @readinessNormal.
  ///
  /// In en, this message translates to:
  /// **'Train normally'**
  String get readinessNormal;

  /// No description provided for @readinessEasy.
  ///
  /// In en, this message translates to:
  /// **'Take it easy'**
  String get readinessEasy;

  /// No description provided for @readinessRest.
  ///
  /// In en, this message translates to:
  /// **'Rest today'**
  String get readinessRest;

  /// No description provided for @readinessAdviceHard.
  ///
  /// In en, this message translates to:
  /// **'Your form is good. A hard session fits today.'**
  String get readinessAdviceHard;

  /// No description provided for @readinessAdviceNormal.
  ///
  /// In en, this message translates to:
  /// **'A normal session is fine; keep the hardest intervals for a fresher day.'**
  String get readinessAdviceNormal;

  /// No description provided for @readinessAdviceEasy.
  ///
  /// In en, this message translates to:
  /// **'Keep it easy: endurance pace, no hard efforts.'**
  String get readinessAdviceEasy;

  /// No description provided for @readinessAdviceRest.
  ///
  /// In en, this message translates to:
  /// **'Rest or move very easily. You are carrying a lot of fatigue.'**
  String get readinessAdviceRest;

  /// No description provided for @readinessNoData.
  ///
  /// In en, this message translates to:
  /// **'Record an activity to see readiness.'**
  String get readinessNoData;

  /// No description provided for @readinessLoadOnly.
  ///
  /// In en, this message translates to:
  /// **'Add a daily check-in to include how you feel.'**
  String get readinessLoadOnly;

  /// No description provided for @readinessWhyScore.
  ///
  /// In en, this message translates to:
  /// **'Why {score}'**
  String readinessWhyScore(Object score);

  /// No description provided for @readinessNotMedical.
  ///
  /// In en, this message translates to:
  /// **'A guide for training, not a medical measure.'**
  String get readinessNotMedical;

  /// No description provided for @readinessFactorForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get readinessFactorForm;

  /// No description provided for @readinessFactorRamp.
  ///
  /// In en, this message translates to:
  /// **'7-day ramp'**
  String get readinessFactorRamp;

  /// No description provided for @readinessFactorRecentLoad.
  ///
  /// In en, this message translates to:
  /// **'Effort score, last 2 days'**
  String get readinessFactorRecentLoad;

  /// No description provided for @readinessFactorWellbeing.
  ///
  /// In en, this message translates to:
  /// **'How you feel'**
  String get readinessFactorWellbeing;

  /// No description provided for @readinessFactorRpe.
  ///
  /// In en, this message translates to:
  /// **'Last activity RPE'**
  String get readinessFactorRpe;

  /// No description provided for @wellbeing.
  ///
  /// In en, this message translates to:
  /// **'Wellbeing'**
  String get wellbeing;

  /// No description provided for @wellbeingConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Wellbeing check-ins'**
  String get wellbeingConsentTitle;

  /// No description provided for @wellbeingConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Track sleep, energy and soreness in 10 seconds a day. Only you see your notes; coaches you share with see scores, never notes. A guide for riding, not a medical measure.'**
  String get wellbeingConsentBody;

  /// No description provided for @wellbeingConsentAction.
  ///
  /// In en, this message translates to:
  /// **'Agree and enable check-ins'**
  String get wellbeingConsentAction;

  /// No description provided for @wellbeingWithdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw and delete your wellbeing answers?'**
  String get wellbeingWithdrawTitle;

  /// No description provided for @wellbeingWithdrawBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes every check-in, effort score and activity note, and your coaches stop seeing them. It cannot be undone, so download your data first if you want to keep it. You can agree again at any time.'**
  String get wellbeingWithdrawBody;

  /// No description provided for @wellbeingWithdrawConsent.
  ///
  /// In en, this message translates to:
  /// **'Withdraw and delete'**
  String get wellbeingWithdrawConsent;

  /// No description provided for @wellbeingToday.
  ///
  /// In en, this message translates to:
  /// **'How do you feel today?'**
  String get wellbeingToday;

  /// No description provided for @wellbeingSaved.
  ///
  /// In en, this message translates to:
  /// **'Today\'s check-in'**
  String get wellbeingSaved;

  /// No description provided for @wellbeingEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit today'**
  String get wellbeingEdit;

  /// No description provided for @wellbeingSave.
  ///
  /// In en, this message translates to:
  /// **'Save check-in'**
  String get wellbeingSave;

  /// No description provided for @wellbeingFatigue.
  ///
  /// In en, this message translates to:
  /// **'Fatigue'**
  String get wellbeingFatigue;

  /// No description provided for @wellbeingSoreness.
  ///
  /// In en, this message translates to:
  /// **'Soreness'**
  String get wellbeingSoreness;

  /// No description provided for @wellbeingMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get wellbeingMood;

  /// No description provided for @wellbeingStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get wellbeingStress;

  /// No description provided for @wellbeingMotivation.
  ///
  /// In en, this message translates to:
  /// **'Motivation'**
  String get wellbeingMotivation;

  /// No description provided for @wellbeingSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get wellbeingSleep;

  /// No description provided for @wellbeingHistory14.
  ///
  /// In en, this message translates to:
  /// **'Last 14 days'**
  String get wellbeingHistory14;

  /// No description provided for @wellbeingCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get wellbeingCheckIn;

  /// No description provided for @wellbeingHowYouFeel.
  ///
  /// In en, this message translates to:
  /// **'How you feel'**
  String get wellbeingHowYouFeel;

  /// No description provided for @wellbeingNoToday.
  ///
  /// In en, this message translates to:
  /// **'No check-in today. Your readiness is measured from your activities alone.'**
  String get wellbeingNoToday;

  /// No description provided for @wellbeingRpe.
  ///
  /// In en, this message translates to:
  /// **'How hard was it?'**
  String get wellbeingRpe;

  /// No description provided for @wellbeingRpeHint.
  ///
  /// In en, this message translates to:
  /// **'1 easy, 10 maximal'**
  String get wellbeingRpeHint;

  /// No description provided for @wellbeingNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get wellbeingNotes;

  /// No description provided for @wellbeingRpeSaved.
  ///
  /// In en, this message translates to:
  /// **'RPE {rpe}/10'**
  String wellbeingRpeSaved(int rpe);

  /// No description provided for @wellbeingRpeDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get wellbeingRpeDelete;

  /// No description provided for @wellbeingConsentNeeded.
  ///
  /// In en, this message translates to:
  /// **'Set up wellbeing in Progress to add how an activity felt.'**
  String get wellbeingConsentNeeded;

  /// No description provided for @shareWellbeing.
  ///
  /// In en, this message translates to:
  /// **'Wellbeing'**
  String get shareWellbeing;

  /// No description provided for @shareWellbeingHelper.
  ///
  /// In en, this message translates to:
  /// **'Check-in scores and activity RPE; notes stay private.'**
  String get shareWellbeingHelper;

  /// No description provided for @shareRidesHelper.
  ///
  /// In en, this message translates to:
  /// **'Your activities and the training built from them.'**
  String get shareRidesHelper;

  /// No description provided for @sharesWellbeing.
  ///
  /// In en, this message translates to:
  /// **'Wellbeing'**
  String get sharesWellbeing;

  /// No description provided for @powerCurve.
  ///
  /// In en, this message translates to:
  /// **'Power curve'**
  String get powerCurve;

  /// No description provided for @powerCurveEmpty.
  ///
  /// In en, this message translates to:
  /// **'Record activities with a power meter to see your curve.'**
  String get powerCurveEmpty;

  /// No description provided for @powerBestEfforts.
  ///
  /// In en, this message translates to:
  /// **'Best efforts'**
  String get powerBestEfforts;

  /// No description provided for @powerFigurePeak5.
  ///
  /// In en, this message translates to:
  /// **'Peak 5 s'**
  String get powerFigurePeak5;

  /// No description provided for @powerFigureVo2Max.
  ///
  /// In en, this message translates to:
  /// **'VO2max'**
  String get powerFigureVo2Max;

  /// No description provided for @powerFigureCp.
  ///
  /// In en, this message translates to:
  /// **'CP'**
  String get powerFigureCp;

  /// No description provided for @powerViewTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get powerViewTable;

  /// No description provided for @powerViewChart.
  ///
  /// In en, this message translates to:
  /// **'Chart'**
  String get powerViewChart;

  /// No description provided for @powerProfile.
  ///
  /// In en, this message translates to:
  /// **'Power profile'**
  String get powerProfile;

  /// No description provided for @powerCurveSentence.
  ///
  /// In en, this message translates to:
  /// **'Your best power for every duration in the last {days} days.'**
  String powerCurveSentence(Object days);

  /// No description provided for @bestEffortsDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get bestEffortsDuration;

  /// No description provided for @bestEffortsPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get bestEffortsPower;

  /// No description provided for @bestEffortsWPerKg.
  ///
  /// In en, this message translates to:
  /// **'W/kg'**
  String get bestEffortsWPerKg;

  /// No description provided for @criticalPowerExplain.
  ///
  /// In en, this message translates to:
  /// **'The power you can hold for a long time, and the reserve above it for short attacks.'**
  String get criticalPowerExplain;

  /// No description provided for @criticalPowerTitle.
  ///
  /// In en, this message translates to:
  /// **'Critical power'**
  String get criticalPowerTitle;

  /// No description provided for @criticalPowerPeak.
  ///
  /// In en, this message translates to:
  /// **'Peak {peak} W'**
  String criticalPowerPeak(Object peak);

  /// No description provided for @ftpValue.
  ///
  /// In en, this message translates to:
  /// **'FTP {watts} W'**
  String ftpValue(Object watts);

  /// No description provided for @ftpCurrent.
  ///
  /// In en, this message translates to:
  /// **'FTP'**
  String get ftpCurrent;

  /// No description provided for @ftpUse.
  ///
  /// In en, this message translates to:
  /// **'Use {watts} W'**
  String ftpUse(int watts);

  /// No description provided for @ftpSourceManual.
  ///
  /// In en, this message translates to:
  /// **'Set by you on {date}'**
  String ftpSourceManual(String date);

  /// No description provided for @ftpSourceEstimate.
  ///
  /// In en, this message translates to:
  /// **'From your estimate, adopted on {date}'**
  String ftpSourceEstimate(String date);

  /// No description provided for @ftpSourceTest.
  ///
  /// In en, this message translates to:
  /// **'From your activity on {date}'**
  String ftpSourceTest(String date);

  /// No description provided for @ftpSourceEarlier.
  ///
  /// In en, this message translates to:
  /// **'Set before {date}'**
  String ftpSourceEarlier(String date);

  /// No description provided for @ftpHistory.
  ///
  /// In en, this message translates to:
  /// **'FTP history'**
  String get ftpHistory;

  /// No description provided for @ftpHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your FTP has been set once, so there is nothing to compare it with yet.'**
  String get ftpHistoryEmpty;

  /// No description provided for @ftpYouTypedIt.
  ///
  /// In en, this message translates to:
  /// **'You typed it'**
  String get ftpYouTypedIt;

  /// No description provided for @ftpFromTheEstimate.
  ///
  /// In en, this message translates to:
  /// **'From the estimate'**
  String get ftpFromTheEstimate;

  /// No description provided for @ftpFromYourRide.
  ///
  /// In en, this message translates to:
  /// **'From your activity'**
  String get ftpFromYourRide;

  /// No description provided for @ftpBeforeHistory.
  ///
  /// In en, this message translates to:
  /// **'Before history was kept'**
  String get ftpBeforeHistory;

  /// No description provided for @ftpSuggestionTitle.
  ///
  /// In en, this message translates to:
  /// **'This activity suggests an FTP of {watts} W'**
  String ftpSuggestionTitle(String watts);

  /// No description provided for @ftpSuggestionMethod20.
  ///
  /// In en, this message translates to:
  /// **'95 % of your best 20 minutes ({effort} W)'**
  String ftpSuggestionMethod20(String effort);

  /// No description provided for @ftpSuggestionMethod30.
  ///
  /// In en, this message translates to:
  /// **'97 % of your best 30 minutes ({effort} W)'**
  String ftpSuggestionMethod30(String effort);

  /// No description provided for @ftpSuggestionMethod60.
  ///
  /// In en, this message translates to:
  /// **'Your best 60 minutes'**
  String get ftpSuggestionMethod60;

  /// No description provided for @ftpSuggestionUse.
  ///
  /// In en, this message translates to:
  /// **'Use {watts} W'**
  String ftpSuggestionUse(String watts);

  /// No description provided for @ftpSuggestionDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get ftpSuggestionDismiss;

  /// No description provided for @notificationFtpSuggested.
  ///
  /// In en, this message translates to:
  /// **'An activity suggests an FTP of {record}.'**
  String notificationFtpSuggested(String record);

  /// No description provided for @notificationHeartRateMaxMeasured.
  ///
  /// In en, this message translates to:
  /// **'Your maximum heart rate is now {bpm} bpm, measured on an activity.'**
  String notificationHeartRateMaxMeasured(int bpm);

  /// No description provided for @notificationHeartRateThresholdMeasured.
  ///
  /// In en, this message translates to:
  /// **'Your threshold heart rate is now {bpm} bpm, measured on an activity.'**
  String notificationHeartRateThresholdMeasured(int bpm);

  /// No description provided for @notificationHeartRateMaxSuggested.
  ///
  /// In en, this message translates to:
  /// **'An activity suggests a maximum heart rate of {bpm} bpm.'**
  String notificationHeartRateMaxSuggested(int bpm);

  /// No description provided for @notificationHeartRateThresholdSuggested.
  ///
  /// In en, this message translates to:
  /// **'An activity suggests a threshold heart rate of {bpm} bpm.'**
  String notificationHeartRateThresholdSuggested(int bpm);

  /// No description provided for @vo2MaxEstimate.
  ///
  /// In en, this message translates to:
  /// **'VO2max estimate'**
  String get vo2MaxEstimate;

  /// No description provided for @vo2MaxNeedsWeight.
  ///
  /// In en, this message translates to:
  /// **'Set your weight to estimate VO2max.'**
  String get vo2MaxNeedsWeight;

  /// No description provided for @vo2MaxNeedsEffort.
  ///
  /// In en, this message translates to:
  /// **'A 5-minute effort is needed to estimate VO2max.'**
  String get vo2MaxNeedsEffort;

  /// No description provided for @ftpEstimateSource20.
  ///
  /// In en, this message translates to:
  /// **'95 % of your best 20 minutes, on {date}'**
  String ftpEstimateSource20(String date);

  /// No description provided for @ftpEstimateSource8.
  ///
  /// In en, this message translates to:
  /// **'90 % of your best 8 minutes, on {date}'**
  String ftpEstimateSource8(String date);

  /// No description provided for @vo2MaxSource.
  ///
  /// In en, this message translates to:
  /// **'From your best 5 minutes on {date} and your weight'**
  String vo2MaxSource(String date);

  /// No description provided for @coachWellbeing.
  ///
  /// In en, this message translates to:
  /// **'Wellbeing'**
  String get coachWellbeing;

  /// No description provided for @coachWellbeingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Wellbeing was shared, but there are no check-ins yet.'**
  String get coachWellbeingEmpty;

  /// No description provided for @coachWellbeingNoNotes.
  ///
  /// In en, this message translates to:
  /// **'Scores and RPE only. Notes stay private.'**
  String get coachWellbeingNoNotes;

  /// No description provided for @coachPowerCurve.
  ///
  /// In en, this message translates to:
  /// **'Power curve'**
  String get coachPowerCurve;

  /// No description provided for @criticalPowerSource.
  ///
  /// In en, this message translates to:
  /// **'Fitted from your best {durations} in this range'**
  String criticalPowerSource(String durations);

  /// No description provided for @criticalPowerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not enough hard efforts of 2 to 20 minutes in this range to work out critical power.'**
  String get criticalPowerUnavailable;

  /// No description provided for @criticalPowerFitHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use the fit: {cp} W · {wPrime} kJ'**
  String criticalPowerFitHint(String cp, String wPrime);

  /// No description provided for @criticalPowerNoFit.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use the fit. There is none yet.'**
  String get criticalPowerNoFit;

  /// No description provided for @criticalPowerSetByRider.
  ///
  /// In en, this message translates to:
  /// **'Set by the rider on {date}'**
  String criticalPowerSetByRider(String date);

  /// No description provided for @criticalPowerSetByYou.
  ///
  /// In en, this message translates to:
  /// **'Set by you on {date}'**
  String criticalPowerSetByYou(String date);

  /// No description provided for @criticalPowerWPrime.
  ///
  /// In en, this message translates to:
  /// **'W′ {wPrime} kJ'**
  String criticalPowerWPrime(String wPrime);

  /// No description provided for @errorCriticalPower.
  ///
  /// In en, this message translates to:
  /// **'Critical power is 50 to 600 W.'**
  String get errorCriticalPower;

  /// No description provided for @errorWPrime.
  ///
  /// In en, this message translates to:
  /// **'W′ is 3 to 50 kJ.'**
  String get errorWPrime;

  /// No description provided for @wPrimeRanOutOwn.
  ///
  /// In en, this message translates to:
  /// **'This activity was harder than the reserve you set above critical power (W′ {wPrime} kJ), so your real reserve is probably bigger.'**
  String wPrimeRanOutOwn(String wPrime);

  /// No description provided for @criticalPowerMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String criticalPowerMinutes(int minutes);

  /// No description provided for @criticalPowerSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds'**
  String criticalPowerSeconds(int seconds);

  /// No description provided for @criticalPowerDurationList.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String criticalPowerDurationList(String first, String last);

  /// No description provided for @rideFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get rideFilterAll;

  /// No description provided for @rideFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get rideFilterTitle;

  /// No description provided for @rideFilterSearch.
  ///
  /// In en, this message translates to:
  /// **'Search activities'**
  String get rideFilterSearch;

  /// No description provided for @rideFilterSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search titles and descriptions'**
  String get rideFilterSearchHint;

  /// No description provided for @rideFilterClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get rideFilterClearSearch;

  /// No description provided for @rideFilterDatesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Choose dates'**
  String get rideFilterDatesTooltip;

  /// No description provided for @rideFilterType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get rideFilterType;

  /// No description provided for @uploadRideShort.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get uploadRideShort;

  /// No description provided for @uploadBrowseTitle.
  ///
  /// In en, this message translates to:
  /// **'Drop files or folder here'**
  String get uploadBrowseTitle;

  /// No description provided for @uploadBrowseHint.
  ///
  /// In en, this message translates to:
  /// **'or click to browse · .fit, .gpx, .tcx, .gz'**
  String get uploadBrowseHint;

  /// No description provided for @uploadBrowseHintTouch.
  ///
  /// In en, this message translates to:
  /// **'or tap to browse · .fit, .gpx, .tcx, .gz'**
  String get uploadBrowseHintTouch;

  /// No description provided for @rideFactTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get rideFactTime;

  /// No description provided for @rideFactClimb.
  ///
  /// In en, this message translates to:
  /// **'Climb'**
  String get rideFactClimb;

  /// No description provided for @rideFactPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get rideFactPower;

  /// No description provided for @rideFactAvgSpeed.
  ///
  /// In en, this message translates to:
  /// **'Avg speed'**
  String get rideFactAvgSpeed;

  /// No description provided for @rideFactAvgPower.
  ///
  /// In en, this message translates to:
  /// **'Avg power'**
  String get rideFactAvgPower;

  /// No description provided for @rideFactAvgHr.
  ///
  /// In en, this message translates to:
  /// **'Avg HR'**
  String get rideFactAvgHr;

  /// No description provided for @rideFactAvgCadence.
  ///
  /// In en, this message translates to:
  /// **'Avg cadence'**
  String get rideFactAvgCadence;

  /// No description provided for @rideFilterRemoveDates.
  ///
  /// In en, this message translates to:
  /// **'Remove the date filter'**
  String get rideFilterRemoveDates;

  /// No description provided for @rideFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get rideFilterClear;

  /// No description provided for @noRidesMatch.
  ///
  /// In en, this message translates to:
  /// **'No activities match.'**
  String get noRidesMatch;

  /// No description provided for @rideDateRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String rideDateRange(String from, String to);

  /// No description provided for @rideDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'{period, select, morning{Morning} afternoon{Afternoon} evening{Evening} other{Night}} {kind, select, commute{commute} virtual{virtual activity} indoor{indoor activity} road{road activity} gravel{gravel activity} mountain{mountain bike activity} track{track activity} ebike{e-bike activity} other{activity}}'**
  String rideDefaultTitle(String period, String kind);

  /// No description provided for @rideTextEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit title and description'**
  String get rideTextEdit;

  /// No description provided for @rideDownloadOriginal.
  ///
  /// In en, this message translates to:
  /// **'Download original file'**
  String get rideDownloadOriginal;

  /// No description provided for @rideDownloadFit.
  ///
  /// In en, this message translates to:
  /// **'Download as FIT'**
  String get rideDownloadFit;

  /// No description provided for @rideTextSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Name this activity'**
  String get rideTextSheetTitle;

  /// No description provided for @rideTextHelp.
  ///
  /// In en, this message translates to:
  /// **'Your own words. Coaches you share activities with can read them.'**
  String get rideTextHelp;

  /// No description provided for @rideTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get rideTextTitle;

  /// No description provided for @rideTextTitleHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for a name made from the time and type of activity.'**
  String get rideTextTitleHelper;

  /// No description provided for @rideTextDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get rideTextDescription;

  /// No description provided for @actionSaveRideDetails.
  ///
  /// In en, this message translates to:
  /// **'save the title and description'**
  String get actionSaveRideDetails;

  /// No description provided for @rideViewedBy.
  ///
  /// In en, this message translates to:
  /// **'Seen by {name} · {when}'**
  String rideViewedBy(String name, String when);

  /// No description provided for @rideViewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody else has looked at this activity.'**
  String get rideViewsEmpty;

  /// No description provided for @rideTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity details'**
  String get rideTypeTitle;

  /// No description provided for @rideTypeHelp.
  ///
  /// In en, this message translates to:
  /// **'What kind of activity was it? Everything here is optional.'**
  String get rideTypeHelp;

  /// No description provided for @rideTypeDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Surface'**
  String get rideTypeDiscipline;

  /// No description provided for @rideTypeAssist.
  ///
  /// In en, this message translates to:
  /// **'E-bike'**
  String get rideTypeAssist;

  /// No description provided for @rideTypeEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get rideTypeEnvironment;

  /// No description provided for @rideTypeCommute.
  ///
  /// In en, this message translates to:
  /// **'Commute'**
  String get rideTypeCommute;

  /// No description provided for @rideTypeNotSet.
  ///
  /// In en, this message translates to:
  /// **'Set activity details'**
  String get rideTypeNotSet;

  /// No description provided for @rideTypeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit activity details'**
  String get rideTypeEdit;

  /// No description provided for @rideTypeUnset.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get rideTypeUnset;

  /// No description provided for @rideTypeNoAssist.
  ///
  /// In en, this message translates to:
  /// **'No e-bike'**
  String get rideTypeNoAssist;

  /// No description provided for @rideTypeOutdoor.
  ///
  /// In en, this message translates to:
  /// **'Outdoor'**
  String get rideTypeOutdoor;

  /// No description provided for @rideTypeIndoor.
  ///
  /// In en, this message translates to:
  /// **'Indoor'**
  String get rideTypeIndoor;

  /// No description provided for @rideTypeVirtual.
  ///
  /// In en, this message translates to:
  /// **'Virtual'**
  String get rideTypeVirtual;

  /// No description provided for @actionChangeRideType.
  ///
  /// In en, this message translates to:
  /// **'change this activity\'s details'**
  String get actionChangeRideType;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @lapsTitle.
  ///
  /// In en, this message translates to:
  /// **'Laps'**
  String get lapsTitle;

  /// No description provided for @lap.
  ///
  /// In en, this message translates to:
  /// **'Lap'**
  String get lap;

  /// No description provided for @recorderRideType.
  ///
  /// In en, this message translates to:
  /// **'Activity type'**
  String get recorderRideType;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @recorderEbike.
  ///
  /// In en, this message translates to:
  /// **'E-bike'**
  String get recorderEbike;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordCaption.
  ///
  /// In en, this message translates to:
  /// **'Password help'**
  String get forgotPasswordCaption;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address for your account. If it can be reset, we will send you a link.'**
  String get forgotPasswordHelp;

  /// No description provided for @forgotPasswordSent.
  ///
  /// In en, this message translates to:
  /// **'If an account matches {email}, a reset link is on the way.'**
  String forgotPasswordSent(String email);

  /// No description provided for @forgotPasswordUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This server is not set up to send email. Ask your club admin to reset your password.'**
  String get forgotPasswordUnavailable;

  /// No description provided for @forgotPasswordTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a few minutes.'**
  String get forgotPasswordTooMany;

  /// No description provided for @forgotPasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the reset. Try again.'**
  String get forgotPasswordFailed;

  /// No description provided for @errorEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get errorEnterEmail;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get sendResetLink;

  /// No description provided for @resetPasswordCaption.
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get resetPasswordCaption;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Set a new password.'**
  String get resetPasswordHelp;

  /// No description provided for @resetPasswordHelpFor.
  ///
  /// In en, this message translates to:
  /// **'Set a new password for {email}.'**
  String resetPasswordHelpFor(String email);

  /// No description provided for @setNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get setNewPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 10 characters for your new password.'**
  String get passwordTooShort;

  /// No description provided for @resetPasswordInvalid.
  ///
  /// In en, this message translates to:
  /// **'This link is not valid or has expired. Ask for a new one.'**
  String get resetPasswordInvalid;

  /// No description provided for @resetPasswordDone.
  ///
  /// In en, this message translates to:
  /// **'Your password is changed. Sign in with the new one.'**
  String get resetPasswordDone;

  /// No description provided for @goToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Go to sign in'**
  String get goToSignIn;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @passwordWrongCurrent.
  ///
  /// In en, this message translates to:
  /// **'The current password is not right.'**
  String get passwordWrongCurrent;

  /// No description provided for @passwordNoPassword.
  ///
  /// In en, this message translates to:
  /// **'This account signs in with single sign-on.'**
  String get passwordNoPassword;

  /// No description provided for @passwordChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change the password. Try again.'**
  String get passwordChangeFailed;

  /// No description provided for @actionChangePassword.
  ///
  /// In en, this message translates to:
  /// **'change your password'**
  String get actionChangePassword;

  /// No description provided for @actionResetPassword.
  ///
  /// In en, this message translates to:
  /// **'reset this password'**
  String get actionResetPassword;

  /// No description provided for @actionResendVerification.
  ///
  /// In en, this message translates to:
  /// **'send the link again'**
  String get actionResendVerification;

  /// No description provided for @actionVerifyEmail.
  ///
  /// In en, this message translates to:
  /// **'confirm this email'**
  String get actionVerifyEmail;

  /// No description provided for @resetPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordLink;

  /// No description provided for @resetPasswordLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Password reset link for {name}'**
  String resetPasswordLinkTitle(String name);

  /// No description provided for @resetPasswordLinkHelp.
  ///
  /// In en, this message translates to:
  /// **'Send this link to the member. It works once and expires in 30 minutes.'**
  String get resetPasswordLinkHelp;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get linkCopied;

  /// No description provided for @actionLoadNearbyClubs.
  ///
  /// In en, this message translates to:
  /// **'find clubs near you'**
  String get actionLoadNearbyClubs;

  /// No description provided for @actionRequestJoinClub.
  ///
  /// In en, this message translates to:
  /// **'ask to join the club'**
  String get actionRequestJoinClub;

  /// No description provided for @actionCancelJoinRequest.
  ///
  /// In en, this message translates to:
  /// **'cancel your request'**
  String get actionCancelJoinRequest;

  /// No description provided for @actionLoadJoinRequests.
  ///
  /// In en, this message translates to:
  /// **'load the join requests'**
  String get actionLoadJoinRequests;

  /// No description provided for @actionApproveJoinRequest.
  ///
  /// In en, this message translates to:
  /// **'approve the request'**
  String get actionApproveJoinRequest;

  /// No description provided for @actionDeclineJoinRequest.
  ///
  /// In en, this message translates to:
  /// **'decline the request'**
  String get actionDeclineJoinRequest;

  /// No description provided for @actionLoadSecurity.
  ///
  /// In en, this message translates to:
  /// **'load your sign-in settings'**
  String get actionLoadSecurity;

  /// No description provided for @actionChangeSecurity.
  ///
  /// In en, this message translates to:
  /// **'change your sign-in settings'**
  String get actionChangeSecurity;

  /// No description provided for @clubLocation.
  ///
  /// In en, this message translates to:
  /// **'Club location'**
  String get clubLocation;

  /// No description provided for @clubLocationHelp.
  ///
  /// In en, this message translates to:
  /// **'Where the club meets. Only used to show the club to riders nearby.'**
  String get clubLocationHelp;

  /// No description provided for @clubLocationNone.
  ///
  /// In en, this message translates to:
  /// **'No location yet'**
  String get clubLocationNone;

  /// No description provided for @clubLocationSet.
  ///
  /// In en, this message translates to:
  /// **'Choose on the map'**
  String get clubLocationSet;

  /// No description provided for @clubLocationChange.
  ///
  /// In en, this message translates to:
  /// **'Change location'**
  String get clubLocationChange;

  /// No description provided for @clubDiscoverable.
  ///
  /// In en, this message translates to:
  /// **'Show this club to riders nearby'**
  String get clubDiscoverable;

  /// No description provided for @clubDiscoverableHelp.
  ///
  /// In en, this message translates to:
  /// **'Riders without a club can find it by distance and ask to join.'**
  String get clubDiscoverableHelp;

  /// No description provided for @locationPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a point'**
  String get locationPickerTitle;

  /// No description provided for @locationPickerHelp.
  ///
  /// In en, this message translates to:
  /// **'Drag the map until the pin is on the place.'**
  String get locationPickerHelp;

  /// No description provided for @locationPickerUse.
  ///
  /// In en, this message translates to:
  /// **'Use this point'**
  String get locationPickerUse;

  /// No description provided for @locationPickerCurrent.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get locationPickerCurrent;

  /// No description provided for @locationCurrentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your device did not share its position.'**
  String get locationCurrentUnavailable;

  /// No description provided for @locationMapFirst.
  ///
  /// In en, this message translates to:
  /// **'Drag the map to the place first.'**
  String get locationMapFirst;

  /// No description provided for @nearbyUseDevice.
  ///
  /// In en, this message translates to:
  /// **'Use my position'**
  String get nearbyUseDevice;

  /// No description provided for @nearbyRadius.
  ///
  /// In en, this message translates to:
  /// **'Within {km} km'**
  String nearbyRadius(int km);

  /// No description provided for @nearbyRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get nearbyRequested;

  /// No description provided for @nearbyCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get nearbyCancel;

  /// No description provided for @nearbyRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask to join {club}'**
  String nearbyRequestTitle(String club);

  /// No description provided for @nearbyRequestNote.
  ///
  /// In en, this message translates to:
  /// **'A word for the owner (optional)'**
  String get nearbyRequestNote;

  /// No description provided for @nearbyRequestSend.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get nearbyRequestSend;

  /// No description provided for @nearbyRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. The owner decides when they can.'**
  String get nearbyRequestSent;

  /// No description provided for @nearbyReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw your request to {club}?'**
  String nearbyReplaceTitle(String club);

  /// No description provided for @nearbyReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'You can have one open request. Asking another club withdraws this one.'**
  String get nearbyReplaceBody;

  /// No description provided for @soloHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Ride at your own pace'**
  String get soloHintTitle;

  /// No description provided for @soloHintBody.
  ///
  /// In en, this message translates to:
  /// **'There are clubs near you when you want one.'**
  String get soloHintBody;

  /// No description provided for @soloHintSee.
  ///
  /// In en, this message translates to:
  /// **'See clubs'**
  String get soloHintSee;

  /// No description provided for @soloHintDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get soloHintDismiss;

  /// No description provided for @joinRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Join requests'**
  String get joinRequestsTitle;

  /// No description provided for @joinRequestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one is waiting to join.'**
  String get joinRequestsEmpty;

  /// No description provided for @joinRequestApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get joinRequestApprove;

  /// No description provided for @joinRequestDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get joinRequestDecline;

  /// No description provided for @joinRequestApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Let {name} in?'**
  String joinRequestApproveTitle(String name);

  /// No description provided for @joinRequestApproveBody.
  ///
  /// In en, this message translates to:
  /// **'They become a rider. Your activities stay yours; sharing is still their choice.'**
  String get joinRequestApproveBody;

  /// No description provided for @joinRequestDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline {name}?'**
  String joinRequestDeclineTitle(String name);

  /// No description provided for @joinRequestDeclineBody.
  ///
  /// In en, this message translates to:
  /// **'They are told, without a reason.'**
  String get joinRequestDeclineBody;

  /// No description provided for @noteQuoted.
  ///
  /// In en, this message translates to:
  /// **'“{note}”'**
  String noteQuoted(String note);

  /// No description provided for @notificationClubJoinRequest.
  ///
  /// In en, this message translates to:
  /// **'{name} asked to join your club.'**
  String notificationClubJoinRequest(String name);

  /// No description provided for @notificationClubJoinApproved.
  ///
  /// In en, this message translates to:
  /// **'{club} accepted you. Welcome!'**
  String notificationClubJoinApproved(String club);

  /// No description provided for @notificationClubJoinDeclined.
  ///
  /// In en, this message translates to:
  /// **'{club} declined your request.'**
  String notificationClubJoinDeclined(String club);

  /// No description provided for @actionLoadTemplates.
  ///
  /// In en, this message translates to:
  /// **'load your build templates'**
  String get actionLoadTemplates;

  /// No description provided for @actionSaveTemplate.
  ///
  /// In en, this message translates to:
  /// **'save the build template'**
  String get actionSaveTemplate;

  /// No description provided for @actionApplyTemplate.
  ///
  /// In en, this message translates to:
  /// **'apply the build template'**
  String get actionApplyTemplate;

  /// No description provided for @saveAsTemplate.
  ///
  /// In en, this message translates to:
  /// **'Save as build template'**
  String get saveAsTemplate;

  /// No description provided for @applyTemplate.
  ///
  /// In en, this message translates to:
  /// **'Apply a build template'**
  String get applyTemplate;

  /// No description provided for @saveTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Save this bike\'s parts as a template'**
  String get saveTemplateTitle;

  /// No description provided for @templateName.
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get templateName;

  /// No description provided for @templateNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Gravel build, 2024'**
  String get templateNameHint;

  /// No description provided for @templateParts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 part} other{{count} parts}}'**
  String templateParts(int count);

  /// No description provided for @noTemplates.
  ///
  /// In en, this message translates to:
  /// **'No build templates yet. Save a bike\'s parts as a template to reuse them.'**
  String get noTemplates;

  /// No description provided for @applyTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply a build template'**
  String get applyTemplateTitle;

  /// No description provided for @templateApplied.
  ///
  /// In en, this message translates to:
  /// **'Build template applied.'**
  String get templateApplied;

  /// No description provided for @errorTemplateName.
  ///
  /// In en, this message translates to:
  /// **'Give the template a name.'**
  String get errorTemplateName;

  /// No description provided for @sharedCatalogue.
  ///
  /// In en, this message translates to:
  /// **'Shared parts catalogue'**
  String get sharedCatalogue;

  /// No description provided for @sharePartsHelp.
  ///
  /// In en, this message translates to:
  /// **'Non-custom parts that the shared catalogue does not list are sent to the publisher. Custom parts stay only on your bike.'**
  String get sharePartsHelp;

  /// No description provided for @catalogueNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'This server has no contribution endpoint configured, so nothing is sent.'**
  String get catalogueNotConfigured;

  /// No description provided for @catalogueNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'The shared catalogue has not been checked yet.'**
  String get catalogueNeverSynced;

  /// No description provided for @catalogueSynced.
  ///
  /// In en, this message translates to:
  /// **'Shared catalogue last checked {date}'**
  String catalogueSynced(String date);

  /// No description provided for @contributionCounts.
  ///
  /// In en, this message translates to:
  /// **'{pending} waiting · {sent} sent · {rejected} rejected · {failed} failed'**
  String contributionCounts(int pending, int sent, int rejected, int failed);

  /// No description provided for @catalogueProblems.
  ///
  /// In en, this message translates to:
  /// **'Parts the shared catalogue did not take'**
  String get catalogueProblems;

  /// No description provided for @contributionRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get contributionRejected;

  /// No description provided for @contributionFailed.
  ///
  /// In en, this message translates to:
  /// **'Gave up'**
  String get contributionFailed;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom part'**
  String get custom;

  /// No description provided for @customPart.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customPart;

  /// No description provided for @customHelper.
  ///
  /// In en, this message translates to:
  /// **'Keep this part out of the shared catalogue; it will not be sent to the publisher.'**
  String get customHelper;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @telemetryHelp.
  ///
  /// In en, this message translates to:
  /// **'Help improve Velomine with anonymous crash reports and performance data. Nothing you record is ever included.'**
  String get telemetryHelp;

  /// No description provided for @telemetryTitle.
  ///
  /// In en, this message translates to:
  /// **'Help improve Velomine'**
  String get telemetryTitle;

  /// No description provided for @crashReports.
  ///
  /// In en, this message translates to:
  /// **'Crash reports'**
  String get crashReports;

  /// No description provided for @crashReportsHelp.
  ///
  /// In en, this message translates to:
  /// **'Stack traces and app version, so a bug can be fixed.'**
  String get crashReportsHelp;

  /// No description provided for @usageData.
  ///
  /// In en, this message translates to:
  /// **'Performance and usage data'**
  String get usageData;

  /// No description provided for @usageDataHelp.
  ///
  /// In en, this message translates to:
  /// **'Slow screens and which features are used, without your activities or health data.'**
  String get usageDataHelp;

  /// No description provided for @telemetryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This server does not collect telemetry.'**
  String get telemetryUnavailable;

  /// No description provided for @telemetrySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get telemetrySaved;

  /// No description provided for @telemetryRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart the app to apply this choice.'**
  String get telemetryRestart;

  /// No description provided for @powerCurveSummary.
  ///
  /// In en, this message translates to:
  /// **'Power curve. Best 5 seconds {p5s} watts, 1 minute {p1m}, 5 minutes {p5m}, 20 minutes {p20m}. Estimated FTP {ftp} watts.'**
  String powerCurveSummary(
    String p5s,
    String p1m,
    String p5m,
    String p20m,
    String ftp,
  );

  /// No description provided for @routeMapSummary.
  ///
  /// In en, this message translates to:
  /// **'Route map. {distance}, with {climb} of climbing.'**
  String routeMapSummary(String distance, String climb);

  /// No description provided for @routeMapDistanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Route map. {distance}.'**
  String routeMapDistanceSummary(String distance);

  /// No description provided for @importFromStrava.
  ///
  /// In en, this message translates to:
  /// **'Import from Strava'**
  String get importFromStrava;

  /// No description provided for @importStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting import…'**
  String get importStarting;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Strava'**
  String get importTitle;

  /// No description provided for @importRunning.
  ///
  /// In en, this message translates to:
  /// **'Reading your archive. This can take a few minutes.'**
  String get importRunning;

  /// No description provided for @importProgressUnit.
  ///
  /// In en, this message translates to:
  /// **'of {total} activities read'**
  String importProgressUnit(Object total);

  /// No description provided for @importFinished.
  ///
  /// In en, this message translates to:
  /// **'Import finished'**
  String get importFinished;

  /// No description provided for @importSummaryImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity imported} other{{count} activities imported}}'**
  String importSummaryImported(int count);

  /// No description provided for @importSummaryDuplicates.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity was already here} other{{count} activities were already here}}'**
  String importSummaryDuplicates(int count);

  /// No description provided for @importSummaryFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file could not be read} other{{count} files could not be read}}'**
  String importSummaryFailed(int count);

  /// No description provided for @importSummarySkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity skipped, not an activity or without a file} other{{count} activities skipped, not activities or without a file}}'**
  String importSummarySkipped(int count);

  /// No description provided for @importBackToRides.
  ///
  /// In en, this message translates to:
  /// **'Back to activities'**
  String get importBackToRides;

  /// No description provided for @importErrorNotStrava.
  ///
  /// In en, this message translates to:
  /// **'This is not a Strava export: it has no activities.csv.'**
  String get importErrorNotStrava;

  /// No description provided for @importErrorMissing.
  ///
  /// In en, this message translates to:
  /// **'The archive is no longer on the server. Choose it again.'**
  String get importErrorMissing;

  /// No description provided for @importErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'The archive could not be read.'**
  String get importErrorUnknown;

  /// No description provided for @actionImportRides.
  ///
  /// In en, this message translates to:
  /// **'import your activities'**
  String get actionImportRides;

  /// No description provided for @actionLoadImport.
  ///
  /// In en, this message translates to:
  /// **'check the import'**
  String get actionLoadImport;

  /// No description provided for @notificationRideImport.
  ///
  /// In en, this message translates to:
  /// **'Your import of {subject} has finished.'**
  String notificationRideImport(String subject);

  /// No description provided for @actionStartClub.
  ///
  /// In en, this message translates to:
  /// **'start the club'**
  String get actionStartClub;

  /// No description provided for @actionSetClubPlan.
  ///
  /// In en, this message translates to:
  /// **'save the club\'s plan'**
  String get actionSetClubPlan;

  /// No description provided for @clubPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get clubPlanTitle;

  /// No description provided for @clubPlanMembers.
  ///
  /// In en, this message translates to:
  /// **'{count} of {limit} members'**
  String clubPlanMembers(int count, int limit);

  /// No description provided for @clubPlanPaidUntil.
  ///
  /// In en, this message translates to:
  /// **'Paid until {date}'**
  String clubPlanPaidUntil(String date);

  /// No description provided for @clubPlanFullNotice.
  ///
  /// In en, this message translates to:
  /// **'The club is full. To take more members, get in touch to move up to a larger size.'**
  String get clubPlanFullNotice;

  /// No description provided for @clubPlanEndedNotice.
  ///
  /// In en, this message translates to:
  /// **'The club\'s plan ended on {date}. Everything keeps working, but new members cannot join until it is renewed. Get in touch to renew it.'**
  String clubPlanEndedNotice(String date);

  /// No description provided for @joinRequestsBlockedFull.
  ///
  /// In en, this message translates to:
  /// **'The club is full, so requests cannot be approved yet. Get in touch to move up to a larger size.'**
  String get joinRequestsBlockedFull;

  /// No description provided for @joinRequestsBlockedEnded.
  ///
  /// In en, this message translates to:
  /// **'The club\'s plan has ended, so requests cannot be approved until it is renewed.'**
  String get joinRequestsBlockedEnded;

  /// No description provided for @notificationClubPlanEnding.
  ///
  /// In en, this message translates to:
  /// **'Your club\'s plan ends on {date}. Get in touch to renew it.'**
  String notificationClubPlanEnding(String date);

  /// No description provided for @notificationClubPlanEnded.
  ///
  /// In en, this message translates to:
  /// **'Your club\'s plan ended after {date}. Members keep everything, but new members cannot join until it is renewed.'**
  String notificationClubPlanEnded(String date);

  /// No description provided for @adminClubCreation.
  ///
  /// In en, this message translates to:
  /// **'Riders can start clubs'**
  String get adminClubCreation;

  /// No description provided for @adminClubCreationHelp.
  ///
  /// In en, this message translates to:
  /// **'A signed-in rider without a club can start one. It begins with room for 25 members and a month to try it.'**
  String get adminClubCreationHelp;

  /// No description provided for @adminClubEditPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get adminClubEditPlan;

  /// No description provided for @adminClubLimit.
  ///
  /// In en, this message translates to:
  /// **'Room for'**
  String get adminClubLimit;

  /// No description provided for @adminClubLimitNone.
  ///
  /// In en, this message translates to:
  /// **'More than 150 members (no limit)'**
  String get adminClubLimitNone;

  /// No description provided for @adminClubLimitOption.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} members'**
  String adminClubLimitOption(int count);

  /// No description provided for @adminClubPaidUntil.
  ///
  /// In en, this message translates to:
  /// **'Paid until'**
  String get adminClubPaidUntil;

  /// No description provided for @adminClubNoDate.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get adminClubNoDate;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @actionLoadServiceLog.
  ///
  /// In en, this message translates to:
  /// **'load the service log'**
  String get actionLoadServiceLog;

  /// No description provided for @actionSaveReminder.
  ///
  /// In en, this message translates to:
  /// **'save the reminder'**
  String get actionSaveReminder;

  /// No description provided for @actionRemoveReminder.
  ///
  /// In en, this message translates to:
  /// **'delete the reminder'**
  String get actionRemoveReminder;

  /// No description provided for @actionCompleteReminder.
  ///
  /// In en, this message translates to:
  /// **'mark the job as done'**
  String get actionCompleteReminder;

  /// No description provided for @actionSaveServiceEntry.
  ///
  /// In en, this message translates to:
  /// **'save the entry'**
  String get actionSaveServiceEntry;

  /// No description provided for @actionRemoveServiceEntry.
  ///
  /// In en, this message translates to:
  /// **'delete the entry'**
  String get actionRemoveServiceEntry;

  /// No description provided for @service.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get service;

  /// No description provided for @serviceRemindersIntro.
  ///
  /// In en, this message translates to:
  /// **'Reminders tell you when a job is due. Pick a common one to start.'**
  String get serviceRemindersIntro;

  /// No description provided for @serviceAddReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get serviceAddReminder;

  /// No description provided for @serviceCommonJobs.
  ///
  /// In en, this message translates to:
  /// **'Common jobs'**
  String get serviceCommonJobs;

  /// No description provided for @reminderStatusOk.
  ///
  /// In en, this message translates to:
  /// **'Fine'**
  String get reminderStatusOk;

  /// No description provided for @reminderStatusSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get reminderStatusSoon;

  /// No description provided for @reminderStatusDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get reminderStatusDue;

  /// No description provided for @reminderStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get reminderStatusPaused;

  /// No description provided for @reminderLastDone.
  ///
  /// In en, this message translates to:
  /// **'Last done {date}'**
  String reminderLastDone(String date);

  /// No description provided for @reminderDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reminderDone;

  /// No description provided for @reminderDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Counting starts again from the day you pick, and the job goes in the service log.'**
  String get reminderDoneBody;

  /// No description provided for @reminderPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get reminderPause;

  /// No description provided for @reminderResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get reminderResume;

  /// No description provided for @reminderFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a reminder'**
  String get reminderFormAddTitle;

  /// No description provided for @reminderFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get reminderFormEditTitle;

  /// No description provided for @reminderName.
  ///
  /// In en, this message translates to:
  /// **'What needs doing?'**
  String get reminderName;

  /// No description provided for @reminderIntervalHelp.
  ///
  /// In en, this message translates to:
  /// **'It is due at the first of these. Leave empty what you do not need.'**
  String get reminderIntervalHelp;

  /// No description provided for @reminderErrorName.
  ///
  /// In en, this message translates to:
  /// **'Give the job a name.'**
  String get reminderErrorName;

  /// No description provided for @reminderErrorInterval.
  ///
  /// In en, this message translates to:
  /// **'Set a distance, hours or months.'**
  String get reminderErrorInterval;

  /// No description provided for @reminderRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this reminder?'**
  String get reminderRemoveTitle;

  /// No description provided for @reminderRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'The service log keeps what you already did.'**
  String get reminderRemoveBody;

  /// No description provided for @jobChainLube.
  ///
  /// In en, this message translates to:
  /// **'Lube the chain'**
  String get jobChainLube;

  /// No description provided for @jobChainWearCheck.
  ///
  /// In en, this message translates to:
  /// **'Check chain wear'**
  String get jobChainWearCheck;

  /// No description provided for @jobSealantTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top up tyre sealant'**
  String get jobSealantTopUp;

  /// No description provided for @jobBrakeBleed.
  ///
  /// In en, this message translates to:
  /// **'Bleed the brakes'**
  String get jobBrakeBleed;

  /// No description provided for @jobForkService.
  ///
  /// In en, this message translates to:
  /// **'Service the fork lowers'**
  String get jobForkService;

  /// No description provided for @jobShockService.
  ///
  /// In en, this message translates to:
  /// **'Service the rear shock'**
  String get jobShockService;

  /// No description provided for @jobBoltCheck.
  ///
  /// In en, this message translates to:
  /// **'Check bolt torque'**
  String get jobBoltCheck;

  /// No description provided for @jobShiftingBattery.
  ///
  /// In en, this message translates to:
  /// **'Charge the electronic shifting'**
  String get jobShiftingBattery;

  /// No description provided for @serviceLog.
  ///
  /// In en, this message translates to:
  /// **'Service log'**
  String get serviceLog;

  /// No description provided for @serviceLogIntro.
  ///
  /// In en, this message translates to:
  /// **'Service history for this bike, logged with its distance.'**
  String get serviceLogIntro;

  /// No description provided for @serviceAddEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get serviceAddEntry;

  /// No description provided for @entryAtDistance.
  ///
  /// In en, this message translates to:
  /// **'at {distance}'**
  String entryAtDistance(String distance);

  /// No description provided for @entryAtHome.
  ///
  /// In en, this message translates to:
  /// **'At home'**
  String get entryAtHome;

  /// No description provided for @entryFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to the service log'**
  String get entryFormAddTitle;

  /// No description provided for @entryFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get entryFormEditTitle;

  /// No description provided for @entryTitleField.
  ///
  /// In en, this message translates to:
  /// **'What was done?'**
  String get entryTitleField;

  /// No description provided for @entryNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get entryNotes;

  /// No description provided for @entryPlace.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get entryPlace;

  /// No description provided for @entryPlaceHelp.
  ///
  /// In en, this message translates to:
  /// **'A shop\'s name. Leave empty if you did it at home.'**
  String get entryPlaceHelp;

  /// No description provided for @entryCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get entryCost;

  /// No description provided for @entryCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get entryCurrency;

  /// No description provided for @entryPart.
  ///
  /// In en, this message translates to:
  /// **'About which part?'**
  String get entryPart;

  /// No description provided for @entryNoPart.
  ///
  /// In en, this message translates to:
  /// **'No particular part'**
  String get entryNoPart;

  /// No description provided for @entryReminder.
  ///
  /// In en, this message translates to:
  /// **'About which reminder?'**
  String get entryReminder;

  /// No description provided for @entryNoReminder.
  ///
  /// In en, this message translates to:
  /// **'No particular reminder'**
  String get entryNoReminder;

  /// No description provided for @entryErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Say what was done.'**
  String get entryErrorTitle;

  /// No description provided for @entryErrorCost.
  ///
  /// In en, this message translates to:
  /// **'Enter the cost as a number, with a three-letter currency like EUR.'**
  String get entryErrorCost;

  /// No description provided for @entryRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get entryRemoveTitle;

  /// No description provided for @entryRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'It is removed from the log. This cannot be undone.'**
  String get entryRemoveBody;

  /// No description provided for @entryRemoveDoneBody.
  ///
  /// In en, this message translates to:
  /// **'It is removed from the log. The reminder keeps counting from the day it was done.'**
  String get entryRemoveDoneBody;

  /// No description provided for @logFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get logFilterLabel;

  /// No description provided for @logFilterAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get logFilterAll;

  /// No description provided for @logFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the log for this part yet.'**
  String get logFilterEmpty;

  /// No description provided for @logShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get logShowMore;

  /// No description provided for @logReplacedPart.
  ///
  /// In en, this message translates to:
  /// **'Replaced {part}'**
  String logReplacedPart(String part);

  /// No description provided for @logReplacedPartWith.
  ///
  /// In en, this message translates to:
  /// **'Replaced {part}: {make}'**
  String logReplacedPartWith(String part, String make);

  /// No description provided for @bikeServiceDue.
  ///
  /// In en, this message translates to:
  /// **'Service due'**
  String get bikeServiceDue;

  /// No description provided for @bikeServiceSoon.
  ///
  /// In en, this message translates to:
  /// **'Service due soon'**
  String get bikeServiceSoon;

  /// No description provided for @notificationReminderSoon.
  ///
  /// In en, this message translates to:
  /// **'Maintenance nearly due: {subject}.'**
  String notificationReminderSoon(String subject);

  /// No description provided for @notificationReminderDue.
  ///
  /// In en, this message translates to:
  /// **'Maintenance due: {subject}.'**
  String notificationReminderDue(String subject);

  /// No description provided for @actionLoadRoutes.
  ///
  /// In en, this message translates to:
  /// **'load the club\'s routes'**
  String get actionLoadRoutes;

  /// No description provided for @actionLoadRoute.
  ///
  /// In en, this message translates to:
  /// **'load this route'**
  String get actionLoadRoute;

  /// No description provided for @actionAddRoute.
  ///
  /// In en, this message translates to:
  /// **'add the route'**
  String get actionAddRoute;

  /// No description provided for @actionSaveRoute.
  ///
  /// In en, this message translates to:
  /// **'save the route'**
  String get actionSaveRoute;

  /// No description provided for @actionDeleteRoute.
  ///
  /// In en, this message translates to:
  /// **'delete the route'**
  String get actionDeleteRoute;

  /// No description provided for @actionLoadClubRides.
  ///
  /// In en, this message translates to:
  /// **'load the club\'s activities'**
  String get actionLoadClubRides;

  /// No description provided for @actionLoadClubRide.
  ///
  /// In en, this message translates to:
  /// **'load this club activity'**
  String get actionLoadClubRide;

  /// No description provided for @actionSaveClubRide.
  ///
  /// In en, this message translates to:
  /// **'save the club activity'**
  String get actionSaveClubRide;

  /// No description provided for @actionCancelClubRide.
  ///
  /// In en, this message translates to:
  /// **'cancel the club activity'**
  String get actionCancelClubRide;

  /// No description provided for @actionJoinClubRide.
  ///
  /// In en, this message translates to:
  /// **'say you are in'**
  String get actionJoinClubRide;

  /// No description provided for @actionLeaveClubRide.
  ///
  /// In en, this message translates to:
  /// **'take your name off'**
  String get actionLeaveClubRide;

  /// No description provided for @actionLoadCalendarFeed.
  ///
  /// In en, this message translates to:
  /// **'load your calendar address'**
  String get actionLoadCalendarFeed;

  /// No description provided for @actionSaveCalendarFeed.
  ///
  /// In en, this message translates to:
  /// **'change your calendar address'**
  String get actionSaveCalendarFeed;

  /// No description provided for @clubRidesTitle.
  ///
  /// In en, this message translates to:
  /// **'Club activities'**
  String get clubRidesTitle;

  /// No description provided for @clubRidesHelp.
  ///
  /// In en, this message translates to:
  /// **'The club\'s next activities, and who is in.'**
  String get clubRidesHelp;

  /// No description provided for @clubRidesSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all activities'**
  String get clubRidesSeeAll;

  /// No description provided for @clubPlanRide.
  ///
  /// In en, this message translates to:
  /// **'Plan a club activity'**
  String get clubPlanRide;

  /// No description provided for @clubPlanShort.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get clubPlanShort;

  /// No description provided for @clubRoutesTitle.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get clubRoutesTitle;

  /// No description provided for @clubRoutesHelp.
  ///
  /// In en, this message translates to:
  /// **'Lines the club shares, each one kept by the member who added it.'**
  String get clubRoutesHelp;

  /// No description provided for @clubRoutesSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all routes'**
  String get clubRoutesSeeAll;

  /// No description provided for @clubAddRoute.
  ///
  /// In en, this message translates to:
  /// **'Add a route'**
  String get clubAddRoute;

  /// No description provided for @clubRoutesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No routes yet. Add one from one of your activities or from a GPX file.'**
  String get clubRoutesEmpty;

  /// No description provided for @routesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All surfaces'**
  String get routesFilterAll;

  /// No description provided for @routesAll.
  ///
  /// In en, this message translates to:
  /// **'All routes'**
  String get routesAll;

  /// No description provided for @routesMine.
  ///
  /// In en, this message translates to:
  /// **'My routes'**
  String get routesMine;

  /// No description provided for @routesShared.
  ///
  /// In en, this message translates to:
  /// **'Shared routes'**
  String get routesShared;

  /// No description provided for @routesSharedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody has shared a route with you yet.'**
  String get routesSharedEmpty;

  /// No description provided for @routeAudienceTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can see it'**
  String get routeAudienceTitle;

  /// No description provided for @routeAudienceOnlyMe.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get routeAudienceOnlyMe;

  /// No description provided for @routeAudienceClub.
  ///
  /// In en, this message translates to:
  /// **'My club'**
  String get routeAudienceClub;

  /// No description provided for @routeAudienceEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get routeAudienceEveryone;

  /// No description provided for @routeAudienceOnlyMeHelp.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this route.'**
  String get routeAudienceOnlyMeHelp;

  /// No description provided for @routeAudienceClubHelp.
  ///
  /// In en, this message translates to:
  /// **'The members of your club can see this route and who added it.'**
  String get routeAudienceClubHelp;

  /// No description provided for @routeAudienceEveryoneHelp.
  ///
  /// In en, this message translates to:
  /// **'Every rider on this server can see this route and who added it.'**
  String get routeAudienceEveryoneHelp;

  /// No description provided for @routeAudienceNoClub.
  ///
  /// In en, this message translates to:
  /// **'Join a club to share a route with it.'**
  String get routeAudienceNoClub;

  /// No description provided for @routesIntentLabel.
  ///
  /// In en, this message translates to:
  /// **'What do you feel like riding?'**
  String get routesIntentLabel;

  /// No description provided for @routesIntentHint.
  ///
  /// In en, this message translates to:
  /// **'For example: a steep climb and I want to sweat'**
  String get routesIntentHint;

  /// No description provided for @routesIntentSend.
  ///
  /// In en, this message translates to:
  /// **'Find routes'**
  String get routesIntentSend;

  /// No description provided for @routesIntentConflict.
  ///
  /// In en, this message translates to:
  /// **'{a} or {b}? They pull in different directions. Tap the one you meant.'**
  String routesIntentConflict(String a, String b);

  /// No description provided for @routesIntentUnusable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t use: {words}'**
  String routesIntentUnusable(String words);

  /// No description provided for @routesIntentWords.
  ///
  /// In en, this message translates to:
  /// **'Matched by words, not by the model.'**
  String get routesIntentWords;

  /// No description provided for @actionReadRouteIntents.
  ///
  /// In en, this message translates to:
  /// **'read what you typed'**
  String get actionReadRouteIntents;

  /// No description provided for @routeIntentEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get routeIntentEasy;

  /// No description provided for @routeIntentHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get routeIntentHard;

  /// No description provided for @routeIntentSteep.
  ///
  /// In en, this message translates to:
  /// **'Steep climbs'**
  String get routeIntentSteep;

  /// No description provided for @routeIntentFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get routeIntentFlat;

  /// No description provided for @routeIntentRolling.
  ///
  /// In en, this message translates to:
  /// **'Rolling'**
  String get routeIntentRolling;

  /// No description provided for @routeIntentShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get routeIntentShort;

  /// No description provided for @routeIntentLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get routeIntentLong;

  /// No description provided for @routeIntentLoop.
  ///
  /// In en, this message translates to:
  /// **'Loop'**
  String get routeIntentLoop;

  /// No description provided for @routeIntentRoad.
  ///
  /// In en, this message translates to:
  /// **'Road'**
  String get routeIntentRoad;

  /// No description provided for @routeIntentGravel.
  ///
  /// In en, this message translates to:
  /// **'Gravel'**
  String get routeIntentGravel;

  /// No description provided for @routesViewMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get routesViewMap;

  /// No description provided for @routesViewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get routesViewList;

  /// No description provided for @routesFilterSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get routesFilterSource;

  /// No description provided for @routesFilterSurface.
  ///
  /// In en, this message translates to:
  /// **'Surface'**
  String get routesFilterSurface;

  /// No description provided for @routesFilterSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get routesFilterSort;

  /// No description provided for @routesSearchMapLabel.
  ///
  /// In en, this message translates to:
  /// **'Map of the routes you can see'**
  String get routesSearchMapLabel;

  /// No description provided for @routesSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No routes start here. Move the map, or loosen the controls.'**
  String get routesSearchEmpty;

  /// No description provided for @routesSearchMore.
  ///
  /// In en, this message translates to:
  /// **'There are more routes here. Zoom in to see them.'**
  String get routesSearchMore;

  /// No description provided for @routesAnyDistance.
  ///
  /// In en, this message translates to:
  /// **'Any distance'**
  String get routesAnyDistance;

  /// No description provided for @routesAnyTime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get routesAnyTime;

  /// No description provided for @routesUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {value}'**
  String routesUpTo(String value);

  /// No description provided for @routesEasyOnly.
  ///
  /// In en, this message translates to:
  /// **'Rideable at my easy effort'**
  String get routesEasyOnly;

  /// No description provided for @routeSearchEstimateYou.
  ///
  /// In en, this message translates to:
  /// **'About {time} for you, at {watts} W.'**
  String routeSearchEstimateYou(String time, int watts);

  /// No description provided for @routeSearchEstimateReference.
  ///
  /// In en, this message translates to:
  /// **'About {time} for a reference rider, at {watts} W. Add your FTP and weight in My Condition for your own.'**
  String routeSearchEstimateReference(String time, int watts);

  /// No description provided for @routeSearchNoEstimate.
  ///
  /// In en, this message translates to:
  /// **'No elevation, so no time estimate.'**
  String get routeSearchNoEstimate;

  /// No description provided for @routesInThisArea.
  ///
  /// In en, this message translates to:
  /// **'In this area'**
  String get routesInThisArea;

  /// No description provided for @routesInView.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 route} other{{count} routes}}'**
  String routesInView(int count);

  /// No description provided for @routeSearchOpen.
  ///
  /// In en, this message translates to:
  /// **'Open route'**
  String get routeSearchOpen;

  /// No description provided for @routeSearchYours.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get routeSearchYours;

  /// No description provided for @routeEasyBadge.
  ///
  /// In en, this message translates to:
  /// **'Easy for you'**
  String get routeEasyBadge;

  /// No description provided for @actionSearchRoutes.
  ///
  /// In en, this message translates to:
  /// **'search for routes'**
  String get actionSearchRoutes;

  /// No description provided for @routeEstimateNote.
  ///
  /// In en, this message translates to:
  /// **'An estimate for a {kg} kg rider at an easy effort, {percent} % of FTP. It is the same for every rider.'**
  String routeEstimateNote(int kg, int percent);

  /// No description provided for @routeEstimateUnknown.
  ///
  /// In en, this message translates to:
  /// **'This line has no elevation, so it has no time estimate.'**
  String get routeEstimateUnknown;

  /// No description provided for @routeEstimatedTime.
  ///
  /// In en, this message translates to:
  /// **'Estimated time'**
  String get routeEstimatedTime;

  /// No description provided for @actionReportRoute.
  ///
  /// In en, this message translates to:
  /// **'send the report'**
  String get actionReportRoute;

  /// No description provided for @actionLoadRouteReports.
  ///
  /// In en, this message translates to:
  /// **'load the reported routes'**
  String get actionLoadRouteReports;

  /// No description provided for @actionModerateRoute.
  ///
  /// In en, this message translates to:
  /// **'change what the route shows'**
  String get actionModerateRoute;

  /// No description provided for @routesReportsMenu.
  ///
  /// In en, this message translates to:
  /// **'Reported routes'**
  String get routesReportsMenu;

  /// No description provided for @routesReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reported routes'**
  String get routesReportsTitle;

  /// No description provided for @routesReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What riders reported, and what you hid. A hidden route stays with its owner.'**
  String get routesReportsSubtitle;

  /// No description provided for @routesReportsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been reported.'**
  String get routesReportsEmpty;

  /// No description provided for @routeReportCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 report} other{{count} reports}}'**
  String routeReportCount(int count);

  /// No description provided for @routeHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get routeHide;

  /// No description provided for @routeShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Show again'**
  String get routeShowAgain;

  /// No description provided for @routeHideEntry.
  ///
  /// In en, this message translates to:
  /// **'Hide from the people it is shared with'**
  String get routeHideEntry;

  /// No description provided for @routeReport.
  ///
  /// In en, this message translates to:
  /// **'Report this route'**
  String get routeReport;

  /// No description provided for @routeReportReason.
  ///
  /// In en, this message translates to:
  /// **'What is wrong with it?'**
  String get routeReportReason;

  /// No description provided for @routeReportHelp.
  ///
  /// In en, this message translates to:
  /// **'Only the admins who look after this route read your words.'**
  String get routeReportHelp;

  /// No description provided for @routeReportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get routeReportSend;

  /// No description provided for @routeHiddenBadge.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get routeHiddenBadge;

  /// No description provided for @routeHiddenByClub.
  ///
  /// In en, this message translates to:
  /// **'A club admin hid this route from your club. It is still yours, and stays hidden until they show it again.'**
  String get routeHiddenByClub;

  /// No description provided for @routeHiddenByServer.
  ///
  /// In en, this message translates to:
  /// **'A server admin hid this route from everyone. It is still yours, and stays hidden until they show it again.'**
  String get routeHiddenByServer;

  /// No description provided for @notificationRouteHidden.
  ///
  /// In en, this message translates to:
  /// **'{route}: an admin hid this route from the people you shared it with. It is still yours.'**
  String notificationRouteHidden(String route);

  /// No description provided for @notificationRouteShown.
  ///
  /// In en, this message translates to:
  /// **'{route}: an admin showed this route again.'**
  String notificationRouteShown(String route);

  /// No description provided for @routesEmptyCta.
  ///
  /// In en, this message translates to:
  /// **'Add the first route'**
  String get routesEmptyCta;

  /// No description provided for @routesSortBest.
  ///
  /// In en, this message translates to:
  /// **'Best match'**
  String get routesSortBest;

  /// No description provided for @routesSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get routesSortNewest;

  /// No description provided for @routesSortShortest.
  ///
  /// In en, this message translates to:
  /// **'Shortest'**
  String get routesSortShortest;

  /// No description provided for @routesSortLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get routesSortLongest;

  /// No description provided for @routeSurfaceRoad.
  ///
  /// In en, this message translates to:
  /// **'Road'**
  String get routeSurfaceRoad;

  /// No description provided for @routeSurfaceGravel.
  ///
  /// In en, this message translates to:
  /// **'Gravel'**
  String get routeSurfaceGravel;

  /// No description provided for @routeSurfaceMountain.
  ///
  /// In en, this message translates to:
  /// **'Mountain'**
  String get routeSurfaceMountain;

  /// No description provided for @routeSurfaceMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get routeSurfaceMixed;

  /// No description provided for @routeAddedBy.
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String routeAddedBy(String name);

  /// No description provided for @routeNotSharedBody.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this route.'**
  String get routeNotSharedBody;

  /// No description provided for @routeOpenGpx.
  ///
  /// In en, this message translates to:
  /// **'Download GPX'**
  String get routeOpenGpx;

  /// No description provided for @routeClubRides.
  ///
  /// In en, this message translates to:
  /// **'Club activities'**
  String get routeClubRides;

  /// No description provided for @routeTheRoute.
  ///
  /// In en, this message translates to:
  /// **'The route'**
  String get routeTheRoute;

  /// No description provided for @routeDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get routeDescription;

  /// No description provided for @routeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit route'**
  String get routeEdit;

  /// No description provided for @routeDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete route?'**
  String get routeDeleteConfirmTitle;

  /// No description provided for @routeDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes {name} from your routes. This cannot be undone. Club activities that planned it keep their own details.'**
  String routeDeleteConfirmBody(String name);

  /// No description provided for @routeOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the member who added this route can change it.'**
  String get routeOwnerOnly;

  /// No description provided for @addRouteTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a route'**
  String get addRouteTitle;

  /// No description provided for @addRouteHelp.
  ///
  /// In en, this message translates to:
  /// **'A route is a line on the map with a name. Nothing about how you rode it is shared.'**
  String get addRouteHelp;

  /// No description provided for @addRouteFromRide.
  ///
  /// In en, this message translates to:
  /// **'From one of my activities'**
  String get addRouteFromRide;

  /// No description provided for @addRouteFromFile.
  ///
  /// In en, this message translates to:
  /// **'From a GPX file'**
  String get addRouteFromFile;

  /// No description provided for @addRouteChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a GPX file'**
  String get addRouteChooseFile;

  /// No description provided for @addRouteNoRides.
  ///
  /// In en, this message translates to:
  /// **'You have no activities with a map yet. Import an activity first, then come back.'**
  String get addRouteNoRides;

  /// No description provided for @addRoutePreview.
  ///
  /// In en, this message translates to:
  /// **'This is the line others will see'**
  String get addRoutePreview;

  /// No description provided for @addRoutePrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your privacy zones and your start and end trimming are already applied.'**
  String get addRoutePrivacyNote;

  /// No description provided for @addRouteDetails.
  ///
  /// In en, this message translates to:
  /// **'Name and details'**
  String get addRouteDetails;

  /// No description provided for @addRouteName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get addRouteName;

  /// No description provided for @addRouteDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get addRouteDescription;

  /// No description provided for @addRouteSurface.
  ///
  /// In en, this message translates to:
  /// **'Surface'**
  String get addRouteSurface;

  /// No description provided for @addRouteSave.
  ///
  /// In en, this message translates to:
  /// **'Add route'**
  String get addRouteSave;

  /// No description provided for @editRouteTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit the route'**
  String get editRouteTitle;

  /// No description provided for @ridesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activities planned yet. A coach can plan the club\'s next activity.'**
  String get ridesEmpty;

  /// No description provided for @ridesUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get ridesUpcoming;

  /// No description provided for @ridesPast.
  ///
  /// In en, this message translates to:
  /// **'Just happened'**
  String get ridesPast;

  /// No description provided for @rideCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get rideCancelled;

  /// No description provided for @rideFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get rideFull;

  /// No description provided for @rideSignedUp.
  ///
  /// In en, this message translates to:
  /// **'You are in'**
  String get rideSignedUp;

  /// No description provided for @rideCountIn.
  ///
  /// In en, this message translates to:
  /// **'{count} in'**
  String rideCountIn(int count);

  /// No description provided for @ridePlacesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} places left'**
  String ridePlacesLeft(int count, int max);

  /// No description provided for @ridePaceEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get ridePaceEasy;

  /// No description provided for @ridePaceSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get ridePaceSteady;

  /// No description provided for @ridePaceFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get ridePaceFast;

  /// No description provided for @rideNoDrop.
  ///
  /// In en, this message translates to:
  /// **'No-drop'**
  String get rideNoDrop;

  /// No description provided for @ridePlannedBy.
  ///
  /// In en, this message translates to:
  /// **'Planned by {name}'**
  String ridePlannedBy(String name);

  /// No description provided for @rideMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get rideMeeting;

  /// No description provided for @rideRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get rideRoute;

  /// No description provided for @rideNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get rideNotes;

  /// No description provided for @rideWhoIsIn.
  ///
  /// In en, this message translates to:
  /// **'Who is in'**
  String get rideWhoIsIn;

  /// No description provided for @rideNobodyIn.
  ///
  /// In en, this message translates to:
  /// **'Nobody is in yet.'**
  String get rideNobodyIn;

  /// No description provided for @rideImIn.
  ///
  /// In en, this message translates to:
  /// **'I\'m in'**
  String get rideImIn;

  /// No description provided for @rideImOut.
  ///
  /// In en, this message translates to:
  /// **'Take me out'**
  String get rideImOut;

  /// No description provided for @rideEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit activity'**
  String get rideEdit;

  /// No description provided for @rideCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel activity'**
  String get rideCancel;

  /// No description provided for @rideCancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this activity?'**
  String get rideCancelConfirmTitle;

  /// No description provided for @rideCancelConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The riders who are in get a notification. The activity stays on the calendar, marked cancelled.'**
  String get rideCancelConfirmBody;

  /// No description provided for @rideCancelledReason.
  ///
  /// In en, this message translates to:
  /// **'This activity is cancelled.'**
  String get rideCancelledReason;

  /// No description provided for @rideFullReason.
  ///
  /// In en, this message translates to:
  /// **'This activity is full.'**
  String get rideFullReason;

  /// No description provided for @rideStartedReason.
  ///
  /// In en, this message translates to:
  /// **'This activity has already started.'**
  String get rideStartedReason;

  /// No description provided for @planRideTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan a club activity'**
  String get planRideTitle;

  /// No description provided for @editRideTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit the activity'**
  String get editRideTitle;

  /// No description provided for @rideFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get rideFormTitle;

  /// No description provided for @rideFormMeetingName.
  ///
  /// In en, this message translates to:
  /// **'Meeting point name'**
  String get rideFormMeetingName;

  /// No description provided for @rideFormPickMeeting.
  ///
  /// In en, this message translates to:
  /// **'Pick the meeting point on the map'**
  String get rideFormPickMeeting;

  /// No description provided for @rideFormPickMeetingShort.
  ///
  /// In en, this message translates to:
  /// **'Pick on the map'**
  String get rideFormPickMeetingShort;

  /// No description provided for @rideFormRoute.
  ///
  /// In en, this message translates to:
  /// **'Route (optional)'**
  String get rideFormRoute;

  /// No description provided for @rideFormNoRoute.
  ///
  /// In en, this message translates to:
  /// **'No route'**
  String get rideFormNoRoute;

  /// No description provided for @rideFormPace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get rideFormPace;

  /// No description provided for @rideFormNoDrop.
  ///
  /// In en, this message translates to:
  /// **'No-drop'**
  String get rideFormNoDrop;

  /// No description provided for @rideFormNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get rideFormNotes;

  /// No description provided for @rideFormMaxRiders.
  ///
  /// In en, this message translates to:
  /// **'Maximum riders (optional)'**
  String get rideFormMaxRiders;

  /// No description provided for @rideFormDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get rideFormDetails;

  /// No description provided for @rideFormSave.
  ///
  /// In en, this message translates to:
  /// **'Save the activity'**
  String get rideFormSave;

  /// No description provided for @rideFormNeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Give the activity a title.'**
  String get rideFormNeedTitle;

  /// No description provided for @rideFormNeedMeeting.
  ///
  /// In en, this message translates to:
  /// **'Name the meeting point.'**
  String get rideFormNeedMeeting;

  /// No description provided for @rideFormNeedPoint.
  ///
  /// In en, this message translates to:
  /// **'Pick the meeting point on the map.'**
  String get rideFormNeedPoint;

  /// No description provided for @rideFormFuture.
  ///
  /// In en, this message translates to:
  /// **'Choose a date and time in the future.'**
  String get rideFormFuture;

  /// No description provided for @rideFormMaxRange.
  ///
  /// In en, this message translates to:
  /// **'The limit is a number from 1 to 500, or leave it empty.'**
  String get rideFormMaxRange;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar subscription'**
  String get calendarTitle;

  /// No description provided for @calendarAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your address'**
  String get calendarAddressTitle;

  /// No description provided for @clubCalendarCaption.
  ///
  /// In en, this message translates to:
  /// **'Club calendar'**
  String get clubCalendarCaption;

  /// No description provided for @calendarHelp.
  ///
  /// In en, this message translates to:
  /// **'Subscribe the calendar on your phone or computer to the club\'s activities. The address is private: whoever has it sees the club\'s activities, never who is in.'**
  String get calendarHelp;

  /// No description provided for @calendarInactive.
  ///
  /// In en, this message translates to:
  /// **'No calendar address yet.'**
  String get calendarInactive;

  /// No description provided for @calendarActive.
  ///
  /// In en, this message translates to:
  /// **'A calendar address is active.'**
  String get calendarActive;

  /// No description provided for @calendarCreate.
  ///
  /// In en, this message translates to:
  /// **'Create the address'**
  String get calendarCreate;

  /// No description provided for @calendarReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace the address'**
  String get calendarReplace;

  /// No description provided for @calendarReplaceConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the calendar address?'**
  String get calendarReplaceConfirmTitle;

  /// No description provided for @calendarReplaceConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The old address stops working at once and your calendar needs the new one.'**
  String get calendarReplaceConfirmBody;

  /// No description provided for @calendarDelete.
  ///
  /// In en, this message translates to:
  /// **'Stop the address'**
  String get calendarDelete;

  /// No description provided for @calendarDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop the calendar address?'**
  String get calendarDeleteConfirmTitle;

  /// No description provided for @calendarDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your calendar stops updating. You can make a new address at any time.'**
  String get calendarDeleteConfirmBody;

  /// No description provided for @calendarCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy the address'**
  String get calendarCopy;

  /// No description provided for @calendarShownOnce.
  ///
  /// In en, this message translates to:
  /// **'Copy it now. The server keeps only a hash, so it cannot show the address again; if you lose it, replace it.'**
  String get calendarShownOnce;

  /// No description provided for @notificationClubRidePlanned.
  ///
  /// In en, this message translates to:
  /// **'{ride}: the club planned an activity.'**
  String notificationClubRidePlanned(String ride);

  /// No description provided for @notificationClubRideChanged.
  ///
  /// In en, this message translates to:
  /// **'{ride}: the time or the meeting point changed.'**
  String notificationClubRideChanged(String ride);

  /// No description provided for @notificationClubRideCancelled.
  ///
  /// In en, this message translates to:
  /// **'{ride}: the activity is cancelled.'**
  String notificationClubRideCancelled(String ride);

  /// No description provided for @notificationPowerRecord.
  ///
  /// In en, this message translates to:
  /// **'Personal best: {record}.'**
  String notificationPowerRecord(String record);

  /// No description provided for @powerRecordAllTime.
  ///
  /// In en, this message translates to:
  /// **'Best {duration} ever: {watts} W'**
  String powerRecordAllTime(String duration, int watts);

  /// No description provided for @powerRecordNinetyDays.
  ///
  /// In en, this message translates to:
  /// **'Best {duration} in 90 days: {watts} W'**
  String powerRecordNinetyDays(String duration, int watts);

  /// No description provided for @recordDurationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String recordDurationSeconds(int seconds);

  /// No description provided for @recordDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String recordDurationMinutes(int minutes);

  /// No description provided for @supporterBecome.
  ///
  /// In en, this message translates to:
  /// **'Become a supporter'**
  String get supporterBecome;

  /// No description provided for @supporterKey.
  ///
  /// In en, this message translates to:
  /// **'Licence key'**
  String get supporterKey;

  /// No description provided for @supporterKeyHelp.
  ///
  /// In en, this message translates to:
  /// **'Paste the key you were sent. It is checked offline, so nobody sees who you are.'**
  String get supporterKeyHelp;

  /// No description provided for @supporterActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get supporterActivate;

  /// No description provided for @supporterKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'That key is not valid. Check that you pasted all of it.'**
  String get supporterKeyInvalid;

  /// No description provided for @supporterAlreadyActivated.
  ///
  /// In en, this message translates to:
  /// **'You already have a supporter licence, or this key was already activated.'**
  String get supporterAlreadyActivated;

  /// No description provided for @supporterClubOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner of the club can activate a club licence.'**
  String get supporterClubOwnerOnly;

  /// No description provided for @supporterUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This server does not accept supporter licences.'**
  String get supporterUnavailable;

  /// No description provided for @supporterThanksName.
  ///
  /// In en, this message translates to:
  /// **'Thank you, {name}.'**
  String supporterThanksName(String name);

  /// No description provided for @supporterBody.
  ///
  /// In en, this message translates to:
  /// **'You just made Velomine a little freer. Nothing changes: everything stays everyone\'s, and your data stays yours.'**
  String get supporterBody;

  /// No description provided for @supporterSerialNumber.
  ///
  /// In en, this message translates to:
  /// **'Supporter no. {serial} · {date}'**
  String supporterSerialNumber(int serial, String date);

  /// No description provided for @supporterReplayLink.
  ///
  /// In en, this message translates to:
  /// **'Play the celebration again'**
  String get supporterReplayLink;

  /// No description provided for @supporterBadgeReplayHint.
  ///
  /// In en, this message translates to:
  /// **'Plays the licence moment again. Three quick taps.'**
  String get supporterBadgeReplayHint;

  /// No description provided for @supporterContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get supporterContinue;

  /// No description provided for @supporter.
  ///
  /// In en, this message translates to:
  /// **'Supporter'**
  String get supporter;

  /// No description provided for @supporterHideBadge.
  ///
  /// In en, this message translates to:
  /// **'Hide supporter badge'**
  String get supporterHideBadge;

  /// No description provided for @supporterHideBadgeHelp.
  ///
  /// In en, this message translates to:
  /// **'The licence still counts. The badge is yours to show or hide.'**
  String get supporterHideBadgeHelp;

  /// No description provided for @actionLoadSupporter.
  ///
  /// In en, this message translates to:
  /// **'load your supporter licence'**
  String get actionLoadSupporter;

  /// No description provided for @actionActivateSupporter.
  ///
  /// In en, this message translates to:
  /// **'activate the licence'**
  String get actionActivateSupporter;

  /// No description provided for @actionSaveSupporter.
  ///
  /// In en, this message translates to:
  /// **'save your supporter badge'**
  String get actionSaveSupporter;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @intensityTitle.
  ///
  /// In en, this message translates to:
  /// **'Easy, moderate, hard'**
  String get intensityTitle;

  /// No description provided for @intensityShares.
  ///
  /// In en, this message translates to:
  /// **'{easy} % easy · {moderate} % moderate · {hard} % hard'**
  String intensityShares(String easy, String moderate, String hard);

  /// No description provided for @intensitySource.
  ///
  /// In en, this message translates to:
  /// **'From power where you have it, otherwise heart rate.'**
  String get intensitySource;

  /// No description provided for @intensityLabelPolarised.
  ///
  /// In en, this message translates to:
  /// **'Polarised: mostly easy, a real share of hard, little in between'**
  String get intensityLabelPolarised;

  /// No description provided for @intensityLabelPyramidal.
  ///
  /// In en, this message translates to:
  /// **'Pyramidal: most easy, less moderate, least hard'**
  String get intensityLabelPyramidal;

  /// No description provided for @intensityLabelThreshold.
  ///
  /// In en, this message translates to:
  /// **'Threshold-heavy: a lot of moderate riding'**
  String get intensityLabelThreshold;

  /// No description provided for @intensityLabelHiit.
  ///
  /// In en, this message translates to:
  /// **'High-intensity heavy: a lot of hard riding'**
  String get intensityLabelHiit;

  /// No description provided for @intensityLabelBase.
  ///
  /// In en, this message translates to:
  /// **'Base: almost all easy riding'**
  String get intensityLabelBase;

  /// No description provided for @intensityLabelMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get intensityLabelMixed;

  /// No description provided for @seriesWPrimeBalance.
  ///
  /// In en, this message translates to:
  /// **'W′ balance'**
  String get seriesWPrimeBalance;

  /// No description provided for @wPrimeRanOut.
  ///
  /// In en, this message translates to:
  /// **'This activity was harder than your estimated reserve above critical power (W′ {wPrime} kJ), so your real reserve is probably bigger.'**
  String wPrimeRanOut(String wPrime);

  /// No description provided for @wPrimeLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest W′ balance {min} kJ of {wPrime} kJ'**
  String wPrimeLowest(String min, String wPrime);

  /// No description provided for @efficiencyFactor.
  ///
  /// In en, this message translates to:
  /// **'Efficiency factor {ef}'**
  String efficiencyFactor(String ef);

  /// No description provided for @decoupling.
  ///
  /// In en, this message translates to:
  /// **'Decoupling {pct} % · {word}'**
  String decoupling(String pct, String word);

  /// No description provided for @decouplingSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady heart rate'**
  String get decouplingSteady;

  /// No description provided for @decouplingDrift.
  ///
  /// In en, this message translates to:
  /// **'Some drift'**
  String get decouplingDrift;

  /// No description provided for @decouplingLargeDrift.
  ///
  /// In en, this message translates to:
  /// **'Large drift'**
  String get decouplingLargeDrift;

  /// No description provided for @decouplingSource.
  ///
  /// In en, this message translates to:
  /// **'From steady pedalling after a 15-minute warm-up'**
  String get decouplingSource;

  /// No description provided for @efficiencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Aerobic efficiency'**
  String get efficiencyTitle;

  /// No description provided for @efficiencyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Appears after a steady activity of about an hour with power and heart rate.'**
  String get efficiencyEmpty;

  /// No description provided for @efficiencyWeekSemantics.
  ///
  /// In en, this message translates to:
  /// **'{date}: efficiency factor {ef} over {count, plural, =1{1 activity} other{{count} activities}}'**
  String efficiencyWeekSemantics(String date, String ef, int count);

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsTitle;

  /// No description provided for @noEvents.
  ///
  /// In en, this message translates to:
  /// **'You don\'t need an event to ride or build your week.'**
  String get noEvents;

  /// No description provided for @eventAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an event'**
  String get eventAdd;

  /// No description provided for @eventChange.
  ///
  /// In en, this message translates to:
  /// **'Change the event'**
  String get eventChange;

  /// No description provided for @eventName.
  ///
  /// In en, this message translates to:
  /// **'Event name'**
  String get eventName;

  /// No description provided for @eventKind.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get eventKind;

  /// No description provided for @eventKindRace.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get eventKindRace;

  /// No description provided for @eventKindSportive.
  ///
  /// In en, this message translates to:
  /// **'Sportive'**
  String get eventKindSportive;

  /// No description provided for @eventKindTour.
  ///
  /// In en, this message translates to:
  /// **'Tour'**
  String get eventKindTour;

  /// No description provided for @eventKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get eventKindOther;

  /// No description provided for @eventDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get eventDistance;

  /// No description provided for @eventClimbing.
  ///
  /// In en, this message translates to:
  /// **'Climbing'**
  String get eventClimbing;

  /// No description provided for @eventNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get eventNotes;

  /// No description provided for @eventToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get eventToday;

  /// No description provided for @eventYourRide.
  ///
  /// In en, this message translates to:
  /// **'Your event: {name}'**
  String eventYourRide(String name);

  /// No description provided for @eventLinkRide.
  ///
  /// In en, this message translates to:
  /// **'Link an activity'**
  String get eventLinkRide;

  /// No description provided for @eventUnlinkRide.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get eventUnlinkRide;

  /// No description provided for @eventNoRidesThatDay.
  ///
  /// In en, this message translates to:
  /// **'No ready activities on that day.'**
  String get eventNoRidesThatDay;

  /// No description provided for @eventDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this event?'**
  String get eventDeleteTitle;

  /// No description provided for @eventDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is removed. The activity it was stays.'**
  String eventDeleteBody(String name);

  /// No description provided for @errorEventName.
  ///
  /// In en, this message translates to:
  /// **'Give the event a name.'**
  String get errorEventName;

  /// No description provided for @actionAddEvent.
  ///
  /// In en, this message translates to:
  /// **'add the event'**
  String get actionAddEvent;

  /// No description provided for @actionSaveEvent.
  ///
  /// In en, this message translates to:
  /// **'save the event'**
  String get actionSaveEvent;

  /// No description provided for @actionDeleteEvent.
  ///
  /// In en, this message translates to:
  /// **'delete the event'**
  String get actionDeleteEvent;

  /// No description provided for @seriesEstimatedPower.
  ///
  /// In en, this message translates to:
  /// **'Estimated watts'**
  String get seriesEstimatedPower;

  /// No description provided for @statEstimatedAveragePower.
  ///
  /// In en, this message translates to:
  /// **'Estimated average power'**
  String get statEstimatedAveragePower;

  /// No description provided for @estimatedPowerSource.
  ///
  /// In en, this message translates to:
  /// **'From your speed, the slope and your weight with the bike. No wind, so it can be far off on the flat.'**
  String get estimatedPowerSource;

  /// No description provided for @bikeWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get bikeWeight;

  /// No description provided for @bikeWeightHelper.
  ///
  /// In en, this message translates to:
  /// **'Used to estimate watts on activities without a power meter.'**
  String get bikeWeightHelper;

  /// No description provided for @errorBikeWeight.
  ///
  /// In en, this message translates to:
  /// **'Enter the bike\'s weight in kilograms: 3 to 40.'**
  String get errorBikeWeight;

  /// No description provided for @profileWeightEstimateHint.
  ///
  /// In en, this message translates to:
  /// **'Add your weight to estimate watts on activities without a power meter.'**
  String get profileWeightEstimateHint;

  /// No description provided for @moreDetailsAll.
  ///
  /// In en, this message translates to:
  /// **'Show all details'**
  String get moreDetailsAll;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @navTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get navTraining;

  /// No description provided for @autoTrainingSentence.
  ///
  /// In en, this message translates to:
  /// **'Velomine plans your week from your activities. It is new:'**
  String get autoTrainingSentence;

  /// No description provided for @autoTrainingFeedback.
  ///
  /// In en, this message translates to:
  /// **'tell us what feels wrong'**
  String get autoTrainingFeedback;

  /// No description provided for @autoTrainingOffBody.
  ///
  /// In en, this message translates to:
  /// **'Your plan for this week and later goes. Your past sessions stay.'**
  String get autoTrainingOffBody;

  /// No description provided for @trainingPlanStarts.
  ///
  /// In en, this message translates to:
  /// **'Your plan starts {day}.'**
  String trainingPlanStarts(String day);

  /// No description provided for @trainingHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Hours a week'**
  String get trainingHoursLabel;

  /// No description provided for @trainingBirthYear.
  ///
  /// In en, this message translates to:
  /// **'Year of birth'**
  String get trainingBirthYear;

  /// No description provided for @errorTrainingDays.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day you can ride.'**
  String get errorTrainingDays;

  /// No description provided for @errorTrainingHours.
  ///
  /// In en, this message translates to:
  /// **'Enter the hours you can ride in a week: 1 to 30.'**
  String get errorTrainingHours;

  /// No description provided for @errorTrainingBirthYear.
  ///
  /// In en, this message translates to:
  /// **'Enter your year of birth.'**
  String get errorTrainingBirthYear;

  /// No description provided for @actionLoadTraining.
  ///
  /// In en, this message translates to:
  /// **'load your training plan'**
  String get actionLoadTraining;

  /// No description provided for @actionSaveTrainingPlan.
  ///
  /// In en, this message translates to:
  /// **'save your setup'**
  String get actionSaveTrainingPlan;

  /// No description provided for @actionTurnOffTraining.
  ///
  /// In en, this message translates to:
  /// **'turn off auto training'**
  String get actionTurnOffTraining;

  /// No description provided for @actionMatchTrainingSession.
  ///
  /// In en, this message translates to:
  /// **'answer the session question'**
  String get actionMatchTrainingSession;

  /// No description provided for @trainingTodayCaption.
  ///
  /// In en, this message translates to:
  /// **'Today · {day}'**
  String trainingTodayCaption(String day);

  /// No description provided for @trainingRestDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get trainingRestDay;

  /// No description provided for @trainingRestDaySentence.
  ///
  /// In en, this message translates to:
  /// **'Nothing today. Rest is part of the plan.'**
  String get trainingRestDaySentence;

  /// No description provided for @trainingStatePlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get trainingStatePlanned;

  /// No description provided for @trainingStateDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get trainingStateDone;

  /// No description provided for @trainingStateDoneScore.
  ///
  /// In en, this message translates to:
  /// **'Done · {score}'**
  String trainingStateDoneScore(int score);

  /// No description provided for @trainingStateEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy instead'**
  String get trainingStateEasy;

  /// No description provided for @trainingStateMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved'**
  String get trainingStateMoved;

  /// No description provided for @trainingStateMovedFrom.
  ///
  /// In en, this message translates to:
  /// **'Moved from {day}'**
  String trainingStateMovedFrom(String day);

  /// No description provided for @trainingStateSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get trainingStateSkipped;

  /// No description provided for @trainingStateMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get trainingStateMissed;

  /// No description provided for @trainingFeel.
  ///
  /// In en, this message translates to:
  /// **'feel {range}'**
  String trainingFeel(String range);

  /// No description provided for @trainingEstimated.
  ///
  /// In en, this message translates to:
  /// **'estimated'**
  String get trainingEstimated;

  /// No description provided for @trainingSessionMissing.
  ///
  /// In en, this message translates to:
  /// **'This session is not in this week\'s plan.'**
  String get trainingSessionMissing;

  /// No description provided for @trainingQuestionTitle.
  ///
  /// In en, this message translates to:
  /// **'Was this your {day} {name}?'**
  String trainingQuestionTitle(String day, String name);

  /// No description provided for @trainingQuestionYesterday.
  ///
  /// In en, this message translates to:
  /// **'This activity looks like the session planned for yesterday.'**
  String get trainingQuestionYesterday;

  /// No description provided for @trainingQuestionTomorrow.
  ///
  /// In en, this message translates to:
  /// **'This activity looks like the session planned for tomorrow.'**
  String get trainingQuestionTomorrow;

  /// No description provided for @trainingLinkedTitle.
  ///
  /// In en, this message translates to:
  /// **'This was your {day} {name}.'**
  String trainingLinkedTitle(String day, String name);

  /// No description provided for @trainingNotThisSession.
  ///
  /// In en, this message translates to:
  /// **'Not this session'**
  String get trainingNotThisSession;

  /// No description provided for @actionMakeTrainingEasy.
  ///
  /// In en, this message translates to:
  /// **'make today easy'**
  String get actionMakeTrainingEasy;

  /// No description provided for @actionBackToTrainingPlan.
  ///
  /// In en, this message translates to:
  /// **'put the session back'**
  String get actionBackToTrainingPlan;

  /// No description provided for @actionMoveTrainingSession.
  ///
  /// In en, this message translates to:
  /// **'move the session'**
  String get actionMoveTrainingSession;

  /// No description provided for @actionSkipTrainingSession.
  ///
  /// In en, this message translates to:
  /// **'skip the session'**
  String get actionSkipTrainingSession;

  /// No description provided for @trainingMakeEasy.
  ///
  /// In en, this message translates to:
  /// **'Make today easy'**
  String get trainingMakeEasy;

  /// No description provided for @trainingBackToPlan.
  ///
  /// In en, this message translates to:
  /// **'Back to the plan'**
  String get trainingBackToPlan;

  /// No description provided for @trainingMoveSession.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get trainingMoveSession;

  /// No description provided for @trainingSkipSession.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get trainingSkipSession;

  /// No description provided for @trainingEasyLine.
  ///
  /// In en, this message translates to:
  /// **'Easy today: {reason}.'**
  String trainingEasyLine(String reason);

  /// No description provided for @trainingEasyMoved.
  ///
  /// In en, this message translates to:
  /// **'The hard day moves to {day}.'**
  String trainingEasyMoved(String day);

  /// No description provided for @trainingEasySleptPoorly.
  ///
  /// In en, this message translates to:
  /// **'you slept poorly'**
  String get trainingEasySleptPoorly;

  /// No description provided for @trainingEasyTired.
  ///
  /// In en, this message translates to:
  /// **'you feel tired'**
  String get trainingEasyTired;

  /// No description provided for @trainingEasySore.
  ///
  /// In en, this message translates to:
  /// **'you are sore'**
  String get trainingEasySore;

  /// No description provided for @trainingEasyFormLow.
  ///
  /// In en, this message translates to:
  /// **'your form is low'**
  String get trainingEasyFormLow;

  /// No description provided for @trainingEasyAsked.
  ///
  /// In en, this message translates to:
  /// **'you asked for an easier day'**
  String get trainingEasyAsked;

  /// No description provided for @trainingMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move this session'**
  String get trainingMoveTitle;

  /// No description provided for @trainingMoveHelp.
  ///
  /// In en, this message translates to:
  /// **'Any day left this week, whether you ride that day or not. A hard day cannot sit next to another hard day or next to the long activity.'**
  String get trainingMoveHelp;

  /// No description provided for @trainingMoveRefusedHard.
  ///
  /// In en, this message translates to:
  /// **'Next to another hard day'**
  String get trainingMoveRefusedHard;

  /// No description provided for @trainingMoveRefusedLongRide.
  ///
  /// In en, this message translates to:
  /// **'Next to the long activity'**
  String get trainingMoveRefusedLongRide;

  /// No description provided for @trainingMoveRefusedSession.
  ///
  /// In en, this message translates to:
  /// **'That day already has a session'**
  String get trainingMoveRefusedSession;

  /// No description provided for @trainingMoveRefusedLoaded.
  ///
  /// In en, this message translates to:
  /// **'That would make a fourth loaded day'**
  String get trainingMoveRefusedLoaded;

  /// No description provided for @trainingMoveNearest.
  ///
  /// In en, this message translates to:
  /// **'The nearest day that works is {day}'**
  String trainingMoveNearest(String day);

  /// No description provided for @trainingSkipTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip this session'**
  String get trainingSkipTitle;

  /// No description provided for @trainingSkipReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Why? (optional)'**
  String get trainingSkipReasonLabel;

  /// No description provided for @trainingSkipReasonTired.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get trainingSkipReasonTired;

  /// No description provided for @trainingSkipReasonIll.
  ///
  /// In en, this message translates to:
  /// **'Ill or injured'**
  String get trainingSkipReasonIll;

  /// No description provided for @trainingSkipReasonNoTime.
  ///
  /// In en, this message translates to:
  /// **'No time'**
  String get trainingSkipReasonNoTime;

  /// No description provided for @trainingSkipReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get trainingSkipReasonOther;

  /// No description provided for @trainingSkipAction.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get trainingSkipAction;

  /// No description provided for @trainingSkipRestOfWeek.
  ///
  /// In en, this message translates to:
  /// **'Skip the rest of this week?'**
  String get trainingSkipRestOfWeek;

  /// No description provided for @trainingSkipRestOfWeekBody.
  ///
  /// In en, this message translates to:
  /// **'The sessions left this week go too, and none of them moves to another day.'**
  String get trainingSkipRestOfWeekBody;

  /// No description provided for @notificationTrainingToday.
  ///
  /// In en, this message translates to:
  /// **'Today: {name}.'**
  String notificationTrainingToday(String name);

  /// No description provided for @notificationTrainingMoved.
  ///
  /// In en, this message translates to:
  /// **'{name} moves to {day}.'**
  String notificationTrainingMoved(String name, String day);

  /// No description provided for @notificationTrainingSkipped.
  ///
  /// In en, this message translates to:
  /// **'{name} on {day} is skipped.'**
  String notificationTrainingSkipped(String name, String day);

  /// No description provided for @sessionHowItWent.
  ///
  /// In en, this message translates to:
  /// **'How it went'**
  String get sessionHowItWent;

  /// No description provided for @sessionOfHundred.
  ///
  /// In en, this message translates to:
  /// **'of 100'**
  String get sessionOfHundred;

  /// No description provided for @sessionKindSpotOn.
  ///
  /// In en, this message translates to:
  /// **'Spot on. Textbook session.'**
  String get sessionKindSpotOn;

  /// No description provided for @sessionKindOnPlan.
  ///
  /// In en, this message translates to:
  /// **'Right on plan. That is how it should feel.'**
  String get sessionKindOnPlan;

  /// No description provided for @sessionKindClose.
  ///
  /// In en, this message translates to:
  /// **'Good work: most of the plan, ridden well.'**
  String get sessionKindClose;

  /// No description provided for @sessionKindMost.
  ///
  /// In en, this message translates to:
  /// **'You got most of it. It counts.'**
  String get sessionKindMost;

  /// No description provided for @sessionKindAny.
  ///
  /// In en, this message translates to:
  /// **'Not the session on paper, but the activity counts.'**
  String get sessionKindAny;

  /// No description provided for @sessionPlannedDone.
  ///
  /// In en, this message translates to:
  /// **'{planned} planned · {done} ridden'**
  String sessionPlannedDone(String planned, String done);

  /// No description provided for @sessionMainSetWatts.
  ///
  /// In en, this message translates to:
  /// **'{planned} W planned · {done} W ridden'**
  String sessionMainSetWatts(String planned, String done);

  /// No description provided for @sessionMainSetBpm.
  ///
  /// In en, this message translates to:
  /// **'{planned} bpm planned · {done} bpm ridden'**
  String sessionMainSetBpm(String planned, String done);

  /// No description provided for @sessionMainSetPlannedOnly.
  ///
  /// In en, this message translates to:
  /// **'{planned} planned'**
  String sessionMainSetPlannedOnly(String planned);

  /// No description provided for @sessionOpenRide.
  ///
  /// In en, this message translates to:
  /// **'Open the activity →'**
  String get sessionOpenRide;

  /// No description provided for @sessionTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get sessionTime;

  /// No description provided for @sessionEffortScore.
  ///
  /// In en, this message translates to:
  /// **'Effort score'**
  String get sessionEffortScore;

  /// No description provided for @sessionMainSet.
  ///
  /// In en, this message translates to:
  /// **'Main set'**
  String get sessionMainSet;

  /// No description provided for @relativeNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get relativeNow;

  /// No description provided for @relativeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String relativeMinutes(int count);

  /// No description provided for @relativeHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String relativeHours(int count);

  /// No description provided for @relativeYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get relativeYesterday;

  /// No description provided for @totalsColumnWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get totalsColumnWeek;

  /// No description provided for @totalsColumnMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get totalsColumnMonth;

  /// No description provided for @totalsColumnYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get totalsColumnYear;

  /// No description provided for @wellbeingFeelSentence.
  ///
  /// In en, this message translates to:
  /// **'{today} out of 5 today; your usual is {usual}.'**
  String wellbeingFeelSentence(String today, String usual);

  /// No description provided for @wellbeingPrivateNotes.
  ///
  /// In en, this message translates to:
  /// **'Only you see your notes. Coaches you share with see scores and activity effort, never notes.'**
  String get wellbeingPrivateNotes;

  /// No description provided for @accountSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name or email'**
  String get accountSearchHint;

  /// No description provided for @askedJustNow.
  ///
  /// In en, this message translates to:
  /// **'asked just now'**
  String get askedJustNow;

  /// No description provided for @askedHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'asked {count} h ago'**
  String askedHoursAgo(int count);

  /// No description provided for @askedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'asked {count} d ago'**
  String askedDaysAgo(int count);

  /// No description provided for @registerHelp.
  ///
  /// In en, this message translates to:
  /// **'Ride, track your fitness, and own your data.'**
  String get registerHelp;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get passwordHide;

  /// No description provided for @recordingScreenOff.
  ///
  /// In en, this message translates to:
  /// **'The activity keeps recording with the screen off. A banner above the navigation brings you back here from any page.'**
  String get recordingScreenOff;

  /// No description provided for @addRouteSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Where does it come from?'**
  String get addRouteSourceTitle;

  /// No description provided for @addRouteChosen.
  ///
  /// In en, this message translates to:
  /// **'Chosen'**
  String get addRouteChosen;

  /// No description provided for @wellbeingDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get wellbeingDay;

  /// No description provided for @wellbeingRpeColumn.
  ///
  /// In en, this message translates to:
  /// **'RPE'**
  String get wellbeingRpeColumn;

  /// No description provided for @importReadingArchive.
  ///
  /// In en, this message translates to:
  /// **'Reading the archive'**
  String get importReadingArchive;

  /// No description provided for @rideFeelNotRated.
  ///
  /// In en, this message translates to:
  /// **'Not rated'**
  String get rideFeelNotRated;

  /// No description provided for @rideFeelEffort.
  ///
  /// In en, this message translates to:
  /// **'Effort {rpe}/10'**
  String rideFeelEffort(int rpe);

  /// No description provided for @rideFeelLog.
  ///
  /// In en, this message translates to:
  /// **'Log effort'**
  String get rideFeelLog;

  /// No description provided for @rideFeelEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get rideFeelEdit;

  /// No description provided for @rideFeelHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get rideFeelHide;

  /// No description provided for @statEstimatedAveragePowerShort.
  ///
  /// In en, this message translates to:
  /// **'Est. avg power'**
  String get statEstimatedAveragePowerShort;

  /// No description provided for @momentHintTouch.
  ///
  /// In en, this message translates to:
  /// **'Touch and drag a chart to see values along the activity.'**
  String get momentHintTouch;

  /// No description provided for @routesAddShort.
  ///
  /// In en, this message translates to:
  /// **'Add route'**
  String get routesAddShort;

  /// No description provided for @routeShareEntry.
  ///
  /// In en, this message translates to:
  /// **'Share route'**
  String get routeShareEntry;

  /// No description provided for @routeDeleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete route'**
  String get routeDeleteEntry;

  /// No description provided for @progressSport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get progressSport;

  /// No description provided for @fitnessHeadline.
  ///
  /// In en, this message translates to:
  /// **'Fitness {fitness} · Fatigue {fatigue} · Form {form}'**
  String fitnessHeadline(String fitness, String fatigue, String form);

  /// No description provided for @totalsRowActivities.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity} other{{count} activities}}'**
  String totalsRowActivities(int count);

  /// No description provided for @athletesActive.
  ///
  /// In en, this message translates to:
  /// **'Active trainees'**
  String get athletesActive;

  /// No description provided for @athletesActiveSharing.
  ///
  /// In en, this message translates to:
  /// **'{count} sharing condition'**
  String athletesActiveSharing(int count);

  /// No description provided for @athletesRoster.
  ///
  /// In en, this message translates to:
  /// **'Trainee roster'**
  String get athletesRoster;

  /// No description provided for @athletesRosterHint.
  ///
  /// In en, this message translates to:
  /// **'Select a trainee to inspect their condition.'**
  String get athletesRosterHint;

  /// No description provided for @athletesCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get athletesCondition;

  /// No description provided for @coachRecentRides.
  ///
  /// In en, this message translates to:
  /// **'Recent activities'**
  String get coachRecentRides;

  /// No description provided for @coachSharedWith.
  ///
  /// In en, this message translates to:
  /// **'Shared with coach'**
  String get coachSharedWith;

  /// No description provided for @coachEffortIn.
  ///
  /// In en, this message translates to:
  /// **'Effort score, {days}'**
  String coachEffortIn(String days);

  /// No description provided for @range30DaysShort.
  ///
  /// In en, this message translates to:
  /// **'30d'**
  String get range30DaysShort;

  /// No description provided for @range90DaysShort.
  ///
  /// In en, this message translates to:
  /// **'90d'**
  String get range90DaysShort;

  /// No description provided for @rangeOneYearShort.
  ///
  /// In en, this message translates to:
  /// **'1y'**
  String get rangeOneYearShort;

  /// No description provided for @fitnessAndForm.
  ///
  /// In en, this message translates to:
  /// **'Fitness & form'**
  String get fitnessAndForm;

  /// No description provided for @dailyLoadPeak.
  ///
  /// In en, this message translates to:
  /// **'{rides, plural, =1{1 activity} other{{rides} activities}} · hardest day: effort score {tss}.'**
  String dailyLoadPeak(int rides, int tss);

  /// No description provided for @intensityLoadTitle.
  ///
  /// In en, this message translates to:
  /// **'Intensity & {days}d load'**
  String intensityLoadTitle(int days);

  /// No description provided for @joinCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. VELO-842'**
  String get joinCodeHint;

  /// No description provided for @joinBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get joinBrowse;

  /// No description provided for @joinCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get joinCreate;

  /// No description provided for @browseClubsTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse clubs'**
  String get browseClubsTitle;

  /// No description provided for @browseSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search club name'**
  String get browseSearchHint;

  /// No description provided for @browseSetLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your location'**
  String get browseSetLocationTitle;

  /// No description provided for @browseSetLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Nearby clubs are shown within {km} km of your location.'**
  String browseSetLocationBody(int km);

  /// No description provided for @browseSetLocation.
  ///
  /// In en, this message translates to:
  /// **'Set location'**
  String get browseSetLocation;

  /// No description provided for @browseOutOfRangeTitle.
  ///
  /// In en, this message translates to:
  /// **'No clubs in range'**
  String get browseOutOfRangeTitle;

  /// No description provided for @browseOutOfRangeBody.
  ///
  /// In en, this message translates to:
  /// **'No clubs found within {km} km. Join with a code or create your own.'**
  String browseOutOfRangeBody(int km);

  /// No description provided for @browseNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No clubs match.'**
  String get browseNoMatch;

  /// No description provided for @browseRiders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rider} other{{count} riders}}'**
  String browseRiders(int count);

  /// No description provided for @browseRidesPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{rides} rides/wk'**
  String browseRidesPerWeek(String rides);

  /// No description provided for @browseDistance.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String browseDistance(int km);

  /// No description provided for @browseJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get browseJoin;

  /// No description provided for @browseRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get browseRequest;

  /// No description provided for @browseNoLongerOpen.
  ///
  /// In en, this message translates to:
  /// **'This club is no longer open to browsers.'**
  String get browseNoLongerOpen;

  /// No description provided for @createClubTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a club'**
  String get createClubTitle;

  /// No description provided for @createClubName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get createClubName;

  /// No description provided for @createClubNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Harbor Morning Riders'**
  String get createClubNameHint;

  /// No description provided for @createClubNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a club name.'**
  String get createClubNameRequired;

  /// No description provided for @createClubHomeBase.
  ///
  /// In en, this message translates to:
  /// **'Home base (optional)'**
  String get createClubHomeBase;

  /// No description provided for @createClubHomeBaseHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Portland, OR'**
  String get createClubHomeBaseHint;

  /// No description provided for @createClubHomeBaseTooLong.
  ///
  /// In en, this message translates to:
  /// **'Home base must be 100 characters or fewer.'**
  String get createClubHomeBaseTooLong;

  /// No description provided for @createClubDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Main discipline (optional)'**
  String get createClubDiscipline;

  /// No description provided for @createClubPolicy.
  ///
  /// In en, this message translates to:
  /// **'Join policy'**
  String get createClubPolicy;

  /// No description provided for @createClubPolicyOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get createClubPolicyOpen;

  /// No description provided for @createClubPolicyRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get createClubPolicyRequest;

  /// No description provided for @createClubPolicyCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get createClubPolicyCode;

  /// No description provided for @createClubAction.
  ///
  /// In en, this message translates to:
  /// **'Create club'**
  String get createClubAction;

  /// No description provided for @nearbyCancelBody.
  ///
  /// In en, this message translates to:
  /// **'The club\'s owner will no longer see it. You can ask again at any time.'**
  String get nearbyCancelBody;

  /// No description provided for @nearbyCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel your request to {club}?'**
  String nearbyCancelTitle(String club);

  /// No description provided for @joinErrorDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss error'**
  String get joinErrorDismiss;

  /// No description provided for @joinClubPlanEnded.
  ///
  /// In en, this message translates to:
  /// **'This club\'s plan has ended.'**
  String get joinClubPlanEnded;

  /// No description provided for @joinClubFull.
  ///
  /// In en, this message translates to:
  /// **'This club is full.'**
  String get joinClubFull;

  /// No description provided for @clubGrowingAfter.
  ///
  /// In en, this message translates to:
  /// **' will appear here once approved. Each member chooses what they share with the club.'**
  String get clubGrowingAfter;

  /// No description provided for @clubGrowingBefore.
  ///
  /// In en, this message translates to:
  /// **'Riders who join with code '**
  String get clubGrowingBefore;

  /// No description provided for @clubGrowingTitle.
  ///
  /// In en, this message translates to:
  /// **'Growing the club'**
  String get clubGrowingTitle;

  /// No description provided for @clubRosterActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active} other{{count} active}}'**
  String clubRosterActive(int count);

  /// No description provided for @clubRoster.
  ///
  /// In en, this message translates to:
  /// **'Club roster'**
  String get clubRoster;

  /// No description provided for @clubCopyInviteLink.
  ///
  /// In en, this message translates to:
  /// **'Copy invite link'**
  String get clubCopyInviteLink;

  /// No description provided for @clubCopyInvite.
  ///
  /// In en, this message translates to:
  /// **'Copy invite'**
  String get clubCopyInvite;

  /// No description provided for @clubPolicyCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Join by code'**
  String get clubPolicyCodeLabel;

  /// No description provided for @clubPolicyRequestLabel.
  ///
  /// In en, this message translates to:
  /// **'Join by request'**
  String get clubPolicyRequestLabel;

  /// No description provided for @clubPolicyOpenLabel.
  ///
  /// In en, this message translates to:
  /// **'Open to join'**
  String get clubPolicyOpenLabel;

  /// No description provided for @clubPolicyCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Only riders with the join code can join.'**
  String get clubPolicyCodeHint;

  /// No description provided for @clubPolicyRequestHint.
  ///
  /// In en, this message translates to:
  /// **'Riders ask and you approve.'**
  String get clubPolicyRequestHint;

  /// No description provided for @clubPolicyOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Anyone nearby can join at once.'**
  String get clubPolicyOpenHint;

  /// No description provided for @clubEditPolicyNote.
  ///
  /// In en, this message translates to:
  /// **'Changing the policy keeps everyone already in the club and the requests already waiting.'**
  String get clubEditPolicyNote;

  /// No description provided for @clubEditHomeBaseHelp.
  ///
  /// In en, this message translates to:
  /// **'City or area riders know the club by.'**
  String get clubEditHomeBaseHelp;

  /// No description provided for @clubEditHomeBaseHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Vancouver, BC'**
  String get clubEditHomeBaseHint;

  /// No description provided for @clubEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the club. Try again.'**
  String get clubEditFailed;

  /// No description provided for @clubEditSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get clubEditSaving;

  /// No description provided for @clubEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit club'**
  String get clubEdit;

  /// No description provided for @notificationClubJoinedOpen.
  ///
  /// In en, this message translates to:
  /// **'{name} joined your club.'**
  String notificationClubJoinedOpen(String name);

  /// No description provided for @accountAndData.
  ///
  /// In en, this message translates to:
  /// **'Account & data'**
  String get accountAndData;

  /// No description provided for @privacyAndSharing.
  ///
  /// In en, this message translates to:
  /// **'Privacy & sharing'**
  String get privacyAndSharing;

  /// No description provided for @wellbeingConsentActive.
  ///
  /// In en, this message translates to:
  /// **'Active · Stop using check-ins and activity notes.'**
  String get wellbeingConsentActive;

  /// No description provided for @clubSharingLabel.
  ///
  /// In en, this message translates to:
  /// **'Club sharing'**
  String get clubSharingLabel;

  /// No description provided for @profileWithdrawConsent.
  ///
  /// In en, this message translates to:
  /// **'Withdraw wellbeing consent'**
  String get profileWithdrawConsent;

  /// No description provided for @clubSharingLinkHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose what your club\'s coaches see, and who looked.'**
  String get clubSharingLinkHelp;

  /// No description provided for @clubMembersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No members yet.'**
  String get clubMembersEmpty;

  /// No description provided for @shareRoutesHelper.
  ///
  /// In en, this message translates to:
  /// **'Your routes, so a shared activity shows its map.'**
  String get shareRoutesHelper;

  /// No description provided for @clubStartUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Club creation is turned off on this server.'**
  String get clubStartUnavailable;

  /// No description provided for @twoFactorStateOff.
  ///
  /// In en, this message translates to:
  /// **'Two-factor sign-in is off.'**
  String get twoFactorStateOff;

  /// No description provided for @privacyZoneRadiusLine.
  ///
  /// In en, this message translates to:
  /// **'Radius {distance}'**
  String privacyZoneRadiusLine(String distance);

  /// No description provided for @intensityEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get intensityEasy;

  /// No description provided for @intensityModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get intensityModerate;

  /// No description provided for @intensityHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get intensityHard;

  /// No description provided for @twoFactorCaption.
  ///
  /// In en, this message translates to:
  /// **'Two-factor verification'**
  String get twoFactorCaption;

  /// No description provided for @verifyEmailCaption.
  ///
  /// In en, this message translates to:
  /// **'Account status'**
  String get verifyEmailCaption;

  /// No description provided for @authBusySigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get authBusySigningIn;

  /// No description provided for @authBusyVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get authBusyVerifying;

  /// No description provided for @authBusyCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get authBusyCreating;

  /// No description provided for @authBusySending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get authBusySending;

  /// No description provided for @authBusyUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get authBusyUpdating;

  /// No description provided for @authBusyChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get authBusyChecking;

  /// No description provided for @sectionsOf.
  ///
  /// In en, this message translates to:
  /// **'{group} sections'**
  String sectionsOf(String group);

  /// No description provided for @partInstalledLabel.
  ///
  /// In en, this message translates to:
  /// **'Installed on'**
  String get partInstalledLabel;

  /// No description provided for @partRemovedLabel.
  ///
  /// In en, this message translates to:
  /// **'Removed on'**
  String get partRemovedLabel;

  /// No description provided for @lastDoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Last done'**
  String get lastDoneLabel;

  /// No description provided for @doneOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Done on'**
  String get doneOnLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @errorEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get errorEnterPassword;

  /// No description provided for @errorEnterJoinCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the club\'s join code.'**
  String get errorEnterJoinCode;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// No description provided for @homeTodayTraining.
  ///
  /// In en, this message translates to:
  /// **'Today · Training'**
  String get homeTodayTraining;

  /// No description provided for @homeTodayClubActivity.
  ///
  /// In en, this message translates to:
  /// **'Today · Club activity'**
  String get homeTodayClubActivity;

  /// No description provided for @homeTodayEvent.
  ///
  /// In en, this message translates to:
  /// **'Today · Event'**
  String get homeTodayEvent;

  /// No description provided for @homeLinkSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get homeLinkSession;

  /// No description provided for @homeLinkClubRide.
  ///
  /// In en, this message translates to:
  /// **'Club ride'**
  String get homeLinkClubRide;

  /// No description provided for @homeLinkEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get homeLinkEvent;

  /// No description provided for @homeLinkActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get homeLinkActivity;

  /// No description provided for @homeRoute.
  ///
  /// In en, this message translates to:
  /// **'Route: {name}'**
  String homeRoute(String name);

  /// No description provided for @homeNothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for today.'**
  String get homeNothingPlanned;

  /// No description provided for @homeBrowseRoutes.
  ///
  /// In en, this message translates to:
  /// **'Browse routes'**
  String get homeBrowseRoutes;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get homeRecent;

  /// No description provided for @homeEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get homeEvents;

  /// No description provided for @homeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get homeGetStarted;

  /// No description provided for @homeWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Bring in your rides'**
  String get homeWelcomeTitle;

  /// No description provided for @homeWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Upload FIT, GPX or TCX files, or import your Strava archive to see your week and fitness.'**
  String get homeWelcomeBody;

  /// No description provided for @homeWelcomeBodyRecord.
  ///
  /// In en, this message translates to:
  /// **'Upload FIT, GPX or TCX files, import from Strava, or record your first ride.'**
  String get homeWelcomeBodyRecord;

  /// No description provided for @homeUploadFiles.
  ///
  /// In en, this message translates to:
  /// **'Upload files'**
  String get homeUploadFiles;

  /// No description provided for @homeRecordARide.
  ///
  /// In en, this message translates to:
  /// **'Record a ride'**
  String get homeRecordARide;

  /// No description provided for @homeAddGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Your goals'**
  String get homeAddGoalTitle;

  /// No description provided for @homeAddGoalBody.
  ///
  /// In en, this message translates to:
  /// **'Add a goal to see how you\'re doing.'**
  String get homeAddGoalBody;

  /// No description provided for @homeGoalFitter.
  ///
  /// In en, this message translates to:
  /// **'Get fitter'**
  String get homeGoalFitter;

  /// No description provided for @homeGoalFaster.
  ///
  /// In en, this message translates to:
  /// **'Ride faster'**
  String get homeGoalFaster;

  /// No description provided for @homeGoalEndurance.
  ///
  /// In en, this message translates to:
  /// **'Build endurance'**
  String get homeGoalEndurance;

  /// No description provided for @homeGoalFitterLine.
  ///
  /// In en, this message translates to:
  /// **'Your fitness today.'**
  String get homeGoalFitterLine;

  /// No description provided for @homeGoalFasterLine.
  ///
  /// In en, this message translates to:
  /// **'Your best 20 minutes in the last 90 days.'**
  String get homeGoalFasterLine;

  /// No description provided for @homeGoalEnduranceLine.
  ///
  /// In en, this message translates to:
  /// **'Your longest ride in the last 90 days.'**
  String get homeGoalEnduranceLine;

  /// No description provided for @homeGoalEventLine.
  ///
  /// In en, this message translates to:
  /// **'{date} · event in preparation.'**
  String homeGoalEventLine(String date);

  /// No description provided for @homeOf.
  ///
  /// In en, this message translates to:
  /// **'of {value}'**
  String homeOf(String value);

  /// No description provided for @homeRidesOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {planned} rides'**
  String homeRidesOf(int done, int planned);

  /// No description provided for @homeRidesDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ride} other{{count} rides}}'**
  String homeRidesDone(int count);

  /// No description provided for @homeWeekSentence.
  ///
  /// In en, this message translates to:
  /// **'{rides} · {why}.'**
  String homeWeekSentence(String rides, String why);

  /// No description provided for @homeWeekByPlan.
  ///
  /// In en, this message translates to:
  /// **'set by your plan'**
  String get homeWeekByPlan;

  /// No description provided for @homeWeekByValue.
  ///
  /// In en, this message translates to:
  /// **'your weekly value'**
  String get homeWeekByValue;

  /// No description provided for @homeWeekByAverage.
  ///
  /// In en, this message translates to:
  /// **'your 12-week average'**
  String get homeWeekByAverage;

  /// No description provided for @homeBests.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 best} other{{count} bests}}'**
  String homeBests(int count);

  /// No description provided for @homeCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in to see your readiness.'**
  String get homeCheckIn;

  /// No description provided for @homeCheckInLink.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get homeCheckInLink;

  /// No description provided for @homeEventPreparing.
  ///
  /// In en, this message translates to:
  /// **'In preparation'**
  String get homeEventPreparing;

  /// No description provided for @homeEventOnCalendar.
  ///
  /// In en, this message translates to:
  /// **'On calendar'**
  String get homeEventOnCalendar;

  /// No description provided for @homeAllActivities.
  ///
  /// In en, this message translates to:
  /// **'All activities'**
  String get homeAllActivities;

  /// No description provided for @homeAllTotals.
  ///
  /// In en, this message translates to:
  /// **'All totals'**
  String get homeAllTotals;

  /// No description provided for @trainingApproachManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get trainingApproachManual;

  /// No description provided for @trainingApproachAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get trainingApproachAuto;

  /// No description provided for @trainingExperimental.
  ///
  /// In en, this message translates to:
  /// **'Experimental'**
  String get trainingExperimental;

  /// No description provided for @trainingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How you\'re doing on your goals, and what you do this week.'**
  String get trainingSubtitle;

  /// No description provided for @trainingBuiltForEvent.
  ///
  /// In en, this message translates to:
  /// **'This week is built for {event} · week {week} of {weeks}.'**
  String trainingBuiltForEvent(String event, int week, int weeks);

  /// No description provided for @trainingBuiltForGoals.
  ///
  /// In en, this message translates to:
  /// **'This week is built for {goals}.'**
  String trainingBuiltForGoals(String goals);

  /// No description provided for @trainingBuiltForSessionEvent.
  ///
  /// In en, this message translates to:
  /// **'Built for {event} · week {week} of {weeks}'**
  String trainingBuiltForSessionEvent(String event, int week, int weeks);

  /// No description provided for @trainingBuiltForSessionGoals.
  ///
  /// In en, this message translates to:
  /// **'Built for {goals}'**
  String trainingBuiltForSessionGoals(String goals);

  /// No description provided for @trainingChangeDays.
  ///
  /// In en, this message translates to:
  /// **'Change days'**
  String get trainingChangeDays;

  /// No description provided for @trainingSwitchManual.
  ///
  /// In en, this message translates to:
  /// **'Switch to manual'**
  String get trainingSwitchManual;

  /// No description provided for @trainingSwitchManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to manual?'**
  String get trainingSwitchManualTitle;

  /// No description provided for @trainingExperimentalTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto training is experimental'**
  String get trainingExperimentalTitle;

  /// No description provided for @trainingExperimentalOne.
  ///
  /// In en, this message translates to:
  /// **'The efforts it proposes are suggestions, not medical advice. Don\'t take them for granted: ease off or stop if you feel unwell during a ride, and check with a doctor if in doubt.'**
  String get trainingExperimentalOne;

  /// No description provided for @trainingExperimentalTwo.
  ///
  /// In en, this message translates to:
  /// **'If you have a heart condition or have not exercised for a long time, check with a doctor first.'**
  String get trainingExperimentalTwo;

  /// No description provided for @trainingUnderstand.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get trainingUnderstand;

  /// No description provided for @goalMeasureFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get goalMeasureFitness;

  /// No description provided for @goalMeasureBest20.
  ///
  /// In en, this message translates to:
  /// **'Best 20 min'**
  String get goalMeasureBest20;

  /// No description provided for @goalMeasureLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest ride'**
  String get goalMeasureLongest;

  /// No description provided for @trainingGoalRange.
  ///
  /// In en, this message translates to:
  /// **'{measure} · {range}'**
  String trainingGoalRange(String measure, String range);

  /// No description provided for @trainingGoalTrendUp.
  ///
  /// In en, this message translates to:
  /// **'{measure} ↑ {change} in 90 days'**
  String trainingGoalTrendUp(String measure, String change);

  /// No description provided for @trainingGoalTrendDown.
  ///
  /// In en, this message translates to:
  /// **'{measure} ↓ {change} in 90 days'**
  String trainingGoalTrendDown(String measure, String change);

  /// No description provided for @trainingGoalTrendFlat.
  ///
  /// In en, this message translates to:
  /// **'{measure} · no change in 90 days'**
  String trainingGoalTrendFlat(String measure);

  /// No description provided for @trainingGoalNoData.
  ///
  /// In en, this message translates to:
  /// **'{measure} · no data yet'**
  String trainingGoalNoData(String measure);

  /// No description provided for @trainingSetTarget.
  ///
  /// In en, this message translates to:
  /// **'Set a target'**
  String get trainingSetTarget;

  /// No description provided for @trainingEventLine.
  ///
  /// In en, this message translates to:
  /// **'Preparation {percent} % · {days}'**
  String trainingEventLine(int percent, String days);

  /// No description provided for @trainingEventsMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String trainingEventsMore(int count);

  /// No description provided for @trainingAddGoalLine.
  ///
  /// In en, this message translates to:
  /// **'Add a goal to see how you\'re doing'**
  String get trainingAddGoalLine;

  /// No description provided for @trainingGoalsLink.
  ///
  /// In en, this message translates to:
  /// **'Goals →'**
  String get trainingGoalsLink;

  /// No description provided for @trainingEventsLink.
  ///
  /// In en, this message translates to:
  /// **'Events →'**
  String get trainingEventsLink;

  /// No description provided for @trainingGoalsNone.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get trainingGoalsNone;

  /// No description provided for @trainingGoalsActive.
  ///
  /// In en, this message translates to:
  /// **'{count} active · {names}'**
  String trainingGoalsActive(int count, String names);

  /// No description provided for @trainingEventsNone.
  ///
  /// In en, this message translates to:
  /// **'No events yet'**
  String get trainingEventsNone;

  /// No description provided for @trainingValuesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your values'**
  String get trainingValuesTitle;

  /// No description provided for @trainingEditValues.
  ///
  /// In en, this message translates to:
  /// **'Edit values'**
  String get trainingEditValues;

  /// No description provided for @trainingValuesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Set a weekly, monthly or yearly value for time, distance, climbing or rides.'**
  String get trainingValuesEmpty;

  /// No description provided for @trainingValuesPlanNote.
  ///
  /// In en, this message translates to:
  /// **'Your plan sets the weekly values.'**
  String get trainingValuesPlanNote;

  /// No description provided for @trainingValuesEmptyHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave a field empty for no value.'**
  String get trainingValuesEmptyHelp;

  /// No description provided for @trainingValueOf.
  ///
  /// In en, this message translates to:
  /// **'{current} of {target}'**
  String trainingValueOf(String current, String target);

  /// No description provided for @trainingValueYours.
  ///
  /// In en, this message translates to:
  /// **'your value'**
  String get trainingValueYours;

  /// No description provided for @trainingValueRides.
  ///
  /// In en, this message translates to:
  /// **'Rides'**
  String get trainingValueRides;

  /// No description provided for @trainingDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{last day} =1{1 day left} other{{days} days left}}'**
  String trainingDaysLeft(int days);

  /// No description provided for @trainingHintRides.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} rides, {left}.'**
  String trainingHintRides(int done, int target, String left);

  /// No description provided for @trainingHintRidesDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} rides: that is the week.'**
  String trainingHintRidesDone(int done, int target);

  /// No description provided for @trainingHintLongest.
  ///
  /// In en, this message translates to:
  /// **'Your longest ride is {longest}; your goal is {target}.'**
  String trainingHintLongest(String longest, String target);

  /// No description provided for @trainingAim.
  ///
  /// In en, this message translates to:
  /// **'For {event}, aim for about {hours} h a week with one ride over {longRide} h'**
  String trainingAim(String event, int hours, int longRide);

  /// No description provided for @trainingAimUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get trainingAimUse;

  /// No description provided for @trainingSetupCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Two things for your plan'**
  String get trainingSetupCardTitle;

  /// No description provided for @trainingSetupCardBody.
  ///
  /// In en, this message translates to:
  /// **'Tell Velomine how much time you have and which days you ride.'**
  String get trainingSetupCardBody;

  /// No description provided for @trainingHoursChip.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String trainingHoursChip(int hours);

  /// No description provided for @trainingHoursType.
  ///
  /// In en, this message translates to:
  /// **'Or type hours'**
  String get trainingHoursType;

  /// No description provided for @trainingRidingDays.
  ///
  /// In en, this message translates to:
  /// **'Riding days'**
  String get trainingRidingDays;

  /// No description provided for @trainingLongRideDay.
  ///
  /// In en, this message translates to:
  /// **'Long-ride day'**
  String get trainingLongRideDay;

  /// No description provided for @trainingBuild.
  ///
  /// In en, this message translates to:
  /// **'Build my plan'**
  String get trainingBuild;

  /// No description provided for @trainingSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'This week\'s sessions'**
  String get trainingSessionsTitle;

  /// No description provided for @trainingRestorePlanned.
  ///
  /// In en, this message translates to:
  /// **'Restore planned ride'**
  String get trainingRestorePlanned;

  /// No description provided for @trainingAbout.
  ///
  /// In en, this message translates to:
  /// **'About {distance}'**
  String trainingAbout(String distance);

  /// No description provided for @trainingClimbing.
  ///
  /// In en, this message translates to:
  /// **'{climbing} climbing'**
  String trainingClimbing(String climbing);

  /// No description provided for @trainingUsedTitle.
  ///
  /// In en, this message translates to:
  /// **'What the plan used'**
  String get trainingUsedTitle;

  /// No description provided for @trainingUsedLine.
  ///
  /// In en, this message translates to:
  /// **'Built from {items}.'**
  String trainingUsedLine(String items);

  /// No description provided for @trainingUsedFtp.
  ///
  /// In en, this message translates to:
  /// **'FTP {watts} W'**
  String trainingUsedFtp(int watts);

  /// No description provided for @trainingUsedWeight.
  ///
  /// In en, this message translates to:
  /// **'weight {weight}'**
  String trainingUsedWeight(String weight);

  /// No description provided for @trainingUsedThreshold.
  ///
  /// In en, this message translates to:
  /// **'threshold heart rate {bpm}'**
  String trainingUsedThreshold(int bpm);

  /// No description provided for @trainingUsedNothing.
  ///
  /// In en, this message translates to:
  /// **'The plan has none of your numbers yet. Add them for better targets.'**
  String get trainingUsedNothing;

  /// No description provided for @trainingUsedMaxHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Add your maximum heart rate for better targets'**
  String get trainingUsedMaxHeartRate;

  /// No description provided for @trainingShapeTitle.
  ///
  /// In en, this message translates to:
  /// **'Session shape'**
  String get trainingShapeTitle;

  /// No description provided for @trainingEffortTitle.
  ///
  /// In en, this message translates to:
  /// **'Effort target'**
  String get trainingEffortTitle;

  /// No description provided for @trainingShapedFromEvent.
  ///
  /// In en, this message translates to:
  /// **'Shaped from {event}\'s climbing ratio and your usual pace. Ride any road loop with a similar profile.'**
  String trainingShapedFromEvent(String event);

  /// No description provided for @trainingShapedFromYou.
  ///
  /// In en, this message translates to:
  /// **'Shaped from your usual pace and climbing. Ride any road loop with a similar profile.'**
  String get trainingShapedFromYou;

  /// No description provided for @trainingFlatAlternative.
  ///
  /// In en, this message translates to:
  /// **'No climbs near you? Ride {reps} × {minutes} min at climbing effort ({effort}) on the flat or indoors.'**
  String trainingFlatAlternative(int reps, int minutes, String effort);

  /// No description provided for @trainingEffortVeryEasy.
  ///
  /// In en, this message translates to:
  /// **'Very easy: you could chat all ride'**
  String get trainingEffortVeryEasy;

  /// No description provided for @trainingEffortEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy enough to talk in full sentences'**
  String get trainingEffortEasy;

  /// No description provided for @trainingEffortSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady: short sentences only'**
  String get trainingEffortSteady;

  /// No description provided for @trainingEffortHard.
  ///
  /// In en, this message translates to:
  /// **'Hard: a few words at a time'**
  String get trainingEffortHard;

  /// No description provided for @trainingEffortVeryHard.
  ///
  /// In en, this message translates to:
  /// **'Very hard: you cannot talk'**
  String get trainingEffortVeryHard;

  /// No description provided for @errorValue.
  ///
  /// In en, this message translates to:
  /// **'Enter a number above 0, or leave it empty.'**
  String get errorValue;

  /// No description provided for @goalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What you want to reach over time. Up to 3 goals, each with a target number.'**
  String get goalsSubtitle;

  /// No description provided for @goalsYours.
  ///
  /// In en, this message translates to:
  /// **'Your goals'**
  String get goalsYours;

  /// No description provided for @goalsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 3'**
  String goalsCount(int count);

  /// No description provided for @goalsNone.
  ///
  /// In en, this message translates to:
  /// **'No goals yet. Write what you want to reach below.'**
  String get goalsNone;

  /// No description provided for @goalsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a goal'**
  String get goalsAddTitle;

  /// No description provided for @goalsSlotsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 slot left} other{{count} slots left}}. Write what you want to reach in your own words.'**
  String goalsSlotsLeft(int count);

  /// No description provided for @goalsFull.
  ///
  /// In en, this message translates to:
  /// **'You have {count} goals. Remove one to add another.'**
  String goalsFull(int count);

  /// No description provided for @goalsSentenceLabel.
  ///
  /// In en, this message translates to:
  /// **'What do you want to reach?'**
  String get goalsSentenceLabel;

  /// No description provided for @goalsSentenceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ride faster, build endurance, or get fitter'**
  String get goalsSentenceHint;

  /// No description provided for @goalsSentenceSend.
  ///
  /// In en, this message translates to:
  /// **'Read what I wrote'**
  String get goalsSentenceSend;

  /// No description provided for @goalsAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add goals'**
  String get goalsAddButton;

  /// No description provided for @goalsConflict.
  ///
  /// In en, this message translates to:
  /// **'Faster and with less time pull apart.'**
  String get goalsConflict;

  /// No description provided for @goalsLessTime.
  ///
  /// In en, this message translates to:
  /// **'With less time'**
  String get goalsLessTime;

  /// No description provided for @goalsCouldNotUse.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t use: {wishes}'**
  String goalsCouldNotUse(String wishes);

  /// No description provided for @goalsEventsHelp.
  ///
  /// In en, this message translates to:
  /// **'Races, sportives and tours are events. Switch on Prepare for this event to make one a goal.'**
  String get goalsEventsHelp;

  /// No description provided for @goalsEventShapes.
  ///
  /// In en, this message translates to:
  /// **'{name} ({date}) has Prepare for this event on and shapes your weekly plan.'**
  String goalsEventShapes(String name, String date);

  /// No description provided for @goalChipTarget.
  ///
  /// In en, this message translates to:
  /// **'{goal} · target {target}'**
  String goalChipTarget(String goal, String target);

  /// No description provided for @goalChipChange.
  ///
  /// In en, this message translates to:
  /// **'{goal} · change target {from} → {to}'**
  String goalChipChange(String goal, String from, String to);

  /// No description provided for @goalStartedAt.
  ///
  /// In en, this message translates to:
  /// **'{measure} · started at {value}'**
  String goalStartedAt(String measure, String value);

  /// No description provided for @goalTargetIs.
  ///
  /// In en, this message translates to:
  /// **'Target {value}'**
  String goalTargetIs(String value);

  /// No description provided for @goalSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Your {measure} is {current}. Aim for {target}?'**
  String goalSuggestion(String measure, String current, String target);

  /// No description provided for @goalAimFor.
  ///
  /// In en, this message translates to:
  /// **'Aim for {value}?'**
  String goalAimFor(String value);

  /// No description provided for @goalEditTarget.
  ///
  /// In en, this message translates to:
  /// **'Edit target'**
  String get goalEditTarget;

  /// No description provided for @goalSetTarget.
  ///
  /// In en, this message translates to:
  /// **'Set a target'**
  String get goalSetTarget;

  /// No description provided for @goalNeedsPowerMeter.
  ///
  /// In en, this message translates to:
  /// **'Measuring speed needs a power meter. Until then, Fitness shows how you\'re improving →'**
  String get goalNeedsPowerMeter;

  /// No description provided for @goalRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get goalRemove;

  /// No description provided for @goalRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this goal?'**
  String get goalRemoveTitle;

  /// No description provided for @goalRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'The goal and its target are removed. Your activities stay exactly as they are.'**
  String get goalRemoveBody;

  /// No description provided for @eventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Races, sportives and tours on a date. Switch on Prepare for this event to count one as a goal.'**
  String get eventsSubtitle;

  /// No description provided for @eventsUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get eventsUpcoming;

  /// No description provided for @eventDaysToGo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{in 1 day} other{in {days} days}}'**
  String eventDaysToGo(int days);

  /// No description provided for @eventsPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get eventsPast;

  /// No description provided for @eventsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event} other{{count} events}}'**
  String eventsCount(int count);

  /// No description provided for @eventsShape.
  ///
  /// In en, this message translates to:
  /// **'{name} shapes your weekly sessions on Training.'**
  String eventsShape(String name);

  /// No description provided for @eventKindSportiveOption.
  ///
  /// In en, this message translates to:
  /// **'Sportive (Granfondo)'**
  String get eventKindSportiveOption;

  /// No description provided for @eventPrepare.
  ///
  /// In en, this message translates to:
  /// **'Prepare for this event'**
  String get eventPrepare;

  /// No description provided for @eventPrepareHelp.
  ///
  /// In en, this message translates to:
  /// **'Your plan builds up to this event, starting about 12 weeks before.'**
  String get eventPrepareHelp;

  /// No description provided for @eventPrepareFuture.
  ///
  /// In en, this message translates to:
  /// **'Only an event after today can be prepared for.'**
  String get eventPrepareFuture;

  /// No description provided for @eventPrepareCounts.
  ///
  /// In en, this message translates to:
  /// **'Sessions made easy count as done'**
  String get eventPrepareCounts;

  /// No description provided for @eventPrepareNearest.
  ///
  /// In en, this message translates to:
  /// **'{name} is nearest'**
  String eventPrepareNearest(String name);

  /// No description provided for @eventPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get eventPreparing;

  /// No description provided for @eventOnCalendar.
  ///
  /// In en, this message translates to:
  /// **'On calendar'**
  String get eventOnCalendar;

  /// No description provided for @eventNotAGoal.
  ///
  /// In en, this message translates to:
  /// **'Saved on calendar, not a goal'**
  String get eventNotAGoal;

  /// No description provided for @eventPrepStarted.
  ///
  /// In en, this message translates to:
  /// **'Preparation started {date} · week {week} of {weeks}'**
  String eventPrepStarted(String date, int week, int weeks);

  /// No description provided for @eventPrepStarts.
  ///
  /// In en, this message translates to:
  /// **'Preparation starts on {date}'**
  String eventPrepStarts(String date);

  /// No description provided for @eventPrepWeeksLeft.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{1 week to go: your plan makes the most of it} other{{weeks} weeks to go: your plan makes the most of them}}'**
  String eventPrepWeeksLeft(int weeks);

  /// No description provided for @eventLongestClimb.
  ///
  /// In en, this message translates to:
  /// **'longest climb {value}'**
  String eventLongestClimb(String value);

  /// No description provided for @eventExpectedTime.
  ///
  /// In en, this message translates to:
  /// **'about {time}'**
  String eventExpectedTime(String time);

  /// No description provided for @eventExpectedEstimate.
  ///
  /// In en, this message translates to:
  /// **'about {time} (estimate)'**
  String eventExpectedEstimate(String time);

  /// No description provided for @eventRouteLink.
  ///
  /// In en, this message translates to:
  /// **'Route →'**
  String get eventRouteLink;

  /// No description provided for @eventRideLink.
  ///
  /// In en, this message translates to:
  /// **'Your activity →'**
  String get eventRideLink;

  /// No description provided for @eventAttachRoute.
  ///
  /// In en, this message translates to:
  /// **'Attach a route'**
  String get eventAttachRoute;

  /// No description provided for @eventRouteAttached.
  ///
  /// In en, this message translates to:
  /// **'Route attached'**
  String get eventRouteAttached;

  /// No description provided for @eventRouteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove route'**
  String get eventRouteRemove;

  /// No description provided for @eventNoRoutes.
  ///
  /// In en, this message translates to:
  /// **'No routes yet. Choose a GPX file to add one.'**
  String get eventNoRoutes;

  /// No description provided for @eventExpectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected time'**
  String get eventExpectedLabel;

  /// No description provided for @eventExpectedHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 5 h 15'**
  String get eventExpectedHint;

  /// No description provided for @eventExpectedHelp.
  ///
  /// In en, this message translates to:
  /// **'Left empty, Velomine estimates it from your usual speed.'**
  String get eventExpectedHelp;

  /// No description provided for @errorEventTime.
  ///
  /// In en, this message translates to:
  /// **'Write the time as hours and minutes, like 5 h 15.'**
  String get errorEventTime;

  /// No description provided for @routePicked.
  ///
  /// In en, this message translates to:
  /// **'Picked'**
  String get routePicked;

  /// No description provided for @routesPickedCount.
  ///
  /// In en, this message translates to:
  /// **'Picked ({count})'**
  String routesPickedCount(int count);

  /// No description provided for @routesPickedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing picked yet. Tap Ride this on a route to pick it.'**
  String get routesPickedEmpty;

  /// No description provided for @routePickedMessage.
  ///
  /// In en, this message translates to:
  /// **'Added to Picked'**
  String get routePickedMessage;

  /// No description provided for @recordRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get recordRoute;

  /// No description provided for @recordRouteNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get recordRouteNone;

  /// No description provided for @recordRouteFree.
  ///
  /// In en, this message translates to:
  /// **'Free ride'**
  String get recordRouteFree;

  /// No description provided for @recordRouteClubActivity.
  ///
  /// In en, this message translates to:
  /// **'Today\'s club activity'**
  String get recordRouteClubActivity;

  /// No description provided for @recordRouteEvent.
  ///
  /// In en, this message translates to:
  /// **'Today\'s event'**
  String get recordRouteEvent;

  /// No description provided for @saveActivity.
  ///
  /// In en, this message translates to:
  /// **'Save activity'**
  String get saveActivity;

  /// No description provided for @activityDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get activityDiscard;

  /// No description provided for @activityDetails.
  ///
  /// In en, this message translates to:
  /// **'Activity details'**
  String get activityDetails;

  /// No description provided for @activityDetailsOptional.
  ///
  /// In en, this message translates to:
  /// **'All optional'**
  String get activityDetailsOptional;

  /// No description provided for @activitySurface.
  ///
  /// In en, this message translates to:
  /// **'Surface'**
  String get activitySurface;

  /// No description provided for @activityWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get activityWhere;

  /// No description provided for @activityMtb.
  ///
  /// In en, this message translates to:
  /// **'MTB'**
  String get activityMtb;

  /// No description provided for @activityOutdoors.
  ///
  /// In en, this message translates to:
  /// **'Outdoors'**
  String get activityOutdoors;

  /// No description provided for @activityIndoors.
  ///
  /// In en, this message translates to:
  /// **'Indoors'**
  String get activityIndoors;

  /// No description provided for @hideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get hideDetails;

  /// No description provided for @rideTechnicalNumbers.
  ///
  /// In en, this message translates to:
  /// **'Technical numbers'**
  String get rideTechnicalNumbers;

  /// No description provided for @ftpSuggestionNew.
  ///
  /// In en, this message translates to:
  /// **'New FTP {watts} W'**
  String ftpSuggestionNew(String watts);

  /// No description provided for @ftpSuggestionUseShort.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get ftpSuggestionUseShort;

  /// No description provided for @coachMadeEasy.
  ///
  /// In en, this message translates to:
  /// **'Made easy after today\'s check-in'**
  String get coachMadeEasy;

  /// No description provided for @coachMadeEasyBecause.
  ///
  /// In en, this message translates to:
  /// **'Made easy after today\'s check-in: {reason}.'**
  String coachMadeEasyBecause(String reason);

  /// No description provided for @chartValue.
  ///
  /// In en, this message translates to:
  /// **'Value {value}'**
  String chartValue(String value);

  /// No description provided for @totalsYearLabel.
  ///
  /// In en, this message translates to:
  /// **'{label} ({year})'**
  String totalsYearLabel(String label, int year);

  /// No description provided for @totalsKpiOfWeek.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} this week'**
  String totalsKpiOfWeek(String done, String target);

  /// No description provided for @totalsKpiThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{value} this week'**
  String totalsKpiThisWeek(String value);

  /// No description provided for @totalsKpiYearValue.
  ///
  /// In en, this message translates to:
  /// **'Value: {value} / yr'**
  String totalsKpiYearValue(String value);

  /// No description provided for @totalsKpiRidesOfWeek.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} activities this week'**
  String totalsKpiRidesOfWeek(int done, int target);

  /// No description provided for @totalsKpiRidesThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity} other{{count} activities}} this week'**
  String totalsKpiRidesThisWeek(int count);

  /// No description provided for @efficiencyUp.
  ///
  /// In en, this message translates to:
  /// **'More power for the same heart rate than the time before.'**
  String get efficiencyUp;

  /// No description provided for @efficiencyDown.
  ///
  /// In en, this message translates to:
  /// **'Less power for the same heart rate than the time before.'**
  String get efficiencyDown;

  /// No description provided for @efficiencySame.
  ///
  /// In en, this message translates to:
  /// **'Your power for each heartbeat on steady activities.'**
  String get efficiencySame;

  /// No description provided for @efficiencyAddNumbers.
  ///
  /// In en, this message translates to:
  /// **'Add numbers in My Condition'**
  String get efficiencyAddNumbers;

  /// No description provided for @efficiencyUses.
  ///
  /// In en, this message translates to:
  /// **'Uses FTP & HR in My Condition'**
  String get efficiencyUses;

  /// No description provided for @efficiencyNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers in My Condition'**
  String get efficiencyNumbers;

  /// No description provided for @powerChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get powerChange;

  /// No description provided for @powerNoMeterTitle.
  ///
  /// In en, this message translates to:
  /// **'Power needs a power meter'**
  String get powerNoMeterTitle;

  /// No description provided for @powerNoMeterBody.
  ///
  /// In en, this message translates to:
  /// **'Your bests, power curve and critical power appear after your first ride with one.'**
  String get powerNoMeterBody;

  /// No description provided for @powerNoMeterLink.
  ///
  /// In en, this message translates to:
  /// **'Know your FTP from somewhere else? Add it in My Condition'**
  String get powerNoMeterLink;

  /// No description provided for @vo2MaxFrom.
  ///
  /// In en, this message translates to:
  /// **'From your best 5 minutes ({watts} W) at {weight}.'**
  String vo2MaxFrom(int watts, String weight);

  /// No description provided for @bestEffortsFooter.
  ///
  /// In en, this message translates to:
  /// **'{days}-day personal bests'**
  String bestEffortsFooter(int days);

  /// No description provided for @bestEffortsFooterAtWeight.
  ///
  /// In en, this message translates to:
  /// **'{days}-day personal bests at {weight}'**
  String bestEffortsFooterAtWeight(int days, String weight);

  /// No description provided for @ftpEstimateFrom.
  ///
  /// In en, this message translates to:
  /// **'Estimate from {minutes} min best: {watts} W'**
  String ftpEstimateFrom(int minutes, int watts);

  /// No description provided for @wellbeingManageConsent.
  ///
  /// In en, this message translates to:
  /// **'Manage consent →'**
  String get wellbeingManageConsent;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you ride'**
  String get termsTitle;

  /// No description provided for @termsCaption.
  ///
  /// In en, this message translates to:
  /// **'Terms and privacy'**
  String get termsCaption;

  /// No description provided for @termsHelp.
  ///
  /// In en, this message translates to:
  /// **'Velomine is a free early test run by one person. Please read these pages first.'**
  String get termsHelp;

  /// No description provided for @termsRead.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsRead;

  /// No description provided for @termsReadPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get termsReadPrivacy;

  /// No description provided for @termsAccept.
  ///
  /// In en, this message translates to:
  /// **'I am 18 or older and I accept the terms of use.'**
  String get termsAccept;

  /// No description provided for @termsContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get termsContinue;

  /// No description provided for @healthConsentAllow.
  ///
  /// In en, this message translates to:
  /// **'I allow Velomine to use my health data (optional).'**
  String get healthConsentAllow;

  /// No description provided for @healthConsentBody.
  ///
  /// In en, this message translates to:
  /// **'This is your heart rate, power and weight, and the fitness numbers worked out from them, such as FTP and training load. They come from your activity files, the services you connect, such as Garmin or Wahoo, and what you type in. Velomine uses them only to show you your activities and training, and coaches see only what you share with them. Without this you can\'t add activities; everything else works. You can withdraw it in Profile at any time.'**
  String get healthConsentBody;

  /// No description provided for @healthConsentAllowTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow health data'**
  String get healthConsentAllowTitle;

  /// No description provided for @healthConsentAllowAction.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get healthConsentAllowAction;

  /// No description provided for @healthConsentOff.
  ///
  /// In en, this message translates to:
  /// **'Off · You can\'t add activities.'**
  String get healthConsentOff;

  /// No description provided for @healthConsentWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw health data consent'**
  String get healthConsentWithdraw;

  /// No description provided for @healthConsentOn.
  ///
  /// In en, this message translates to:
  /// **'Allowed · Heart rate, power, weight and fitness numbers.'**
  String get healthConsentOn;

  /// No description provided for @healthConsentWithdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw and delete your activities?'**
  String get healthConsentWithdrawTitle;

  /// No description provided for @healthConsentWithdrawBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes every activity with its original file, and your FTP, critical power, heart rates and weight, and disconnects every connected service. The distance those activities added to your bikes goes too. It cannot be undone, so download your data first if you want to keep it.'**
  String get healthConsentWithdrawBody;

  /// No description provided for @healthConsentWithdrawAction.
  ///
  /// In en, this message translates to:
  /// **'Withdraw and delete'**
  String get healthConsentWithdrawAction;

  /// No description provided for @failureHealthConsent.
  ///
  /// In en, this message translates to:
  /// **'Allow health data in Profile first: activities hold heart rate and power.'**
  String get failureHealthConsent;

  /// No description provided for @actionAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'accept the terms'**
  String get actionAcceptTerms;

  /// No description provided for @actionSaveHealthConsent.
  ///
  /// In en, this message translates to:
  /// **'change the health data consent'**
  String get actionSaveHealthConsent;

  /// No description provided for @connectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Connected services'**
  String get connectionsTitle;

  /// No description provided for @connectionsIntro.
  ///
  /// In en, this message translates to:
  /// **'Let Velomine fetch your activities, so you don\'t have to upload them.'**
  String get connectionsIntro;

  /// No description provided for @connectionsRowHelp.
  ///
  /// In en, this message translates to:
  /// **'Bring in your activities without uploading them.'**
  String get connectionsRowHelp;

  /// No description provided for @connectionComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get connectionComingSoon;

  /// No description provided for @connectionNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Not available on this server yet'**
  String get connectionNotSetUp;

  /// No description provided for @connectionConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect {service}'**
  String connectionConnect(String service);

  /// No description provided for @connectionReconnect.
  ///
  /// In en, this message translates to:
  /// **'Connect again'**
  String get connectionReconnect;

  /// No description provided for @connectionConsent.
  ///
  /// In en, this message translates to:
  /// **'You sign in on {service}\'s own page and decide there. If you accept, Velomine can read your {service} profile and your activities, past and new. It never sees your password and changes nothing at {service}.'**
  String connectionConsent(String service);

  /// No description provided for @connectionConsentNewOnly.
  ///
  /// In en, this message translates to:
  /// **'You sign in on {service}\'s own page and decide there. If you accept, Velomine receives the activities you record from now on. {service} does not send older ones: upload those as files. Velomine never sees your password and changes nothing at {service}.'**
  String connectionConsentNewOnly(String service);

  /// No description provided for @connectionSharing.
  ///
  /// In en, this message translates to:
  /// **'The activities that arrive follow your privacy and sharing choices, like the ones you upload.'**
  String get connectionSharing;

  /// No description provided for @connectionInBrowser.
  ///
  /// In en, this message translates to:
  /// **'This opens Velomine in your browser. Sign in there and connect from Profile, Connected services.'**
  String get connectionInBrowser;

  /// No description provided for @connectionOn.
  ///
  /// In en, this message translates to:
  /// **'New activities from {service} arrive by themselves.'**
  String connectionOn(String service);

  /// No description provided for @connectionImporting.
  ///
  /// In en, this message translates to:
  /// **'Your activities are on their way. This can take a few minutes.'**
  String get connectionImporting;

  /// No description provided for @connectionLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last checked: {when}'**
  String connectionLastSync(String when);

  /// No description provided for @connectionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{service} didn\'t answer. Velomine will try again by itself.'**
  String connectionUnavailable(String service);

  /// No description provided for @connectionNeedsReconnect.
  ///
  /// In en, this message translates to:
  /// **'{service} no longer lets Velomine read your activities. Connect again to keep them coming.'**
  String connectionNeedsReconnect(String service);

  /// No description provided for @connectionDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get connectionDisconnect;

  /// No description provided for @connectionDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect {service}?'**
  String connectionDisconnectTitle(String service);

  /// No description provided for @connectionDisconnectBody.
  ///
  /// In en, this message translates to:
  /// **'Velomine stops reading your {service} account and forgets its access. The activities already here stay.'**
  String connectionDisconnectBody(String service);

  /// No description provided for @connectionDenied.
  ///
  /// In en, this message translates to:
  /// **'Nothing was connected, because access wasn\'t approved.'**
  String get connectionDenied;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'The connection didn\'t work. It may have taken too long, or you came back signed in as someone else. Try again.'**
  String get connectionFailed;

  /// No description provided for @notificationRideReadyDay.
  ///
  /// In en, this message translates to:
  /// **'Your activity of {day} is ready.'**
  String notificationRideReadyDay(String day);

  /// No description provided for @viewSummary.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get viewSummary;

  /// No description provided for @coachValuesTitle.
  ///
  /// In en, this message translates to:
  /// **'Their targets'**
  String get coachValuesTitle;

  /// No description provided for @coachValueTheirs.
  ///
  /// In en, this message translates to:
  /// **'set by the athlete'**
  String get coachValueTheirs;

  /// No description provided for @coachWeekByPlan.
  ///
  /// In en, this message translates to:
  /// **'set by the plan'**
  String get coachWeekByPlan;

  /// No description provided for @homeTodayMakeEasy.
  ///
  /// In en, this message translates to:
  /// **'Your readiness is low today. You can make this session easy.'**
  String get homeTodayMakeEasy;

  /// No description provided for @routeSearchEstimateRides.
  ///
  /// In en, this message translates to:
  /// **'About {time} for you, at the pace of your past rides.'**
  String routeSearchEstimateRides(String time);

  /// No description provided for @routeEstimateNoteRides.
  ///
  /// In en, this message translates to:
  /// **'An estimate for you, at the pace of your past rides.'**
  String get routeEstimateNoteRides;

  /// No description provided for @routeEstimateNoteFtp.
  ///
  /// In en, this message translates to:
  /// **'An estimate for you at an easy effort, from your FTP and weight.'**
  String get routeEstimateNoteFtp;

  /// No description provided for @actionLoadBlockedRiders.
  ///
  /// In en, this message translates to:
  /// **'load the riders you blocked'**
  String get actionLoadBlockedRiders;

  /// No description provided for @actionBlockRider.
  ///
  /// In en, this message translates to:
  /// **'block this rider'**
  String get actionBlockRider;

  /// No description provided for @actionUnblockRider.
  ///
  /// In en, this message translates to:
  /// **'unblock this rider'**
  String get actionUnblockRider;

  /// No description provided for @actionLoadRiderReports.
  ///
  /// In en, this message translates to:
  /// **'load the reported riders'**
  String get actionLoadRiderReports;

  /// No description provided for @actionCloseRiderReports.
  ///
  /// In en, this message translates to:
  /// **'close the reports'**
  String get actionCloseRiderReports;

  /// No description provided for @riderReport.
  ///
  /// In en, this message translates to:
  /// **'Report {name}'**
  String riderReport(String name);

  /// No description provided for @riderReportHelp.
  ///
  /// In en, this message translates to:
  /// **'Only Velomine\'s admins read your words. {name} is not told.'**
  String riderReportHelp(String name);

  /// No description provided for @riderReportReason.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get riderReportReason;

  /// No description provided for @riderReportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent. An admin will read it.'**
  String get riderReportSent;

  /// No description provided for @riderBlock.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String riderBlock(String name);

  /// No description provided for @riderBlockBody.
  ///
  /// In en, this message translates to:
  /// **'You will not see each other\'s shared routes, and neither can see what the other shares with coaches. {name} is not told, and you both stay in the club.'**
  String riderBlockBody(String name);

  /// No description provided for @riderBlockAction.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get riderBlockAction;

  /// No description provided for @riderBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Blocked. You can undo it in Profile, under Activity privacy.'**
  String get riderBlockedMessage;

  /// No description provided for @riderUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get riderUnblock;

  /// No description provided for @blockedRidersTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked riders'**
  String get blockedRidersTitle;

  /// No description provided for @blockedRidersHelp.
  ///
  /// In en, this message translates to:
  /// **'You and a blocked rider do not see what the other shares.'**
  String get blockedRidersHelp;

  /// No description provided for @blockedRidersEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not blocked anyone.'**
  String get blockedRidersEmpty;

  /// No description provided for @riderReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reported riders'**
  String get riderReportsTitle;

  /// No description provided for @riderReportsClose.
  ///
  /// In en, this message translates to:
  /// **'Close report'**
  String get riderReportsClose;

  /// No description provided for @notificationRiderReported.
  ///
  /// In en, this message translates to:
  /// **'Someone reported {name}.'**
  String notificationRiderReported(String name);

  /// No description provided for @actionJoinAndroidTest.
  ///
  /// In en, this message translates to:
  /// **'send your address'**
  String get actionJoinAndroidTest;

  /// No description provided for @betaTitle.
  ///
  /// In en, this message translates to:
  /// **'Velomine is in beta'**
  String get betaTitle;

  /// No description provided for @betaBody.
  ///
  /// In en, this message translates to:
  /// **'Bugs can happen, and that\'s why it\'s free for now. Keep a copy of the ride files you care about, and tell us what breaks.'**
  String get betaBody;

  /// No description provided for @betaTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Have an Android phone? Help us get on Google Play.'**
  String get betaTestTitle;

  /// No description provided for @betaTestBody.
  ///
  /// In en, this message translates to:
  /// **'We need at least 12 testers for 14 days. The test isn\'t open yet: leave the address of your Google account and you get the invitation when it starts. Google receives it to let you in. You must be 18 or older.'**
  String get betaTestBody;

  /// No description provided for @betaTestEmail.
  ///
  /// In en, this message translates to:
  /// **'Your Google account address'**
  String get betaTestEmail;

  /// No description provided for @betaTestJoin.
  ///
  /// In en, this message translates to:
  /// **'Offer to test'**
  String get betaTestJoin;

  /// No description provided for @betaTestSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you. You get the invitation when the test starts.'**
  String get betaTestSent;

  /// No description provided for @betaAccept.
  ///
  /// In en, this message translates to:
  /// **'I understand, continue'**
  String get betaAccept;

  /// No description provided for @recorderLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Velomine uses your location'**
  String get recorderLocationTitle;

  /// No description provided for @recorderLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Velomine collects location data to record your route, distance and speed, even when the app is closed or not in use. It does so only from Start until you stop the activity.\n\nThe activity is saved on this phone and sent to your Velomine account. Your phone asks for permission next.'**
  String get recorderLocationBody;

  /// No description provided for @recorderLocationAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get recorderLocationAccept;

  /// No description provided for @recorderLocationDecline.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get recorderLocationDecline;

  /// No description provided for @privacyDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get privacyDocuments;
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
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
