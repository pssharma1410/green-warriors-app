import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';
import 'package:green_warrior_app/features/home/presentation/pages/home_page.dart';
import 'package:green_warrior_app/features/home/presentation/view_models/home_dependencies.dart';

import '../../../helpers/fake_home_repository.dart';

void main() {
  testWidgets('renders the localized home screen and environment', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          homeRepositoryProvider.overrideWithValue(
            const SuccessfulHomeRepository(environmentName: 'widget'),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomePage(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(find.text('A scalable Flutter foundation'), findsOneWidget);
    expect(find.textContaining('widget'), findsOneWidget);
  });
}
