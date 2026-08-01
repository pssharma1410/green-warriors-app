import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';
import 'package:green_warrior_app/core/navigation/app_route_observer.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_session.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_role.dart';
import 'package:green_warrior_app/features/auth/presentation/pages/login_page.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/auth_dependencies.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/login_view_model.dart';
import 'package:go_router/go_router.dart';

import '../../../helpers/fake_auth_repository.dart';

Widget _wrap(Widget child, {required List<Override> overrides}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  testWidgets(
    'renders email/password fields and hides biometric button when unavailable',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          const LoginPage(),
          overrides: <Override>[
            authRepositoryProvider.overrideWithValue(
              FakeAuthRepository(
                hasStoredSessionResult: const AppSuccess<bool>(false),
              ),
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign in with biometric'), findsNothing);
    },
  );

  testWidgets(
    'shows biometric button when a stored session and biometrics are available',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          const LoginPage(),
          overrides: <Override>[
            authRepositoryProvider.overrideWithValue(
              FakeAuthRepository(
                hasStoredSessionResult: const AppSuccess<bool>(true),
                biometricEnabledResult: const AppSuccess<bool>(true),
                biometricAvailableResult: const AppSuccess<bool>(true),
              ),
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Sign in with biometric'), findsOneWidget);
    },
  );

  testWidgets('shows Google sign-in only for nursery logins', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const LoginPage(userRole: UserRole.admin),
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      ),
    );
    await tester.pump();

    expect(find.text('Continue with Google'), findsNothing);

    await tester.pumpWidget(
      _wrap(
        const LoginPage(userRole: UserRole.nursery),
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      ),
    );
    await tester.pump();

    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('clears a login error after returning from another screen', (
    tester,
  ) async {
    final routeObserver = RouteObserver<ModalRoute<dynamic>>();
    final container = ProviderContainer(
      overrides: <Override>[
        appRouteObserverProvider.overrideWithValue(routeObserver),
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            loginResult: const AppFailureResult<AuthSession>(
              invalidCredentialsFailure,
            ),
          ),
        ),
      ],
    );
    final router = GoRouter(
      initialLocation: '/login',
      observers: <NavigatorObserver>[routeObserver],
      routes: <RouteBase>[
        GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
        GoRoute(
          path: '/other',
          builder: (context, state) => const Scaffold(body: Text('Other')),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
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

    await container
        .read(loginViewModelProvider.notifier)
        .submit(email: 'nursery@example.com', password: 'wrong-password');
    await tester.pump();
    expect(find.text(invalidCredentialsFailure.message), findsOneWidget);

    router.push('/other');
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();

    expect(find.text(invalidCredentialsFailure.message), findsNothing);
  });
}
