import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:green_warrior_app/features/admin_accounts/presentation/state/admin_accounts_state.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/state/admin_stock_match_finder_state.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_accounts_dependencies.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_accounts_view_model.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_stock_match_finder_view_model.dart';

void main() {
  test(
    'AdminAccountsViewModel loads dashboard without loading full tabs',
    () async {
      final repository = _FakeAdminAccountsRepository();
      final container = ProviderContainer(
        overrides: [
          adminAccountsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(adminAccountsViewModelProvider.notifier).load();

      final state = container.read(adminAccountsViewModelProvider);
      expect(state.status, AdminAccountsStatus.ready);
      expect(state.dashboard?.priorityRequest?.plantName, 'Date palm');
      expect(state.requests, isEmpty);
      expect(repository.pendingNurseriesCalls, 0);
      expect(repository.plantInventoryCalls, 0);
      expect(repository.nurseriesCalls, 0);
      expect(repository.stockRequestsCalls, 0);
    },
  );

  test('stock request load failure does not block dashboard', () async {
    final container = ProviderContainer(
      overrides: [
        adminAccountsRepositoryProvider.overrideWithValue(
          _FakeAdminAccountsRepository(failStockRequests: true),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(adminAccountsViewModelProvider.notifier).load();

    final state = container.read(adminAccountsViewModelProvider);
    expect(state.status, AdminAccountsStatus.ready);
    expect(state.dashboard?.approvalCount, 1);
    expect(state.errorMessage, isNull);
  });

  test(
    'stock match finder loads all external inventory and clears stale filters',
    () async {
      final repository = _FakeAdminAccountsRepository(
        inventory: const <AdminPlantListing>[
          AdminPlantListing(
            id: 'listing-1',
            plantName: 'Bougainvillea',
            category: 'Ornamental Shrubs',
            availableQuantity: 240,
            nursery: AdminNurserySummary(
              id: 'supplier-1',
              nurseryName: 'Al Barsha Verdant Nursery',
            ),
          ),
          AdminPlantListing(
            id: 'matching-listing',
            plantName: 'Date palm',
            category: 'Palms',
            specification: 'Large',
            availableQuantity: 8,
            nursery: AdminNurserySummary(
              id: 'supplier-3',
              nurseryName: 'Palm Supplier Nursery',
            ),
          ),
          AdminPlantListing(
            id: 'own-listing',
            plantName: 'Date palm',
            category: 'Palms',
            availableQuantity: 5,
            nursery: AdminNurserySummary(
              id: 'nursery-1',
              nurseryName: 'Green Leaf Nursery',
            ),
          ),
          AdminPlantListing(
            id: 'out-of-stock-listing',
            plantName: 'Monstera',
            category: 'Indoor',
            availableQuantity: 0,
            nursery: AdminNurserySummary(
              id: 'supplier-2',
              nurseryName: 'Other Nursery',
            ),
          ),
        ],
      );
      final container = ProviderContainer(
        overrides: [
          adminAccountsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      final provider = adminStockMatchFinderViewModelProvider(
        'stock-request-1',
      );
      final notifier = container.read(provider.notifier);
      notifier.setSearchQuery('monstera');
      notifier.setNurseryFilter(const <String>{'missing-nursery'});

      await notifier.load();

      final state = container.read(provider);
      expect(state.status, AdminStockMatchFinderStatus.ready);
      expect(state.searchQuery, isEmpty);
      expect(state.selectedNurseryIds, isEmpty);
      expect(state.nurseries, hasLength(2));
      expect(state.listings, hasLength(2));
      expect(state.listings.map((listing) => listing.id), <String>[
        'matching-listing',
        'listing-1',
      ]);
      expect(state.listings.map((listing) => listing.plantName), <String>[
        'Date palm',
        'Bougainvillea',
      ]);
      expect(repository.plantInventoryCalls, 1);
      expect(repository.matchCandidatesCalls, 0);
      expect(repository.nurseriesCalls, 0);
    },
  );

  test(
    'stock match finder quantity cannot be edited when backend reports fully matched',
    () async {
      final repository = _FakeAdminAccountsRepository(
        stockRequest: const AdminStockRequest(
          id: 'stock-request-1',
          plantName: 'Date palm',
          category: 'Palms',
          quantity: 4,
          status: 'MATCHED',
          matchedQuantity: 4,
          requestingNursery: AdminNurserySummary(
            id: 'nursery-1',
            nurseryName: 'Green Leaf Nursery',
          ),
        ),
        inventory: const <AdminPlantListing>[
          AdminPlantListing(
            id: 'listing-1',
            plantName: 'Date palm',
            category: 'Palms',
            availableQuantity: 10,
            nursery: AdminNurserySummary(
              id: 'supplier-1',
              nurseryName: 'Supplier Nursery',
            ),
          ),
        ],
      );
      final container = ProviderContainer(
        overrides: [
          adminAccountsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      final provider = adminStockMatchFinderViewModelProvider(
        'stock-request-1',
      );
      final notifier = container.read(provider.notifier);

      await notifier.load();
      notifier.setQuantity('listing-1', 1);

      final state = container.read(provider);
      expect(state.selectedQuantities, isEmpty);
      expect(state.maxSelectableQuantityFor(state.listings.single), 0);
    },
  );

  test(
    'stock match finder quantity is capped by remaining request quantity',
    () async {
      final repository = _FakeAdminAccountsRepository(
        stockRequest: const AdminStockRequest(
          id: 'stock-request-1',
          plantName: 'Date palm',
          category: 'Palms',
          quantity: 4,
          status: 'NEW',
          matchedQuantity: 0,
          requestingNursery: AdminNurserySummary(
            id: 'nursery-1',
            nurseryName: 'Green Leaf Nursery',
          ),
        ),
        inventory: const <AdminPlantListing>[
          AdminPlantListing(
            id: 'listing-1',
            plantName: 'Date palm',
            category: 'Palms',
            availableQuantity: 10,
            nursery: AdminNurserySummary(
              id: 'supplier-1',
              nurseryName: 'Supplier Nursery',
            ),
          ),
        ],
      );
      final container = ProviderContainer(
        overrides: [
          adminAccountsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      final provider = adminStockMatchFinderViewModelProvider(
        'stock-request-1',
      );
      final notifier = container.read(provider.notifier);

      await notifier.load();
      notifier.setQuantity('listing-1', 5);

      final state = container.read(provider);
      expect(state.selectedQuantities['listing-1'], 4);
      expect(state.selectedTotal, 4);
    },
  );

  test(
    'stock match finder quantity is capped by partially matched remainder',
    () async {
      final repository = _FakeAdminAccountsRepository(
        stockRequest: const AdminStockRequest(
          id: 'stock-request-1',
          plantName: 'Date palm',
          category: 'Palms',
          quantity: 4,
          status: 'PARTIALLY_MATCHED',
          matchedQuantity: 1,
          requestingNursery: AdminNurserySummary(
            id: 'nursery-1',
            nurseryName: 'Green Leaf Nursery',
          ),
        ),
        inventory: const <AdminPlantListing>[
          AdminPlantListing(
            id: 'listing-1',
            plantName: 'Date palm',
            category: 'Palms',
            availableQuantity: 10,
            nursery: AdminNurserySummary(
              id: 'supplier-1',
              nurseryName: 'Supplier Nursery',
            ),
          ),
        ],
      );
      final container = ProviderContainer(
        overrides: [
          adminAccountsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      final provider = adminStockMatchFinderViewModelProvider(
        'stock-request-1',
      );
      final notifier = container.read(provider.notifier);

      await notifier.load();
      notifier.setQuantity('listing-1', 5);

      final state = container.read(provider);
      expect(state.selectedQuantities['listing-1'], 3);
      expect(state.selectedTotal, 3);
    },
  );

  test('stock match finder locks after a full match is saved', () async {
    final repository = _FakeAdminAccountsRepository(
      stockRequest: const AdminStockRequest(
        id: 'stock-request-1',
        plantName: 'Date palm',
        category: 'Palms',
        quantity: 4,
        status: 'NEW',
        matchedQuantity: 0,
        requestingNursery: AdminNurserySummary(
          id: 'nursery-1',
          nurseryName: 'Green Leaf Nursery',
        ),
      ),
      inventory: const <AdminPlantListing>[
        AdminPlantListing(
          id: 'listing-1',
          plantName: 'Date palm',
          category: 'Palms',
          availableQuantity: 10,
          nursery: AdminNurserySummary(
            id: 'supplier-1',
            nurseryName: 'Supplier Nursery',
          ),
        ),
      ],
      matchResponse: const <AdminStockRequestMatch>[
        AdminStockRequestMatch(
          id: 'match-1',
          listingId: 'listing-1',
          supplierNursery: AdminNurserySummary(
            id: 'supplier-1',
            nurseryName: 'Supplier Nursery',
          ),
          quantity: 4,
        ),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        adminAccountsRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    final provider = adminStockMatchFinderViewModelProvider('stock-request-1');
    final notifier = container.read(provider.notifier);

    await notifier.load();
    notifier.setQuantity('listing-1', 4);
    final saved = await notifier.submit();
    notifier.setQuantity('listing-1', 1);

    final state = container.read(provider);
    expect(saved, isTrue);
    expect(repository.matchCalls, 1);
    expect(state.request?.status, 'MATCHED');
    expect(state.request?.matchedQuantity, 4);
    expect(state.remainingQuantity, 0);
    expect(state.isFullyMatched, isTrue);
    expect(state.selectedQuantities, isEmpty);
  });
}

final class _FakeAdminAccountsRepository implements AdminAccountsRepository {
  _FakeAdminAccountsRepository({
    this.failStockRequests = false,
    this.inventory = const <AdminPlantListing>[],
    this.stockRequest = _stockRequest,
    this.matchResponse = const <AdminStockRequestMatch>[],
  });

  final bool failStockRequests;
  final List<AdminPlantListing> inventory;
  final AdminStockRequest stockRequest;
  final List<AdminStockRequestMatch> matchResponse;
  int pendingNurseriesCalls = 0;
  int plantInventoryCalls = 0;
  int matchCandidatesCalls = 0;
  int nurseriesCalls = 0;
  int stockRequestsCalls = 0;
  int matchCalls = 0;

  @override
  Future<AppResult<AdminDashboard>> loadDashboard() async {
    return const AppSuccess<AdminDashboard>(
      AdminDashboard(
        openRequestCount: 1,
        matchingRequestCount: 0,
        inTransitRequestCount: 0,
        completedTodayCount: 0,
        approvalCount: 1,
        pricesToSetCount: 0,
        verifiedNurseryCount: 1,
        totalNurseryCount: 1,
        recentlyUpdatedNurseryCount: 1,
        activeDriverCount: 0,
        priorityRequest: AdminStockRequest(
          id: 'stock-request-1',
          plantName: 'Date palm',
          category: 'Palms',
          quantity: 4,
          status: 'NEW',
          matchedQuantity: 0,
        ),
      ),
    );
  }

  @override
  Future<AppResult<NurseryAccountRequest>> approveNursery(String userId) async {
    return AppSuccess<NurseryAccountRequest>(_request);
  }

  @override
  Future<AppResult<List<NurseryAccountRequest>>> loadPendingNurseries() async {
    pendingNurseriesCalls += 1;
    return const AppSuccess<List<NurseryAccountRequest>>(
      <NurseryAccountRequest>[_request],
    );
  }

  @override
  Future<AppResult<List<AdminPlantListing>>> loadPlantInventory() async {
    plantInventoryCalls += 1;
    return AppSuccess<List<AdminPlantListing>>(inventory);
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
    stockRequestsCalls += 1;
    if (failStockRequests) {
      return const AppFailureResult<List<AdminStockRequest>>(
        NetworkFailure(message: 'Stock requests are unavailable.'),
      );
    }
    return const AppSuccess<List<AdminStockRequest>>(<AdminStockRequest>[
      AdminStockRequest(
        id: 'stock-request-1',
        plantName: 'Date palm',
        category: 'Palms',
        quantity: 4,
        status: 'NEW',
        matchedQuantity: 0,
      ),
    ]);
  }

  @override
  Future<AppResult<AdminStockRequest>> loadStockRequestDetail(
    String requestId,
  ) async {
    return AppSuccess<AdminStockRequest>(stockRequest);
  }

  @override
  Future<AppResult<List<AdminMatchCandidate>>> loadMatchCandidates(
    String requestId,
  ) async {
    matchCandidatesCalls += 1;
    return const AppSuccess<List<AdminMatchCandidate>>(<AdminMatchCandidate>[]);
  }

  @override
  Future<AppResult<List<AdminStockRequestMatch>>> matchStockRequest(
    String requestId,
    List<AdminStockMatchLine> matches,
  ) async {
    matchCalls += 1;
    return AppSuccess<List<AdminStockRequestMatch>>(matchResponse);
  }

  @override
  Future<AppResult<void>> dispatchStockRequest(String requestId) async {
    return const AppSuccess<void>(null);
  }

  @override
  Future<AppResult<List<AdminNurserySummary>>> loadNurseries() async {
    nurseriesCalls += 1;
    return const AppSuccess<List<AdminNurserySummary>>(<AdminNurserySummary>[
      AdminNurserySummary(id: 'nursery-1', nurseryName: 'Green Leaf Nursery'),
    ]);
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
  city: 'Dubai',
);

const _stockRequest = AdminStockRequest(
  id: 'stock-request-1',
  plantName: 'Date palm',
  category: 'Palms',
  quantity: 4,
  status: 'NEW',
  matchedQuantity: 0,
  requestingNursery: AdminNurserySummary(
    id: 'nursery-1',
    nurseryName: 'Green Leaf Nursery',
  ),
);
