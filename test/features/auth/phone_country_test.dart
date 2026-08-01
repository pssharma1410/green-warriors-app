import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/features/auth/domain/value_objects/phone_country.dart';

void main() {
  group('PhoneCountry', () {
    test('uses the UAE as the default supported country', () {
      expect(PhoneCountries.supported.first.isoCode, 'AE');
      expect(PhoneCountries.unitedArabEmirates.dialCode, '+971');
      expect(PhoneCountries.unitedArabEmirates.mobileNumberHint, '50 123 4567');
    });

    test('validates and formats UAE mobile numbers', () {
      final country = PhoneCountries.unitedArabEmirates;

      expect(country.isValidMobileNumber('050 123 4567'), isTrue);
      expect(country.isValidMobileNumber('401234567'), isFalse);
      expect(
        country.formatInternationalNumber('050 123 4567'),
        '+971501234567',
      );
    });
  });
}
