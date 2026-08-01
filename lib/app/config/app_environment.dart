enum AppEnvironment {
  development('development'),
  staging('staging'),
  production('production');

  const AppEnvironment(this.value);

  final String value;

  static AppEnvironment parse(
    String value, {
    required AppEnvironment fallback,
  }) {
    for (final environment in AppEnvironment.values) {
      if (environment.value == value) {
        return environment;
      }
    }
    return fallback;
  }
}
