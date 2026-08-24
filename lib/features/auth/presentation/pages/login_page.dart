import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';
import 'package:green_warrior_app/app/router/route_paths.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/core/navigation/app_route_observer.dart';
import 'package:green_warrior_app/core/widgets/app_content_frame.dart';
import 'package:green_warrior_app/core/widgets/language_toggle.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_role.dart';
import 'package:green_warrior_app/features/auth/presentation/state/login_state.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/login_view_model.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_primary_button.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_screen_heading.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/biometric_offer_dialog.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({this.userRole = UserRole.unknown, super.key});

  final UserRole userRole;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> with RouteAware {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final RouteObserver<ModalRoute<dynamic>> _routeObserver;
  ModalRoute<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    _routeObserver = ref.read(appRouteObserverProvider);
    _scheduleFailureClear();
    Future<void>.microtask(() {
      ref
          .read(loginViewModelProvider.notifier)
          .checkBiometricButtonVisibility();
    });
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

  Future<void> _handleSuccess(LoginState state) async {
    if (state.showBiometricOffer) {
      final accepted = await showBiometricOfferDialog(context);
      if (!mounted) {
        return;
      }
      if (accepted) {
        await ref
            .read(loginViewModelProvider.notifier)
            .confirmEnableBiometric();
      } else {
        ref.read(loginViewModelProvider.notifier).declineBiometricOffer();
      }
    }
    if (!mounted) {
      return;
    }
    context.go(RoutePaths.accountApproved);
  }

  void _scheduleFailureClear() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      ref.read(loginViewModelProvider.notifier).clearFailure();
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    ref.listen<LoginState>(loginViewModelProvider, (previous, next) {
      if (next.status == LoginStatus.success &&
          previous?.status != LoginStatus.success) {
        _handleSuccess(next);
      }
      if (next.status == LoginStatus.pendingApproval &&
          previous?.status != LoginStatus.pendingApproval) {
        context.go(RoutePaths.accountPending);
      }
      if (next.status == LoginStatus.registrationRequired &&
          previous?.status != LoginStatus.registrationRequired &&
          next.googleRegistrationDraft != null) {
        context.push(RoutePaths.register, extra: next.googleRegistrationDraft);
      }
    });

    final state = ref.watch(loginViewModelProvider);
    final isSubmitting = state.status == LoginStatus.submitting;
    final canSignInWithGoogle = widget.userRole == UserRole.nursery;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          context.go(RoutePaths.welcome);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: AppContentFrame(
            maxWidth: 480,
            padding: const EdgeInsets.all(24),
            child: ListView(
              children: <Widget>[
                AuthScreenHeading(title: localizations.loginTitle),
                const SizedBox(height: 32),
                AuthTextField(
                  controller: _emailController,
                  label: localizations.loginEmailLabel,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  controller: _passwordController,
                  label: localizations.loginPasswordLabel,
                  obscureText: true,
                  showObscureToggle: true,
                  showObscureLabel: localizations.authShowPasswordAction,
                  hideObscureLabel: localizations.authHidePasswordAction,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: isSubmitting
                        ? null
                        : () => context.push(RoutePaths.forgotPassword),
                    child: Text(localizations.loginForgotPasswordAction),
                  ),
                ),
                if ((state.status == LoginStatus.failure ||
                        state.status == LoginStatus.pendingApproval) &&
                    state.failure != null) ...<Widget>[
                  const SizedBox(height: 8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(
                        color: colorScheme.error.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.error_outline,
                            color: colorScheme.error,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              state.failure!.message,
                              style: TextStyle(color: colorScheme.onSurface),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                AuthPrimaryButton(
                  label: localizations.loginSubmitAction,
                  isLoading: isSubmitting,
                  onPressed: () {
                    ref
                        .read(loginViewModelProvider.notifier)
                        .submit(
                          email: _emailController.text.trim(),
                          password: _passwordController.text,
                        );
                  },
                ),
                if (canSignInWithGoogle) ...<Widget>[
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Divider(color: colorScheme.outlineVariant),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          localizations.loginOrDivider,
                          style: TextStyle(color: colorScheme.onSurfaceVariant),
                        ),
                      ),
                      Expanded(
                        child: Divider(color: colorScheme.outlineVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: isSubmitting
                          ? null
                          : () {
                              ref
                                  .read(loginViewModelProvider.notifier)
                                  .signInWithGoogle();
                            },
                      icon: const Icon(Icons.account_circle_outlined),
                      label: Text(localizations.loginGoogleAction),
                    ),
                  ),
                ],
                if (state.isBiometricButtonVisible) ...<Widget>[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: isSubmitting
                          ? null
                          : () {
                              ref
                                  .read(loginViewModelProvider.notifier)
                                  .signInWithBiometric();
                            },
                      icon: const Icon(Icons.fingerprint),
                      label: Text(localizations.loginBiometricAction),
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                const Center(child: LanguageToggle()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
