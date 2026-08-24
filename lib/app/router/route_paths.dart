abstract final class RoutePaths {
  static const String splash = '/splash';
  static const String home = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String register = '/register';
  static const String accountPending = '/account-pending';
  static const String accountApproved = '/account-approved';
  static const String adminPlantDetail = '/admin/plants/:plantId';
  static const String adminNurseryDetail = '/admin/nurseries/:nurseryId';
  static const String adminStockMatch =
      '/admin/stock-requests/:requestId/match';
  static const String adminStockMatchFinder =
      '/admin/stock-requests/:requestId/match/find';
}
