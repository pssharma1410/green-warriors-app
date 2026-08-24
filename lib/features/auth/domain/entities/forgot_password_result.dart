enum ForgotPasswordOutcome { resetLinkSent, googleSignInRequired }

class ForgotPasswordResult {
  const ForgotPasswordResult({required this.outcome, required this.message});

  final ForgotPasswordOutcome outcome;
  final String message;
}
