enum UserRole {
  nursery,
  driver,
  admin,
  unknown;

  static UserRole parse(String value) {
    for (final role in UserRole.values) {
      if (role.name.toUpperCase() == value.toUpperCase()) {
        return role;
      }
    }
    return UserRole.unknown;
  }
}
