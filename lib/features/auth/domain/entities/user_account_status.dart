enum UserAccountStatus {
  pendingApproval,
  active,
  disabled,
  unknown;

  static UserAccountStatus parse(String value) {
    return switch (value.toUpperCase()) {
      'PENDING_APPROVAL' => UserAccountStatus.pendingApproval,
      'ACTIVE' => UserAccountStatus.active,
      'DISABLED' => UserAccountStatus.disabled,
      _ => UserAccountStatus.unknown,
    };
  }
}
