import 'package:flutter/material.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';

/// Shown right after a successful password login, offering to enable
/// biometric sign-in for next time.
Future<bool> showBiometricOfferDialog(BuildContext context) async {
  final localizations = AppLocalizations.of(context);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(localizations.authBiometricOfferTitle),
        content: Text(localizations.authBiometricOfferMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localizations.authBiometricOfferDecline),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localizations.authBiometricOfferConfirm),
          ),
        ],
      );
    },
  );

  return confirmed ?? false;
}
