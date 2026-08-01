import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';
import 'package:green_warrior_app/app/router/route_paths.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/core/navigation/app_route_observer.dart';
import 'package:green_warrior_app/core/widgets/app_content_frame.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_registration_draft.dart';
import 'package:green_warrior_app/features/auth/domain/value_objects/phone_country.dart';
import 'package:green_warrior_app/features/auth/presentation/state/login_state.dart';
import 'package:green_warrior_app/features/auth/presentation/state/register_state.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/login_view_model.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/register_view_model.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_primary_button.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_screen_heading.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/country_phone_field.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({this.googleDraft, super.key});

  final GoogleRegistrationDraft? googleDraft;

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> with RouteAware {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nurseryNameController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _addressLineController = TextEditingController();
  final _cityController = TextEditingController();
  PhoneCountry _selectedPhoneCountry = PhoneCountries.unitedArabEmirates;
  GoogleRegistrationDraft? _googleDraft;
  late final RouteObserver<ModalRoute<dynamic>> _routeObserver;
  ModalRoute<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    _routeObserver = ref.read(appRouteObserverProvider);
    _scheduleFailureClear();
    _applyGoogleDraft(widget.googleDraft);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == _route) {
      return;
    }
    if (_route != null) {
      _routeObserver.unsubscribe(this);
    }
    _route = route;
    if (route != null) {
      _routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    _routeObserver.unsubscribe(this);
    _emailController.dispose();
    _passwordController.dispose();
    _nurseryNameController.dispose();
    _contactPhoneController.dispose();
    _addressLineController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  void didPush() {
    _scheduleFailureClear();
  }

  @override
  void didPushNext() {
    _scheduleFailureClear();
  }

  @override
  void didPopNext() {
    _scheduleFailureClear();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final state = ref.watch(registerViewModelProvider);
    final loginState = ref.watch(loginViewModelProvider);
    final isSubmitting = state.status == RegisterStatus.submitting;
    final isGoogleSubmitting = loginState.status == LoginStatus.submitting;
    final isGoogleRegistration = _googleDraft != null;
    final isBusy = isSubmitting || isGoogleSubmitting;

    ref.listen<RegisterState>(registerViewModelProvider, (previous, next) {
      if (next.status == RegisterStatus.success &&
          previous?.status != RegisterStatus.success) {
        context.go(RoutePaths.accountPending);
      }
    });

    ref.listen<LoginState>(loginViewModelProvider, (previous, next) {
      if (next.status == LoginStatus.success &&
          previous?.status != LoginStatus.success) {
        context.go(RoutePaths.accountApproved);
      }
      if (next.status == LoginStatus.pendingApproval &&
          previous?.status != LoginStatus.pendingApproval) {
        context.go(RoutePaths.accountPending);
      }
      if (next.status == LoginStatus.registrationRequired &&
          previous?.status != LoginStatus.registrationRequired &&
          next.googleRegistrationDraft != null) {
        setState(() => _applyGoogleDraft(next.googleRegistrationDraft));
      }
    });

    return Scaffold(
      body: SafeArea(
        child: AppContentFrame(
          maxWidth: 560,
          child: Form(
            key: _formKey,
            child: ListView(
              children: <Widget>[
                AuthScreenHeading(
                  title: isGoogleRegistration
                      ? localizations.registerGoogleTitle
                      : localizations.registerTitle,
                ),
                const SizedBox(height: AppSpacing.xl),
                if (!isGoogleRegistration) ...<Widget>[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: isBusy
                          ? null
                          : () {
                              ref
                                  .read(loginViewModelProvider.notifier)
                                  .signInWithGoogle();
                            },
                      icon: const Icon(Icons.account_circle_outlined),
                      label: Text(localizations.registerGoogleAction),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (isGoogleRegistration) ...<Widget>[
                  Text(
                    localizations.registerGoogleLinkedMessage,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                AuthTextField(
                  controller: _emailController,
                  label: localizations.registerEmailLabel,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  readOnly: isGoogleRegistration,
                ),
                if (!isGoogleRegistration) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  AuthTextField(
                    controller: _passwordController,
                    label: localizations.registerPasswordLabel,
                    obscureText: true,
                    showObscureToggle: true,
                    showObscureLabel: localizations.authShowPasswordAction,
                    hideObscureLabel: localizations.authHidePasswordAction,
                    textInputAction: TextInputAction.next,
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  controller: _nurseryNameController,
                  label: localizations.registerNurseryNameLabel,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                CountryPhoneField(
                  controller: _contactPhoneController,
                  label: localizations.registerContactPhoneLabel,
                  selectedCountry: _selectedPhoneCountry,
                  invalidMessage: localizations.registerInvalidContactPhone,
                  textInputAction: TextInputAction.next,
                  onCountryChanged: (country) {
                    setState(() => _selectedPhoneCountry = country);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  controller: _addressLineController,
                  label: localizations.registerAddressLabel,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  controller: _cityController,
                  label: localizations.registerCityLabel,
                  textInputAction: TextInputAction.done,
                ),
                if (state.status == RegisterStatus.failure &&
                    state.failure != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    state.failure!.message,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AuthPrimaryButton(
                  key: const Key('registerSubmitButton'),
                  label: localizations.registerSubmitAction,
                  isLoading: isBusy,
                  onPressed: () {
                    if (!(_formKey.currentState?.validate() ?? false)) {
                      return;
                    }
                    ref
                        .read(registerViewModelProvider.notifier)
                        .submit(
                          email: isGoogleRegistration
                              ? _googleDraft!.email
                              : _emailController.text.trim(),
                          password: _passwordController.text,
                          nurseryName: _nurseryNameController.text.trim(),
                          contactPhone: _selectedPhoneCountry
                              .formatInternationalNumber(
                                _contactPhoneController.text,
                              ),
                          addressLine: _addressLineController.text.trim(),
                          city: _cityController.text.trim(),
                          googleDraft: _googleDraft,
                        );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _applyGoogleDraft(GoogleRegistrationDraft? draft) {
    _googleDraft = draft;
    if (draft == null) {
      return;
    }
    _emailController.text = draft.email;
    final displayName = draft.displayName;
    if (displayName != null &&
        displayName.isNotEmpty &&
        _nurseryNameController.text.isEmpty) {
      _nurseryNameController.text = displayName;
    }
  }

  void _scheduleFailureClear() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      ref.read(registerViewModelProvider.notifier).clearFailure();
    });
  }
}
