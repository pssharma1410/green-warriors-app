import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/features/auth/domain/value_objects/phone_country.dart';

class CountryPhoneField extends StatelessWidget {
  const CountryPhoneField({
    required this.controller,
    required this.label,
    required this.selectedCountry,
    required this.onCountryChanged,
    required this.invalidMessage,
    this.textInputAction,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final PhoneCountry selectedCountry;
  final ValueChanged<PhoneCountry> onCountryChanged;
  final String invalidMessage;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 124,
              child: DropdownButtonFormField<PhoneCountry>(
                initialValue: selectedCountry,
                isExpanded: true,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                ),
                items: PhoneCountries.supported
                    .map(
                      (country) => DropdownMenuItem<PhoneCountry>(
                        value: country,
                        child: Text(country.label),
                      ),
                    )
                    .toList(growable: false),
                selectedItemBuilder: (context) {
                  return PhoneCountries.supported
                      .map(
                        (country) => Text(
                          country.dialCode,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )
                      .toList(growable: false);
                },
                onChanged: (country) {
                  if (country != null) {
                    onCountryChanged(country);
                  }
                },
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: TextFormField(
                controller: controller,
                keyboardType: TextInputType.phone,
                textInputAction: textInputAction,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9\s-]')),
                ],
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (!selectedCountry.isValidMobileNumber(text)) {
                    return invalidMessage;
                  }
                  return null;
                },
                decoration: InputDecoration(
                  hintText: selectedCountry.mobileNumberHint,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
