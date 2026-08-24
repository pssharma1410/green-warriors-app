import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';
import 'package:green_warrior_app/app/router/route_paths.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/core/widgets/app_content_frame.dart';
import 'package:green_warrior_app/core/widgets/app_empty_state.dart';
import 'package:green_warrior_app/features/auth/domain/entities/forgot_password_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_role.dart';
import 'package:green_warrior_app/features/auth/presentation/state/forgot_password_state.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/forgot_password_view_model.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_primary_button.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_screen_heading.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_text_field.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref.read(forgotPasswordViewModelProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final state = ref.watch(forgotPasswordViewModelProvider);
    final isSubmitting = state.status == ForgotPasswordStatus.submitting;

    return Scaffold(
      body: SafeArea(
        child: AppContentFrame(
          maxWidth: 480,
          padding: const EdgeInsets.all(24),
          child: ListView(
            children: <Widget>[
              AuthScreenHeading(title: localizations.forgotPasswordTitle),
              const SizedBox(height: AppSpacing.xl),
              if (state.status == ForgotPasswordStatus.success &&
                  state.result != null)
                _ForgotPasswordResultView(result: state.result!)
              else ...<Widget>[
                Text(
                  localizations.forgotPasswordMessage,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  controller: _emailController,
                  label: localizations.loginEmailLabel,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                ),
                if (state.status == ForgotPasswordStatus.failure &&
                    state.failure != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  _AuthMessagePanel(
                    message: state.failure!.message,
                    isError: true,
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AuthPrimaryButton(
                  label: localizations.forgotPasswordSubmitAction,
                  isLoading: isSubmitting,
                  onPressed: () {
                    ref
                        .read(forgotPasswordViewModelProvider.notifier)
                        .submit(email: _emailController.text.trim());
                  },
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

class _ForgotPasswordResultView extends StatelessWidget {
  const _ForgotPasswordResultView({required this.result});

  final ForgotPasswordResult result;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final isGoogleOnly =
        result.outcome == ForgotPasswordOutcome.googleSignInRequired;

    return Column(
      children: <Widget>[
        AppEmptyState(
          title: isGoogleOnly
              ? localizations.forgotPasswordGoogleTitle
              : localizations.forgotPasswordEmailSentTitle,
          description: isGoogleOnly
              ? localizations.forgotPasswordGoogleMessage
              : localizations.forgotPasswordEmailSentMessage,
          icon: isGoogleOnly
              ? Icons.account_circle_outlined
              : Icons.mark_email_read_outlined,
        ),
        const SizedBox(height: AppSpacing.md),
        if (isGoogleOnly)
          AuthPrimaryButton(
            label: localizations.loginGoogleAction,
            onPressed: () =>
                context.go(RoutePaths.login, extra: UserRole.nursery),
          )
        else
          OutlinedButton.icon(
            onPressed: () => context.go(RoutePaths.login),
            icon: const Icon(Icons.arrow_back),
            label: Text(localizations.forgotPasswordBackToLoginAction),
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
