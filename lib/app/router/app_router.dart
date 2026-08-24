import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/auth/auth_status_provider.dart';
import 'package:green_warrior_app/app/router/route_names.dart';
import 'package:green_warrior_app/app/router/route_paths.dart';
import 'package:green_warrior_app/app/router/role_home_page.dart';
import 'package:green_warrior_app/app/router/splash_page.dart';
import 'package:green_warrior_app/core/navigation/app_route_observer.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/pages/admin_nursery_detail_page.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/pages/admin_plant_detail_page.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/pages/admin_stock_match_finder_page.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/pages/admin_stock_match_page.dart';
import 'package:green_warrior_app/features/auth/auth_feature.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authStatus = ref.watch(authStatusProvider);
  final routeObserver = ref.watch(appRouteObserverProvider);

  return GoRouter(
    initialLocation: RoutePaths.splash,
    observers: <NavigatorObserver>[routeObserver],
    routes: <RouteBase>[
      GoRoute(
        name: RouteNames.splash,
        path: RoutePaths.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        name: RouteNames.home,
        path: RoutePaths.home,
        builder: (context, state) => const RoleHomePage(),
      ),
      GoRoute(
        name: RouteNames.welcome,
        path: RoutePaths.welcome,
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        name: RouteNames.login,
        path: RoutePaths.login,
        builder: (context, state) {
          final extra = state.extra;
          return LoginPage(
            userRole: extra is UserRole ? extra : UserRole.unknown,
          );
        },
      ),
      GoRoute(
        name: RouteNames.forgotPassword,
        path: RoutePaths.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        name: RouteNames.resetPassword,
        path: RoutePaths.resetPassword,
        builder: (context, state) {
          return ResetPasswordPage(
            token: state.uri.queryParameters['token'] ?? '',
          );
        },
      ),
      GoRoute(
        name: RouteNames.register,
        path: RoutePaths.register,
        builder: (context, state) {
          final extra = state.extra;
          return RegisterPage(
            googleDraft: extra is GoogleRegistrationDraft ? extra : null,
          );
        },
      ),
      GoRoute(
        name: RouteNames.accountPending,
        path: RoutePaths.accountPending,
        builder: (context, state) => const AccountPendingPage(),
      ),
      GoRoute(
        name: RouteNames.accountApproved,
        path: RoutePaths.accountApproved,
        builder: (context, state) => const AccountApprovedPage(),
      ),
      GoRoute(
        name: RouteNames.adminPlantDetail,
        path: RoutePaths.adminPlantDetail,
        builder: (context, state) =>
            AdminPlantDetailPage(plantId: state.pathParameters['plantId']!),
      ),
      GoRoute(
        name: RouteNames.adminNurseryDetail,
        path: RoutePaths.adminNurseryDetail,
        builder: (context, state) => AdminNurseryDetailPage(
          nurseryId: state.pathParameters['nurseryId']!,
        ),
      ),
      GoRoute(
        name: RouteNames.adminStockMatch,
        path: RoutePaths.adminStockMatch,
        builder: (context, state) =>
            AdminStockMatchPage(requestId: state.pathParameters['requestId']!),
      ),
      GoRoute(
        name: RouteNames.adminStockMatchFinder,
        path: RoutePaths.adminStockMatchFinder,
        builder: (context, state) => AdminStockMatchFinderPage(
          requestId: state.pathParameters['requestId']!,
        ),
      ),
    ],
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isAuthRoute =
          location == RoutePaths.welcome ||
          location == RoutePaths.login ||
          location == RoutePaths.forgotPassword ||
          location == RoutePaths.resetPassword ||
          location == RoutePaths.register ||
          location == RoutePaths.accountPending;
      final isSplash = location == RoutePaths.splash;

      if (authStatus == AuthStatus.unknown) {
        return isSplash ? null : RoutePaths.splash;
      }
      if (authStatus == AuthStatus.unauthenticated) {
        return isAuthRoute ? null : RoutePaths.welcome;
      }
      // authenticated
      return (isAuthRoute || isSplash) ? RoutePaths.home : null;
    },
  );
});
