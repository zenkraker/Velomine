// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navRides => 'Logbook';

  @override
  String get navActivities => 'Activities';

  @override
  String get navRoutes => 'Routes';

  @override
  String get routeRideThis => 'Ride this';

  @override
  String get actionLoadNext => 'load what you can ride today';

  @override
  String get actionPickRoute => 'choose this route for Next';

  @override
  String get actionUnpickRoute => 'take this route off Next';

  @override
  String get navPlan => 'Plan';

  @override
  String get navCondition => 'My Condition';

  @override
  String get conditionSubtitle =>
      'Every number Velomine uses. Changes save automatically.';

  @override
  String get conditionHeartTitle => 'Heart';

  @override
  String get conditionBodyTitle => 'Body';

  @override
  String get conditionHistory => 'History';

  @override
  String conditionFtpPerKilo(String perKilo, String weight) {
    return '$perKilo W/kg at $weight';
  }

  @override
  String get conditionNoPowerRides =>
      'No rides with power yet. Add your FTP if you know it.';

  @override
  String get conditionOptional => 'Optional · add if you know it';

  @override
  String get conditionSetByYou => 'Set by you';

  @override
  String conditionMaxHeartEstimate(int bpm) {
    return 'Estimated from your age: $bpm';
  }

  @override
  String conditionSuggests(String value, String date) {
    return 'Velomine suggests $value from your ride on $date';
  }

  @override
  String zonesPowerHeading(int count, String ftp) {
    return 'Power · $count zones from FTP $ftp W';
  }

  @override
  String zonesHeartThresholdHeading(int count, String bpm) {
    return 'Heart rate · $count zones from threshold $bpm bpm';
  }

  @override
  String zonesHeartMaxHeading(int count, String bpm) {
    return 'Heart rate · $count zones from maximum $bpm bpm';
  }

  @override
  String zoneBelow(int to, String unit) {
    return '< $to $unit';
  }

  @override
  String zoneAbove(int from, String unit) {
    return '> $from $unit';
  }

  @override
  String get workshopRowHelp => 'Every bike you ride and what it needs.';

  @override
  String get navGoals => 'Goals';

  @override
  String get navClubRides => 'Club activities';

  @override
  String get navSharing => 'Sharing';

  @override
  String get navTotals => 'Totals';

  @override
  String get nextEvent => 'Next event';

  @override
  String get dayUnit => 'day';

  @override
  String get daysUnit => 'days';

  @override
  String get privacyCardTitle => 'Your data is yours.';

  @override
  String get privacyCardBody => 'Private unless you share it.';

  @override
  String get ridesSubtitle => 'Your activities and races.';

  @override
  String get rideDetailTitle => 'Activity';

  @override
  String get navRecord => 'Record';

  @override
  String get navRecording => 'Recording';

  @override
  String get navRecordingPaused => 'Paused';

  @override
  String get navProgress => 'Progress';

  @override
  String get navWorkshop => 'Workshop';

  @override
  String get navAdmin => 'Admin';

  @override
  String get accountMenu => 'Account';

  @override
  String get recordPermissionHelp =>
      'Starting asks for your position and shows a notification while the activity records, even with the screen off.';

  @override
  String get rideNoData => 'No data';

  @override
  String get notifications => 'Notifications';

  @override
  String notificationsUnread(int count) {
    return 'Notifications, $count unread';
  }

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get signOut => 'Sign out';

  @override
  String themeTooltip(String name) {
    return 'Theme: $name';
  }

  @override
  String get themeSystem => 'Follow this device';

  @override
  String get themeLight => 'Day';

  @override
  String get themeDark => 'Night';

  @override
  String get appearanceLabel => 'Appearance';

  @override
  String get appearanceHelp => 'Available in every color theme.';

  @override
  String get paletteLabel => 'Color theme';

  @override
  String get paletteHelp => 'Sets your accent and surface palette.';

  @override
  String get paletteVolt => 'Volt';

  @override
  String get paletteRoad => 'Road';

  @override
  String get paletteGravel => 'Gravel';

  @override
  String get paletteMtb => 'MTB';

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get units => 'Units';

  @override
  String get unitsMetric => 'Metric (km, kg)';

  @override
  String get unitsImperial => 'Imperial (miles, lb)';

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get password => 'Password';

  @override
  String get passwordConfirmHint => 'Re-enter your password';

  @override
  String get passwordNewHint => 'At least 10 characters';

  @override
  String get nameHint => 'Alex Rivera';

  @override
  String get passwordSignInHint => 'Your password';

  @override
  String get name => 'Name';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get staySignedIn => 'Stay signed in';

  @override
  String get pressBackAgain => 'Press back again to exit';

  @override
  String get signInHelp => 'Sign in to see your activities and fitness.';

  @override
  String get signInTitle => 'Welcome back';

  @override
  String get signIn => 'Sign in';

  @override
  String get change => 'Change';

  @override
  String get tryAgain => 'Try again';

  @override
  String continueWith(String provider) {
    return 'Continue with $provider';
  }

  @override
  String get createAccount => 'Create an account';

  @override
  String get registerCaption => 'New account';

  @override
  String get createAccountAction => 'Create account';

  @override
  String get haveAccount => 'Already have an account';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get passwordHint =>
      'At least 10 characters, with an uppercase letter, a lowercase letter, and a number.';

  @override
  String get registeredReady =>
      'Your account is ready. Sign in to start riding.';

  @override
  String get registeredPending => 'An admin needs to approve your access.';

  @override
  String registeredCheckEmail(String email) {
    return 'Link sent to $email.';
  }

  @override
  String get resendShort => 'Resend';

  @override
  String get resendVerification => 'Send the link again';

  @override
  String get resendVerificationSent => 'Sent. It may take a minute to arrive.';

  @override
  String get resendVerificationTooMany =>
      'Too many requests. Try again in 15 minutes.';

  @override
  String get resendVerificationUnavailable =>
      'This server does not send email, so there is nothing to resend.';

  @override
  String get verifyEmailTitle => 'Confirm your email';

  @override
  String get verifyEmailContinue => 'Continue to sign in';

  @override
  String get verifyEmailReadyDetail =>
      'Sign in to start riding, view team plans, and log sessions.';

  @override
  String get verifyEmailReadyHeading => 'Your account is ready';

  @override
  String get verifyEmailReadySubtitle => 'Your Velomine account is active.';

  @override
  String get verifyEmailReadyTitle => 'Account ready';

  @override
  String get verifyEmailWorking => 'Confirming your address…';

  @override
  String get verifyEmailInvalid =>
      'This link is not valid or has expired. Sign in to ask for a new one.';

  @override
  String get verifyEmailSendAgain => 'Send a new link';

  @override
  String get verifyEmailResent => 'A new link is on its way.';

  @override
  String soloTrialActive(int days) {
    return 'Solo trial · $days days left';
  }

  @override
  String get soloTrialLastDay => 'Solo trial · last day';

  @override
  String get soloTrialEnded => 'Solo trial · ended';

  @override
  String get authEmailNotConfirmed => 'Confirm your email before signing in.';

  @override
  String get authWrongPassword => 'Email or password is incorrect.';

  @override
  String get authNotApproved =>
      'Your account is waiting for an admin to approve it.';

  @override
  String get authLockedOut =>
      'Too many failed attempts. Try again in 5 minutes.';

  @override
  String get authSignUpClosed => 'New registrations are closed on this server.';

  @override
  String get authWeakPassword =>
      'The password needs at least 10 characters, with an uppercase letter, a lowercase letter, and a number.';

  @override
  String get authEmailTaken => 'An account with this email already exists.';

  @override
  String get authUnavailable => 'Could not reach the server. Try again.';

  @override
  String get authWrongCode =>
      'That code didn’t match. Check your app and try again.';

  @override
  String get twoFactorTitle => 'Two-factor sign-in';

  @override
  String get twoFactorStepTitle => 'Enter your code';

  @override
  String twoFactorHelp(String email) {
    return 'Enter the 6-digit code from your authenticator app for $email.';
  }

  @override
  String get twoFactorCode => 'Verification code';

  @override
  String get twoFactorRecoveryHint => 'Or enter an 8-character recovery code.';

  @override
  String get twoFactorCodeHint => '000 000';

  @override
  String get twoFactorVerify => 'Verify';

  @override
  String get twoFactorStateOn => 'Two-factor sign-in is on.';

  @override
  String get twoFactorIntro =>
      'After your password, you enter a code from your authenticator app. It is optional, and you can turn it off again.';

  @override
  String get twoFactorNoPassword =>
      'This account signs in with single sign-on, so it already has a second step.';

  @override
  String get twoFactorStartSetup => 'Start setup';

  @override
  String get twoFactorKeyHelp =>
      'Type this key into your authenticator app, then enter the code it shows.';

  @override
  String get twoFactorKey => 'Key';

  @override
  String get twoFactorPassword => 'Your password';

  @override
  String get twoFactorCodeLabel => 'Code from the app';

  @override
  String get twoFactorEnable => 'Turn on';

  @override
  String get twoFactorDisable => 'Turn off';

  @override
  String get twoFactorRegenerate => 'New recovery codes';

  @override
  String get twoFactorRecoveryTitle => 'Recovery codes';

  @override
  String get twoFactorRecoveryHelp =>
      'Save them somewhere safe. Each works once, in place of the app code.';

  @override
  String get twoFactorSetupTitle => 'Set up an authenticator';

  @override
  String get ssoEmailNotVerified =>
      'Your sign-in provider has not verified your email address.';

  @override
  String get ssoNoAccount =>
      'There is no account for you here yet. Ask an admin.';

  @override
  String get ssoLockedOut =>
      'This account is locked. Try again in a few minutes.';

  @override
  String get ssoNoEmail =>
      'Your sign-in provider did not share an email address.';

  @override
  String get ssoFailed => 'Single sign-on did not work. Try again.';

  @override
  String get ssoGeneric => 'single sign-on';

  @override
  String get setupTitle => 'Connect to a server';

  @override
  String get setupCaption => 'Connection';

  @override
  String get setupServerAddress => 'Server address';

  @override
  String get setupServerHint => 'https://club.velomine.eu';

  @override
  String get setupHttpsHint =>
      'HTTPS is recommended for sign-in and activity sync.';

  @override
  String get setupInsecure =>
      'This address is not encrypted. Use it only on a network you trust, or ask your admin for an https address.';

  @override
  String get setupConnect => 'Connect';

  @override
  String get setupHelp =>
      'Enter your club or self-hosted Velomine server address.';

  @override
  String get setupInvalidAddress =>
      'Enter a valid server address, for example https://club.velomine.eu.';

  @override
  String get setupUnreachable =>
      'Could not reach this server. Check the address and try again.';

  @override
  String get setupSaveFailed => 'Could not save the address. Try again.';

  @override
  String get failureRejected =>
      'The server did not accept that. Check the values.';

  @override
  String get failureMissing => 'It no longer exists.';

  @override
  String get failureConflict => 'That is not allowed.';

  @override
  String get failureMail =>
      'The mail server did not accept it. Check the email settings.';

  @override
  String get failureWrongConfirmation =>
      'That does not match. Nothing was deleted.';

  @override
  String get failureLastAdmin =>
      'You are the only admin. Make someone else an admin first.';

  @override
  String get failureSoleClubOwner =>
      'This account owns a club with other members. The server admin must make another member the owner first.';

  @override
  String get failureSessionEnded => 'Your session ended. Sign in again.';

  @override
  String get failureForbidden => 'Your account may not do that.';

  @override
  String get failureDemoLocked =>
      'This is switched off in the demo, because everyone shares these accounts.';

  @override
  String get failureTooMany =>
      'Too many requests. Wait a moment and try again.';

  @override
  String get failureUnreachable => 'Could not reach the server. Try again.';

  @override
  String failureFailed(String action, int code) {
    return 'Could not $action ($code). Try again.';
  }

  @override
  String get actionGeneral => 'do that';

  @override
  String get actionLoadRides => 'load your activities';

  @override
  String get actionUploadRide => 'upload this file';

  @override
  String get actionLoadRide => 'load this activity';

  @override
  String get actionChangeRideBike => 'change the bike';

  @override
  String get actionDeleteRide => 'delete the activity';

  @override
  String get actionLoadBikes => 'load your bikes';

  @override
  String get actionAddBike => 'add the bike';

  @override
  String get actionLoadBike => 'load this bike';

  @override
  String get actionSaveBike => 'save the bike';

  @override
  String get actionSetDefaultBike => 'set the default';

  @override
  String get actionDeleteBike => 'delete the bike';

  @override
  String get actionAddPart => 'add the part';

  @override
  String get actionSavePart => 'save the part';

  @override
  String get actionRemovePart => 'remove the part';

  @override
  String get actionLoadProgress => 'load your progress';

  @override
  String get actionAddGoal => 'add the goal';

  @override
  String get actionChangeGoal => 'change the goal';

  @override
  String get actionDeleteGoal => 'delete the goal';

  @override
  String get actionSaveWellbeing => 'save how you feel';

  @override
  String get actionSetFtp => 'set your FTP';

  @override
  String get actionLoadAdmin => 'load the admin pages';

  @override
  String get actionReloadAccounts => 'reload the accounts';

  @override
  String get actionApproveAccount => 'approve the account';

  @override
  String get actionChangeRoles => 'change the roles';

  @override
  String get actionLockAccount => 'lock the account';

  @override
  String get actionUnlockAccount => 'unlock the account';

  @override
  String get actionDeleteAccount => 'delete the account';

  @override
  String get actionSendTestEmail => 'send the test email';

  @override
  String get actionSaveSettings => 'save the settings';

  @override
  String get actionLoadProfile => 'load your profile';

  @override
  String get actionPrepareData => 'prepare your data';

  @override
  String get actionSaveProfile => 'save your profile';

  @override
  String get actionLoadNotifications => 'load your notifications';

  @override
  String get actionMarkRead => 'mark it read';

  @override
  String get actionMarkAllRead => 'mark them read';

  @override
  String get actionLoadClub => 'load your club';

  @override
  String get actionJoinClub => 'join the club';

  @override
  String get actionLeaveClub => 'leave the club';

  @override
  String get actionRotateJoinCode => 'make a new join code';

  @override
  String get actionChangeClubRole => 'change the member\'s role';

  @override
  String get actionLoadAdminClubs => 'load the clubs';

  @override
  String get actionCreateClub => 'create the club';

  @override
  String get actionUpdateClub => 'change the club';

  @override
  String get actionSetClubOwner => 'name the owner';

  @override
  String get actionLoadSharing => 'load your sharing choices';

  @override
  String get actionSaveSharing => 'save your sharing choices';

  @override
  String get actionLoadPrivacy => 'load your privacy choices';

  @override
  String get actionSavePrivacy => 'save your privacy choices';

  @override
  String get actionLoadConnections => 'load your connected services';

  @override
  String get actionChangeConnection => 'change this connection';

  @override
  String get actionLoadAthletes => 'load the athletes';

  @override
  String get actionLoadAthlete => 'load the athlete';

  @override
  String get actionLoadCoachRide => 'load this activity';

  @override
  String get navClub => 'Club';

  @override
  String get joinTitle => 'Join a club';

  @override
  String get joinCode => 'Join code';

  @override
  String get joinAction => 'Join';

  @override
  String get joinSkip => 'Continue without a club';

  @override
  String get joinInvalid =>
      'That code is not right, or the club is not taking new members.';

  @override
  String get joinAlready => 'You\'re already in a club.';

  @override
  String get clubJoinWithCode => 'Join with a code';

  @override
  String get clubSubtitle => 'Your club, its activities and the people in it.';

  @override
  String get clubInactive => 'This club is not active. Joining is closed.';

  @override
  String get clubOwner => 'Owner';

  @override
  String get clubCoach => 'Coach';

  @override
  String get clubMemberRole => 'Rider';

  @override
  String get clubMembers => 'Members';

  @override
  String clubMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get clubJoinCode => 'Join code';

  @override
  String get clubJoinCodeHelp =>
      'Share this code or the link with the people who should join.';

  @override
  String get clubNewCode => 'Regenerate join code';

  @override
  String get clubNewCodeConfirm =>
      'The old code stops working at once. Continue?';

  @override
  String get clubAthletesHelp =>
      'View shared activities, readiness, and training load for club athletes.';

  @override
  String get clubLeave => 'Leave club';

  @override
  String get clubLeaveTitle => 'Leave this club?';

  @override
  String get clubLeaveBody =>
      'You can join again with a new code. Your activities stay yours.';

  @override
  String get clubOwnerCannotLeave =>
      'The owner cannot leave. Ask the server admin to name another owner first.';

  @override
  String get clubMakeCoach => 'Make coach';

  @override
  String get clubMakeMember => 'Make rider';

  @override
  String clubMemberJoined(String date) {
    return 'Joined $date';
  }

  @override
  String get clubCopy => 'Copy';

  @override
  String get sharingTitle => 'What you share';

  @override
  String get sharingHelp =>
      'Only what you turn on leaves your account. Your club always sees your name and place in the roster.';

  @override
  String get shareRides => 'Activities';

  @override
  String get shareAnalytics => 'Training';

  @override
  String get shareRoutes => 'Routes';

  @override
  String get routesNeedRides =>
      'Turn on activities first; routes add the map to them.';

  @override
  String get shareStatsConfirmTitle => 'Share with your coaches?';

  @override
  String get shareStatsConfirmBody =>
      'Your coaches will see every number of your activities: power, heart rate, speed, cadence, elevation, temperature, and the training built from them. They only read; your activities stay yours to change or delete. The map needs Routes, and even then the start, the end and your saved places stay hidden.';

  @override
  String get shareWellbeingConfirmTitle =>
      'Share your wellbeing with your coaches?';

  @override
  String get shareWellbeingConfirmBody =>
      'Your coaches will see your daily check-in scores and how hard each activity felt. This is health data, so we ask you first. Your notes stay private, and you can stop sharing at any time.';

  @override
  String get shareConfirmAction => 'Share';

  @override
  String get privacyTitle => 'Activity privacy';

  @override
  String get privacyHelp =>
      'What your club and coaches never see of your routes. You always see everything.';

  @override
  String get privacyTrimTitle => 'Hide the start and end';

  @override
  String get privacyTrimStart => 'Start';

  @override
  String get privacyTrimEnd => 'End';

  @override
  String get privacyTrimHelp =>
      'Metres hidden at the start and end of every activity. 0 keeps everything.';

  @override
  String get privacyZonesTitle => 'Saved places';

  @override
  String get privacyZonesHelp =>
      'Every activity hides up to a mile around these places, and the route line breaks there. At most ten places.';

  @override
  String get privacyZonesEmpty => 'No saved places yet.';

  @override
  String get privacyAddZone => 'Add a place';

  @override
  String get privacyZoneName => 'Name';

  @override
  String get privacyZoneRadius => 'Radius';

  @override
  String get privacyZoneRadiusHelp =>
      '200 to 1609 metres, that is 0.1 to 1.0 miles.';

  @override
  String privacyZoneDelete(String name) {
    return 'Remove $name';
  }

  @override
  String get privacyErrorRadius =>
      'Choose a radius from 200 to 1609 metres (0.1 to 1.0 miles).';

  @override
  String get privacyErrorName => 'Give the place a name.';

  @override
  String get privacyErrorTrim =>
      'Choose 0 to 5000 metres for each end (0 to 3.1 miles).';

  @override
  String get privacyRidePrivacy => 'Activity privacy';

  @override
  String get privacyRidePrivacyHelp => 'What your coach and shared links see.';

  @override
  String get viewsTitle => 'Who looked';

  @override
  String get viewsEmpty => 'Nobody has looked yet.';

  @override
  String get athletesTitle => 'Athletes';

  @override
  String get athletesSubtitle =>
      'The members who share their activities or training with you.';

  @override
  String get athletesEmpty =>
      'No athletes are sharing with you yet. Members turn sharing on in their Club tab.';

  @override
  String lastRideOn(String date) {
    return 'Last activity $date';
  }

  @override
  String get days7 => '7 days';

  @override
  String get days42 => '42 days';

  @override
  String get sharesRides => 'Activities';

  @override
  String get sharesTraining => 'Training';

  @override
  String get sharesRoutes => 'Routes';

  @override
  String get coachAthleteNotFound => 'This athlete is not sharing with you.';

  @override
  String get coachRideNotFound => 'This activity is not shared with you.';

  @override
  String get coachReadOnly => 'Shared by the athlete, read-only.';

  @override
  String get coachNoRides => 'No activities shared yet.';

  @override
  String get coachPlan => 'Plan';

  @override
  String coachPlanPlannedRidden(String planned, String ridden) {
    return '$planned planned · $ridden ridden';
  }

  @override
  String get routeNotShared => 'The athlete has not shared the route.';

  @override
  String get adminClubs => 'Clubs';

  @override
  String get adminCreateClub => 'Create club';

  @override
  String get adminClubName => 'Club name';

  @override
  String get adminClubOwnerEmail => 'Owner\'s email';

  @override
  String get adminClubOwnerHelp =>
      'An existing account, which becomes the club\'s owner.';

  @override
  String get adminClubActive => 'Active';

  @override
  String get adminClubInactive => 'Inactive';

  @override
  String get adminClubPlanEnded => 'Plan ended';

  @override
  String get adminClubActivate => 'Activate club';

  @override
  String get adminClubDeactivate => 'Deactivate club';

  @override
  String get adminClubActiveHelp =>
      'An inactive club keeps its members and activities, but nobody can join it until it is turned back on.';

  @override
  String get adminPeopleAndRides => 'People and activities';

  @override
  String get adminServer => 'Server';

  @override
  String get adminClubJoinCode => 'Join code';

  @override
  String get adminNoClubs => 'No clubs yet. Create the first one.';

  @override
  String get changeOwner => 'Change owner';

  @override
  String get chooseOwner => 'Choose the new owner';

  @override
  String get errorClubName => 'Give the club a name.';

  @override
  String get errorClubOwner => 'Enter the owner\'s email.';

  @override
  String notificationRideReady(String subject) {
    return 'Your activity $subject is ready.';
  }

  @override
  String notificationRideFailed(String subject) {
    return '$subject could not be read.';
  }

  @override
  String notificationRideDuplicate(String subject) {
    return '$subject was already uploaded, so it is hidden.';
  }

  @override
  String notificationSignupWaiting(String subject) {
    return '$subject signed up and is waiting for approval.';
  }

  @override
  String notificationPartSoon(String subject) {
    return '$subject is nearly worn.';
  }

  @override
  String notificationPartWorn(String subject) {
    return '$subject is worn out. Time to replace it.';
  }

  @override
  String get rideErrorCorrupt => 'The file is damaged or incomplete.';

  @override
  String get rideErrorInvalid => 'This is not an activity file.';

  @override
  String get rideErrorUnsupported =>
      'Only FIT, GPX and TCX files are supported.';

  @override
  String get rideErrorNotCycling => 'This is not a cycling activity.';

  @override
  String get rideErrorNoTimestamps => 'The file has no timestamps.';

  @override
  String get rideErrorNoRecords => 'The file has no usable activity data.';

  @override
  String get rideErrorTooLarge => 'The file is too large.';

  @override
  String get rideErrorUnknown => 'The server could not read this file.';

  @override
  String get uploadRide => 'Upload activity';

  @override
  String get uploading => 'Uploading…';

  @override
  String get bulkDropTitle => 'Drop to add your activities';

  @override
  String get bulkDropHint =>
      'Files or a whole folder: .fit, .gpx and .tcx files are read, also zipped (.gz).';

  @override
  String get bulkTitle => 'Adding activities from files';

  @override
  String get bulkScanning => 'Looking through the files…';

  @override
  String bulkProgress(int done, int total) {
    return 'Reading $done of $total';
  }

  @override
  String get bulkCancel => 'Cancel';

  @override
  String get bulkStopping => 'Stopping…';

  @override
  String get bulkDone => 'All files read';

  @override
  String get bulkStopped => 'Stopped before the end';

  @override
  String bulkAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new activities',
      one: '1 new activity',
      zero: 'No new activities',
    );
    return '$_temp0';
  }

  @override
  String bulkAlreadyHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities were already here',
      one: '1 activity was already here',
    );
    return '$_temp0';
  }

  @override
  String bulkUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files could not be read',
      one: '1 file could not be read',
    );
    return '$_temp0';
  }

  @override
  String bulkSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files skipped: not activity files',
      one: '1 file skipped: not an activity file',
    );
    return '$_temp0';
  }

  @override
  String bulkNotRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files were not read',
      one: '1 file was not read',
    );
    return '$_temp0';
  }

  @override
  String bulkAndMore(int count) {
    return 'and $count more';
  }

  @override
  String get bulkClose => 'Close';

  @override
  String get bulkSignedOut => 'Sign in first, then add your activities again.';

  @override
  String get bulkNothing =>
      'No activity files found. Velomine reads .fit, .gpx and .tcx files, also zipped (.gz).';

  @override
  String get bulkWaiting => 'Waiting a moment, the server is busy…';

  @override
  String incomingAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities added. They will upload in the background.',
      one: '1 activity added. It will upload in the background.',
    );
    return '$_temp0';
  }

  @override
  String incomingAlreadyHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities were already here.',
      one: '1 activity was already here.',
    );
    return '$_temp0';
  }

  @override
  String incomingRejectedOne(String name) {
    return '$name is not an activity file and was skipped.';
  }

  @override
  String incomingRejectedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files are not activity files and were skipped.',
      one: '1 file is not an activity file and was skipped.',
    );
    return '$_temp0';
  }

  @override
  String incomingSignedOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities are kept. Sign in and they will upload.',
      one: '1 activity is kept. Sign in and it will upload.',
    );
    return '$_temp0';
  }

  @override
  String get incomingOpen => 'Activity list';

  @override
  String get noRides => 'No activities yet. Upload a FIT, GPX or TCX file.';

  @override
  String get loadMore => 'Load more';

  @override
  String get readingFile => 'Reading the file…';

  @override
  String get delete => 'Delete';

  @override
  String get deleteRideTitle => 'Delete activity?';

  @override
  String get deleteRideBody =>
      'The activity, its charts and the file you uploaded are removed. This cannot be undone.';

  @override
  String get keepIt => 'Keep it';

  @override
  String get rideNotFound =>
      'This activity does not exist, or it is not yours.';

  @override
  String get couldNotLoadRide => 'Could not load this activity.';

  @override
  String get trainingHint =>
      'Set your maximum heart rate and FTP in My Condition to see zones and training load.';

  @override
  String get heartRateZones => 'Heart rate zones';

  @override
  String heartRateZonesFromThreshold(String bpm) {
    return 'Zones from your threshold heart rate ($bpm bpm)';
  }

  @override
  String heartRateZonesFromMax(String bpm) {
    return 'Zones from your maximum heart rate ($bpm bpm)';
  }

  @override
  String heartRateZonesFromMaxEstimated(String bpm) {
    return 'Zones from your maximum heart rate ($bpm bpm, estimated)';
  }

  @override
  String get powerZones => 'Power zones';

  @override
  String get zonesTitle => 'Zones';

  @override
  String get zonesEdit => 'Edit';

  @override
  String get zonesEditTitle => 'Your zones';

  @override
  String get zonesEditHelp =>
      'Upper limit of each zone (W or bpm), scaled from your FTP and max HR.';

  @override
  String zonesLimitLabel(int zone) {
    return 'Zone $zone up to';
  }

  @override
  String get zonesInvalidLimit =>
      'Type a whole number above zero for every zone.';

  @override
  String get zonesNotRising =>
      'Each zone\'s limit must be higher than the one before it.';

  @override
  String get zonesBackToAutomatic => 'Back to automatic';

  @override
  String get zonesResetTitle => 'Use the standard zones?';

  @override
  String get zonesResetBody =>
      'Your own limits are removed for every zone, and the standard ones apply again.';

  @override
  String get zonesResetAction => 'Use the standard zones';

  @override
  String get zonesCustom => 'Your own limits';

  @override
  String get momentHint =>
      'Move over a chart, or touch and drag, to see the values along the activity.';

  @override
  String momentAt(String time, String distance) {
    return 'At $time$distance';
  }

  @override
  String get rideNumbers => 'Numbers';

  @override
  String get statDistance => 'Distance';

  @override
  String get statMovingTime => 'Moving time';

  @override
  String get statElapsedTime => 'Elapsed time';

  @override
  String get statClimbing => 'Climbing';

  @override
  String get statDescending => 'Descending';

  @override
  String get statAverageSpeed => 'Average speed';

  @override
  String get statTopSpeed => 'Top speed';

  @override
  String get statAveragePower => 'Average power';

  @override
  String get statNormalizedPower => 'Normalized power';

  @override
  String get statMaxPower => 'Max power';

  @override
  String get statIntensity => 'Intensity';

  @override
  String get statTss => 'TSS';

  @override
  String get statTrimp => 'TRIMP';

  @override
  String get statEffortScore => 'Effort score';

  @override
  String get effortFromPower => 'From your power';

  @override
  String get effortFromHeartRate => 'From your heart rate';

  @override
  String get effortFromFeel => 'From how hard it felt';

  @override
  String get effortFromEstimated => 'From estimated watts';

  @override
  String get statEfficiency => 'Efficiency factor';

  @override
  String get statDecoupling => 'Decoupling';

  @override
  String get statAverageHeartRate => 'Average heart rate';

  @override
  String get statMaxHeartRate => 'Max heart rate';

  @override
  String get statAverageCadence => 'Average cadence';

  @override
  String get speedFromGps => 'Speed is worked out from GPS positions.';

  @override
  String get loadHint =>
      'TSS uses your FTP. TRIMP is Edwards\' zone-weighted score: the minutes in each heart-rate zone, weighted from 1 to 5.';

  @override
  String zoneSemantics(int zone, String range, String duration) {
    return 'Zone $zone, $range, $duration';
  }

  @override
  String zoneRange(int from, int to, String unit) {
    return '$from–$to $unit';
  }

  @override
  String zoneRangeOpen(int from, String unit) {
    return '≥ $from $unit';
  }

  @override
  String zoneName(String zone) {
    String _temp0 = intl.Intl.selectLogic(zone, {
      '1': 'Z1 Recovery',
      '2': 'Z2 Endurance',
      '3': 'Z3 Tempo',
      '4': 'Z4 Threshold',
      '5': 'Z5 VO2max',
      '6': 'Z6 Anaerobic',
      '7': 'Z7 Neuromuscular',
      'other': 'Zone',
    });
    return '$_temp0';
  }

  @override
  String get bike => 'Bike';

  @override
  String get noBike => 'No bike';

  @override
  String get mapOfRoute => 'Map of the route';

  @override
  String get mapVirtualWorld =>
      'Virtual world: the line is drawn without a map.';

  @override
  String get heartRateOnMap => 'Show heart rate on the map';

  @override
  String mapHeartRateHint(int min, int max) {
    return 'Route colour shows heart rate from $min to $max bpm';
  }

  @override
  String mapHeartRateLegend(int min, int max) {
    return '$min–$max bpm';
  }

  @override
  String get seriesElevation => 'Elevation';

  @override
  String get seriesSpeed => 'Speed';

  @override
  String get seriesPower => 'Power';

  @override
  String get seriesHeartRate => 'Heart rate';

  @override
  String get seriesCadence => 'Cadence';

  @override
  String chartSemantics(String name, String low, String average, String high) {
    return '$name chart: lowest $low, average $average, highest $high';
  }

  @override
  String chartAverageMax(String average, String max) {
    return 'avg $average · max $max';
  }

  @override
  String get addBike => 'Add bike';

  @override
  String get noBikes =>
      'No bikes yet. Add one to keep track of its distance and the wear on its parts. New activities are given your default bike.';

  @override
  String get defaultBike => 'Default';

  @override
  String get archived => 'Archived';

  @override
  String get deleteBikeTitle => 'Delete this bike?';

  @override
  String get deleteBikeBody =>
      'The bike and its parts are removed. Your activities stay, but they will no longer say which bike you rode. To keep the history, archive the bike instead.';

  @override
  String removePartTitle(String name) {
    return 'Remove $name from the list?';
  }

  @override
  String get removePartBody =>
      'Its history is deleted. To keep it, use Replace, which retires the part but keeps its wear.';

  @override
  String get remove => 'Remove';

  @override
  String get bikeNotFound => 'This bike does not exist, or it is not yours.';

  @override
  String wheelLabel(int mm) {
    return 'wheel $mm mm';
  }

  @override
  String get metricPower => 'Power';

  @override
  String get statRides => 'Activities';

  @override
  String get edit => 'Edit';

  @override
  String get makeDefault => 'Make default';

  @override
  String get archive => 'Archive';

  @override
  String get restore => 'Restore';

  @override
  String get parts => 'Parts';

  @override
  String get totals => 'Totals';

  @override
  String get addPartAction => 'Add part';

  @override
  String get noParts =>
      'No parts yet. Add the chain, tyres or brake pads to see how worn they are.';

  @override
  String get wearReplace => 'Replace it';

  @override
  String get wearSoon => 'Getting worn';

  @override
  String get wearReplaced => 'Replaced';

  @override
  String get wearGood => 'Good';

  @override
  String wearDistance(String used, String expected) {
    return '$used of $expected';
  }

  @override
  String wearHours(String used, String expected) {
    return '$used of $expected h';
  }

  @override
  String wearMonths(String used, int expected) {
    return '$used of $expected months';
  }

  @override
  String wearNoLimit(String distance, String hours) {
    return '$distance · $hours h, no limit set';
  }

  @override
  String wearPercent(int percent) {
    return '$percent% worn';
  }

  @override
  String installedOn(String date) {
    return 'Installed $date';
  }

  @override
  String installedAndRemoved(String installed, String removed) {
    return 'Installed $installed · removed $removed';
  }

  @override
  String get replace => 'Replace';

  @override
  String get addBikeTitle => 'Add a bike';

  @override
  String get editBikeTitle => 'Edit bike';

  @override
  String get kind => 'Kind';

  @override
  String get brand => 'Brand';

  @override
  String get model => 'Model';

  @override
  String get modelYear => 'Model year';

  @override
  String get buildSpec => 'Build or spec';

  @override
  String get frameSize => 'Frame size';

  @override
  String get modelYearHelper => 'Such as 2023. Optional.';

  @override
  String get buildSpecHelper =>
      'Such as SL 7, Comp or the groupset name. Optional.';

  @override
  String get frameSizeHelper => '56, M or 17.5\".';

  @override
  String get wheelCircumference => 'Wheel circumference (mm)';

  @override
  String get wheelHelper =>
      'Typical values below; measure one roll of your own wheel for the exact number.';

  @override
  String get initialDistance => 'Distance before Velomine (km)';

  @override
  String get initialHelper =>
      'For a bike you already rode. Leave empty for a new one.';

  @override
  String get purchaseDate => 'Purchase date (optional)';

  @override
  String get errorBikeName => 'Give the bike a name.';

  @override
  String get errorModelYear => 'The model year is 1900 to 2100, or empty.';

  @override
  String get errorWheelRange => 'The wheel circumference is 1000 to 2600 mm.';

  @override
  String get errorInitialDistance =>
      'Distance before Velomine must be 0 or more.';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String replacePartTitle(String name) {
    return 'Replace $name';
  }

  @override
  String get editPartTitle => 'Edit part';

  @override
  String get addPartTitle => 'Add a part';

  @override
  String get partLabel => 'Part';

  @override
  String get findPart => 'Find a known part';

  @override
  String get findPartHint => 'Brand, model or part number';

  @override
  String get mpn => 'Part number (MPN)';

  @override
  String get gtin => 'Barcode (GTIN)';

  @override
  String get mpnHelper => 'The code on the part, such as CN-M8100. Optional.';

  @override
  String get gtinHelper => 'The number under the barcode on the box. Optional.';

  @override
  String get stillOnBike => 'Still on the bike';

  @override
  String removedOn(String date) {
    return 'Removed $date';
  }

  @override
  String get putBackOnBike => 'Put it back on the bike';

  @override
  String get partLimitsHelp =>
      'Replace it when it reaches the first of these limits. Typical values are only a starting point; leave a field empty for no limit.';

  @override
  String get hours => 'hours';

  @override
  String get months => 'months';

  @override
  String get errorChoosePart => 'Choose what kind of part it is.';

  @override
  String get errorLimits => 'Limits must be numbers above 0, or empty.';

  @override
  String get errorRemovedBeforeInstalled =>
      'It cannot be removed before it was installed.';

  @override
  String get errorGtin =>
      'A GTIN is 8, 12, 13 or 14 digits with a valid check digit.';

  @override
  String get bikeKindRoad => 'Road';

  @override
  String get bikeKindGravel => 'Gravel';

  @override
  String get bikeKindMountain => 'Mountain';

  @override
  String get bikeKindEbike => 'E-bike';

  @override
  String get bikeKindTimeTrial => 'Time trial';

  @override
  String get bikeKindTrack => 'Track';

  @override
  String get bikeKindCity => 'Commuter';

  @override
  String get bikeKindOther => 'Other';

  @override
  String get partChain => 'Chain';

  @override
  String get partCassette => 'Cassette';

  @override
  String get partChainring => 'Chainring';

  @override
  String get partCrankset => 'Crankset';

  @override
  String get partBottomBracket => 'Bottom bracket';

  @override
  String get partFrontDerailleur => 'Front derailleur';

  @override
  String get partRearDerailleur => 'Rear derailleur';

  @override
  String get partDerailleurHanger => 'Derailleur hanger';

  @override
  String get partShifters => 'Shifters';

  @override
  String get partShiftCables => 'Shift cables';

  @override
  String get partPedals => 'Pedals';

  @override
  String get partFrontTire => 'Front tire';

  @override
  String get partRearTire => 'Rear tire';

  @override
  String get partTubelessSealant => 'Tubeless sealant';

  @override
  String get partInnerTubes => 'Inner tubes';

  @override
  String get partWheelset => 'Wheelset';

  @override
  String get partHubService => 'Hub service';

  @override
  String get partFrontBrakePads => 'Front brake pads';

  @override
  String get partRearBrakePads => 'Rear brake pads';

  @override
  String get partFrontRotor => 'Front rotor';

  @override
  String get partRearRotor => 'Rear rotor';

  @override
  String get partBrakeFluid => 'Brake fluid';

  @override
  String get partBrakeCables => 'Brake cables';

  @override
  String get partHandlebarTape => 'Handlebar tape or grips';

  @override
  String get partHandlebar => 'Handlebar';

  @override
  String get partStem => 'Stem';

  @override
  String get partHeadset => 'Headset';

  @override
  String get partSaddle => 'Saddle';

  @override
  String get partSeatpost => 'Seatpost';

  @override
  String get partForkService => 'Fork service';

  @override
  String get partShockService => 'Rear shock service';

  @override
  String get partDropperPostService => 'Dropper post service';

  @override
  String get partEBattery => 'E-bike battery';

  @override
  String get partEMotor => 'E-bike motor';

  @override
  String get partOther => 'Other part';

  @override
  String get partGroupDrivetrain => 'Drivetrain';

  @override
  String get partGroupWheels => 'Wheels';

  @override
  String get partGroupBrakes => 'Brakes';

  @override
  String get partGroupCockpit => 'Cockpit';

  @override
  String get partGroupSuspension => 'Suspension';

  @override
  String get partGroupElectric => 'Electric';

  @override
  String get partGroupOther => 'Other';

  @override
  String get periodWeeks => 'Weeks';

  @override
  String get periodMonths => 'Months';

  @override
  String get periodYears => 'Years';

  @override
  String get thisWeek => 'This week';

  @override
  String get thisMonth => 'This month';

  @override
  String get thisYear => 'This year';

  @override
  String get periodWordWeek => 'week';

  @override
  String get periodWordMonth => 'month';

  @override
  String get periodWordYear => 'year';

  @override
  String get goals => 'Goals';

  @override
  String get goalMetricDistance => 'Distance';

  @override
  String get goalMetricElevation => 'Climbing';

  @override
  String get goalMetricTime => 'Riding time';

  @override
  String get goalMetricRides => 'Activities';

  @override
  String get goalUnitRides => 'activities';

  @override
  String goalRideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities',
      one: '1 activity',
      zero: 'No activities',
    );
    return '$_temp0';
  }

  @override
  String get goalTarget => 'Target';

  @override
  String get errorGoalTarget => 'Enter a target above 0.';

  @override
  String get goalReached => 'Reached';

  @override
  String goalPercent(int percent) {
    return '$percent %';
  }

  @override
  String goalLeft(Object value) {
    return '$value to go';
  }

  @override
  String chartAverage(String value) {
    return 'Average $value';
  }

  @override
  String totalsSemanticsMeasure(String measure, String period, String value) {
    return '$measure per $period. This $period: $value.';
  }

  @override
  String get fitnessTrendRising => 'Your fitness is rising.';

  @override
  String get fitnessTrendFalling => 'Your fitness is falling.';

  @override
  String get noEventPlanned =>
      'No event planned. Add one to see the days to go.';

  @override
  String get totalsEmpty =>
      'No activities yet. Upload or record an activity to see your totals.';

  @override
  String get progressFilterTitle => 'Filter progress';

  @override
  String get totalsTitleWeekly => 'Distance per week';

  @override
  String get totalsTitleMonthly => 'Distance per month';

  @override
  String get totalsTitleYearly => 'Distance per year';

  @override
  String get totalsShowEarlier => 'Show earlier';

  @override
  String get loadZones => 'Zones';

  @override
  String get loadDaily => 'Daily';

  @override
  String get loadIntensityTitle => 'Load & intensity';

  @override
  String loadTssRange(int days) {
    return '${days}d TSS';
  }

  @override
  String get loadNotesTitle => 'How the load is counted';

  @override
  String get range30Days => '30 days';

  @override
  String get range90Days => '90 days';

  @override
  String get rangeOneYear => '1 year';

  @override
  String get trainingLoadHint =>
      'Set your FTP or wear a heart-rate strap, then upload an activity to see training load.';

  @override
  String get fitnessHeartRateLoad =>
      'Includes activities scored from heart rate.';

  @override
  String get trimpHelp =>
      'TRIMP weights each heart-rate zone from 1 to 5 (Edwards).';

  @override
  String get fitnessFatigueForm => 'Fitness, fatigue and form';

  @override
  String get fitness => 'Fitness';

  @override
  String get fatigue => 'Fatigue';

  @override
  String get form => 'Form';

  @override
  String fitnessSemantics(int fitness, int fatigue, int form) {
    return 'Fitness $fitness, fatigue $fatigue, form $form.';
  }

  @override
  String get dailyLoad => 'Daily load';

  @override
  String dailyLoadSemantics(int days) {
    return 'Effort score of each day for the last $days days.';
  }

  @override
  String get dailyLoadEmpty =>
      'No training load in this range. Activities with power or heart rate add to it.';

  @override
  String get trainingLoadHelp =>
      'Fitness averages the last 42 days of load, fatigue the last 7. Form is fitness minus fatigue.';

  @override
  String get trainingMonotonous =>
      'Every day was about as hard this week. An easy day helps you adapt.';

  @override
  String get trainingHeavyWeek => 'This week was much heavier than usual.';

  @override
  String trainingStrain(String monotony, String strain) {
    return 'Monotony $monotony · Strain $strain';
  }

  @override
  String get accountSearch => 'Find an account';

  @override
  String get clearSearch => 'Clear the search';

  @override
  String get adminAccounts => 'Accounts';

  @override
  String get adminSettings => 'Settings';

  @override
  String get authOr => 'or';

  @override
  String get adminOverview => 'Overview';

  @override
  String get adminOverviewSubtitle => 'This server at a glance.';

  @override
  String get adminAccountsSubtitle => 'Accounts on this server.';

  @override
  String get adminClubsSubtitle => 'Clubs on this server.';

  @override
  String get adminSettingsSubtitle => 'How this server works.';

  @override
  String deleteUserTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String deleteUserBody(String email) {
    return 'This deletes the account of $email for good: their activities, bikes, goals and the activity files. If they are their club\'s only member, the club is deleted too. It cannot be undone.';
  }

  @override
  String get waitingForApproval => 'Waiting for approval';

  @override
  String get nonePending => 'No accounts are waiting for approval.';

  @override
  String get you => 'You';

  @override
  String get locked => 'Locked';

  @override
  String get roleMember => 'Member';

  @override
  String get roleCoach => 'Coach';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get approve => 'Approve';

  @override
  String get changeRoles => 'Change roles';

  @override
  String get unlockAccount => 'Unlock account';

  @override
  String get lockAccount => 'Lock account';

  @override
  String get deleteAccountAction => 'Delete account';

  @override
  String get resetTwoFactor => 'Reset two-factor sign-in';

  @override
  String get resetTwoFactorBody =>
      'The member signs in again with the password and sets up the authenticator app from scratch.';

  @override
  String rolesFor(String name) {
    return 'Roles for $name';
  }

  @override
  String get everyAccountMember => 'Every account is a member.';

  @override
  String get saved => 'Saved.';

  @override
  String get signUp => 'Sign-up';

  @override
  String get peopleCanCreate => 'People can create accounts';

  @override
  String get newAccountsApproval =>
      'New accounts need an admin to approve them';

  @override
  String get envVariables => 'Set with environment variables';

  @override
  String get secretsHelp =>
      'These hold passwords and secrets, so they are never stored in the database or changed from here. Edit the server\'s environment and restart it.';

  @override
  String get sendTestEmail => 'Send a test email to me';

  @override
  String get testEmailSent => 'Test email sent to your own address.';

  @override
  String get emailSmtp => 'Email (SMTP)';

  @override
  String smtpDetail(String host, int port, String security, String from) {
    return '$host:$port · $security · from $from';
  }

  @override
  String get smtpNotConfigured =>
      'Not set up. Set VELOMINE__SMTP__HOST and VELOMINE__SMTP__FROM.';

  @override
  String get singleSignOn => 'Single sign-on';

  @override
  String ssoDetail(String name, String authority) {
    return '$name · $authority';
  }

  @override
  String get ssoNotConfigured =>
      'Not set up. Set VELOMINE__SSO__AUTHORITY, VELOMINE__SSO__CLIENTID and VELOMINE__SSO__CLIENTSECRET.';

  @override
  String get noOverview => 'No overview.';

  @override
  String get noSettings => 'No settings.';

  @override
  String get rideFilesOnDisk => 'Activity files on disk';

  @override
  String get serverVersion => 'Server version';

  @override
  String get rideReaderVersion => 'Activity reader version';

  @override
  String get ridesToReread => 'Activities waiting to be read again';

  @override
  String get ridesNotReread => 'Activities that could not be read again';

  @override
  String get profileTitle => 'Profile';

  @override
  String get preferences => 'Preferences';

  @override
  String get riding => 'Riding';

  @override
  String get weight => 'Weight';

  @override
  String get birthYear => 'Year of birth';

  @override
  String get birthYearHelper => 'Used to estimate maximum heart rate';

  @override
  String heartRateSourceManual(String date) {
    return 'Set by you on $date';
  }

  @override
  String heartRateSourceMeasured(String date) {
    return 'Measured on your activity of $date';
  }

  @override
  String get heartRateSourceMeasuredDeleted =>
      'Measured on an activity you deleted';

  @override
  String get maxHeartRateField => 'Maximum heart rate';

  @override
  String get thresholdHeartRateField => 'Threshold heart rate';

  @override
  String thresholdAboveMax(int max) {
    return 'Above the maximum in use ($max bpm). Your zones still follow the maximum.';
  }

  @override
  String get heartRateSourceMaxEstimate =>
      'Estimated from your age (208 − 0.7 × age)';

  @override
  String get heartRateSourceThresholdEstimate =>
      'Estimated as 89 % of your maximum';

  @override
  String heartRateMaxMeasured(int bpm) {
    return 'New maximum heart rate: $bpm bpm. Your zones now use it.';
  }

  @override
  String heartRateMaxMeasuredOnly(int bpm) {
    return 'New maximum heart rate: $bpm bpm.';
  }

  @override
  String heartRateThresholdMeasured(int bpm) {
    return 'New threshold heart rate: $bpm bpm. Your zones now use it.';
  }

  @override
  String heartRateSuggested(int bpm, int current) {
    return 'This activity reached $bpm bpm, above the $current you set. Use $bpm?';
  }

  @override
  String heartRateSuggestionUse(int bpm) {
    return 'Use $bpm';
  }

  @override
  String heartRateSuggestionKeep(int current) {
    return 'Keep $current';
  }

  @override
  String get timeZone => 'Time zone';

  @override
  String get timeZoneHelper =>
      'Decides which day an activity counts on when its file does not say. Empty means UTC.';

  @override
  String get firstDayOfWeek => 'Weeks start on';

  @override
  String get emailNotifications => 'Email me my notifications';

  @override
  String get emailAvailableHelp =>
      'An activity that was read, a part that is worn, and so on.';

  @override
  String get emailUnavailableHelp =>
      'This server is not set up to send email, so nothing is sent yet.';

  @override
  String get emailAccountNotifications => 'Account and club emails';

  @override
  String get emailAccountNotificationsHelp =>
      'Join requests and approvals, and sign-ups waiting for approval.';

  @override
  String get emailTrainingNotifications => 'Activity and gear emails';

  @override
  String get emailTrainingNotificationsHelp =>
      'Activities finishing or failing, and parts wearing out. Grouped into one email.';

  @override
  String get yourData => 'Your data';

  @override
  String get yourDataHelp =>
      'It is yours. Download everything Velomine keeps about you: your details, bikes, goals and activities, with every activity file exactly as you uploaded it.';

  @override
  String get downloadMyData => 'Download my data';

  @override
  String get exportStarted =>
      'Your download has started in your browser. The link works for two minutes.';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get errorEnterName => 'Enter your name.';

  @override
  String get errorFtp => 'FTP is 30 to 1000 watts.';

  @override
  String get errorWeight =>
      'Enter a weight the server accepts: 20 to 300 kg (44 to 661 lb).';

  @override
  String get errorBirthYear =>
      'Enter a year of birth between 1900 and ten years ago.';

  @override
  String get errorHeartRate =>
      'Enter a maximum of 120–230 bpm or a threshold of 90–220 bpm, below your maximum.';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'This deletes your account and everything in it for good: your activities and the activity files, bikes, goals and notifications. If you are your club\'s only member, the club is deleted too. Download your data first if you want to keep it. It cannot be undone.';

  @override
  String get yourPassword => 'Your password';

  @override
  String get confirmEmail => 'Type your email address to confirm';

  @override
  String get deleteEverything => 'Delete everything';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';

  @override
  String get notificationGroupRides => 'Activities';

  @override
  String get notificationGroupUnread => 'Unread';

  @override
  String get notificationGroupClub => 'Club';

  @override
  String get notificationGroupBikes => 'Bikes';

  @override
  String get notificationGroupAccount => 'Account';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get noNotifications =>
      'Nothing yet. You will hear here when an activity has been read, or a part on your bike is nearly worn.';

  @override
  String get unread => 'Unread';

  @override
  String get starting => 'Starting…';

  @override
  String get startRecording => 'Start recording';

  @override
  String get pauseWhenStopped => 'Pause when stopped';

  @override
  String get pauseWhenStoppedHelp =>
      'After 3 seconds at 0.1 km/h or slower; resumes above it.';

  @override
  String get heartRateStrap => 'Heart-rate strap';

  @override
  String get nonePaired =>
      'None paired. Optional: heart rate is saved with the activity.';

  @override
  String get forget => 'Forget';

  @override
  String get pair => 'Pair';

  @override
  String get sensorConnected => 'Connected';

  @override
  String get sensorConnecting => 'Connecting…';

  @override
  String get bluetoothOffState => 'Bluetooth is off';

  @override
  String get sensorDeniedState => 'Nearby devices not allowed';

  @override
  String get sensorConnectsOnStart => 'Connects when you start an activity';

  @override
  String get autoPaused => 'Auto-paused';

  @override
  String get paused => 'Paused';

  @override
  String get recording => 'Recording';

  @override
  String get moving => 'Moving';

  @override
  String get gps => 'GPS';

  @override
  String get heartRate => 'Heart rate';

  @override
  String get resume => 'Resume';

  @override
  String get pause => 'Pause';

  @override
  String get stopAndSave => 'Stop recording';

  @override
  String get onThisPhone => 'On this phone';

  @override
  String get noLocalRides => 'No activities recorded on this phone yet.';

  @override
  String get recorderBatteryTitle => 'Keep recording with the screen off';

  @override
  String get recorderBatteryBody =>
      'Your phone may stop the GPS when the screen goes off, and the activity loses part of its route. In the settings, open Battery and choose Unrestricted.';

  @override
  String get recorderBatteryOpen => 'Open settings';

  @override
  String get uploaded => 'Uploaded';

  @override
  String get serverReading => 'Server is reading it…';

  @override
  String get waitingToUpload => 'Waiting to upload';

  @override
  String get uploadFailed => 'Upload failed';

  @override
  String get readyToUpload => 'Ready to upload';

  @override
  String get recordingOnPhone => 'Recording on this phone';

  @override
  String get interrupted => 'Interrupted';

  @override
  String get couldNotBeSaved => 'Could not be saved';

  @override
  String get interruptedHelp =>
      'The recording stopped unexpectedly. Finish it to keep the activity.';

  @override
  String get finish => 'Finish';

  @override
  String get errorStateTitle => 'Something went wrong';

  @override
  String get retry => 'Retry';

  @override
  String get upload => 'Upload';

  @override
  String get deleteFromPhone => 'Delete this activity from the phone';

  @override
  String get deleteLocalRideTitle => 'Delete this activity from the phone?';

  @override
  String get deleteLocalRideBodyUploaded =>
      'The activity is already on the server. Only the copy on this phone is removed.';

  @override
  String get deleteLocalRideBodyNotUploaded =>
      'This activity has not been uploaded. If you delete it from the phone it is lost for good.';

  @override
  String get pairStrapTitle => 'Pair a heart-rate strap';

  @override
  String get pairStrapHelp =>
      'Wear the strap so it wakes up, then pick it below. It is remembered for your next activities.';

  @override
  String get searchingStraps => 'Searching for straps…';

  @override
  String get noStraps =>
      'No straps found. Make sure the strap is worn and Bluetooth is on.';

  @override
  String get searchAgain => 'Search again';

  @override
  String sensorSignalStrength(int rssi) {
    return '$rssi dBm';
  }

  @override
  String get recorderPermission =>
      'Allow precise location, and notifications if asked, so the activity can keep recording.';

  @override
  String get recorderGpsOff => 'Turn on location (GPS) to record an activity.';

  @override
  String get recorderLocationFailed =>
      'The phone could not start location updates.';

  @override
  String get recorderUnsupported => 'Recording is only available on the phone.';

  @override
  String get recorderTooShort => 'The activity was too short to save.';

  @override
  String get recorderFitFailed => 'The activity could not be saved.';

  @override
  String get recorderStillRecording => 'Stop the activity before finishing it.';

  @override
  String get recorderRideNotFound =>
      'That activity is no longer on this phone.';

  @override
  String get recorderBluetoothOff =>
      'Turn on Bluetooth to use a heart-rate strap.';

  @override
  String get recorderBluetoothDenied =>
      'Allow nearby devices so the app can find your heart-rate strap.';

  @override
  String get recorderSensorNotFound => 'That strap is no longer nearby.';

  @override
  String get recorderFailed => 'The recorder could not do that. Try again.';

  @override
  String get recorderUnreadable => 'Could not read the recorder.';

  @override
  String get uploadNoFile => 'The FIT file is missing on this phone.';

  @override
  String get uploadOffline => 'Could not reach the server. Try again.';

  @override
  String get uploadSignIn => 'Sign in again to upload.';

  @override
  String get uploadTimeout => 'The server took too long to read the activity.';

  @override
  String get uploadServerFailed => 'The server could not read this activity.';

  @override
  String uploadHttpRefused(String code) {
    return 'The server refused the upload ($code).';
  }

  @override
  String get uploadFailedGeneric => 'Upload failed. Try again.';

  @override
  String get readiness => 'Readiness';

  @override
  String get readinessHard => 'Ready for a hard activity';

  @override
  String get readinessNormal => 'Train normally';

  @override
  String get readinessEasy => 'Take it easy';

  @override
  String get readinessRest => 'Rest today';

  @override
  String get readinessAdviceHard =>
      'Your form is good. A hard session fits today.';

  @override
  String get readinessAdviceNormal =>
      'A normal session is fine; keep the hardest intervals for a fresher day.';

  @override
  String get readinessAdviceEasy =>
      'Keep it easy: endurance pace, no hard efforts.';

  @override
  String get readinessAdviceRest =>
      'Rest or move very easily. You are carrying a lot of fatigue.';

  @override
  String get readinessNoData => 'Record an activity to see readiness.';

  @override
  String get readinessLoadOnly =>
      'Add a daily check-in to include how you feel.';

  @override
  String readinessWhyScore(Object score) {
    return 'Why $score';
  }

  @override
  String get readinessNotMedical =>
      'A guide for training, not a medical measure.';

  @override
  String get readinessFactorForm => 'Form';

  @override
  String get readinessFactorRamp => '7-day ramp';

  @override
  String get readinessFactorRecentLoad => 'Effort score, last 2 days';

  @override
  String get readinessFactorWellbeing => 'How you feel';

  @override
  String get readinessFactorRpe => 'Last activity RPE';

  @override
  String get wellbeing => 'Wellbeing';

  @override
  String get wellbeingConsentTitle => 'Wellbeing check-ins';

  @override
  String get wellbeingConsentBody =>
      'Track sleep, energy and soreness in 10 seconds a day. Only you see your notes; coaches you share with see scores, never notes. A guide for riding, not a medical measure.';

  @override
  String get wellbeingConsentAction => 'Agree and enable check-ins';

  @override
  String get wellbeingWithdrawTitle =>
      'Withdraw and delete your wellbeing answers?';

  @override
  String get wellbeingWithdrawBody =>
      'This deletes every check-in, effort score and activity note, and your coaches stop seeing them. It cannot be undone, so download your data first if you want to keep it. You can agree again at any time.';

  @override
  String get wellbeingWithdrawConsent => 'Withdraw and delete';

  @override
  String get wellbeingToday => 'How do you feel today?';

  @override
  String get wellbeingSaved => 'Today\'s check-in';

  @override
  String get wellbeingEdit => 'Edit today';

  @override
  String get wellbeingSave => 'Save check-in';

  @override
  String get wellbeingFatigue => 'Fatigue';

  @override
  String get wellbeingSoreness => 'Soreness';

  @override
  String get wellbeingMood => 'Mood';

  @override
  String get wellbeingStress => 'Stress';

  @override
  String get wellbeingMotivation => 'Motivation';

  @override
  String get wellbeingSleep => 'Sleep';

  @override
  String get wellbeingHistory14 => 'Last 14 days';

  @override
  String get wellbeingCheckIn => 'Check in';

  @override
  String get wellbeingHowYouFeel => 'How you feel';

  @override
  String get wellbeingNoToday =>
      'No check-in today. Your readiness is measured from your activities alone.';

  @override
  String get wellbeingRpe => 'How hard was it?';

  @override
  String get wellbeingRpeHint => '1 easy, 10 maximal';

  @override
  String get wellbeingNotes => 'Notes (optional)';

  @override
  String wellbeingRpeSaved(int rpe) {
    return 'RPE $rpe/10';
  }

  @override
  String get wellbeingRpeDelete => 'Remove';

  @override
  String get wellbeingConsentNeeded =>
      'Set up wellbeing in Progress to add how an activity felt.';

  @override
  String get shareWellbeing => 'Wellbeing';

  @override
  String get shareWellbeingHelper =>
      'Check-in scores and activity RPE; notes stay private.';

  @override
  String get shareRidesHelper =>
      'Your activities and the training built from them.';

  @override
  String get sharesWellbeing => 'Wellbeing';

  @override
  String get powerCurve => 'Power curve';

  @override
  String get powerCurveEmpty =>
      'Record activities with a power meter to see your curve.';

  @override
  String get powerBestEfforts => 'Best efforts';

  @override
  String get powerFigurePeak5 => 'Peak 5 s';

  @override
  String get powerFigureVo2Max => 'VO2max';

  @override
  String get powerFigureCp => 'CP';

  @override
  String get powerViewTable => 'Table';

  @override
  String get powerViewChart => 'Chart';

  @override
  String get powerProfile => 'Power profile';

  @override
  String powerCurveSentence(Object days) {
    return 'Your best power for every duration in the last $days days.';
  }

  @override
  String get bestEffortsDuration => 'Duration';

  @override
  String get bestEffortsPower => 'Power';

  @override
  String get bestEffortsWPerKg => 'W/kg';

  @override
  String get criticalPowerExplain =>
      'The power you can hold for a long time, and the reserve above it for short attacks.';

  @override
  String get criticalPowerTitle => 'Critical power';

  @override
  String criticalPowerPeak(Object peak) {
    return 'Peak $peak W';
  }

  @override
  String ftpValue(Object watts) {
    return 'FTP $watts W';
  }

  @override
  String get ftpCurrent => 'FTP';

  @override
  String ftpUse(int watts) {
    return 'Use $watts W';
  }

  @override
  String ftpSourceManual(String date) {
    return 'Set by you on $date';
  }

  @override
  String ftpSourceEstimate(String date) {
    return 'From your estimate, adopted on $date';
  }

  @override
  String ftpSourceTest(String date) {
    return 'From your activity on $date';
  }

  @override
  String ftpSourceEarlier(String date) {
    return 'Set before $date';
  }

  @override
  String get ftpHistory => 'FTP history';

  @override
  String get ftpHistoryEmpty =>
      'Your FTP has been set once, so there is nothing to compare it with yet.';

  @override
  String get ftpYouTypedIt => 'You typed it';

  @override
  String get ftpFromTheEstimate => 'From the estimate';

  @override
  String get ftpFromYourRide => 'From your activity';

  @override
  String get ftpBeforeHistory => 'Before history was kept';

  @override
  String ftpSuggestionTitle(String watts) {
    return 'This activity suggests an FTP of $watts W';
  }

  @override
  String ftpSuggestionMethod20(String effort) {
    return '95 % of your best 20 minutes ($effort W)';
  }

  @override
  String ftpSuggestionMethod30(String effort) {
    return '97 % of your best 30 minutes ($effort W)';
  }

  @override
  String get ftpSuggestionMethod60 => 'Your best 60 minutes';

  @override
  String ftpSuggestionUse(String watts) {
    return 'Use $watts W';
  }

  @override
  String get ftpSuggestionDismiss => 'Dismiss';

  @override
  String notificationFtpSuggested(String record) {
    return 'An activity suggests an FTP of $record.';
  }

  @override
  String notificationHeartRateMaxMeasured(int bpm) {
    return 'Your maximum heart rate is now $bpm bpm, measured on an activity.';
  }

  @override
  String notificationHeartRateThresholdMeasured(int bpm) {
    return 'Your threshold heart rate is now $bpm bpm, measured on an activity.';
  }

  @override
  String notificationHeartRateMaxSuggested(int bpm) {
    return 'An activity suggests a maximum heart rate of $bpm bpm.';
  }

  @override
  String notificationHeartRateThresholdSuggested(int bpm) {
    return 'An activity suggests a threshold heart rate of $bpm bpm.';
  }

  @override
  String get vo2MaxEstimate => 'VO2max estimate';

  @override
  String get vo2MaxNeedsWeight => 'Set your weight to estimate VO2max.';

  @override
  String get vo2MaxNeedsEffort =>
      'A 5-minute effort is needed to estimate VO2max.';

  @override
  String ftpEstimateSource20(String date) {
    return '95 % of your best 20 minutes, on $date';
  }

  @override
  String ftpEstimateSource8(String date) {
    return '90 % of your best 8 minutes, on $date';
  }

  @override
  String vo2MaxSource(String date) {
    return 'From your best 5 minutes on $date and your weight';
  }

  @override
  String get coachWellbeing => 'Wellbeing';

  @override
  String get coachWellbeingEmpty =>
      'Wellbeing was shared, but there are no check-ins yet.';

  @override
  String get coachWellbeingNoNotes =>
      'Scores and RPE only. Notes stay private.';

  @override
  String get coachPowerCurve => 'Power curve';

  @override
  String criticalPowerSource(String durations) {
    return 'Fitted from your best $durations in this range';
  }

  @override
  String get criticalPowerUnavailable =>
      'Not enough hard efforts of 2 to 20 minutes in this range to work out critical power.';

  @override
  String criticalPowerFitHint(String cp, String wPrime) {
    return 'Leave empty to use the fit: $cp W · $wPrime kJ';
  }

  @override
  String get criticalPowerNoFit =>
      'Leave empty to use the fit. There is none yet.';

  @override
  String criticalPowerSetByRider(String date) {
    return 'Set by the rider on $date';
  }

  @override
  String criticalPowerSetByYou(String date) {
    return 'Set by you on $date';
  }

  @override
  String criticalPowerWPrime(String wPrime) {
    return 'W′ $wPrime kJ';
  }

  @override
  String get errorCriticalPower => 'Critical power is 50 to 600 W.';

  @override
  String get errorWPrime => 'W′ is 3 to 50 kJ.';

  @override
  String wPrimeRanOutOwn(String wPrime) {
    return 'This activity was harder than the reserve you set above critical power (W′ $wPrime kJ), so your real reserve is probably bigger.';
  }

  @override
  String criticalPowerMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String criticalPowerSeconds(int seconds) {
    return '$seconds seconds';
  }

  @override
  String criticalPowerDurationList(String first, String last) {
    return '$first and $last';
  }

  @override
  String get rideFilterAll => 'All';

  @override
  String get rideFilterTitle => 'Filters';

  @override
  String get rideFilterSearch => 'Search activities';

  @override
  String get rideFilterSearchHint => 'Search titles and descriptions';

  @override
  String get rideFilterClearSearch => 'Clear search';

  @override
  String get rideFilterDatesTooltip => 'Choose dates';

  @override
  String get rideFilterType => 'Type';

  @override
  String get uploadRideShort => 'Upload';

  @override
  String get uploadBrowseTitle => 'Drop files or folder here';

  @override
  String get uploadBrowseHint => 'or click to browse · .fit, .gpx, .tcx, .gz';

  @override
  String get uploadBrowseHintTouch =>
      'or tap to browse · .fit, .gpx, .tcx, .gz';

  @override
  String get rideFactTime => 'Time';

  @override
  String get rideFactClimb => 'Climb';

  @override
  String get rideFactPower => 'Power';

  @override
  String get rideFactAvgSpeed => 'Avg speed';

  @override
  String get rideFactAvgPower => 'Avg power';

  @override
  String get rideFactAvgHr => 'Avg HR';

  @override
  String get rideFactAvgCadence => 'Avg cadence';

  @override
  String get rideFilterRemoveDates => 'Remove the date filter';

  @override
  String get rideFilterClear => 'Clear filters';

  @override
  String get noRidesMatch => 'No activities match.';

  @override
  String rideDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String rideDefaultTitle(String period, String kind) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'morning': 'Morning',
      'afternoon': 'Afternoon',
      'evening': 'Evening',
      'other': 'Night',
    });
    String _temp1 = intl.Intl.selectLogic(kind, {
      'commute': 'commute',
      'virtual': 'virtual activity',
      'indoor': 'indoor activity',
      'road': 'road activity',
      'gravel': 'gravel activity',
      'mountain': 'mountain bike activity',
      'track': 'track activity',
      'ebike': 'e-bike activity',
      'other': 'activity',
    });
    return '$_temp0 $_temp1';
  }

  @override
  String get rideTextEdit => 'Edit title and description';

  @override
  String get rideDownloadOriginal => 'Download original file';

  @override
  String get rideDownloadFit => 'Download as FIT';

  @override
  String get rideTextSheetTitle => 'Name this activity';

  @override
  String get rideTextHelp =>
      'Your own words. Coaches you share activities with can read them.';

  @override
  String get rideTextTitle => 'Title';

  @override
  String get rideTextTitleHelper =>
      'Leave empty for a name made from the time and type of activity.';

  @override
  String get rideTextDescription => 'Description';

  @override
  String get actionSaveRideDetails => 'save the title and description';

  @override
  String rideViewedBy(String name, String when) {
    return 'Seen by $name · $when';
  }

  @override
  String get rideViewsEmpty => 'Nobody else has looked at this activity.';

  @override
  String get rideTypeTitle => 'Activity details';

  @override
  String get rideTypeHelp =>
      'What kind of activity was it? Everything here is optional.';

  @override
  String get rideTypeDiscipline => 'Surface';

  @override
  String get rideTypeAssist => 'E-bike';

  @override
  String get rideTypeEnvironment => 'Where';

  @override
  String get rideTypeCommute => 'Commute';

  @override
  String get rideTypeNotSet => 'Set activity details';

  @override
  String get rideTypeEdit => 'Edit activity details';

  @override
  String get rideTypeUnset => 'Not set';

  @override
  String get rideTypeNoAssist => 'No e-bike';

  @override
  String get rideTypeOutdoor => 'Outdoor';

  @override
  String get rideTypeIndoor => 'Indoor';

  @override
  String get rideTypeVirtual => 'Virtual';

  @override
  String get actionChangeRideType => 'change this activity\'s details';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get lapsTitle => 'Laps';

  @override
  String get lap => 'Lap';

  @override
  String get recorderRideType => 'Activity type';

  @override
  String get done => 'Done';

  @override
  String get recorderEbike => 'E-bike';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordCaption => 'Password help';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordHelp =>
      'Enter the email address for your account. If it can be reset, we will send you a link.';

  @override
  String forgotPasswordSent(String email) {
    return 'If an account matches $email, a reset link is on the way.';
  }

  @override
  String get forgotPasswordUnavailable =>
      'This server is not set up to send email. Ask your club admin to reset your password.';

  @override
  String get forgotPasswordTooMany =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String get forgotPasswordFailed => 'Could not start the reset. Try again.';

  @override
  String get errorEnterEmail => 'Enter your email address.';

  @override
  String get sendResetLink => 'Send link';

  @override
  String get resetPasswordCaption => 'Password reset';

  @override
  String get resetPasswordTitle => 'Choose a new password';

  @override
  String get resetPasswordHelp => 'Set a new password.';

  @override
  String resetPasswordHelpFor(String email) {
    return 'Set a new password for $email.';
  }

  @override
  String get setNewPassword => 'Update password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'Confirm new password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get passwordTooShort =>
      'Use at least 10 characters for your new password.';

  @override
  String get resetPasswordInvalid =>
      'This link is not valid or has expired. Ask for a new one.';

  @override
  String get resetPasswordDone =>
      'Your password is changed. Sign in with the new one.';

  @override
  String get goToSignIn => 'Go to sign in';

  @override
  String get changePassword => 'Change password';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get passwordWrongCurrent => 'The current password is not right.';

  @override
  String get passwordNoPassword => 'This account signs in with single sign-on.';

  @override
  String get passwordChangeFailed =>
      'Could not change the password. Try again.';

  @override
  String get actionChangePassword => 'change your password';

  @override
  String get actionResetPassword => 'reset this password';

  @override
  String get actionResendVerification => 'send the link again';

  @override
  String get actionVerifyEmail => 'confirm this email';

  @override
  String get resetPasswordLink => 'Reset password';

  @override
  String resetPasswordLinkTitle(String name) {
    return 'Password reset link for $name';
  }

  @override
  String get resetPasswordLinkHelp =>
      'Send this link to the member. It works once and expires in 30 minutes.';

  @override
  String get copyLink => 'Copy link';

  @override
  String get linkCopied => 'Copied';

  @override
  String get actionLoadNearbyClubs => 'find clubs near you';

  @override
  String get actionRequestJoinClub => 'ask to join the club';

  @override
  String get actionCancelJoinRequest => 'cancel your request';

  @override
  String get actionLoadJoinRequests => 'load the join requests';

  @override
  String get actionApproveJoinRequest => 'approve the request';

  @override
  String get actionDeclineJoinRequest => 'decline the request';

  @override
  String get actionLoadSecurity => 'load your sign-in settings';

  @override
  String get actionChangeSecurity => 'change your sign-in settings';

  @override
  String get clubLocation => 'Club location';

  @override
  String get clubLocationHelp =>
      'Where the club meets. Only used to show the club to riders nearby.';

  @override
  String get clubLocationNone => 'No location yet';

  @override
  String get clubLocationSet => 'Choose on the map';

  @override
  String get clubLocationChange => 'Change location';

  @override
  String get clubDiscoverable => 'Show this club to riders nearby';

  @override
  String get clubDiscoverableHelp =>
      'Riders without a club can find it by distance and ask to join.';

  @override
  String get locationPickerTitle => 'Pick a point';

  @override
  String get locationPickerHelp =>
      'Drag the map until the pin is on the place.';

  @override
  String get locationPickerUse => 'Use this point';

  @override
  String get locationPickerCurrent => 'Use my current location';

  @override
  String get locationCurrentUnavailable =>
      'Your device did not share its position.';

  @override
  String get locationMapFirst => 'Drag the map to the place first.';

  @override
  String get nearbyUseDevice => 'Use my position';

  @override
  String nearbyRadius(int km) {
    return 'Within $km km';
  }

  @override
  String get nearbyRequested => 'Requested';

  @override
  String get nearbyCancel => 'Cancel request';

  @override
  String nearbyRequestTitle(String club) {
    return 'Ask to join $club';
  }

  @override
  String get nearbyRequestNote => 'A word for the owner (optional)';

  @override
  String get nearbyRequestSend => 'Send request';

  @override
  String get nearbyRequestSent =>
      'Request sent. The owner decides when they can.';

  @override
  String nearbyReplaceTitle(String club) {
    return 'Withdraw your request to $club?';
  }

  @override
  String get nearbyReplaceBody =>
      'You can have one open request. Asking another club withdraws this one.';

  @override
  String get soloHintTitle => 'Ride at your own pace';

  @override
  String get soloHintBody => 'There are clubs near you when you want one.';

  @override
  String get soloHintSee => 'See clubs';

  @override
  String get soloHintDismiss => 'Not now';

  @override
  String get joinRequestsTitle => 'Join requests';

  @override
  String get joinRequestsEmpty => 'No one is waiting to join.';

  @override
  String get joinRequestApprove => 'Approve';

  @override
  String get joinRequestDecline => 'Decline';

  @override
  String joinRequestApproveTitle(String name) {
    return 'Let $name in?';
  }

  @override
  String get joinRequestApproveBody =>
      'They become a rider. Your activities stay yours; sharing is still their choice.';

  @override
  String joinRequestDeclineTitle(String name) {
    return 'Decline $name?';
  }

  @override
  String get joinRequestDeclineBody => 'They are told, without a reason.';

  @override
  String noteQuoted(String note) {
    return '“$note”';
  }

  @override
  String notificationClubJoinRequest(String name) {
    return '$name asked to join your club.';
  }

  @override
  String notificationClubJoinApproved(String club) {
    return '$club accepted you. Welcome!';
  }

  @override
  String notificationClubJoinDeclined(String club) {
    return '$club declined your request.';
  }

  @override
  String get actionLoadTemplates => 'load your build templates';

  @override
  String get actionSaveTemplate => 'save the build template';

  @override
  String get actionApplyTemplate => 'apply the build template';

  @override
  String get saveAsTemplate => 'Save as build template';

  @override
  String get applyTemplate => 'Apply a build template';

  @override
  String get saveTemplateTitle => 'Save this bike\'s parts as a template';

  @override
  String get templateName => 'Template name';

  @override
  String get templateNameHint => 'For example: Gravel build, 2024';

  @override
  String templateParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String get noTemplates =>
      'No build templates yet. Save a bike\'s parts as a template to reuse them.';

  @override
  String get applyTemplateTitle => 'Apply a build template';

  @override
  String get templateApplied => 'Build template applied.';

  @override
  String get errorTemplateName => 'Give the template a name.';

  @override
  String get sharedCatalogue => 'Shared parts catalogue';

  @override
  String get sharePartsHelp =>
      'Non-custom parts that the shared catalogue does not list are sent to the publisher. Custom parts stay only on your bike.';

  @override
  String get catalogueNotConfigured =>
      'This server has no contribution endpoint configured, so nothing is sent.';

  @override
  String get catalogueNeverSynced =>
      'The shared catalogue has not been checked yet.';

  @override
  String catalogueSynced(String date) {
    return 'Shared catalogue last checked $date';
  }

  @override
  String contributionCounts(int pending, int sent, int rejected, int failed) {
    return '$pending waiting · $sent sent · $rejected rejected · $failed failed';
  }

  @override
  String get catalogueProblems => 'Parts the shared catalogue did not take';

  @override
  String get contributionRejected => 'Rejected';

  @override
  String get contributionFailed => 'Gave up';

  @override
  String get custom => 'Custom part';

  @override
  String get customPart => 'Custom';

  @override
  String get customHelper =>
      'Keep this part out of the shared catalogue; it will not be sent to the publisher.';

  @override
  String get privacy => 'Privacy';

  @override
  String get telemetryHelp =>
      'Help improve Velomine with anonymous crash reports and performance data. Nothing you record is ever included.';

  @override
  String get telemetryTitle => 'Help improve Velomine';

  @override
  String get crashReports => 'Crash reports';

  @override
  String get crashReportsHelp =>
      'Stack traces and app version, so a bug can be fixed.';

  @override
  String get usageData => 'Performance and usage data';

  @override
  String get usageDataHelp =>
      'Slow screens and which features are used, without your activities or health data.';

  @override
  String get telemetryUnavailable => 'This server does not collect telemetry.';

  @override
  String get telemetrySaved => 'Saved.';

  @override
  String get telemetryRestart => 'Restart the app to apply this choice.';

  @override
  String powerCurveSummary(
    String p5s,
    String p1m,
    String p5m,
    String p20m,
    String ftp,
  ) {
    return 'Power curve. Best 5 seconds $p5s watts, 1 minute $p1m, 5 minutes $p5m, 20 minutes $p20m. Estimated FTP $ftp watts.';
  }

  @override
  String routeMapSummary(String distance, String climb) {
    return 'Route map. $distance, with $climb of climbing.';
  }

  @override
  String routeMapDistanceSummary(String distance) {
    return 'Route map. $distance.';
  }

  @override
  String get importFromStrava => 'Import from Strava';

  @override
  String get importStarting => 'Starting import…';

  @override
  String get importTitle => 'Import from Strava';

  @override
  String get importRunning =>
      'Reading your archive. This can take a few minutes.';

  @override
  String importProgressUnit(Object total) {
    return 'of $total activities read';
  }

  @override
  String get importFinished => 'Import finished';

  @override
  String importSummaryImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities imported',
      one: '1 activity imported',
    );
    return '$_temp0';
  }

  @override
  String importSummaryDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities were already here',
      one: '1 activity was already here',
    );
    return '$_temp0';
  }

  @override
  String importSummaryFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files could not be read',
      one: '1 file could not be read',
    );
    return '$_temp0';
  }

  @override
  String importSummarySkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities skipped, not activities or without a file',
      one: '1 activity skipped, not an activity or without a file',
    );
    return '$_temp0';
  }

  @override
  String get importBackToRides => 'Back to activities';

  @override
  String get importErrorNotStrava =>
      'This is not a Strava export: it has no activities.csv.';

  @override
  String get importErrorMissing =>
      'The archive is no longer on the server. Choose it again.';

  @override
  String get importErrorUnknown => 'The archive could not be read.';

  @override
  String get actionImportRides => 'import your activities';

  @override
  String get actionLoadImport => 'check the import';

  @override
  String notificationRideImport(String subject) {
    return 'Your import of $subject has finished.';
  }

  @override
  String get actionStartClub => 'start the club';

  @override
  String get actionSetClubPlan => 'save the club\'s plan';

  @override
  String get clubPlanTitle => 'Plan';

  @override
  String clubPlanMembers(int count, int limit) {
    return '$count of $limit members';
  }

  @override
  String clubPlanPaidUntil(String date) {
    return 'Paid until $date';
  }

  @override
  String get clubPlanFullNotice =>
      'The club is full. To take more members, get in touch to move up to a larger size.';

  @override
  String clubPlanEndedNotice(String date) {
    return 'The club\'s plan ended on $date. Everything keeps working, but new members cannot join until it is renewed. Get in touch to renew it.';
  }

  @override
  String get joinRequestsBlockedFull =>
      'The club is full, so requests cannot be approved yet. Get in touch to move up to a larger size.';

  @override
  String get joinRequestsBlockedEnded =>
      'The club\'s plan has ended, so requests cannot be approved until it is renewed.';

  @override
  String notificationClubPlanEnding(String date) {
    return 'Your club\'s plan ends on $date. Get in touch to renew it.';
  }

  @override
  String notificationClubPlanEnded(String date) {
    return 'Your club\'s plan ended after $date. Members keep everything, but new members cannot join until it is renewed.';
  }

  @override
  String get adminClubCreation => 'Riders can start clubs';

  @override
  String get adminClubCreationHelp =>
      'A signed-in rider without a club can start one. It begins with room for 25 members and a month to try it.';

  @override
  String get adminClubEditPlan => 'Edit plan';

  @override
  String get adminClubLimit => 'Room for';

  @override
  String get adminClubLimitNone => 'More than 150 members (no limit)';

  @override
  String adminClubLimitOption(int count) {
    return 'Up to $count members';
  }

  @override
  String get adminClubPaidUntil => 'Paid until';

  @override
  String get adminClubNoDate => 'No end date';

  @override
  String get loading => 'Loading';

  @override
  String get actionLoadServiceLog => 'load the service log';

  @override
  String get actionSaveReminder => 'save the reminder';

  @override
  String get actionRemoveReminder => 'delete the reminder';

  @override
  String get actionCompleteReminder => 'mark the job as done';

  @override
  String get actionSaveServiceEntry => 'save the entry';

  @override
  String get actionRemoveServiceEntry => 'delete the entry';

  @override
  String get service => 'Service';

  @override
  String get serviceRemindersIntro =>
      'Reminders tell you when a job is due. Pick a common one to start.';

  @override
  String get serviceAddReminder => 'Add reminder';

  @override
  String get serviceCommonJobs => 'Common jobs';

  @override
  String get reminderStatusOk => 'Fine';

  @override
  String get reminderStatusSoon => 'Due soon';

  @override
  String get reminderStatusDue => 'Due';

  @override
  String get reminderStatusPaused => 'Paused';

  @override
  String reminderLastDone(String date) {
    return 'Last done $date';
  }

  @override
  String get reminderDone => 'Done';

  @override
  String get reminderDoneBody =>
      'Counting starts again from the day you pick, and the job goes in the service log.';

  @override
  String get reminderPause => 'Pause';

  @override
  String get reminderResume => 'Resume';

  @override
  String get reminderFormAddTitle => 'Add a reminder';

  @override
  String get reminderFormEditTitle => 'Edit reminder';

  @override
  String get reminderName => 'What needs doing?';

  @override
  String get reminderIntervalHelp =>
      'It is due at the first of these. Leave empty what you do not need.';

  @override
  String get reminderErrorName => 'Give the job a name.';

  @override
  String get reminderErrorInterval => 'Set a distance, hours or months.';

  @override
  String get reminderRemoveTitle => 'Delete this reminder?';

  @override
  String get reminderRemoveBody =>
      'The service log keeps what you already did.';

  @override
  String get jobChainLube => 'Lube the chain';

  @override
  String get jobChainWearCheck => 'Check chain wear';

  @override
  String get jobSealantTopUp => 'Top up tyre sealant';

  @override
  String get jobBrakeBleed => 'Bleed the brakes';

  @override
  String get jobForkService => 'Service the fork lowers';

  @override
  String get jobShockService => 'Service the rear shock';

  @override
  String get jobBoltCheck => 'Check bolt torque';

  @override
  String get jobShiftingBattery => 'Charge the electronic shifting';

  @override
  String get serviceLog => 'Service log';

  @override
  String get serviceLogIntro =>
      'Service history for this bike, logged with its distance.';

  @override
  String get serviceAddEntry => 'Add entry';

  @override
  String entryAtDistance(String distance) {
    return 'at $distance';
  }

  @override
  String get entryAtHome => 'At home';

  @override
  String get entryFormAddTitle => 'Add to the service log';

  @override
  String get entryFormEditTitle => 'Edit entry';

  @override
  String get entryTitleField => 'What was done?';

  @override
  String get entryNotes => 'Notes';

  @override
  String get entryPlace => 'Where';

  @override
  String get entryPlaceHelp =>
      'A shop\'s name. Leave empty if you did it at home.';

  @override
  String get entryCost => 'Cost';

  @override
  String get entryCurrency => 'Currency';

  @override
  String get entryPart => 'About which part?';

  @override
  String get entryNoPart => 'No particular part';

  @override
  String get entryReminder => 'About which reminder?';

  @override
  String get entryNoReminder => 'No particular reminder';

  @override
  String get entryErrorTitle => 'Say what was done.';

  @override
  String get entryErrorCost =>
      'Enter the cost as a number, with a three-letter currency like EUR.';

  @override
  String get entryRemoveTitle => 'Delete this entry?';

  @override
  String get entryRemoveBody =>
      'It is removed from the log. This cannot be undone.';

  @override
  String get entryRemoveDoneBody =>
      'It is removed from the log. The reminder keeps counting from the day it was done.';

  @override
  String get logFilterLabel => 'Show';

  @override
  String get logFilterAll => 'Everything';

  @override
  String get logFilterEmpty => 'Nothing in the log for this part yet.';

  @override
  String get logShowMore => 'Show more';

  @override
  String logReplacedPart(String part) {
    return 'Replaced $part';
  }

  @override
  String logReplacedPartWith(String part, String make) {
    return 'Replaced $part: $make';
  }

  @override
  String get bikeServiceDue => 'Service due';

  @override
  String get bikeServiceSoon => 'Service due soon';

  @override
  String notificationReminderSoon(String subject) {
    return 'Maintenance nearly due: $subject.';
  }

  @override
  String notificationReminderDue(String subject) {
    return 'Maintenance due: $subject.';
  }

  @override
  String get actionLoadRoutes => 'load the club\'s routes';

  @override
  String get actionLoadRoute => 'load this route';

  @override
  String get actionAddRoute => 'add the route';

  @override
  String get actionSaveRoute => 'save the route';

  @override
  String get actionDeleteRoute => 'delete the route';

  @override
  String get actionLoadClubRides => 'load the club\'s activities';

  @override
  String get actionLoadClubRide => 'load this club activity';

  @override
  String get actionSaveClubRide => 'save the club activity';

  @override
  String get actionCancelClubRide => 'cancel the club activity';

  @override
  String get actionJoinClubRide => 'say you are in';

  @override
  String get actionLeaveClubRide => 'take your name off';

  @override
  String get actionLoadCalendarFeed => 'load your calendar address';

  @override
  String get actionSaveCalendarFeed => 'change your calendar address';

  @override
  String get clubRidesTitle => 'Club activities';

  @override
  String get clubRidesHelp => 'The club\'s next activities, and who is in.';

  @override
  String get clubRidesSeeAll => 'See all activities';

  @override
  String get clubPlanRide => 'Plan a club activity';

  @override
  String get clubPlanShort => 'Plan';

  @override
  String get clubRoutesTitle => 'Routes';

  @override
  String get clubRoutesHelp =>
      'Lines the club shares, each one kept by the member who added it.';

  @override
  String get clubRoutesSeeAll => 'See all routes';

  @override
  String get clubAddRoute => 'Add a route';

  @override
  String get clubRoutesEmpty =>
      'No routes yet. Add one from one of your activities or from a GPX file.';

  @override
  String get routesFilterAll => 'All surfaces';

  @override
  String get routesAll => 'All routes';

  @override
  String get routesMine => 'My routes';

  @override
  String get routesShared => 'Shared routes';

  @override
  String get routesSharedEmpty => 'Nobody has shared a route with you yet.';

  @override
  String get routeAudienceTitle => 'Who can see it';

  @override
  String get routeAudienceOnlyMe => 'Only me';

  @override
  String get routeAudienceClub => 'My club';

  @override
  String get routeAudienceEveryone => 'Everyone';

  @override
  String get routeAudienceOnlyMeHelp => 'Only you can see this route.';

  @override
  String get routeAudienceClubHelp =>
      'The members of your club can see this route and who added it.';

  @override
  String get routeAudienceEveryoneHelp =>
      'Every rider on this server can see this route and who added it.';

  @override
  String get routeAudienceNoClub => 'Join a club to share a route with it.';

  @override
  String get routesIntentLabel => 'What do you feel like riding?';

  @override
  String get routesIntentHint =>
      'For example: a steep climb and I want to sweat';

  @override
  String get routesIntentSend => 'Find routes';

  @override
  String routesIntentConflict(String a, String b) {
    return '$a or $b? They pull in different directions. Tap the one you meant.';
  }

  @override
  String routesIntentUnusable(String words) {
    return 'Couldn\'t use: $words';
  }

  @override
  String get routesIntentWords => 'Matched by words, not by the model.';

  @override
  String get actionReadRouteIntents => 'read what you typed';

  @override
  String get routeIntentEasy => 'Easy';

  @override
  String get routeIntentHard => 'Hard';

  @override
  String get routeIntentSteep => 'Steep climbs';

  @override
  String get routeIntentFlat => 'Flat';

  @override
  String get routeIntentRolling => 'Rolling';

  @override
  String get routeIntentShort => 'Short';

  @override
  String get routeIntentLong => 'Long';

  @override
  String get routeIntentLoop => 'Loop';

  @override
  String get routeIntentRoad => 'Road';

  @override
  String get routeIntentGravel => 'Gravel';

  @override
  String get routesViewMap => 'Map';

  @override
  String get routesViewList => 'List';

  @override
  String get routesFilterSource => 'Source';

  @override
  String get routesFilterSurface => 'Surface';

  @override
  String get routesFilterSort => 'Sort';

  @override
  String get routesSearchMapLabel => 'Map of the routes you can see';

  @override
  String get routesSearchEmpty =>
      'No routes start here. Move the map, or loosen the controls.';

  @override
  String get routesSearchMore =>
      'There are more routes here. Zoom in to see them.';

  @override
  String get routesAnyDistance => 'Any distance';

  @override
  String get routesAnyTime => 'Any time';

  @override
  String routesUpTo(String value) {
    return 'Up to $value';
  }

  @override
  String get routesEasyOnly => 'Rideable at my easy effort';

  @override
  String routeSearchEstimateYou(String time, int watts) {
    return 'About $time for you, at $watts W.';
  }

  @override
  String routeSearchEstimateReference(String time, int watts) {
    return 'About $time for a reference rider, at $watts W. Add your FTP and weight in My Condition for your own.';
  }

  @override
  String get routeSearchNoEstimate => 'No elevation, so no time estimate.';

  @override
  String get routesInThisArea => 'In this area';

  @override
  String routesInView(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routes',
      one: '1 route',
    );
    return '$_temp0';
  }

  @override
  String get routeSearchOpen => 'Open route';

  @override
  String get routeSearchYours => 'Yours';

  @override
  String get routeEasyBadge => 'Easy for you';

  @override
  String get actionSearchRoutes => 'search for routes';

  @override
  String routeEstimateNote(int kg, int percent) {
    return 'An estimate for a $kg kg rider at an easy effort, $percent % of FTP. It is the same for every rider.';
  }

  @override
  String get routeEstimateUnknown =>
      'This line has no elevation, so it has no time estimate.';

  @override
  String get routeEstimatedTime => 'Estimated time';

  @override
  String get actionReportRoute => 'send the report';

  @override
  String get actionLoadRouteReports => 'load the reported routes';

  @override
  String get actionModerateRoute => 'change what the route shows';

  @override
  String get routesReportsMenu => 'Reported routes';

  @override
  String get routesReportsTitle => 'Reported routes';

  @override
  String get routesReportsSubtitle =>
      'What riders reported, and what you hid. A hidden route stays with its owner.';

  @override
  String get routesReportsEmpty => 'Nothing has been reported.';

  @override
  String routeReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports',
      one: '1 report',
    );
    return '$_temp0';
  }

  @override
  String get routeHide => 'Hide';

  @override
  String get routeShowAgain => 'Show again';

  @override
  String get routeHideEntry => 'Hide from the people it is shared with';

  @override
  String get routeReport => 'Report this route';

  @override
  String get routeReportReason => 'What is wrong with it?';

  @override
  String get routeReportHelp =>
      'Only the admins who look after this route read your words.';

  @override
  String get routeReportSend => 'Send report';

  @override
  String get routeHiddenBadge => 'Hidden';

  @override
  String get routeHiddenByClub =>
      'A club admin hid this route from your club. It is still yours, and stays hidden until they show it again.';

  @override
  String get routeHiddenByServer =>
      'A server admin hid this route from everyone. It is still yours, and stays hidden until they show it again.';

  @override
  String notificationRouteHidden(String route) {
    return '$route: an admin hid this route from the people you shared it with. It is still yours.';
  }

  @override
  String notificationRouteShown(String route) {
    return '$route: an admin showed this route again.';
  }

  @override
  String get routesEmptyCta => 'Add the first route';

  @override
  String get routesSortBest => 'Best match';

  @override
  String get routesSortNewest => 'Newest';

  @override
  String get routesSortShortest => 'Shortest';

  @override
  String get routesSortLongest => 'Longest';

  @override
  String get routeSurfaceRoad => 'Road';

  @override
  String get routeSurfaceGravel => 'Gravel';

  @override
  String get routeSurfaceMountain => 'Mountain';

  @override
  String get routeSurfaceMixed => 'Mixed';

  @override
  String routeAddedBy(String name) {
    return 'Added by $name';
  }

  @override
  String get routeNotSharedBody => 'Only you can see this route.';

  @override
  String get routeOpenGpx => 'Download GPX';

  @override
  String get routeClubRides => 'Club activities';

  @override
  String get routeTheRoute => 'The route';

  @override
  String get routeDescription => 'Description';

  @override
  String get routeEdit => 'Edit route';

  @override
  String get routeDeleteConfirmTitle => 'Delete route?';

  @override
  String routeDeleteConfirmBody(String name) {
    return 'This removes $name from your routes. This cannot be undone. Club activities that planned it keep their own details.';
  }

  @override
  String get routeOwnerOnly =>
      'Only the member who added this route can change it.';

  @override
  String get addRouteTitle => 'Add a route';

  @override
  String get addRouteHelp =>
      'A route is a line on the map with a name. Nothing about how you rode it is shared.';

  @override
  String get addRouteFromRide => 'From one of my activities';

  @override
  String get addRouteFromFile => 'From a GPX file';

  @override
  String get addRouteChooseFile => 'Choose a GPX file';

  @override
  String get addRouteNoRides =>
      'You have no activities with a map yet. Import an activity first, then come back.';

  @override
  String get addRoutePreview => 'This is the line others will see';

  @override
  String get addRoutePrivacyNote =>
      'Your privacy zones and your start and end trimming are already applied.';

  @override
  String get addRouteDetails => 'Name and details';

  @override
  String get addRouteName => 'Name';

  @override
  String get addRouteDescription => 'Description (optional)';

  @override
  String get addRouteSurface => 'Surface';

  @override
  String get addRouteSave => 'Add route';

  @override
  String get editRouteTitle => 'Edit the route';

  @override
  String get ridesEmpty =>
      'No activities planned yet. A coach can plan the club\'s next activity.';

  @override
  String get ridesUpcoming => 'Coming up';

  @override
  String get ridesPast => 'Just happened';

  @override
  String get rideCancelled => 'Cancelled';

  @override
  String get rideFull => 'Full';

  @override
  String get rideSignedUp => 'You are in';

  @override
  String rideCountIn(int count) {
    return '$count in';
  }

  @override
  String ridePlacesLeft(int count, int max) {
    return '$count of $max places left';
  }

  @override
  String get ridePaceEasy => 'Easy';

  @override
  String get ridePaceSteady => 'Steady';

  @override
  String get ridePaceFast => 'Fast';

  @override
  String get rideNoDrop => 'No-drop';

  @override
  String ridePlannedBy(String name) {
    return 'Planned by $name';
  }

  @override
  String get rideMeeting => 'Meeting point';

  @override
  String get rideRoute => 'Route';

  @override
  String get rideNotes => 'Notes';

  @override
  String get rideWhoIsIn => 'Who is in';

  @override
  String get rideNobodyIn => 'Nobody is in yet.';

  @override
  String get rideImIn => 'I\'m in';

  @override
  String get rideImOut => 'Take me out';

  @override
  String get rideEdit => 'Edit activity';

  @override
  String get rideCancel => 'Cancel activity';

  @override
  String get rideCancelConfirmTitle => 'Cancel this activity?';

  @override
  String get rideCancelConfirmBody =>
      'The riders who are in get a notification. The activity stays on the calendar, marked cancelled.';

  @override
  String get rideCancelledReason => 'This activity is cancelled.';

  @override
  String get rideFullReason => 'This activity is full.';

  @override
  String get rideStartedReason => 'This activity has already started.';

  @override
  String get planRideTitle => 'Plan a club activity';

  @override
  String get editRideTitle => 'Edit the activity';

  @override
  String get rideFormTitle => 'Title';

  @override
  String get rideFormMeetingName => 'Meeting point name';

  @override
  String get rideFormPickMeeting => 'Pick the meeting point on the map';

  @override
  String get rideFormPickMeetingShort => 'Pick on the map';

  @override
  String get rideFormRoute => 'Route (optional)';

  @override
  String get rideFormNoRoute => 'No route';

  @override
  String get rideFormPace => 'Pace';

  @override
  String get rideFormNoDrop => 'No-drop';

  @override
  String get rideFormNotes => 'Notes (optional)';

  @override
  String get rideFormMaxRiders => 'Maximum riders (optional)';

  @override
  String get rideFormDetails => 'Details';

  @override
  String get rideFormSave => 'Save the activity';

  @override
  String get rideFormNeedTitle => 'Give the activity a title.';

  @override
  String get rideFormNeedMeeting => 'Name the meeting point.';

  @override
  String get rideFormNeedPoint => 'Pick the meeting point on the map.';

  @override
  String get rideFormFuture => 'Choose a date and time in the future.';

  @override
  String get rideFormMaxRange =>
      'The limit is a number from 1 to 500, or leave it empty.';

  @override
  String get calendarTitle => 'Calendar subscription';

  @override
  String get calendarAddressTitle => 'Your address';

  @override
  String get clubCalendarCaption => 'Club calendar';

  @override
  String get calendarHelp =>
      'Subscribe the calendar on your phone or computer to the club\'s activities. The address is private: whoever has it sees the club\'s activities, never who is in.';

  @override
  String get calendarInactive => 'No calendar address yet.';

  @override
  String get calendarActive => 'A calendar address is active.';

  @override
  String get calendarCreate => 'Create the address';

  @override
  String get calendarReplace => 'Replace the address';

  @override
  String get calendarReplaceConfirmTitle => 'Replace the calendar address?';

  @override
  String get calendarReplaceConfirmBody =>
      'The old address stops working at once and your calendar needs the new one.';

  @override
  String get calendarDelete => 'Stop the address';

  @override
  String get calendarDeleteConfirmTitle => 'Stop the calendar address?';

  @override
  String get calendarDeleteConfirmBody =>
      'Your calendar stops updating. You can make a new address at any time.';

  @override
  String get calendarCopy => 'Copy the address';

  @override
  String get calendarShownOnce =>
      'Copy it now. The server keeps only a hash, so it cannot show the address again; if you lose it, replace it.';

  @override
  String notificationClubRidePlanned(String ride) {
    return '$ride: the club planned an activity.';
  }

  @override
  String notificationClubRideChanged(String ride) {
    return '$ride: the time or the meeting point changed.';
  }

  @override
  String notificationClubRideCancelled(String ride) {
    return '$ride: the activity is cancelled.';
  }

  @override
  String notificationPowerRecord(String record) {
    return 'Personal best: $record.';
  }

  @override
  String powerRecordAllTime(String duration, int watts) {
    return 'Best $duration ever: $watts W';
  }

  @override
  String powerRecordNinetyDays(String duration, int watts) {
    return 'Best $duration in 90 days: $watts W';
  }

  @override
  String recordDurationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String recordDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get supporterBecome => 'Become a supporter';

  @override
  String get supporterKey => 'Licence key';

  @override
  String get supporterKeyHelp =>
      'Paste the key you were sent. It is checked offline, so nobody sees who you are.';

  @override
  String get supporterActivate => 'Activate';

  @override
  String get supporterKeyInvalid =>
      'That key is not valid. Check that you pasted all of it.';

  @override
  String get supporterAlreadyActivated =>
      'You already have a supporter licence, or this key was already activated.';

  @override
  String get supporterClubOwnerOnly =>
      'Only the owner of the club can activate a club licence.';

  @override
  String get supporterUnavailable =>
      'This server does not accept supporter licences.';

  @override
  String supporterThanksName(String name) {
    return 'Thank you, $name.';
  }

  @override
  String get supporterBody =>
      'You just made Velomine a little freer. Nothing changes: everything stays everyone\'s, and your data stays yours.';

  @override
  String supporterSerialNumber(int serial, String date) {
    return 'Supporter no. $serial · $date';
  }

  @override
  String get supporterReplayLink => 'Play the celebration again';

  @override
  String get supporterBadgeReplayHint =>
      'Plays the licence moment again. Three quick taps.';

  @override
  String get supporterContinue => 'Continue';

  @override
  String get supporter => 'Supporter';

  @override
  String get supporterHideBadge => 'Hide supporter badge';

  @override
  String get supporterHideBadgeHelp =>
      'The licence still counts. The badge is yours to show or hide.';

  @override
  String get actionLoadSupporter => 'load your supporter licence';

  @override
  String get actionActivateSupporter => 'activate the licence';

  @override
  String get actionSaveSupporter => 'save your supporter badge';

  @override
  String get moreActions => 'More actions';

  @override
  String get intensityTitle => 'Easy, moderate, hard';

  @override
  String intensityShares(String easy, String moderate, String hard) {
    return '$easy % easy · $moderate % moderate · $hard % hard';
  }

  @override
  String get intensitySource =>
      'From power where you have it, otherwise heart rate.';

  @override
  String get intensityLabelPolarised =>
      'Polarised: mostly easy, a real share of hard, little in between';

  @override
  String get intensityLabelPyramidal =>
      'Pyramidal: most easy, less moderate, least hard';

  @override
  String get intensityLabelThreshold =>
      'Threshold-heavy: a lot of moderate riding';

  @override
  String get intensityLabelHiit => 'High-intensity heavy: a lot of hard riding';

  @override
  String get intensityLabelBase => 'Base: almost all easy riding';

  @override
  String get intensityLabelMixed => 'Mixed';

  @override
  String get seriesWPrimeBalance => 'W′ balance';

  @override
  String wPrimeRanOut(String wPrime) {
    return 'This activity was harder than your estimated reserve above critical power (W′ $wPrime kJ), so your real reserve is probably bigger.';
  }

  @override
  String wPrimeLowest(String min, String wPrime) {
    return 'Lowest W′ balance $min kJ of $wPrime kJ';
  }

  @override
  String efficiencyFactor(String ef) {
    return 'Efficiency factor $ef';
  }

  @override
  String decoupling(String pct, String word) {
    return 'Decoupling $pct % · $word';
  }

  @override
  String get decouplingSteady => 'Steady heart rate';

  @override
  String get decouplingDrift => 'Some drift';

  @override
  String get decouplingLargeDrift => 'Large drift';

  @override
  String get decouplingSource =>
      'From steady pedalling after a 15-minute warm-up';

  @override
  String get efficiencyTitle => 'Aerobic efficiency';

  @override
  String get efficiencyEmpty =>
      'Appears after a steady activity of about an hour with power and heart rate.';

  @override
  String efficiencyWeekSemantics(String date, String ef, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities',
      one: '1 activity',
    );
    return '$date: efficiency factor $ef over $_temp0';
  }

  @override
  String get eventsTitle => 'Events';

  @override
  String get noEvents => 'You don\'t need an event to ride or build your week.';

  @override
  String get eventAdd => 'Add an event';

  @override
  String get eventChange => 'Change the event';

  @override
  String get eventName => 'Event name';

  @override
  String get eventKind => 'Type';

  @override
  String get eventKindRace => 'Race';

  @override
  String get eventKindSportive => 'Sportive';

  @override
  String get eventKindTour => 'Tour';

  @override
  String get eventKindOther => 'Other';

  @override
  String get eventDistance => 'Distance';

  @override
  String get eventClimbing => 'Climbing';

  @override
  String get eventNotes => 'Notes';

  @override
  String get eventToday => 'today';

  @override
  String eventYourRide(String name) {
    return 'Your event: $name';
  }

  @override
  String get eventLinkRide => 'Link an activity';

  @override
  String get eventUnlinkRide => 'Unlink';

  @override
  String get eventNoRidesThatDay => 'No ready activities on that day.';

  @override
  String get eventDeleteTitle => 'Delete this event?';

  @override
  String eventDeleteBody(String name) {
    return '“$name” is removed. The activity it was stays.';
  }

  @override
  String get errorEventName => 'Give the event a name.';

  @override
  String get actionAddEvent => 'add the event';

  @override
  String get actionSaveEvent => 'save the event';

  @override
  String get actionDeleteEvent => 'delete the event';

  @override
  String get seriesEstimatedPower => 'Estimated watts';

  @override
  String get statEstimatedAveragePower => 'Estimated average power';

  @override
  String get estimatedPowerSource =>
      'From your speed, the slope and your weight with the bike. No wind, so it can be far off on the flat.';

  @override
  String get bikeWeight => 'Weight (kg)';

  @override
  String get bikeWeightHelper =>
      'Used to estimate watts on activities without a power meter.';

  @override
  String get errorBikeWeight =>
      'Enter the bike\'s weight in kilograms: 3 to 40.';

  @override
  String get profileWeightEstimateHint =>
      'Add your weight to estimate watts on activities without a power meter.';

  @override
  String get moreDetailsAll => 'Show all details';

  @override
  String get showLess => 'Show less';

  @override
  String get navTraining => 'Training';

  @override
  String get autoTrainingSentence =>
      'Velomine plans your week from your activities. It is new:';

  @override
  String get autoTrainingFeedback => 'tell us what feels wrong';

  @override
  String get autoTrainingOffBody =>
      'Your plan for this week and later goes. Your past sessions stay.';

  @override
  String trainingPlanStarts(String day) {
    return 'Your plan starts $day.';
  }

  @override
  String get trainingHoursLabel => 'Hours a week';

  @override
  String get trainingBirthYear => 'Year of birth';

  @override
  String get errorTrainingDays => 'Choose at least one day you can ride.';

  @override
  String get errorTrainingHours =>
      'Enter the hours you can ride in a week: 1 to 30.';

  @override
  String get errorTrainingBirthYear => 'Enter your year of birth.';

  @override
  String get actionLoadTraining => 'load your training plan';

  @override
  String get actionSaveTrainingPlan => 'save your setup';

  @override
  String get actionTurnOffTraining => 'turn off auto training';

  @override
  String get actionMatchTrainingSession => 'answer the session question';

  @override
  String trainingTodayCaption(String day) {
    return 'Today · $day';
  }

  @override
  String get trainingRestDay => 'Rest day';

  @override
  String get trainingRestDaySentence =>
      'Nothing today. Rest is part of the plan.';

  @override
  String get trainingStatePlanned => 'Planned';

  @override
  String get trainingStateDone => 'Done';

  @override
  String trainingStateDoneScore(int score) {
    return 'Done · $score';
  }

  @override
  String get trainingStateEasy => 'Easy instead';

  @override
  String get trainingStateMoved => 'Moved';

  @override
  String trainingStateMovedFrom(String day) {
    return 'Moved from $day';
  }

  @override
  String get trainingStateSkipped => 'Skipped';

  @override
  String get trainingStateMissed => 'Missed';

  @override
  String trainingFeel(String range) {
    return 'feel $range';
  }

  @override
  String get trainingEstimated => 'estimated';

  @override
  String get trainingSessionMissing =>
      'This session is not in this week\'s plan.';

  @override
  String trainingQuestionTitle(String day, String name) {
    return 'Was this your $day $name?';
  }

  @override
  String get trainingQuestionYesterday =>
      'This activity looks like the session planned for yesterday.';

  @override
  String get trainingQuestionTomorrow =>
      'This activity looks like the session planned for tomorrow.';

  @override
  String trainingLinkedTitle(String day, String name) {
    return 'This was your $day $name.';
  }

  @override
  String get trainingNotThisSession => 'Not this session';

  @override
  String get actionMakeTrainingEasy => 'make today easy';

  @override
  String get actionBackToTrainingPlan => 'put the session back';

  @override
  String get actionMoveTrainingSession => 'move the session';

  @override
  String get actionSkipTrainingSession => 'skip the session';

  @override
  String get trainingMakeEasy => 'Make today easy';

  @override
  String get trainingBackToPlan => 'Back to the plan';

  @override
  String get trainingMoveSession => 'Move';

  @override
  String get trainingSkipSession => 'Skip';

  @override
  String trainingEasyLine(String reason) {
    return 'Easy today: $reason.';
  }

  @override
  String trainingEasyMoved(String day) {
    return 'The hard day moves to $day.';
  }

  @override
  String get trainingEasySleptPoorly => 'you slept poorly';

  @override
  String get trainingEasyTired => 'you feel tired';

  @override
  String get trainingEasySore => 'you are sore';

  @override
  String get trainingEasyFormLow => 'your form is low';

  @override
  String get trainingEasyAsked => 'you asked for an easier day';

  @override
  String get trainingMoveTitle => 'Move this session';

  @override
  String get trainingMoveHelp =>
      'Any day left this week, whether you ride that day or not. A hard day cannot sit next to another hard day or next to the long activity.';

  @override
  String get trainingMoveRefusedHard => 'Next to another hard day';

  @override
  String get trainingMoveRefusedLongRide => 'Next to the long activity';

  @override
  String get trainingMoveRefusedSession => 'That day already has a session';

  @override
  String get trainingMoveRefusedLoaded => 'That would make a fourth loaded day';

  @override
  String trainingMoveNearest(String day) {
    return 'The nearest day that works is $day';
  }

  @override
  String get trainingSkipTitle => 'Skip this session';

  @override
  String get trainingSkipReasonLabel => 'Why? (optional)';

  @override
  String get trainingSkipReasonTired => 'Tired';

  @override
  String get trainingSkipReasonIll => 'Ill or injured';

  @override
  String get trainingSkipReasonNoTime => 'No time';

  @override
  String get trainingSkipReasonOther => 'Other';

  @override
  String get trainingSkipAction => 'Skip';

  @override
  String get trainingSkipRestOfWeek => 'Skip the rest of this week?';

  @override
  String get trainingSkipRestOfWeekBody =>
      'The sessions left this week go too, and none of them moves to another day.';

  @override
  String notificationTrainingToday(String name) {
    return 'Today: $name.';
  }

  @override
  String notificationTrainingMoved(String name, String day) {
    return '$name moves to $day.';
  }

  @override
  String notificationTrainingSkipped(String name, String day) {
    return '$name on $day is skipped.';
  }

  @override
  String get sessionHowItWent => 'How it went';

  @override
  String get sessionOfHundred => 'of 100';

  @override
  String get sessionKindSpotOn => 'Spot on. Textbook session.';

  @override
  String get sessionKindOnPlan => 'Right on plan. That is how it should feel.';

  @override
  String get sessionKindClose => 'Good work: most of the plan, ridden well.';

  @override
  String get sessionKindMost => 'You got most of it. It counts.';

  @override
  String get sessionKindAny =>
      'Not the session on paper, but the activity counts.';

  @override
  String sessionPlannedDone(String planned, String done) {
    return '$planned planned · $done ridden';
  }

  @override
  String sessionMainSetWatts(String planned, String done) {
    return '$planned W planned · $done W ridden';
  }

  @override
  String sessionMainSetBpm(String planned, String done) {
    return '$planned bpm planned · $done bpm ridden';
  }

  @override
  String sessionMainSetPlannedOnly(String planned) {
    return '$planned planned';
  }

  @override
  String get sessionOpenRide => 'Open the activity →';

  @override
  String get sessionTime => 'Time';

  @override
  String get sessionEffortScore => 'Effort score';

  @override
  String get sessionMainSet => 'Main set';

  @override
  String get relativeNow => 'now';

  @override
  String relativeMinutes(int count) {
    return '$count min ago';
  }

  @override
  String relativeHours(int count) {
    return '$count h ago';
  }

  @override
  String get relativeYesterday => 'yesterday';

  @override
  String get totalsColumnWeek => 'Week';

  @override
  String get totalsColumnMonth => 'Month';

  @override
  String get totalsColumnYear => 'Year';

  @override
  String wellbeingFeelSentence(String today, String usual) {
    return '$today out of 5 today; your usual is $usual.';
  }

  @override
  String get wellbeingPrivateNotes =>
      'Only you see your notes. Coaches you share with see scores and activity effort, never notes.';

  @override
  String get accountSearchHint => 'Name or email';

  @override
  String get askedJustNow => 'asked just now';

  @override
  String askedHoursAgo(int count) {
    return 'asked $count h ago';
  }

  @override
  String askedDaysAgo(int count) {
    return 'asked $count d ago';
  }

  @override
  String get registerHelp => 'Ride, track your fitness, and own your data.';

  @override
  String get passwordShow => 'Show';

  @override
  String get passwordHide => 'Hide';

  @override
  String get recordingScreenOff =>
      'The activity keeps recording with the screen off. A banner above the navigation brings you back here from any page.';

  @override
  String get addRouteSourceTitle => 'Where does it come from?';

  @override
  String get addRouteChosen => 'Chosen';

  @override
  String get wellbeingDay => 'Day';

  @override
  String get wellbeingRpeColumn => 'RPE';

  @override
  String get importReadingArchive => 'Reading the archive';

  @override
  String get rideFeelNotRated => 'Not rated';

  @override
  String rideFeelEffort(int rpe) {
    return 'Effort $rpe/10';
  }

  @override
  String get rideFeelLog => 'Log effort';

  @override
  String get rideFeelEdit => 'Edit';

  @override
  String get rideFeelHide => 'Hide';

  @override
  String get statEstimatedAveragePowerShort => 'Est. avg power';

  @override
  String get momentHintTouch =>
      'Touch and drag a chart to see values along the activity.';

  @override
  String get routesAddShort => 'Add route';

  @override
  String get routeShareEntry => 'Share route';

  @override
  String get routeDeleteEntry => 'Delete route';

  @override
  String get progressSport => 'Sport';

  @override
  String fitnessHeadline(String fitness, String fatigue, String form) {
    return 'Fitness $fitness · Fatigue $fatigue · Form $form';
  }

  @override
  String totalsRowActivities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities',
      one: '1 activity',
    );
    return '$_temp0';
  }

  @override
  String get athletesActive => 'Active trainees';

  @override
  String athletesActiveSharing(int count) {
    return '$count sharing condition';
  }

  @override
  String get athletesRoster => 'Trainee roster';

  @override
  String get athletesRosterHint =>
      'Select a trainee to inspect their condition.';

  @override
  String get athletesCondition => 'Condition';

  @override
  String get coachRecentRides => 'Recent activities';

  @override
  String get coachSharedWith => 'Shared with coach';

  @override
  String coachEffortIn(String days) {
    return 'Effort score, $days';
  }

  @override
  String get range30DaysShort => '30d';

  @override
  String get range90DaysShort => '90d';

  @override
  String get rangeOneYearShort => '1y';

  @override
  String get fitnessAndForm => 'Fitness & form';

  @override
  String dailyLoadPeak(int rides, int tss) {
    String _temp0 = intl.Intl.pluralLogic(
      rides,
      locale: localeName,
      other: '$rides activities',
      one: '1 activity',
    );
    return '$_temp0 · hardest day: effort score $tss.';
  }

  @override
  String intensityLoadTitle(int days) {
    return 'Intensity & ${days}d load';
  }

  @override
  String get joinCodeHint => 'e.g. VELO-842';

  @override
  String get joinBrowse => 'Browse';

  @override
  String get joinCreate => 'Create';

  @override
  String get browseClubsTitle => 'Browse clubs';

  @override
  String get browseSearchHint => 'Search club name';

  @override
  String get browseSetLocationTitle => 'Set your location';

  @override
  String browseSetLocationBody(int km) {
    return 'Nearby clubs are shown within $km km of your location.';
  }

  @override
  String get browseSetLocation => 'Set location';

  @override
  String get browseOutOfRangeTitle => 'No clubs in range';

  @override
  String browseOutOfRangeBody(int km) {
    return 'No clubs found within $km km. Join with a code or create your own.';
  }

  @override
  String get browseNoMatch => 'No clubs match.';

  @override
  String browseRiders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count riders',
      one: '1 rider',
    );
    return '$_temp0';
  }

  @override
  String browseRidesPerWeek(String rides) {
    return '$rides rides/wk';
  }

  @override
  String browseDistance(int km) {
    return '$km km';
  }

  @override
  String get browseJoin => 'Join';

  @override
  String get browseRequest => 'Request';

  @override
  String get browseNoLongerOpen => 'This club is no longer open to browsers.';

  @override
  String get createClubTitle => 'Create a club';

  @override
  String get createClubName => 'Name';

  @override
  String get createClubNameHint => 'e.g. Harbor Morning Riders';

  @override
  String get createClubNameRequired => 'Enter a club name.';

  @override
  String get createClubHomeBase => 'Home base (optional)';

  @override
  String get createClubHomeBaseHint => 'e.g. Portland, OR';

  @override
  String get createClubHomeBaseTooLong =>
      'Home base must be 100 characters or fewer.';

  @override
  String get createClubDiscipline => 'Main discipline (optional)';

  @override
  String get createClubPolicy => 'Join policy';

  @override
  String get createClubPolicyOpen => 'Open';

  @override
  String get createClubPolicyRequest => 'Request';

  @override
  String get createClubPolicyCode => 'Code';

  @override
  String get createClubAction => 'Create club';

  @override
  String get nearbyCancelBody =>
      'The club\'s owner will no longer see it. You can ask again at any time.';

  @override
  String nearbyCancelTitle(String club) {
    return 'Cancel your request to $club?';
  }

  @override
  String get joinErrorDismiss => 'Dismiss error';

  @override
  String get joinClubPlanEnded => 'This club\'s plan has ended.';

  @override
  String get joinClubFull => 'This club is full.';

  @override
  String get clubGrowingAfter =>
      ' will appear here once approved. Each member chooses what they share with the club.';

  @override
  String get clubGrowingBefore => 'Riders who join with code ';

  @override
  String get clubGrowingTitle => 'Growing the club';

  @override
  String clubRosterActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active',
      one: '1 active',
    );
    return '$_temp0';
  }

  @override
  String get clubRoster => 'Club roster';

  @override
  String get clubCopyInviteLink => 'Copy invite link';

  @override
  String get clubCopyInvite => 'Copy invite';

  @override
  String get clubPolicyCodeLabel => 'Join by code';

  @override
  String get clubPolicyRequestLabel => 'Join by request';

  @override
  String get clubPolicyOpenLabel => 'Open to join';

  @override
  String get clubPolicyCodeHint => 'Only riders with the join code can join.';

  @override
  String get clubPolicyRequestHint => 'Riders ask and you approve.';

  @override
  String get clubPolicyOpenHint => 'Anyone nearby can join at once.';

  @override
  String get clubEditPolicyNote =>
      'Changing the policy keeps everyone already in the club and the requests already waiting.';

  @override
  String get clubEditHomeBaseHelp => 'City or area riders know the club by.';

  @override
  String get clubEditHomeBaseHint => 'e.g. Vancouver, BC';

  @override
  String get clubEditFailed => 'Couldn\'t save the club. Try again.';

  @override
  String get clubEditSaving => 'Saving…';

  @override
  String get clubEdit => 'Edit club';

  @override
  String notificationClubJoinedOpen(String name) {
    return '$name joined your club.';
  }

  @override
  String get accountAndData => 'Account & data';

  @override
  String get privacyAndSharing => 'Privacy & sharing';

  @override
  String get wellbeingConsentActive =>
      'Active · Stop using check-ins and activity notes.';

  @override
  String get clubSharingLabel => 'Club sharing';

  @override
  String get profileWithdrawConsent => 'Withdraw wellbeing consent';

  @override
  String get clubSharingLinkHelp =>
      'Choose what your club\'s coaches see, and who looked.';

  @override
  String get clubMembersEmpty => 'No members yet.';

  @override
  String get shareRoutesHelper =>
      'Your routes, so a shared activity shows its map.';

  @override
  String get clubStartUnavailable =>
      'Club creation is turned off on this server.';

  @override
  String get twoFactorStateOff => 'Two-factor sign-in is off.';

  @override
  String privacyZoneRadiusLine(String distance) {
    return 'Radius $distance';
  }

  @override
  String get intensityEasy => 'Easy';

  @override
  String get intensityModerate => 'Moderate';

  @override
  String get intensityHard => 'Hard';

  @override
  String get twoFactorCaption => 'Two-factor verification';

  @override
  String get verifyEmailCaption => 'Account status';

  @override
  String get authBusySigningIn => 'Signing in…';

  @override
  String get authBusyVerifying => 'Verifying…';

  @override
  String get authBusyCreating => 'Creating…';

  @override
  String get authBusySending => 'Sending…';

  @override
  String get authBusyUpdating => 'Updating…';

  @override
  String get authBusyChecking => 'Checking…';

  @override
  String sectionsOf(String group) {
    return '$group sections';
  }

  @override
  String get partInstalledLabel => 'Installed on';

  @override
  String get partRemovedLabel => 'Removed on';

  @override
  String get lastDoneLabel => 'Last done';

  @override
  String get doneOnLabel => 'Done on';

  @override
  String get dateLabel => 'Date';

  @override
  String get timeLabel => 'Time';

  @override
  String get errorEnterPassword => 'Enter your password.';

  @override
  String get errorEnterJoinCode => 'Enter the club\'s join code.';

  @override
  String get navHome => 'Home';

  @override
  String get homeToday => 'Today';

  @override
  String get homeTodayTraining => 'Today · Training';

  @override
  String get homeTodayClubActivity => 'Today · Club activity';

  @override
  String get homeTodayEvent => 'Today · Event';

  @override
  String get homeLinkSession => 'Session';

  @override
  String get homeLinkClubRide => 'Club ride';

  @override
  String get homeLinkEvent => 'Event';

  @override
  String get homeLinkActivity => 'Activity';

  @override
  String homeRoute(String name) {
    return 'Route: $name';
  }

  @override
  String get homeNothingPlanned => 'Nothing planned for today.';

  @override
  String get homeBrowseRoutes => 'Browse routes';

  @override
  String get homeRecent => 'Recent';

  @override
  String get homeEvents => 'Events';

  @override
  String get homeGetStarted => 'Get started';

  @override
  String get homeWelcomeTitle => 'Bring in your rides';

  @override
  String get homeWelcomeBody =>
      'Upload FIT, GPX or TCX files, or import your Strava archive to see your week and fitness.';

  @override
  String get homeWelcomeBodyRecord =>
      'Upload FIT, GPX or TCX files, import from Strava, or record your first ride.';

  @override
  String get homeUploadFiles => 'Upload files';

  @override
  String get homeRecordARide => 'Record a ride';

  @override
  String get homeAddGoalTitle => 'Your goals';

  @override
  String get homeAddGoalBody => 'Add a goal to see how you\'re doing.';

  @override
  String get homeGoalFitter => 'Get fitter';

  @override
  String get homeGoalFaster => 'Ride faster';

  @override
  String get homeGoalEndurance => 'Build endurance';

  @override
  String get homeGoalFitterLine => 'Your fitness today.';

  @override
  String get homeGoalFasterLine => 'Your best 20 minutes in the last 90 days.';

  @override
  String get homeGoalEnduranceLine => 'Your longest ride in the last 90 days.';

  @override
  String homeGoalEventLine(String date) {
    return '$date · event in preparation.';
  }

  @override
  String homeOf(String value) {
    return 'of $value';
  }

  @override
  String homeRidesOf(int done, int planned) {
    return '$done of $planned rides';
  }

  @override
  String homeRidesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rides',
      one: '1 ride',
    );
    return '$_temp0';
  }

  @override
  String homeWeekSentence(String rides, String why) {
    return '$rides · $why.';
  }

  @override
  String get homeWeekByPlan => 'set by your plan';

  @override
  String get homeWeekByValue => 'your weekly value';

  @override
  String get homeWeekByAverage => 'your 12-week average';

  @override
  String homeBests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bests',
      one: '1 best',
    );
    return '$_temp0';
  }

  @override
  String get homeCheckIn => 'Check in to see your readiness.';

  @override
  String get homeCheckInLink => 'Check in';

  @override
  String get homeEventPreparing => 'In preparation';

  @override
  String get homeEventOnCalendar => 'On calendar';

  @override
  String get homeAllActivities => 'All activities';

  @override
  String get homeAllTotals => 'All totals';

  @override
  String get trainingApproachManual => 'Manual';

  @override
  String get trainingApproachAuto => 'Auto';

  @override
  String get trainingExperimental => 'Experimental';

  @override
  String get trainingSubtitle =>
      'How you\'re doing on your goals, and what you do this week.';

  @override
  String trainingBuiltForEvent(String event, int week, int weeks) {
    return 'This week is built for $event · week $week of $weeks.';
  }

  @override
  String trainingBuiltForGoals(String goals) {
    return 'This week is built for $goals.';
  }

  @override
  String trainingBuiltForSessionEvent(String event, int week, int weeks) {
    return 'Built for $event · week $week of $weeks';
  }

  @override
  String trainingBuiltForSessionGoals(String goals) {
    return 'Built for $goals';
  }

  @override
  String get trainingChangeDays => 'Change days';

  @override
  String get trainingSwitchManual => 'Switch to manual';

  @override
  String get trainingSwitchManualTitle => 'Switch to manual?';

  @override
  String get trainingExperimentalTitle => 'Auto training is experimental';

  @override
  String get trainingExperimentalOne =>
      'The efforts it proposes are suggestions, not medical advice. Don\'t take them for granted: ease off or stop if you feel unwell during a ride, and check with a doctor if in doubt.';

  @override
  String get trainingExperimentalTwo =>
      'If you have a heart condition or have not exercised for a long time, check with a doctor first.';

  @override
  String get trainingUnderstand => 'I understand';

  @override
  String get goalMeasureFitness => 'Fitness';

  @override
  String get goalMeasureBest20 => 'Best 20 min';

  @override
  String get goalMeasureLongest => 'Longest ride';

  @override
  String trainingGoalRange(String measure, String range) {
    return '$measure · $range';
  }

  @override
  String trainingGoalTrendUp(String measure, String change) {
    return '$measure ↑ $change in 90 days';
  }

  @override
  String trainingGoalTrendDown(String measure, String change) {
    return '$measure ↓ $change in 90 days';
  }

  @override
  String trainingGoalTrendFlat(String measure) {
    return '$measure · no change in 90 days';
  }

  @override
  String trainingGoalNoData(String measure) {
    return '$measure · no data yet';
  }

  @override
  String get trainingSetTarget => 'Set a target';

  @override
  String trainingEventLine(int percent, String days) {
    return 'Preparation $percent % · $days';
  }

  @override
  String trainingEventsMore(int count) {
    return '+$count more';
  }

  @override
  String get trainingAddGoalLine => 'Add a goal to see how you\'re doing';

  @override
  String get trainingGoalsLink => 'Goals →';

  @override
  String get trainingEventsLink => 'Events →';

  @override
  String get trainingGoalsNone => 'No goals yet';

  @override
  String trainingGoalsActive(int count, String names) {
    return '$count active · $names';
  }

  @override
  String get trainingEventsNone => 'No events yet';

  @override
  String get trainingValuesTitle => 'Your values';

  @override
  String get trainingEditValues => 'Edit values';

  @override
  String get trainingValuesEmpty =>
      'Set a weekly, monthly or yearly value for time, distance, climbing or rides.';

  @override
  String get trainingValuesPlanNote => 'Your plan sets the weekly values.';

  @override
  String get trainingValuesEmptyHelp => 'Leave a field empty for no value.';

  @override
  String trainingValueOf(String current, String target) {
    return '$current of $target';
  }

  @override
  String get trainingValueYours => 'your value';

  @override
  String get trainingValueRides => 'Rides';

  @override
  String trainingDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
      zero: 'last day',
    );
    return '$_temp0';
  }

  @override
  String trainingHintRides(int done, int target, String left) {
    return '$done of $target rides, $left.';
  }

  @override
  String trainingHintRidesDone(int done, int target) {
    return '$done of $target rides: that is the week.';
  }

  @override
  String trainingHintLongest(String longest, String target) {
    return 'Your longest ride is $longest; your goal is $target.';
  }

  @override
  String trainingAim(String event, int hours, int longRide) {
    return 'For $event, aim for about $hours h a week with one ride over $longRide h';
  }

  @override
  String get trainingAimUse => 'Use';

  @override
  String get trainingSetupCardTitle => 'Two things for your plan';

  @override
  String get trainingSetupCardBody =>
      'Tell Velomine how much time you have and which days you ride.';

  @override
  String trainingHoursChip(int hours) {
    return '$hours h';
  }

  @override
  String get trainingHoursType => 'Or type hours';

  @override
  String get trainingRidingDays => 'Riding days';

  @override
  String get trainingLongRideDay => 'Long-ride day';

  @override
  String get trainingBuild => 'Build my plan';

  @override
  String get trainingSessionsTitle => 'This week\'s sessions';

  @override
  String get trainingRestorePlanned => 'Restore planned ride';

  @override
  String trainingAbout(String distance) {
    return 'About $distance';
  }

  @override
  String trainingClimbing(String climbing) {
    return '$climbing climbing';
  }

  @override
  String get trainingUsedTitle => 'What the plan used';

  @override
  String trainingUsedLine(String items) {
    return 'Built from $items.';
  }

  @override
  String trainingUsedFtp(int watts) {
    return 'FTP $watts W';
  }

  @override
  String trainingUsedWeight(String weight) {
    return 'weight $weight';
  }

  @override
  String trainingUsedThreshold(int bpm) {
    return 'threshold heart rate $bpm';
  }

  @override
  String get trainingUsedNothing =>
      'The plan has none of your numbers yet. Add them for better targets.';

  @override
  String get trainingUsedMaxHeartRate =>
      'Add your maximum heart rate for better targets';

  @override
  String get trainingShapeTitle => 'Session shape';

  @override
  String get trainingEffortTitle => 'Effort target';

  @override
  String trainingShapedFromEvent(String event) {
    return 'Shaped from $event\'s climbing ratio and your usual pace. Ride any road loop with a similar profile.';
  }

  @override
  String get trainingShapedFromYou =>
      'Shaped from your usual pace and climbing. Ride any road loop with a similar profile.';

  @override
  String trainingFlatAlternative(int reps, int minutes, String effort) {
    return 'No climbs near you? Ride $reps × $minutes min at climbing effort ($effort) on the flat or indoors.';
  }

  @override
  String get trainingEffortVeryEasy => 'Very easy: you could chat all ride';

  @override
  String get trainingEffortEasy => 'Easy enough to talk in full sentences';

  @override
  String get trainingEffortSteady => 'Steady: short sentences only';

  @override
  String get trainingEffortHard => 'Hard: a few words at a time';

  @override
  String get trainingEffortVeryHard => 'Very hard: you cannot talk';

  @override
  String get errorValue => 'Enter a number above 0, or leave it empty.';

  @override
  String get goalsSubtitle =>
      'What you want to reach over time. Up to 3 goals, each with a target number.';

  @override
  String get goalsYours => 'Your goals';

  @override
  String goalsCount(int count) {
    return '$count of 3';
  }

  @override
  String get goalsNone => 'No goals yet. Write what you want to reach below.';

  @override
  String get goalsAddTitle => 'Add a goal';

  @override
  String goalsSlotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slots left',
      one: '1 slot left',
    );
    return '$_temp0. Write what you want to reach in your own words.';
  }

  @override
  String goalsFull(int count) {
    return 'You have $count goals. Remove one to add another.';
  }

  @override
  String get goalsSentenceLabel => 'What do you want to reach?';

  @override
  String get goalsSentenceHint =>
      'e.g. Ride faster, build endurance, or get fitter';

  @override
  String get goalsSentenceSend => 'Read what I wrote';

  @override
  String get goalsAddButton => 'Add goals';

  @override
  String get goalsConflict => 'Faster and with less time pull apart.';

  @override
  String get goalsLessTime => 'With less time';

  @override
  String goalsCouldNotUse(String wishes) {
    return 'Couldn\'t use: $wishes';
  }

  @override
  String get goalsEventsHelp =>
      'Races, sportives and tours are events. Switch on Prepare for this event to make one a goal.';

  @override
  String goalsEventShapes(String name, String date) {
    return '$name ($date) has Prepare for this event on and shapes your weekly plan.';
  }

  @override
  String goalChipTarget(String goal, String target) {
    return '$goal · target $target';
  }

  @override
  String goalChipChange(String goal, String from, String to) {
    return '$goal · change target $from → $to';
  }

  @override
  String goalStartedAt(String measure, String value) {
    return '$measure · started at $value';
  }

  @override
  String goalTargetIs(String value) {
    return 'Target $value';
  }

  @override
  String goalSuggestion(String measure, String current, String target) {
    return 'Your $measure is $current. Aim for $target?';
  }

  @override
  String goalAimFor(String value) {
    return 'Aim for $value?';
  }

  @override
  String get goalEditTarget => 'Edit target';

  @override
  String get goalSetTarget => 'Set a target';

  @override
  String get goalNeedsPowerMeter =>
      'Measuring speed needs a power meter. Until then, Fitness shows how you\'re improving →';

  @override
  String get goalRemove => 'Remove';

  @override
  String get goalRemoveTitle => 'Remove this goal?';

  @override
  String get goalRemoveBody =>
      'The goal and its target are removed. Your activities stay exactly as they are.';

  @override
  String get eventsSubtitle =>
      'Races, sportives and tours on a date. Switch on Prepare for this event to count one as a goal.';

  @override
  String get eventsUpcoming => 'Upcoming';

  @override
  String eventDaysToGo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get eventsPast => 'Past';

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String eventsShape(String name) {
    return '$name shapes your weekly sessions on Training.';
  }

  @override
  String get eventKindSportiveOption => 'Sportive (Granfondo)';

  @override
  String get eventPrepare => 'Prepare for this event';

  @override
  String get eventPrepareHelp =>
      'Your plan builds up to this event, starting about 12 weeks before.';

  @override
  String get eventPrepareFuture =>
      'Only an event after today can be prepared for.';

  @override
  String get eventPrepareCounts => 'Sessions made easy count as done';

  @override
  String eventPrepareNearest(String name) {
    return '$name is nearest';
  }

  @override
  String get eventPreparing => 'Preparing';

  @override
  String get eventOnCalendar => 'On calendar';

  @override
  String get eventNotAGoal => 'Saved on calendar, not a goal';

  @override
  String eventPrepStarted(String date, int week, int weeks) {
    return 'Preparation started $date · week $week of $weeks';
  }

  @override
  String eventPrepStarts(String date) {
    return 'Preparation starts on $date';
  }

  @override
  String eventPrepWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks to go: your plan makes the most of them',
      one: '1 week to go: your plan makes the most of it',
    );
    return '$_temp0';
  }

  @override
  String eventLongestClimb(String value) {
    return 'longest climb $value';
  }

  @override
  String eventExpectedTime(String time) {
    return 'about $time';
  }

  @override
  String eventExpectedEstimate(String time) {
    return 'about $time (estimate)';
  }

  @override
  String get eventRouteLink => 'Route →';

  @override
  String get eventRideLink => 'Your activity →';

  @override
  String get eventAttachRoute => 'Attach a route';

  @override
  String get eventRouteAttached => 'Route attached';

  @override
  String get eventRouteRemove => 'Remove route';

  @override
  String get eventNoRoutes => 'No routes yet. Choose a GPX file to add one.';

  @override
  String get eventExpectedLabel => 'Expected time';

  @override
  String get eventExpectedHint => 'e.g. 5 h 15';

  @override
  String get eventExpectedHelp =>
      'Left empty, Velomine estimates it from your usual speed.';

  @override
  String get errorEventTime =>
      'Write the time as hours and minutes, like 5 h 15.';

  @override
  String get routePicked => 'Picked';

  @override
  String routesPickedCount(int count) {
    return 'Picked ($count)';
  }

  @override
  String get routesPickedEmpty =>
      'Nothing picked yet. Tap Ride this on a route to pick it.';

  @override
  String get routePickedMessage => 'Added to Picked';

  @override
  String get recordRoute => 'Route';

  @override
  String get recordRouteNone => 'None';

  @override
  String get recordRouteFree => 'Free ride';

  @override
  String get recordRouteClubActivity => 'Today\'s club activity';

  @override
  String get recordRouteEvent => 'Today\'s event';

  @override
  String get saveActivity => 'Save activity';

  @override
  String get activityDiscard => 'Discard';

  @override
  String get activityDetails => 'Activity details';

  @override
  String get activityDetailsOptional => 'All optional';

  @override
  String get activitySurface => 'Surface';

  @override
  String get activityWhere => 'Where';

  @override
  String get activityMtb => 'MTB';

  @override
  String get activityOutdoors => 'Outdoors';

  @override
  String get activityIndoors => 'Indoors';

  @override
  String get hideDetails => 'Hide details';

  @override
  String get rideTechnicalNumbers => 'Technical numbers';

  @override
  String ftpSuggestionNew(String watts) {
    return 'New FTP $watts W';
  }

  @override
  String get ftpSuggestionUseShort => 'Use';

  @override
  String get coachMadeEasy => 'Made easy after today\'s check-in';

  @override
  String coachMadeEasyBecause(String reason) {
    return 'Made easy after today\'s check-in: $reason.';
  }

  @override
  String chartValue(String value) {
    return 'Value $value';
  }

  @override
  String totalsYearLabel(String label, int year) {
    return '$label ($year)';
  }

  @override
  String totalsKpiOfWeek(String done, String target) {
    return '$done of $target this week';
  }

  @override
  String totalsKpiThisWeek(String value) {
    return '$value this week';
  }

  @override
  String totalsKpiYearValue(String value) {
    return 'Value: $value / yr';
  }

  @override
  String totalsKpiRidesOfWeek(int done, int target) {
    return '$done of $target activities this week';
  }

  @override
  String totalsKpiRidesThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities',
      one: '1 activity',
    );
    return '$_temp0 this week';
  }

  @override
  String get efficiencyUp =>
      'More power for the same heart rate than the time before.';

  @override
  String get efficiencyDown =>
      'Less power for the same heart rate than the time before.';

  @override
  String get efficiencySame =>
      'Your power for each heartbeat on steady activities.';

  @override
  String get efficiencyAddNumbers => 'Add numbers in My Condition';

  @override
  String get efficiencyUses => 'Uses FTP & HR in My Condition';

  @override
  String get efficiencyNumbers => 'Numbers in My Condition';

  @override
  String get powerChange => 'Change';

  @override
  String get powerNoMeterTitle => 'Power needs a power meter';

  @override
  String get powerNoMeterBody =>
      'Your bests, power curve and critical power appear after your first ride with one.';

  @override
  String get powerNoMeterLink =>
      'Know your FTP from somewhere else? Add it in My Condition';

  @override
  String vo2MaxFrom(int watts, String weight) {
    return 'From your best 5 minutes ($watts W) at $weight.';
  }

  @override
  String bestEffortsFooter(int days) {
    return '$days-day personal bests';
  }

  @override
  String bestEffortsFooterAtWeight(int days, String weight) {
    return '$days-day personal bests at $weight';
  }

  @override
  String ftpEstimateFrom(int minutes, int watts) {
    return 'Estimate from $minutes min best: $watts W';
  }

  @override
  String get wellbeingManageConsent => 'Manage consent →';

  @override
  String get termsTitle => 'Before you ride';

  @override
  String get termsCaption => 'Terms and privacy';

  @override
  String get termsHelp =>
      'Velomine is a free early test run by one person. Please read these pages first.';

  @override
  String get termsRead => 'Terms of use';

  @override
  String get termsReadPrivacy => 'Privacy policy';

  @override
  String get termsAccept => 'I am 18 or older and I accept the terms of use.';

  @override
  String get termsContinue => 'Continue';

  @override
  String get healthConsentAllow =>
      'I allow Velomine to use my health data (optional).';

  @override
  String get healthConsentBody =>
      'This is your heart rate, power and weight, and the fitness numbers worked out from them, such as FTP and training load. They come from your activity files, the services you connect, such as Garmin or Wahoo, and what you type in. Velomine uses them only to show you your activities and training, and coaches see only what you share with them. Without this you can\'t add activities; everything else works. You can withdraw it in Profile at any time.';

  @override
  String get healthConsentAllowTitle => 'Allow health data';

  @override
  String get healthConsentAllowAction => 'Allow';

  @override
  String get healthConsentOff => 'Off · You can\'t add activities.';

  @override
  String get healthConsentWithdraw => 'Withdraw health data consent';

  @override
  String get healthConsentOn =>
      'Allowed · Heart rate, power, weight and fitness numbers.';

  @override
  String get healthConsentWithdrawTitle =>
      'Withdraw and delete your activities?';

  @override
  String get healthConsentWithdrawBody =>
      'This deletes every activity with its original file, and your FTP, critical power, heart rates and weight, and disconnects every connected service. The distance those activities added to your bikes goes too. It cannot be undone, so download your data first if you want to keep it.';

  @override
  String get healthConsentWithdrawAction => 'Withdraw and delete';

  @override
  String get failureHealthConsent =>
      'Allow health data in Profile first: activities hold heart rate and power.';

  @override
  String get actionAcceptTerms => 'accept the terms';

  @override
  String get actionSaveHealthConsent => 'change the health data consent';

  @override
  String get connectionsTitle => 'Connected services';

  @override
  String get connectionsIntro =>
      'Let Velomine fetch your activities, so you don\'t have to upload them.';

  @override
  String get connectionsRowHelp =>
      'Bring in your activities without uploading them.';

  @override
  String get connectionComingSoon => 'Coming soon';

  @override
  String get connectionNotSetUp => 'Not available on this server yet';

  @override
  String connectionConnect(String service) {
    return 'Connect $service';
  }

  @override
  String get connectionReconnect => 'Connect again';

  @override
  String connectionConsent(String service) {
    return 'You sign in on $service\'s own page and decide there. If you accept, Velomine can read your $service profile and your activities, past and new. It never sees your password and changes nothing at $service.';
  }

  @override
  String connectionConsentNewOnly(String service) {
    return 'You sign in on $service\'s own page and decide there. If you accept, Velomine receives the activities you record from now on. $service does not send older ones: upload those as files. Velomine never sees your password and changes nothing at $service.';
  }

  @override
  String get connectionSharing =>
      'The activities that arrive follow your privacy and sharing choices, like the ones you upload.';

  @override
  String get connectionInBrowser =>
      'This opens Velomine in your browser. Sign in there and connect from Profile, Connected services.';

  @override
  String connectionOn(String service) {
    return 'New activities from $service arrive by themselves.';
  }

  @override
  String get connectionImporting =>
      'Your activities are on their way. This can take a few minutes.';

  @override
  String connectionLastSync(String when) {
    return 'Last checked: $when';
  }

  @override
  String connectionUnavailable(String service) {
    return '$service didn\'t answer. Velomine will try again by itself.';
  }

  @override
  String connectionNeedsReconnect(String service) {
    return '$service no longer lets Velomine read your activities. Connect again to keep them coming.';
  }

  @override
  String get connectionDisconnect => 'Disconnect';

  @override
  String connectionDisconnectTitle(String service) {
    return 'Disconnect $service?';
  }

  @override
  String connectionDisconnectBody(String service) {
    return 'Velomine stops reading your $service account and forgets its access. The activities already here stay.';
  }

  @override
  String get connectionDenied =>
      'Nothing was connected, because access wasn\'t approved.';

  @override
  String get connectionFailed =>
      'The connection didn\'t work. It may have taken too long, or you came back signed in as someone else. Try again.';

  @override
  String notificationRideReadyDay(String day) {
    return 'Your activity of $day is ready.';
  }

  @override
  String get viewSummary => 'Overview';

  @override
  String get coachValuesTitle => 'Their targets';

  @override
  String get coachValueTheirs => 'set by the athlete';

  @override
  String get coachWeekByPlan => 'set by the plan';

  @override
  String get homeTodayMakeEasy =>
      'Your readiness is low today. You can make this session easy.';

  @override
  String routeSearchEstimateRides(String time) {
    return 'About $time for you, at the pace of your past rides.';
  }

  @override
  String get routeEstimateNoteRides =>
      'An estimate for you, at the pace of your past rides.';

  @override
  String get routeEstimateNoteFtp =>
      'An estimate for you at an easy effort, from your FTP and weight.';

  @override
  String get actionLoadBlockedRiders => 'load the riders you blocked';

  @override
  String get actionBlockRider => 'block this rider';

  @override
  String get actionUnblockRider => 'unblock this rider';

  @override
  String get actionLoadRiderReports => 'load the reported riders';

  @override
  String get actionCloseRiderReports => 'close the reports';

  @override
  String riderReport(String name) {
    return 'Report $name';
  }

  @override
  String riderReportHelp(String name) {
    return 'Only Velomine\'s admins read your words. $name is not told.';
  }

  @override
  String get riderReportReason => 'What is wrong?';

  @override
  String get riderReportSent => 'Report sent. An admin will read it.';

  @override
  String riderBlock(String name) {
    return 'Block $name';
  }

  @override
  String riderBlockBody(String name) {
    return 'You will not see each other\'s shared routes, and neither can see what the other shares with coaches. $name is not told, and you both stay in the club.';
  }

  @override
  String get riderBlockAction => 'Block';

  @override
  String get riderBlockedMessage =>
      'Blocked. You can undo it in Profile, under Activity privacy.';

  @override
  String get riderUnblock => 'Unblock';

  @override
  String get blockedRidersTitle => 'Blocked riders';

  @override
  String get blockedRidersHelp =>
      'You and a blocked rider do not see what the other shares.';

  @override
  String get blockedRidersEmpty => 'You have not blocked anyone.';

  @override
  String get riderReportsTitle => 'Reported riders';

  @override
  String get riderReportsClose => 'Close report';

  @override
  String notificationRiderReported(String name) {
    return 'Someone reported $name.';
  }

  @override
  String get actionJoinAndroidTest => 'send your address';

  @override
  String get betaTitle => 'Velomine is in beta';

  @override
  String get betaBody =>
      'Bugs can happen, and that\'s why it\'s free for now. Keep a copy of the ride files you care about, and tell us what breaks.';

  @override
  String get betaTestTitle =>
      'Have an Android phone? Help us get on Google Play.';

  @override
  String get betaTestBody =>
      'We need at least 12 testers for 14 days. The test isn\'t open yet: leave the address of your Google account and you get the invitation when it starts. Google receives it to let you in. You must be 18 or older.';

  @override
  String get betaTestEmail => 'Your Google account address';

  @override
  String get betaTestJoin => 'Offer to test';

  @override
  String get betaTestSent =>
      'Thank you. You get the invitation when the test starts.';

  @override
  String get betaAccept => 'I understand, continue';

  @override
  String get recorderLocationTitle => 'Velomine uses your location';

  @override
  String get recorderLocationBody =>
      'Velomine collects location data to record your route, distance and speed, even when the app is closed or not in use. It does so only from Start until you stop the activity.\n\nThe activity is saved on this phone and sent to your Velomine account. Your phone asks for permission next.';

  @override
  String get recorderLocationAccept => 'Accept';

  @override
  String get recorderLocationDecline => 'Not now';

  @override
  String get privacyDocuments => 'Documents';
}
