final class PhoneCountry {
  const PhoneCountry({
    required this.isoCode,
    required this.name,
    required this.dialCode,
    required this.mobileNumberLength,
    required this.mobileNumberHint,
    this.mobilePrefixPattern,
  });

  final String isoCode;
  final String name;
  final String dialCode;
  final int mobileNumberLength;
  final String mobileNumberHint;
  final RegExp? mobilePrefixPattern;

  String get label => '$isoCode $dialCode';

  bool isValidMobileNumber(String value) {
    final number = _nationalDigits(value);
    if (number.length != mobileNumberLength) {
      return false;
    }
    final pattern = mobilePrefixPattern;
    return pattern == null || pattern.hasMatch(number);
  }

  String formatInternationalNumber(String value) {
    return '$dialCode${_nationalDigits(value)}';
  }

  String _nationalDigits(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    return digits.startsWith('0') ? digits.substring(1) : digits;
  }
}

abstract final class PhoneCountries {
  static final PhoneCountry unitedArabEmirates = PhoneCountry(
    isoCode: 'AE',
    name: 'United Arab Emirates',
    dialCode: '+971',
    mobileNumberLength: 9,
    mobileNumberHint: '50 123 4567',
    mobilePrefixPattern: RegExp(r'^5'),
  );

  static final List<PhoneCountry> supported = <PhoneCountry>[
    unitedArabEmirates,
    PhoneCountry(
      isoCode: 'IN',
      name: 'India',
      dialCode: '+91',
      mobileNumberLength: 10,
      mobileNumberHint: '98765 43210',
      mobilePrefixPattern: RegExp(r'^[6-9]'),
    ),
    PhoneCountry(
      isoCode: 'PK',
      name: 'Pakistan',
      dialCode: '+92',
      mobileNumberLength: 10,
      mobileNumberHint: '300 1234567',
      mobilePrefixPattern: RegExp(r'^3'),
    ),
    PhoneCountry(
      isoCode: 'SA',
      name: 'Saudi Arabia',
      dialCode: '+966',
      mobileNumberLength: 9,
      mobileNumberHint: '50 123 4567',
      mobilePrefixPattern: RegExp(r'^5'),
    ),
    const PhoneCountry(
      isoCode: 'QA',
      name: 'Qatar',
      dialCode: '+974',
      mobileNumberLength: 8,
      mobileNumberHint: '3312 3456',
    ),
    const PhoneCountry(
      isoCode: 'KW',
      name: 'Kuwait',
      dialCode: '+965',
      mobileNumberLength: 8,
      mobileNumberHint: '5123 4567',
    ),
    const PhoneCountry(
      isoCode: 'OM',
      name: 'Oman',
      dialCode: '+968',
      mobileNumberLength: 8,
      mobileNumberHint: '9212 3456',
    ),
    const PhoneCountry(
      isoCode: 'BH',
      name: 'Bahrain',
      dialCode: '+973',
      mobileNumberLength: 8,
      mobileNumberHint: '3600 1234',
    ),
    const PhoneCountry(
      isoCode: 'US',
      name: 'United States',
      dialCode: '+1',
      mobileNumberLength: 10,
      mobileNumberHint: '201 555 0123',
    ),
    const PhoneCountry(
      isoCode: 'GB',
      name: 'United Kingdom',
      dialCode: '+44',
      mobileNumberLength: 10,
      mobileNumberHint: '7400 123456',
    ),
  ];
}
