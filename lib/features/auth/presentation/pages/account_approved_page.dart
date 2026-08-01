import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';
import 'package:green_warrior_app/app/router/route_paths.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/core/widgets/app_content_frame.dart';
import 'package:green_warrior_app/core/widgets/app_empty_state.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_primary_button.dart';

class AccountApprovedPage extends StatelessWidget {
  const AccountApprovedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: AppContentFrame(
            maxWidth: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AppEmptyState(
                  title: localizations.accountApprovedTitle,
                  description: localizations.accountApprovedMessage,
                  icon: Icons.verified_outlined,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthPrimaryButton(
                  label: localizations.accountApprovedEnterDashboardAction,
                  onPressed: () => context.go(RoutePaths.home),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
