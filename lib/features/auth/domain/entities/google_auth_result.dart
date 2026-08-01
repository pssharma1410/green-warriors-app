import 'package:green_warrior_app/features/auth/domain/entities/auth_session.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_registration_draft.dart';

sealed class GoogleAuthResult {
  const GoogleAuthResult();
}

final class GoogleAuthAuthenticated extends GoogleAuthResult {
  const GoogleAuthAuthenticated(this.session);

  final AuthSession session;
}

final class GoogleAuthPendingApproval extends GoogleAuthResult {
  const GoogleAuthPendingApproval({required this.message});

  final String message;
}

final class GoogleAuthRegistrationRequired extends GoogleAuthResult {
  const GoogleAuthRegistrationRequired(this.draft);

  final GoogleRegistrationDraft draft;
}
