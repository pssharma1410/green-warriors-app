import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/app/localization/locale_provider.dart';

class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final colorScheme = Theme.of(context).colorScheme;

    TextStyle styleFor(bool selected) {
      return TextStyle(
        color: selected ? colorScheme.onSurface : colorScheme.outline,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      );
    }

    return Semantics(
      label: 'Language',
      child: SegmentedButton<Locale>(
        showSelectedIcon: false,
        segments: <ButtonSegment<Locale>>[
          ButtonSegment<Locale>(
            value: const Locale('en'),
            label: Text(
              'English',
              style: styleFor(locale.languageCode == 'en'),
            ),
          ),
          ButtonSegment<Locale>(
            value: const Locale('ar'),
            label: Text(
              'العربية',
              style: styleFor(locale.languageCode == 'ar'),
            ),
          ),
        ],
        selected: <Locale>{Locale(locale.languageCode)},
        onSelectionChanged: (selected) {
          ref.read(localeProvider.notifier).setLocale(selected.first);
        },
      ),
    );
  }
}
