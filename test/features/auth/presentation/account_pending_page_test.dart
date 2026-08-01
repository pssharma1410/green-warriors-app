import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';
import 'package:green_warrior_app/app/router/route_paths.dart';
import 'package:green_warrior_app/features/auth/presentation/pages/account_pending_page.dart';
import 'package:green_warrior_app/features/auth/presentation/pages/welcome_page.dart';

void main() {
  testWidgets('back to sign in returns to the account-type selection page', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: RoutePaths.accountPending,
      routes: <RouteBase>[
        GoRoute(
          path: RoutePaths.accountPending,
          builder: (context, state) => const AccountPendingPage(),
        ),
        GoRoute(
          path: RoutePaths.welcome,
          builder: (context, state) => const WelcomePage(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Back to sign in'));
    await tester.pumpAndSettle();

    expect(find.text('I AM A…'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });
}
