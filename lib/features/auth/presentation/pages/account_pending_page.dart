import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';
import 'package:green_warrior_app/app/router/route_paths.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/core/widgets/app_content_frame.dart';
import 'package:green_warrior_app/core/widgets/app_empty_state.dart';

class AccountPendingPage extends StatelessWidget {
  const AccountPendingPage({super.key});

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
                  title: localizations.accountPendingTitle,
                  description: localizations.accountPendingMessage,
                  icon: Icons.pending_actions_outlined,
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () => context.go(RoutePaths.welcome),
                  icon: const Icon(Icons.arrow_back),
                  label: Text(localizations.accountPendingBackToLoginAction),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
