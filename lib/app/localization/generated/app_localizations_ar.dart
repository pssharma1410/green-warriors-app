// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'جرين ووريور';

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get homeHeadline => 'أساس فلَتر قابل للتوسّع';

  @override
  String get homeDescription =>
      'معمارية تعتمد على الميزات أولاً بحدود واضحة، مع Riverpod وGoRouter وبنية تحتية مصنّفة الأنواع.';

  @override
  String get homeEnvironmentLabel => 'البيئة';

  @override
  String get homeRefreshAction => 'تحديث';

  @override
  String get homeLoadingLabel => 'جارٍ التحميل';

  @override
  String get homeRetryAction => 'إعادة المحاولة';

  @override
  String get homeUnexpectedError => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get welcomeTitle => 'مرحبًا';

  @override
  String get welcomeRoleLabel => 'أنا…';

  @override
  String get roleNurseryTitle => 'عضو مشتل';

  @override
  String get roleNurseryDescription => 'تصفّح المخزون، وقدّم طلبات التوريد';

  @override
  String get roleDriverTitle => 'سائق';

  @override
  String get roleDriverDescription => 'مهام الاستلام والتوصيل';

  @override
  String get roleAdminTitle => 'فريق الإدارة';

  @override
  String get roleAdminDescription => 'تسجيل الدخول إلى وحدة تحكم المشغّل';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginEmailLabel => 'البريد الإلكتروني';

  @override
  String get loginPasswordLabel => 'كلمة المرور';

  @override
  String get loginSubmitAction => 'تسجيل الدخول';

  @override
  String get loginGoogleAction => 'المتابعة باستخدام Google';

  @override
  String get loginBiometricAction => 'الدخول ببصمة الهوية';

  @override
  String get loginForgotPasswordAction => 'نسيت كلمة المرور';

  @override
  String get loginOrDivider => 'أو';

  @override
  String get authShowPasswordAction => 'إظهار';

  @override
  String get authHidePasswordAction => 'إخفاء';

  @override
  String get loginRegisterPrompt => 'مشتل جديد؟ اطلب حسابًا';

  @override
  String get loginLanguageToggleLabel => 'اللغة';

  @override
  String get forgotPasswordTitle => 'نسيت كلمة المرور';

  @override
  String get forgotPasswordMessage =>
      'أدخل بريد حسابك وسنرسل رابط إعادة التعيين إذا كان تسجيل الدخول بكلمة المرور متاحًا.';

  @override
  String get forgotPasswordSubmitAction => 'إرسال رابط إعادة التعيين';

  @override
  String get forgotPasswordEmailSentTitle => 'تحقق من بريدك';

  @override
  String get forgotPasswordEmailSentMessage =>
      'إذا كان هناك حساب بهذا البريد، فقد تم إرسال رابط إعادة تعيين كلمة المرور.';

  @override
  String get forgotPasswordGoogleTitle => 'استخدم تسجيل الدخول عبر Google';

  @override
  String get forgotPasswordGoogleMessage =>
      'تم إنشاء هذا الحساب باستخدام Google. تابع باستخدام Google لتسجيل الدخول.';

  @override
  String get forgotPasswordBackToLoginAction => 'العودة لتسجيل الدخول';

  @override
  String get resetPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get resetPasswordNewPasswordLabel => 'كلمة المرور الجديدة';

  @override
  String get resetPasswordConfirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get resetPasswordSubmitAction => 'إعادة تعيين كلمة المرور';

  @override
  String get resetPasswordSuccessTitle => 'تمت إعادة تعيين كلمة المرور';

  @override
  String get resetPasswordSuccessMessage =>
      'تم تحديث كلمة المرور. سجّل الدخول باستخدام كلمة المرور الجديدة.';

  @override
  String get resetPasswordBackToLoginAction => 'العودة لتسجيل الدخول';

  @override
  String get resetPasswordMissingTokenError =>
      'رابط إعادة التعيين لا يحتوي على رمز. يرجى طلب رابط جديد لإعادة تعيين كلمة المرور.';

  @override
  String get resetPasswordMismatchError => 'كلمتا المرور غير متطابقتين.';

  @override
  String get registerTitle => 'طلب حساب';

  @override
  String get registerGoogleTitle => 'إكمال طلب حساب Google';

  @override
  String get registerEmailLabel => 'البريد الإلكتروني';

  @override
  String get registerPasswordLabel => 'كلمة المرور';

  @override
  String get registerNurseryNameLabel => 'اسم المشتل';

  @override
  String get registerContactPhoneLabel => 'رقم التواصل';

  @override
  String get registerInvalidContactPhone =>
      'أدخل رقم هاتف محمول صحيحًا للدولة المحددة.';

  @override
  String get registerAddressLabel => 'العنوان';

  @override
  String get registerCityLabel => 'المدينة';

  @override
  String get registerSubmitAction => 'طلب حساب';

  @override
  String get registerGoogleAction => 'المتابعة باستخدام Google';

  @override
  String get registerGoogleLinkedMessage =>
      'تم ربط حساب Google. أكمل بيانات المشتل أدناه لمراجعة الإدارة.';

  @override
  String get registerSuccessTitle => 'تم استلام الطلب';

  @override
  String get registerSuccessMessage =>
      'سنُعلمك بمجرد موافقة جرين ووريور على حسابك، وعندها يمكنك تسجيل الدخول.';

  @override
  String get registerBackToLoginAction => 'العودة لتسجيل الدخول';

  @override
  String get accountPendingTitle => 'الموافقة قيد الانتظار';

  @override
  String get accountPendingMessage =>
      'تم استلام طلب حساب المشتل. سيراجعه فريق إدارة جرين ووريور قبل أن تتمكن من تسجيل الدخول.';

  @override
  String get accountPendingBackToLoginAction => 'العودة لتسجيل الدخول';

  @override
  String get accountApprovedTitle => 'تمت الموافقة على الحساب';

  @override
  String get accountApprovedMessage =>
      'حساب المشتل الخاص بك نشط الآن. يمكنك الدخول إلى لوحة جرين ووريور.';

  @override
  String get accountApprovedEnterDashboardAction => 'دخول اللوحة';

  @override
  String get authBiometricOfferTitle => 'تفعيل الدخول ببصمة الهوية؟';

  @override
  String get authBiometricOfferMessage =>
      'استخدم بصمة الوجه أو الإصبع لتسجيل الدخول بشكل أسرع في المرة القادمة.';

  @override
  String get authBiometricOfferConfirm => 'تفعيل';

  @override
  String get authBiometricOfferDecline => 'ليس الآن';

  @override
  String get authGenericError => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';
}
