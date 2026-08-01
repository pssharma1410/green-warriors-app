// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Green Warrior App';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeHeadline => 'A scalable Flutter foundation';

  @override
  String get homeDescription =>
      'Feature-first architecture with clean boundaries, Riverpod, GoRouter, and typed infrastructure.';

  @override
  String get homeEnvironmentLabel => 'Environment';

  @override
  String get homeRefreshAction => 'Refresh';

  @override
  String get homeLoadingLabel => 'Loading';

  @override
  String get homeRetryAction => 'Retry';

  @override
  String get homeUnexpectedError => 'Something went wrong. Please try again.';

  @override
  String get welcomeTitle => 'Welcome';

  @override
  String get welcomeRoleLabel => 'I am a…';

  @override
  String get roleNurseryTitle => 'Nursery member';

  @override
  String get roleNurseryDescription => 'Browse stock, place sourcing requests';

  @override
  String get roleDriverTitle => 'Driver';

  @override
  String get roleDriverDescription => 'Pickup and delivery jobs';

  @override
  String get roleAdminTitle => 'Admin team';

  @override
  String get roleAdminDescription => 'Sign in to the operator console';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginSubmitAction => 'Sign in';

  @override
  String get loginGoogleAction => 'Continue with Google';

  @override
  String get loginBiometricAction => 'Sign in with biometric';

  @override
  String get loginForgotPasswordAction => 'Forgot password';

  @override
  String get loginOrDivider => 'OR';

  @override
  String get authShowPasswordAction => 'Show';

  @override
  String get authHidePasswordAction => 'Hide';

  @override
  String get loginRegisterPrompt => 'New nursery? Request account';

  @override
  String get loginLanguageToggleLabel => 'Language';

  @override
  String get registerTitle => 'Request account';

  @override
  String get registerGoogleTitle => 'Complete Google account request';

  @override
  String get registerEmailLabel => 'Email';

  @override
  String get registerPasswordLabel => 'Password';

  @override
  String get registerNurseryNameLabel => 'Nursery name';

  @override
  String get registerContactPhoneLabel => 'Contact phone';

  @override
  String get registerInvalidContactPhone =>
      'Enter a valid mobile number for the selected country.';

  @override
  String get registerAddressLabel => 'Address';

  @override
  String get registerCityLabel => 'City';

  @override
  String get registerSubmitAction => 'Request account';

  @override
  String get registerGoogleAction => 'Continue with Google';

  @override
  String get registerGoogleLinkedMessage =>
      'Google account connected. Complete the nursery details below for admin approval.';

  @override
  String get registerSuccessTitle => 'Request received';

  @override
  String get registerSuccessMessage =>
      'We\'ll notify you once GreenWarriors approves your account. You can then sign in.';

  @override
  String get registerBackToLoginAction => 'Back to sign in';

  @override
  String get accountPendingTitle => 'Approval pending';

  @override
  String get accountPendingMessage =>
      'Your nursery account request has been received. The GreenWarriors admin team will review it before you can sign in.';

  @override
  String get accountPendingBackToLoginAction => 'Back to sign in';

  @override
  String get accountApprovedTitle => 'Account approved';

  @override
  String get accountApprovedMessage =>
      'Your nursery account is active. You can now enter the GreenWarriors dashboard.';

  @override
  String get accountApprovedEnterDashboardAction => 'Enter dashboard';

  @override
  String get authBiometricOfferTitle => 'Enable biometric sign-in?';

  @override
  String get authBiometricOfferMessage =>
      'Use Face ID or fingerprint to sign in faster next time.';

  @override
  String get authBiometricOfferConfirm => 'Enable';

  @override
  String get authBiometricOfferDecline => 'Not now';

  @override
  String get authGenericError => 'Something went wrong. Please try again.';
}
