import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';
import 'package:green_warrior_app/app/router/route_paths.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_session.dart';
import 'package:green_warrior_app/features/auth/domain/entities/nursery_registration.dart';
import 'package:green_warrior_app/features/auth/presentation/pages/account_pending_page.dart';
import 'package:green_warrior_app/features/auth/presentation/pages/register_page.dart';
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

Widget _wrapWithRouter({required List<Override> overrides}) {
  final router = GoRouter(
    initialLocation: RoutePaths.register,
    routes: <RouteBase>[
      GoRoute(
        path: RoutePaths.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: RoutePaths.accountPending,
        builder: (context, state) => const AccountPendingPage(),
      ),
    ],
  );

  return ProviderScope(
    overrides: overrides,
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
  );
}

Widget _wrapWithContainer({required ProviderContainer container}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const RegisterPage(),
    ),
  );
}

void main() {
  testWidgets('renders all registration fields', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const RegisterPage(),
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      ),
    );
    await tester.pump();

    expect(find.text('Nursery name'), findsOneWidget);
    expect(find.text('Contact phone'), findsOneWidget);
    expect(find.text('Address'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();

    expect(find.text('City'), findsOneWidget);
  });

  testWidgets('does not show a previous login error', (tester) async {
    final container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            loginResult: const AppFailureResult<AuthSession>(
              invalidCredentialsFailure,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(loginViewModelProvider.notifier)
        .submit(email: 'nursery@example.com', password: 'wrong-password');

    await tester.pumpWidget(_wrapWithContainer(container: container));
    await tester.pump();

    expect(find.text(invalidCredentialsFailure.message), findsNothing);
  });

  testWidgets(
    'successful submission shows the pending-approval panel, not a login redirect',
    (tester) async {
      await tester.pumpWidget(
        _wrapWithRouter(
          overrides: <Override>[
            authRepositoryProvider.overrideWithValue(
              FakeAuthRepository(
                registerResult: const AppSuccess<NurseryRegistration>(
                  testNurseryRegistration,
                ),
              ),
            ),
          ],
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).at(3), '050 123 4567');
      await tester.pump();

      final submitButtonFinder = find.byKey(
        const Key('registerSubmitButton'),
        skipOffstage: false,
      );
      await tester.ensureVisible(submitButtonFinder);
      await tester.pump();
      await tester.tap(submitButtonFinder);
      await tester.pump();
      await tester.pump();

      expect(find.text('Approval pending'), findsOneWidget);
    },
  );

  testWidgets('submits the selected country code with the contact phone', (
    tester,
  ) async {
    final fakeRepository = FakeAuthRepository(
      registerResult: const AppSuccess<NurseryRegistration>(
        testNurseryRegistration,
      ),
    );

    await tester.pumpWidget(
      _wrapWithRouter(
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      ),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextFormField).at(3), '050 123 4567');
    await tester.pump();

    final submitButtonFinder = find.byKey(
      const Key('registerSubmitButton'),
      skipOffstage: false,
    );
    await tester.ensureVisible(submitButtonFinder);
    await tester.pump();
    await tester.tap(submitButtonFinder);
    await tester.pump();

    expect(fakeRepository.lastRegistrationContactPhone, '+971501234567');
  });
}
