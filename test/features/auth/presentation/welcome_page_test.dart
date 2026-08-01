import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';
import 'package:green_warrior_app/app/localization/locale_provider.dart';
import 'package:green_warrior_app/app/router/route_paths.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_role.dart';
import 'package:green_warrior_app/features/auth/presentation/pages/welcome_page.dart';

void main() {
  testWidgets(
    'renders nursery and admin role cards and the request-account link',
    (tester) async {
      final router = GoRouter(
        initialLocation: RoutePaths.welcome,
        routes: <RouteBase>[
          GoRoute(
            path: RoutePaths.welcome,
            builder: (context, state) => const WelcomePage(),
          ),
          GoRoute(
            path: RoutePaths.login,
            builder: (context, state) => Scaffold(
              body: Text('Login screen for ${(state.extra! as UserRole).name}'),
            ),
          ),
          GoRoute(
            path: RoutePaths.register,
            builder: (context, state) =>
                const Scaffold(body: Text('Register screen')),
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
      await tester.pump();

      expect(find.text('Welcome'), findsOneWidget);
      expect(find.text('Nursery member'), findsOneWidget);
      expect(find.text('Driver'), findsNothing);
      expect(find.text('Admin team'), findsOneWidget);
      expect(find.text('New nursery? Request account'), findsOneWidget);
    },
  );

  testWidgets('tapping the nursery role card navigates to login', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: RoutePaths.welcome,
      routes: <RouteBase>[
        GoRoute(
          path: RoutePaths.welcome,
          builder: (context, state) => const WelcomePage(),
        ),
        GoRoute(
          path: RoutePaths.login,
          builder: (context, state) => Scaffold(
            body: Text('Login screen for ${(state.extra! as UserRole).name}'),
          ),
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
    await tester.pump();

    await tester.tap(find.text('Nursery member'));
    await tester.pumpAndSettle();

    expect(find.text('Login screen for nursery'), findsOneWidget);
  });

  testWidgets('tapping the Arabic toggle switches all visible text to Arabic', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: _LocaleAwareApp()));

    await tester.pump();

    expect(find.text('Welcome'), findsOneWidget);

    await tester.tap(find.text('العربية'));
    await tester.pump();

    expect(find.text('مرحبًا'), findsOneWidget);
    expect(find.text('عضو مشتل'), findsOneWidget);
    expect(find.text('Welcome'), findsNothing);
  });
}

/// Wires the real [localeProvider] so the toggle's tap handler actually
/// drives `MaterialApp.locale`, matching how `App` does it in production.
class _LocaleAwareApp extends ConsumerWidget {
  const _LocaleAwareApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return MaterialApp(
      locale: locale,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const WelcomePage(),
    );
  }
}
