import 'package:flutter_riverpod/misc.dart';
import 'package:green_warrior_app/app/config/app_config.dart';
import 'package:green_warrior_app/core/biometrics/biometric_auth.dart';
import 'package:green_warrior_app/core/constants/environment_info.dart';
import 'package:green_warrior_app/core/network/access_token_holder.dart';
import 'package:green_warrior_app/core/network/api_client.dart';
import 'package:green_warrior_app/core/storage/secure_storage.dart';
import 'package:green_warrior_app/features/admin_accounts/data/repositories/default_admin_accounts_repository.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_accounts_dependencies.dart';
import 'package:green_warrior_app/features/auth/data/repositories/default_auth_repository.dart';
import 'package:green_warrior_app/features/auth/data/services/google_auth_service.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/auth_dependencies.dart';
import 'package:green_warrior_app/features/driver_jobs/data/repositories/default_driver_jobs_repository.dart';
import 'package:green_warrior_app/features/driver_jobs/presentation/view_models/driver_jobs_dependencies.dart';
import 'package:green_warrior_app/features/home/data/datasources/home_local_data_source.dart';
import 'package:green_warrior_app/features/home/data/repositories/default_home_repository.dart';
import 'package:green_warrior_app/features/home/presentation/view_models/home_dependencies.dart';
import 'package:green_warrior_app/features/stock_exchange/data/repositories/default_stock_exchange_repository.dart';
import 'package:green_warrior_app/features/stock_exchange/presentation/view_models/stock_exchange_dependencies.dart';

List<Override> appDependencyOverrides(AppConfig config) {
  return <Override>[
    appConfigProvider.overrideWithValue(config),
    environmentInfoProvider.overrideWithValue(config.environmentInfo),
    homeRepositoryProvider.overrideWith((ref) {
      return DefaultHomeRepository(
        localDataSource: EnvironmentHomeLocalDataSource(
          environmentInfo: ref.watch(environmentInfoProvider),
        ),
      );
    }),
    secureStorageProvider.overrideWith((ref) => FlutterSecureStorageService()),
    biometricAuthProvider.overrideWith((ref) => LocalAuthBiometricAuth()),
    googleAuthServiceProvider.overrideWith((ref) {
      final config = ref.watch(appConfigProvider).firebaseClientConfig;
      return FirebaseGoogleAuthService(config: config);
    }),
    apiClientProvider.overrideWith((ref) {
      final config = ref.watch(appConfigProvider);
      final tokenHolder = ref.watch(accessTokenHolderProvider);
      return ApiClient(
        baseUrl: config.apiBaseUrl,
        enableNetworkLogs: config.enableNetworkLogs,
        getAccessToken: () => tokenHolder.accessToken,
      );
    }),
    authRepositoryProvider.overrideWith((ref) {
      return DefaultAuthRepository(
        apiClient: ref.watch(apiClientProvider),
        secureStorage: ref.watch(secureStorageProvider),
        biometricAuth: ref.watch(biometricAuthProvider),
        accessTokenHolder: ref.watch(accessTokenHolderProvider),
        googleAuthService: ref.watch(googleAuthServiceProvider),
      );
    }),
    stockExchangeRepositoryProvider.overrideWith((ref) {
      return DefaultStockExchangeRepository(
        apiClient: ref.watch(apiClientProvider),
      );
    }),
    adminAccountsRepositoryProvider.overrideWith((ref) {
      return DefaultAdminAccountsRepository(
        apiClient: ref.watch(apiClientProvider),
      );
    }),
    driverJobsRepositoryProvider.overrideWith((ref) {
      return DefaultDriverJobsRepository(
        apiClient: ref.watch(apiClientProvider),
      );
    }),
  ];
}
