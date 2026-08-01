import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/features/auth/domain/value_objects/phone_country.dart';
import 'package:green_warrior_app/features/auth/presentation/widgets/country_phone_field.dart';

void main() {
  testWidgets('updates the number hint when the country changes', (
    tester,
  ) async {
    final controller = TextEditingController();
    PhoneCountry selectedCountry = PhoneCountries.unitedArabEmirates;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: CountryPhoneField(
                controller: controller,
                label: 'Contact phone',
                selectedCountry: selectedCountry,
                invalidMessage: 'Enter a valid phone number.',
                onCountryChanged: (country) {
                  setState(() => selectedCountry = country);
                },
              ),
            );
          },
        ),
      ),
    );
    addTearDown(controller.dispose);

    expect(find.text('50 123 4567'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<PhoneCountry>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('IN +91').last);
    await tester.pumpAndSettle();

    expect(find.text('98765 43210'), findsOneWidget);
  });
}
