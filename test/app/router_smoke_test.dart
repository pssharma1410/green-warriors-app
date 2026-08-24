import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/app/app.dart';
import 'package:green_warrior_app/app/auth/auth_status_provider.dart';
import 'package:green_warrior_app/app/config/app_config.dart';
import 'package:green_warrior_app/app/config/app_environment.dart';
import 'package:green_warrior_app/core/constants/environment_info.dart';
import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_dashboard.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_match_candidate.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_detail.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_summary.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_match_line.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request_match.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/nursery_account_request.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/repositories/admin_accounts_repository.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_accounts_dependencies.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_session.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_user.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_account_status.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_role.dart';
import 'package:green_warrior_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/auth_dependencies.dart';
import 'package:green_warrior_app/features/driver_jobs/domain/entities/driver_job.dart';
import 'package:green_warrior_app/features/driver_jobs/domain/repositories/driver_jobs_repository.dart';
import 'package:green_warrior_app/features/driver_jobs/presentation/view_models/driver_jobs_dependencies.dart';
import 'package:green_warrior_app/features/home/data/datasources/home_local_data_source.dart';
import 'package:green_warrior_app/features/home/data/repositories/default_home_repository.dart';
import 'package:green_warrior_app/features/home/presentation/view_models/home_dependencies.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_listing.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/nursery_dashboard.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/paginated_page.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_request_suggestion.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/stock_request.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/repositories/stock_exchange_repository.dart';
import 'package:green_warrior_app/features/stock_exchange/presentation/view_models/stock_exchange_dependencies.dart';

import '../helpers/fake_auth_repository.dart';

/// A minimal, self-contained override list (deliberately not reusing
/// `appDependencyOverrides`, which also wires the real ApiClient/
/// SecureStorage/BiometricAuth providers via `authRepositoryProvider` —
/// duplicating that provider's override here would throw
/// "Tried to override a provider twice"). Home only needs its own
/// self-contained local repository; auth is swapped for a fake so these
/// tests never touch real platform channels.
List<Override> _testOverrides(
  AppConfig config, {
  required AuthRepository authRepository,
}) {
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
    authRepositoryProvider.overrideWithValue(authRepository),
    adminAccountsRepositoryProvider.overrideWithValue(
      _FakeAdminAccountsRepository(),
    ),
    stockExchangeRepositoryProvider.overrideWithValue(_FakeStockRepository()),
    driverJobsRepositoryProvider.overrideWithValue(_FakeDriverJobsRepository()),
  ];
}

void main() {
  final config = AppConfig(
    environment: AppEnvironment.development,
    apiBaseUrl: Uri.parse('https://api.dev.example.com'),
    enableNetworkLogs: false,
  );

  testWidgets('unauthenticated cold start redirects to welcome, not home', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: _testOverrides(
          config,
          authRepository: FakeAuthRepository(
            refreshResult: const AppFailureResult<AuthSession>(
              AuthenticationFailure(message: 'No stored session.'),
            ),
          ),
        ),
        child: const App(),
      ),
    );

    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.text('Welcome'), findsWidgets);
    expect(find.text('Home'), findsNothing);
  });

  testWidgets('authenticated status redirects away from login to home', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: _testOverrides(config, authRepository: FakeAuthRepository()),
        child: const App(),
      ),
    );

    await tester.pump();
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(App)),
    );
    container.read(authStatusProvider.notifier).markAuthenticated();

    await tester.pump();
    await tester.pump();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('admin users land on admin approval dashboard', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: _testOverrides(
          config,
          authRepository: FakeAuthRepository(
            currentUserResult: const AppSuccess<AuthUser>(_adminUser),
          ),
        ),
        child: const App(),
      ),
    );

    await tester.pump();
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(App)),
    );
    container.read(authStatusProvider.notifier).markAuthenticated();

    await tester.pumpAndSettle();

    expect(find.text('NEEDS OPERATOR ACTION'), findsOneWidget);
    expect(find.text('Review nursery access'), findsNothing);
    expect(find.text('Nursery sourcing'), findsNothing);
  });

  testWidgets('logout returns authenticated user to welcome', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: _testOverrides(config, authRepository: FakeAuthRepository()),
        child: const App(),
      ),
    );

    await tester.pump();
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(App)),
    );
    container.read(authStatusProvider.notifier).markAuthenticated();

    await tester.pump();
    await tester.pump();

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pump();
    await tester.ensureVisible(find.text('Log out'));
    await tester.pump();
    await tester.tap(find.text('Log out'));
    await tester.pump();
    expect(find.text('Log out?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
    await tester.pump();

    expect(find.text('Welcome'), findsWidgets);
  });
}

const _adminUser = AuthUser(
  id: 'admin-1',
  email: 'admin@gwd',
  role: UserRole.admin,
  status: UserAccountStatus.active,
  preferredLanguage: 'en',
);

final class _FakeAdminAccountsRepository implements AdminAccountsRepository {
  @override
  Future<AppResult<AdminDashboard>> loadDashboard() async {
    return const AppSuccess<AdminDashboard>(
      AdminDashboard(
        openRequestCount: 0,
        matchingRequestCount: 0,
        inTransitRequestCount: 0,
        completedTodayCount: 0,
        approvalCount: 1,
        pricesToSetCount: 0,
        verifiedNurseryCount: 0,
        totalNurseryCount: 0,
        recentlyUpdatedNurseryCount: 0,
        activeDriverCount: 0,
        priorityRequest: null,
      ),
    );
  }

  @override
  Future<AppResult<NurseryAccountRequest>> approveNursery(String userId) async {
    return AppSuccess<NurseryAccountRequest>(_request);
  }

  @override
  Future<AppResult<List<NurseryAccountRequest>>> loadPendingNurseries() async {
    return const AppSuccess<List<NurseryAccountRequest>>(
      <NurseryAccountRequest>[_request],
    );
  }

  @override
  Future<AppResult<List<AdminPlantListing>>> loadPlantInventory() async {
    return const AppSuccess<List<AdminPlantListing>>(<AdminPlantListing>[]);
  }

  @override
  Future<AppResult<AdminPlantListing>> loadPlantDetail(String plantId) async {
    return AppSuccess<AdminPlantListing>(
      AdminPlantListing(
        id: plantId,
        plantName: 'Date palm',
        category: 'Palms',
        availableQuantity: 4,
      ),
    );
  }

  @override
  Future<AppResult<AdminPlantListing>> approvePlantListing(
    String plantId,
  ) async {
    return loadPlantDetail(plantId);
  }

  @override
  Future<AppResult<AdminPlantListing>> rejectPlantListing(
    String plantId,
  ) async {
    return loadPlantDetail(plantId);
  }

  @override
  Future<AppResult<List<AdminStockRequest>>> loadStockRequests() async {
    return const AppSuccess<List<AdminStockRequest>>(<AdminStockRequest>[]);
  }

  @override
  Future<AppResult<AdminStockRequest>> loadStockRequestDetail(
    String requestId,
  ) async {
    return AppSuccess<AdminStockRequest>(
      AdminStockRequest(
        id: requestId,
        plantName: 'Date palm',
        category: 'Palms',
        quantity: 4,
        status: 'NEW',
        matchedQuantity: 0,
      ),
    );
  }

  @override
  Future<AppResult<List<AdminMatchCandidate>>> loadMatchCandidates(
    String requestId,
  ) async {
    return const AppSuccess<List<AdminMatchCandidate>>(<AdminMatchCandidate>[]);
  }

  @override
  Future<AppResult<List<AdminStockRequestMatch>>> matchStockRequest(
    String requestId,
    List<AdminStockMatchLine> matches,
  ) async {
    return const AppSuccess<List<AdminStockRequestMatch>>(
      <AdminStockRequestMatch>[],
    );
  }

  @override
  Future<AppResult<void>> dispatchStockRequest(String requestId) async {
    return const AppSuccess<void>(null);
  }

  @override
  Future<AppResult<List<AdminNurserySummary>>> loadNurseries() async {
    return const AppSuccess<List<AdminNurserySummary>>(<AdminNurserySummary>[]);
  }

  @override
  Future<AppResult<AdminNurseryDetail>> loadNurseryDetail(
    String nurseryId,
  ) async {
    return AppSuccess<AdminNurseryDetail>(
      AdminNurseryDetail(
        id: nurseryId,
        nurseryName: 'Green Leaf Nursery',
        inventory: const <AdminPlantListing>[],
      ),
    );
  }

  @override
  Future<AppResult<List<AdminPlantListing>>> loadNurseryInventory(
    String nurseryId,
  ) async {
    return const AppSuccess<List<AdminPlantListing>>(<AdminPlantListing>[]);
  }

  @override
  Future<AppResult<NurseryAccountRequest>> rejectNursery(String userId) async {
    return AppSuccess<NurseryAccountRequest>(_request);
  }
}

const _request = NurseryAccountRequest(
  userId: 'user-1',
  email: 'owner@example.com',
  status: 'PENDING_APPROVAL',
  nurseryName: 'Green Leaf Nursery',
);

final class _FakeStockRepository implements StockExchangeRepository {
  @override
  Future<AppResult<NurseryDashboard>> loadDashboard() async {
    return const AppSuccess<NurseryDashboard>(
      NurseryDashboard(
        nurseryName: 'Al Manara Nursery',
        openRequestCount: 0,
        inTransitRequestCount: 0,
        recentActivity: <NurseryDashboardActivity>[],
      ),
    );
  }

  @override
  Future<AppResult<PlantListing>> createInventoryListing({
    required String plantName,
    required PlantCategory category,
    required int availableQuantity,
    String? commonNameAr,
    String? specification,
    double? wholesalePriceAed,
    String? notes,
    List<String> photoPaths = const <String>[],
  }) async {
    return AppSuccess<PlantListing>(
      PlantListing(
        id: 'listing',
        plantName: plantName,
        commonNameAr: commonNameAr,
        category: category,
        availableQuantity: availableQuantity,
      ),
    );
  }

  @override
  Future<AppResult<PlantListing>> updateInventoryListing({
    required String listingId,
    required String plantName,
    required PlantCategory category,
    required int availableQuantity,
    String? commonNameAr,
    String? specification,
    double? wholesalePriceAed,
    String? notes,
    List<String> photoPaths = const <String>[],
  }) async {
    return AppSuccess<PlantListing>(
      PlantListing(
        id: listingId,
        plantName: plantName,
        commonNameAr: commonNameAr,
        category: category,
        availableQuantity: availableQuantity,
      ),
    );
  }

  @override
  Future<AppResult<StockRequest>> createStockRequest({
    required String plantName,
    required PlantCategory category,
    required int quantity,
    String? specification,
    DateTime? requiredBy,
    String? deliveryNote,
    String? notes,
    String? referencePhotoPath,
  }) async {
    return AppSuccess<StockRequest>(
      StockRequest(
        id: 'request',
        plantName: plantName,
        category: category,
        quantity: quantity,
        status: StockRequestStatus.newRequest,
        matchedQuantity: 0,
      ),
    );
  }

  @override
  Future<AppResult<PaginatedPage<PlantListing>>> loadInventory({
    required int page,
    required int size,
    String? search,
    Set<PlantCategory> categories = const <PlantCategory>{},
    bool availableOnly = true,
  }) async {
    return const AppSuccess<PaginatedPage<PlantListing>>(
      PaginatedPage<PlantListing>(
        items: <PlantListing>[],
        page: 0,
        size: 20,
        totalItems: 0,
        totalPages: 0,
        hasNext: false,
      ),
    );
  }

  @override
  Future<AppResult<PaginatedPage<PlantListing>>> loadMyInventory({
    required int page,
    required int size,
  }) async {
    return const AppSuccess<PaginatedPage<PlantListing>>(
      PaginatedPage<PlantListing>(
        items: <PlantListing>[],
        page: 0,
        size: 20,
        totalItems: 0,
        totalPages: 0,
        hasNext: false,
      ),
    );
  }

  @override
  Future<AppResult<List<StockRequest>>> loadRequests() async {
    return const AppSuccess<List<StockRequest>>(<StockRequest>[]);
  }

  @override
  Future<AppResult<List<PlantRequestSuggestion>>> loadStockRequestSuggestions({
    required String query,
    PlantCategory? category,
    int limit = 10,
  }) async {
    return const AppSuccess<List<PlantRequestSuggestion>>(
      <PlantRequestSuggestion>[],
    );
  }

  @override
  Future<AppResult<StockRequest>> loadRequestDetail(String requestId) async {
    return AppSuccess<StockRequest>(
      StockRequest(
        id: requestId,
        plantName: 'Date palm',
        category: PlantCategory.palms,
        quantity: 4,
        status: StockRequestStatus.newRequest,
        matchedQuantity: 0,
      ),
    );
  }

  @override
  Future<AppResult<StockRequest>> confirmReceived(String requestId) async {
    return loadRequestDetail(requestId);
  }

  @override
  Future<AppResult<StockRequest>> reportIssue({
    required String requestId,
    String? notes,
  }) async {
    return loadRequestDetail(requestId);
  }
}

final class _FakeDriverJobsRepository implements DriverJobsRepository {
  @override
  Future<AppResult<List<DriverJob>>> loadJobs() async {
    return AppSuccess<List<DriverJob>>(<DriverJob>[
      DriverJob(
        id: 'job-1',
        stockRequestId: 'request-1',
        jobCode: 'JOB-0312',
        status: DriverJobStatus.assigned,
        plantName: 'Date palm',
        category: 'Palms',
        quantity: 4,
        pickupNurseryName: 'Green Oasis Nursery',
        pickupCity: 'Al Quoz',
        dropNurseryName: 'Al Manara Nursery',
        dropCity: 'Dubai',
        updatedAt: DateTime(2026, 7, 26),
      ),
    ]);
  }

  @override
  Future<AppResult<DriverJob>> loadJob(String jobId) async {
    final jobs = await loadJobs();
    return jobs.when(
      success: (items) => AppSuccess<DriverJob>(items.first),
      failure: AppFailureResult<DriverJob>.new,
    );
  }

  @override
  Future<AppResult<DriverJob>> markPickedUp(String jobId) async {
    return loadJob(jobId);
  }

  @override
  Future<AppResult<DriverJob>> confirmDelivery({
    required String jobId,
    String? proofPhotoPath,
    String? receiverName,
    String? notes,
  }) async {
    return loadJob(jobId);
  }
}
