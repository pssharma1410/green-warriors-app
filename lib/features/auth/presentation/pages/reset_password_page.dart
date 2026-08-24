import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';
import 'package:green_warrior_app/app/router/route_paths.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/core/widgets/app_content_frame.dart';
import 'package:green_warrior_app/core/widgets/app_empty_state.dart';
import 'package:green_warrior_app/features/auth/presentation/state/reset_password_state.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/reset_password_view_model.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_primary_button.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_screen_heading.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_text_field.dart';

class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({required this.token, super.key});

  final String token;

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref.read(resetPasswordViewModelProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final state = ref.watch(resetPasswordViewModelProvider);
    final isSubmitting = state.status == ResetPasswordStatus.submitting;
    final hasToken = widget.token.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: AppContentFrame(
          maxWidth: 480,
          padding: const EdgeInsets.all(24),
          child: ListView(
            children: <Widget>[
              if (state.status == ResetPasswordStatus.success)
                _ResetPasswordSuccess()
              else ...<Widget>[
                AuthScreenHeading(title: localizations.resetPasswordTitle),
                const SizedBox(height: AppSpacing.xl),
                if (!hasToken) ...<Widget>[
                  _AuthMessagePanel(
                    message: localizations.resetPasswordMissingTokenError,
                    isError: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                AuthTextField(
                  controller: _passwordController,
                  label: localizations.resetPasswordNewPasswordLabel,
                  obscureText: true,
                  showObscureToggle: true,
                  showObscureLabel: localizations.authShowPasswordAction,
                  hideObscureLabel: localizations.authHidePasswordAction,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  controller: _confirmPasswordController,
                  label: localizations.resetPasswordConfirmPasswordLabel,
                  obscureText: true,
                  showObscureToggle: true,
                  showObscureLabel: localizations.authShowPasswordAction,
                  hideObscureLabel: localizations.authHidePasswordAction,
                  textInputAction: TextInputAction.done,
                ),
                if (state.status == ResetPasswordStatus.failure &&
                    state.failure != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  _AuthMessagePanel(
                    message: state.failure!.message,
                    isError: true,
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AuthPrimaryButton(
                  label: localizations.resetPasswordSubmitAction,
                  isLoading: isSubmitting,
                  onPressed: hasToken
                      ? () {
                          ref
                              .read(resetPasswordViewModelProvider.notifier)
                              .submit(
                                token: widget.token,
                                newPassword: _passwordController.text,
                                confirmPassword:
                                    _confirmPasswordController.text,
                                passwordMismatchMessage:
                                    localizations.resetPasswordMismatchError,
                              );
                        }
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () => context.go(RoutePaths.login),
                  icon: const Icon(Icons.arrow_back),
                  label: Text(localizations.forgotPasswordBackToLoginAction),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ResetPasswordSuccess extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Column(
      children: <Widget>[
        AppEmptyState(
          title: localizations.resetPasswordSuccessTitle,
          description: localizations.resetPasswordSuccessMessage,
          icon: Icons.lock_reset_outlined,
        ),
        const SizedBox(height: AppSpacing.md),
        AuthPrimaryButton(
          label: localizations.resetPasswordBackToLoginAction,
          onPressed: () => context.go(RoutePaths.login),
        ),
      ],
    );
  }
}

class _AuthMessagePanel extends StatelessWidget {
  const _AuthMessagePanel({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = isError ? colorScheme.error : colorScheme.primary;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            Icon(
              isError ? Icons.error_outline : Icons.info_outline,
              color: color,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}
