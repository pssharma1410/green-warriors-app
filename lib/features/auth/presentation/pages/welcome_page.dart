import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';
import 'package:green_warrior_app/app/router/route_paths.dart';
import 'package:green_warrior_app/app/theme/app_colors.dart';
import 'package:green_warrior_app/core/widgets/app_content_frame.dart';
import 'package:green_warrior_app/core/widgets/language_toggle.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_role.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/auth_screen_heading.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/role_card.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: AppContentFrame(
          maxWidth: 560,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  children: <Widget>[
                    AuthScreenHeading(title: localizations.welcomeTitle),
                    const SizedBox(height: 32),
                    Text(
                      localizations.welcomeRoleLabel.toUpperCase(),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        letterSpacing: 0.7,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    RoleCard(
                      iconColor: AppColors.seed,
                      title: localizations.roleNurseryTitle,
                      description: localizations.roleNurseryDescription,
                      onTap: () => context.push(
                        RoutePaths.login,
                        extra: UserRole.nursery,
                      ),
                    ),
                    const SizedBox(height: 12),
                    RoleCard(
                      iconColor: AppColors.success,
                      title: localizations.roleAdminTitle,
                      description: localizations.roleAdminDescription,
                      onTap: () =>
                          context.push(RoutePaths.login, extra: UserRole.admin),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.push(RoutePaths.register),
                child: Text(localizations.loginRegisterPrompt),
              ),
              const SizedBox(height: 12),
              const Center(child: LanguageToggle()),
            ],
          ),
        ),
      ),
    );
  }
}
