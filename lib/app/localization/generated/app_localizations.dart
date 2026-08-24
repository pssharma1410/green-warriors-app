import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Green Warrior App'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'A scalable Flutter foundation'**
  String get homeHeadline;

  /// No description provided for @homeDescription.
  ///
  /// In en, this message translates to:
  /// **'Feature-first architecture with clean boundaries, Riverpod, GoRouter, and typed infrastructure.'**
  String get homeDescription;

  /// No description provided for @homeEnvironmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get homeEnvironmentLabel;

  /// No description provided for @homeRefreshAction.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get homeRefreshAction;

  /// No description provided for @homeLoadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get homeLoadingLabel;

  /// No description provided for @homeRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get homeRetryAction;

  /// No description provided for @homeUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get homeUnexpectedError;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeTitle;

  /// No description provided for @welcomeRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'I am a…'**
  String get welcomeRoleLabel;

  /// No description provided for @roleNurseryTitle.
  ///
  /// In en, this message translates to:
  /// **'Nursery member'**
  String get roleNurseryTitle;

  /// No description provided for @roleNurseryDescription.
  ///
  /// In en, this message translates to:
  /// **'Browse stock, place sourcing requests'**
  String get roleNurseryDescription;

  /// No description provided for @roleDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get roleDriverTitle;

  /// No description provided for @roleDriverDescription.
  ///
  /// In en, this message translates to:
  /// **'Pickup and delivery jobs'**
  String get roleDriverDescription;

  /// No description provided for @roleAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin team'**
  String get roleAdminTitle;

  /// No description provided for @roleAdminDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the operator console'**
  String get roleAdminDescription;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmitAction;

  /// No description provided for @loginGoogleAction.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get loginGoogleAction;

  /// No description provided for @loginBiometricAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in with biometric'**
  String get loginBiometricAction;

  /// No description provided for @loginForgotPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get loginForgotPasswordAction;

  /// No description provided for @loginOrDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get loginOrDivider;

  /// No description provided for @authShowPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get authShowPasswordAction;

  /// No description provided for @authHidePasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get authHidePasswordAction;

  /// No description provided for @loginRegisterPrompt.
  ///
  /// In en, this message translates to:
  /// **'New nursery? Request account'**
  String get loginRegisterPrompt;

  /// No description provided for @loginLanguageToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get loginLanguageToggleLabel;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email and we\'ll send a reset link if password sign-in is available.'**
  String get forgotPasswordMessage;

  /// No description provided for @forgotPasswordSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get forgotPasswordSubmitAction;

  /// No description provided for @forgotPasswordEmailSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get forgotPasswordEmailSentTitle;

  /// No description provided for @forgotPasswordEmailSentMessage.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this email, a password reset link has been sent.'**
  String get forgotPasswordEmailSentMessage;

  /// No description provided for @forgotPasswordGoogleTitle.
  ///
  /// In en, this message translates to:
  /// **'Use Google sign-in'**
  String get forgotPasswordGoogleTitle;

  /// No description provided for @forgotPasswordGoogleMessage.
  ///
  /// In en, this message translates to:
  /// **'This account was signed up using Google. Continue with Google to sign in.'**
  String get forgotPasswordGoogleMessage;

  /// No description provided for @forgotPasswordBackToLoginAction.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get forgotPasswordBackToLoginAction;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get resetPasswordNewPasswordLabel;

  /// No description provided for @resetPasswordConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get resetPasswordConfirmPasswordLabel;

  /// No description provided for @resetPasswordSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordSubmitAction;

  /// No description provided for @resetPasswordSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get resetPasswordSuccessTitle;

  /// No description provided for @resetPasswordSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your password has been updated. Sign in with the new password.'**
  String get resetPasswordSuccessMessage;

  /// No description provided for @resetPasswordBackToLoginAction.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get resetPasswordBackToLoginAction;

  /// No description provided for @resetPasswordMissingTokenError.
  ///
  /// In en, this message translates to:
  /// **'This reset link is missing a token. Please request a new password reset link.'**
  String get resetPasswordMissingTokenError;

  /// No description provided for @resetPasswordMismatchError.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get resetPasswordMismatchError;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Request account'**
  String get registerTitle;

  /// No description provided for @registerGoogleTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete Google account request'**
  String get registerGoogleTitle;

  /// No description provided for @registerEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get registerEmailLabel;

  /// No description provided for @registerPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get registerPasswordLabel;

  /// No description provided for @registerNurseryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Nursery name'**
  String get registerNurseryNameLabel;

  /// No description provided for @registerContactPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact phone'**
  String get registerContactPhoneLabel;

  /// No description provided for @registerInvalidContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number for the selected country.'**
  String get registerInvalidContactPhone;

  /// No description provided for @registerAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get registerAddressLabel;

  /// No description provided for @registerCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get registerCityLabel;

  /// No description provided for @registerSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Request account'**
  String get registerSubmitAction;

  /// No description provided for @registerGoogleAction.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get registerGoogleAction;

  /// No description provided for @registerGoogleLinkedMessage.
  ///
  /// In en, this message translates to:
  /// **'Google account connected. Complete the nursery details below for admin approval.'**
  String get registerGoogleLinkedMessage;

  /// No description provided for @registerSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Request received'**
  String get registerSuccessTitle;

  /// No description provided for @registerSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'We\'ll notify you once GreenWarriors approves your account. You can then sign in.'**
  String get registerSuccessMessage;

  /// No description provided for @registerBackToLoginAction.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get registerBackToLoginAction;

  /// No description provided for @accountPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Approval pending'**
  String get accountPendingTitle;

  /// No description provided for @accountPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your nursery account request has been received. The GreenWarriors admin team will review it before you can sign in.'**
  String get accountPendingMessage;

  /// No description provided for @accountPendingBackToLoginAction.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get accountPendingBackToLoginAction;

  /// No description provided for @accountApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account approved'**
  String get accountApprovedTitle;

  /// No description provided for @accountApprovedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your nursery account is active. You can now enter the GreenWarriors dashboard.'**
  String get accountApprovedMessage;

  /// No description provided for @accountApprovedEnterDashboardAction.
  ///
  /// In en, this message translates to:
  /// **'Enter dashboard'**
  String get accountApprovedEnterDashboardAction;

  /// No description provided for @authBiometricOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable biometric sign-in?'**
  String get authBiometricOfferTitle;

  /// No description provided for @authBiometricOfferMessage.
  ///
  /// In en, this message translates to:
  /// **'Use Face ID or fingerprint to sign in faster next time.'**
  String get authBiometricOfferMessage;

  /// No description provided for @authBiometricOfferConfirm.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get authBiometricOfferConfirm;

  /// No description provided for @authBiometricOfferDecline.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get authBiometricOfferDecline;

  /// No description provided for @authGenericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authGenericError;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
