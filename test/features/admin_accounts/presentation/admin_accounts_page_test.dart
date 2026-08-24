import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/router/route_names.dart';
import 'package:green_warrior_app/app/router/route_paths.dart';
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
import 'package:green_warrior_app/features/admin_accounts/presentation/pages/admin_nursery_detail_page.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/pages/admin_accounts_page.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/pages/admin_plant_detail_page.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/pages/admin_stock_match_finder_page.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/pages/admin_stock_match_page.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_accounts_dependencies.dart';

void main() {
  testWidgets('switches to nurseries from bottom navigation', (tester) async {
    await _pumpAdminApp(tester);

    await tester.pumpAndSettle();

    expect(find.text('NEEDS OPERATOR ACTION'), findsOneWidget);
    expect(find.text('Review nursery access'), findsNothing);

    await tester.tap(find.text('Network'));
    await tester.pumpAndSettle();

    expect(find.text('NEEDS OPERATOR ACTION'), findsNothing);
    expect(
      find.text('Approved suppliers and nursery account approvals.'),
      findsOneWidget,
    );
    expect(find.text('Nurseries · 4'), findsOneWidget);
    expect(find.text('Pending · 1'), findsOneWidget);
    expect(find.text('Green Leaf Nursery'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Green Leaf Nursery'));
    await tester.pumpAndSettle();

    expect(find.text('Nursery details'), findsOneWidget);
    expect(find.text('Date palm'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('loads fresh data whenever an admin destination opens', (
    tester,
  ) async {
    final repository = _FakeAdminAccountsRepository();
    await _pumpAdminApp(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(repository.dashboardCalls, 1);

    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();
    expect(repository.stockRequestsCalls, 1);

    await tester.tap(find.text('Dispatch'));
    await tester.pumpAndSettle();
    expect(repository.dashboardCalls, 2);

    await tester.tap(find.text('Listings'));
    await tester.pumpAndSettle();
    expect(repository.plantInventoryCalls, 1);

    await tester.tap(find.text('Network'));
    await tester.pumpAndSettle();
    expect(repository.nurseriesCalls, 1);
    expect(repository.pendingNurseriesCalls, 1);

    await tester.tap(find.text('Overview'));
    await tester.pumpAndSettle();
    expect(repository.dashboardCalls, 3);

    await tester.tap(find.text('Listings'));
    await tester.pumpAndSettle();
    expect(repository.plantInventoryCalls, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back returns to overview before showing the app exit dialog', (
    tester,
  ) async {
    await _pumpAdminApp(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Listings'));
    await tester.pumpAndSettle();
    expect(find.text('Live · 4'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('NEEDS OPERATOR ACTION'), findsOneWidget);
    expect(find.text('Close app?'), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Close app?'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Close app?'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('requests pending card opens the requests tab', (tester) async {
    await _pumpAdminApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('Prices to set'), findsNothing);
    await tester.tap(find.text('Requests Pending'));
    await tester.pumpAndSettle();

    expect(find.text('Request queue'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('priority request opens the matching flow', (tester) async {
    await _pumpAdminApp(tester);

    await tester.pump();
    await tester.pump();

    expect(find.text('Network overview'), findsOneWidget);
    expect(find.text('New · unmatched'), findsOneWidget);
    expect(find.text('Monstera × 4 · Large'), findsOneWidget);

    await tester.tap(find.text('Monstera × 4 · Large'));
    await tester.pumpAndSettle();

    expect(find.text('REQ-…ST-1'), findsOneWidget);
    expect(find.text('WHAT THEY NEED'), findsOneWidget);
    expect(find.text('Find stock match'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('plant listing row opens plant detail screen', (tester) async {
    await _pumpAdminApp(tester);

    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Listings'));
    await tester.pump();

    await tester.tap(find.text('Date palm'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Plant details'), findsOneWidget);
    expect(find.text('Palms · Outdoor'), findsOneWidget);
    expect(find.text('Added'), findsOneWidget);
    expect(find.text('01/02/2026 13:30'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pending listing details provide approve and reject actions', (
    tester,
  ) async {
    final repository = _FakeAdminAccountsRepository();
    await _pumpAdminApp(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Listings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pending · 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pending bougainvillea'));
    await tester.pumpAndSettle();

    expect(find.text('Listing approval'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Reject'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Approve'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Approve'));
    await tester.pumpAndSettle();

    expect(repository.approveListingCalls, 1);
    expect(find.text('Plant details'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('approve request asks for confirmation first', (tester) async {
    final repository = _FakeAdminAccountsRepository();
    await _pumpAdminApp(tester, repository: repository);

    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Network'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pending · 1'));
    await tester.pumpAndSettle();

    final approveButton = find.widgetWithText(FilledButton, 'Approve').first;
    await tester.tap(approveButton);
    await tester.pump();

    expect(find.text('Approve nursery?'), findsOneWidget);
    expect(repository.approveCalls, 0);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pump();

    expect(find.text('Approve nursery?'), findsNothing);
    expect(repository.approveCalls, 0);

    await tester.tap(approveButton);
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Approve').last);
    await tester.pump();

    expect(repository.approveCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stock request row opens manual finder and submits matches', (
    tester,
  ) async {
    final repository = _FakeAdminAccountsRepository();
    await _pumpAdminApp(tester, repository: repository);

    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Requests'));
    await tester.pump();

    await tester.tap(find.text('Monstera × 4'));
    await tester.pumpAndSettle();

    expect(find.text('WHAT THEY NEED'), findsOneWidget);
    await tester.tap(find.text('Find stock match'));
    await tester.pumpAndSettle();

    expect(find.text('Match stock'), findsOneWidget);
    expect(find.text('CANDIDATE SOURCES · 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin stock request views show uploaded reference photos', (
    tester,
  ) async {
    final repository = _FakeAdminAccountsRepository(
      referencePhotoUrl: _referencePhotoUrl,
    );
    await _pumpAdminApp(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(
      find.byKey(
        const ValueKey<String>('admin-priority-request-photo-request-1'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('admin-request-queue-photo-request-1')),
      findsOneWidget,
    );

    await tester.tap(find.text('Monstera × 4'));
    await tester.pumpAndSettle();

    expect(find.text('REFERENCE PHOTO'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('admin-request-reference-photo')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('admin-reference-photo-image')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('stock match finder lists plants with quantity controls', (
    tester,
  ) async {
    final repository = _FakeAdminAccountsRepository();
    await _pumpStockMatchFinderApp(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('Match stock'), findsOneWidget);
    expect(find.text('CANDIDATE SOURCES · 3'), findsOneWidget);
    expect(
      find.text('Supplier Nursery · Dubai', skipOffstage: false),
      findsNothing,
    );
    expect(find.text('Supplier Nursery', skipOffstage: false), findsOneWidget);
    expect(find.byTooltip('Decrease', skipOffstage: false), findsWidgets);
    expect(find.byTooltip('Increase', skipOffstage: false), findsWidgets);

    TextField firstQuantityField() =>
        tester.widget<TextField>(find.byType(TextField).first);

    expect(firstQuantityField().controller?.text, '0');

    await tester.tap(find.byTooltip('Increase').first);
    await tester.pump();
    expect(firstQuantityField().controller?.text, '1');

    await tester.tap(find.byTooltip('Decrease').first);
    await tester.pump();
    expect(firstQuantityField().controller?.text, '0');

    await tester.enterText(find.byType(TextField).first, '5');
    await tester.pump();
    expect(firstQuantityField().controller?.text, '3');

    await tester.enterText(find.byType(TextField).first, '2');
    await tester.pump();
    expect(firstQuantityField().controller?.text, '2');

    await tester.tap(find.text('Confirm match & dispatch'));
    await tester.pumpAndSettle();

    expect(repository.matchCalls, 1);
    expect(repository.lastMatchQuantities, <int>[2]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stock match finder locks after completing the full request', (
    tester,
  ) async {
    final repository = _FakeAdminAccountsRepository();
    await _pumpStockMatchFinderApp(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '3');
    await tester.pump();
    await tester.tap(find.text('Confirm match & dispatch'));
    await tester.pumpAndSettle();

    expect(repository.matchCalls, 1);
    expect(repository.lastMatchQuantities, <int>[3]);
    expect(find.text('Fully matched'), findsOneWidget);
    expect(
      find.text(
        'This request is fully matched. No further matching changes are allowed.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

Future<GoRouter> _pumpAdminApp(
  WidgetTester tester, {
  _FakeAdminAccountsRepository? repository,
}) async {
  final router = GoRouter(
    initialLocation: RoutePaths.home,
    routes: <RouteBase>[
      GoRoute(
        path: RoutePaths.home,
        builder: (context, state) => const AdminAccountsPage(),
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
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        adminAccountsRepositoryProvider.overrideWithValue(
          repository ?? _FakeAdminAccountsRepository(),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  return router;
}

Future<void> _pumpStockMatchFinderApp(
  WidgetTester tester, {
  required _FakeAdminAccountsRepository repository,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        adminAccountsRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MaterialApp(
        home: AdminStockMatchFinderPage(requestId: 'request-1'),
      ),
    ),
  );
}

final class _FakeAdminAccountsRepository implements AdminAccountsRepository {
  _FakeAdminAccountsRepository({this.referencePhotoUrl});

  final String? referencePhotoUrl;

  int approveCalls = 0;
  int approveListingCalls = 0;
  int matchCalls = 0;
  int dashboardCalls = 0;
  int pendingNurseriesCalls = 0;
  int plantInventoryCalls = 0;
  int stockRequestsCalls = 0;
  int nurseriesCalls = 0;
  List<int> lastMatchQuantities = const <int>[];

  @override
  Future<AppResult<AdminDashboard>> loadDashboard() async {
    dashboardCalls += 1;
    return AppSuccess<AdminDashboard>(
      AdminDashboard(
        openRequestCount: 1,
        matchingRequestCount: 1,
        inTransitRequestCount: 0,
        completedTodayCount: 0,
        approvalCount: 1,
        pricesToSetCount: 1,
        verifiedNurseryCount: 1,
        totalNurseryCount: 1,
        recentlyUpdatedNurseryCount: 1,
        activeDriverCount: 0,
        priorityRequest: AdminStockRequest(
          id: 'request-1',
          plantName: 'Monstera',
          category: 'Indoor',
          specification: 'Large',
          quantity: 4,
          matchedQuantity: 0,
          status: 'NEW',
          referencePhotoUrl: referencePhotoUrl,
          requestingNursery: const AdminNurserySummary(
            id: 'nursery-1',
            nurseryName: 'Green Leaf Nursery',
            city: 'Dubai',
            contactPhone: '+971500000000',
          ),
        ),
      ),
    );
  }

  @override
  Future<AppResult<NurseryAccountRequest>> approveNursery(String userId) async {
    approveCalls += 1;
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
    return AppSuccess<List<AdminPlantListing>>(<AdminPlantListing>[
      _plant,
      _supplierPlant,
      _rarePlant,
      _farAwayPlant,
      _pendingPlant,
    ]);
  }

  @override
  Future<AppResult<AdminPlantListing>> loadPlantDetail(String plantId) async {
    return AppSuccess<AdminPlantListing>(
      plantId == _pendingPlant.id ? _pendingPlant : _plant,
    );
  }

  @override
  Future<AppResult<AdminPlantListing>> approvePlantListing(
    String plantId,
  ) async {
    approveListingCalls += 1;
    return AppSuccess<AdminPlantListing>(
      plantId == _pendingPlant.id ? _approvedPendingPlant : _plant,
    );
  }

  @override
  Future<AppResult<AdminPlantListing>> rejectPlantListing(
    String plantId,
  ) async {
    return AppSuccess<AdminPlantListing>(
      plantId == _pendingPlant.id ? _rejectedPendingPlant : _plant,
    );
  }

  @override
  Future<AppResult<List<AdminStockRequest>>> loadStockRequests() async {
    stockRequestsCalls += 1;
    return AppSuccess<List<AdminStockRequest>>(<AdminStockRequest>[
      AdminStockRequest(
        id: 'request-1',
        plantName: 'Monstera',
        category: 'Indoor',
        specification: 'Large',
        quantity: 4,
        matchedQuantity: 1,
        status: 'PARTIALLY_MATCHED',
        referencePhotoUrl: referencePhotoUrl,
        requestingNursery: const AdminNurserySummary(
          id: 'nursery-1',
          nurseryName: 'Green Leaf Nursery',
          city: 'Dubai',
          contactPhone: '+971500000000',
        ),
      ),
    ]);
  }

  @override
  Future<AppResult<AdminStockRequest>> loadStockRequestDetail(
    String requestId,
  ) async {
    final stockRequest = referencePhotoUrl == null
        ? _stockRequest
        : _stockRequest.copyWith(referencePhotoUrl: referencePhotoUrl);
    return AppSuccess<AdminStockRequest>(stockRequest);
  }

  @override
  Future<AppResult<List<AdminMatchCandidate>>> loadMatchCandidates(
    String requestId,
  ) async {
    return const AppSuccess<List<AdminMatchCandidate>>(<AdminMatchCandidate>[
      AdminMatchCandidate(
        listingId: 'listing-1',
        nurseryId: 'supplier-1',
        nurseryName: 'Supplier Nursery',
        plantName: 'Monstera',
        category: 'Indoor',
        specification: 'Large',
        availableQuantity: 3,
        wholesalePriceAed: 22,
      ),
    ]);
  }

  @override
  Future<AppResult<List<AdminStockRequestMatch>>> matchStockRequest(
    String requestId,
    List<AdminStockMatchLine> matches,
  ) async {
    matchCalls += 1;
    lastMatchQuantities = matches.map((match) => match.quantity).toList();
    return AppSuccess<List<AdminStockRequestMatch>>(<AdminStockRequestMatch>[
      AdminStockRequestMatch(
        id: 'match-1',
        listingId: 'listing-1',
        supplierNursery: const AdminNurserySummary(
          id: 'supplier-1',
          nurseryName: 'Supplier Nursery',
          city: 'Dubai',
        ),
        quantity: 1,
      ),
      ...matches.map(
        (match) => AdminStockRequestMatch(
          id: 'match-${match.listingId}',
          listingId: match.listingId,
          supplierNursery: const AdminNurserySummary(
            id: 'supplier-1',
            nurseryName: 'Supplier Nursery',
            city: 'Dubai',
          ),
          quantity: match.quantity,
        ),
      ),
    ]);
  }

  @override
  Future<AppResult<void>> dispatchStockRequest(String requestId) async {
    return const AppSuccess<void>(null);
  }

  @override
  Future<AppResult<List<AdminNurserySummary>>> loadNurseries() async {
    nurseriesCalls += 1;
    return const AppSuccess<List<AdminNurserySummary>>(<AdminNurserySummary>[
      AdminNurserySummary(
        id: 'nursery-1',
        nurseryName: 'Green Leaf Nursery',
        city: 'Dubai',
        contactPhone: '+971500000000',
      ),
      AdminNurserySummary(
        id: 'supplier-1',
        nurseryName: 'Supplier Nursery',
        city: 'Dubai',
      ),
      AdminNurserySummary(
        id: 'supplier-2',
        nurseryName: 'Rare Plants Nursery',
        city: 'Sharjah',
      ),
      AdminNurserySummary(
        id: 'supplier-3',
        nurseryName: 'Far Away Nursery',
        city: 'Abu Dhabi',
      ),
    ]);
  }

  @override
  Future<AppResult<AdminNurseryDetail>> loadNurseryDetail(
    String nurseryId,
  ) async {
    return AppSuccess<AdminNurseryDetail>(
      AdminNurseryDetail(
        id: 'nursery-1',
        nurseryName: 'Green Leaf Nursery',
        city: 'Dubai',
        contactPhone: '+971500000000',
        createdAt: _createdAt,
        updatedAt: _updatedAt,
        inventory: <AdminPlantListing>[_plant],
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
  id: 'request-1',
  plantName: 'Monstera',
  category: 'Indoor',
  specification: 'Large',
  quantity: 4,
  matchedQuantity: 1,
  status: 'PARTIALLY_MATCHED',
  referencePhotoUrl: null,
  requestingNursery: AdminNurserySummary(
    id: 'nursery-1',
    nurseryName: 'Green Leaf Nursery',
    city: 'Dubai',
    contactPhone: '+971500000000',
  ),
);

const _referencePhotoUrl = 'http://127.0.0.1:8080/api/v1/files/request.jpg';

final _createdAt = DateTime.utc(2026, 2, 1, 8);
final _updatedAt = DateTime.utc(2026, 2, 2, 10);

final _plant = AdminPlantListing(
  id: 'plant-1',
  plantName: 'Date palm',
  category: 'Palms',
  specification: 'Outdoor',
  availableQuantity: 7,
  wholesalePriceAed: 125,
  notes: 'Healthy young date palm.',
  createdAt: _createdAt,
  updatedAt: _updatedAt,
  nursery: AdminNurserySummary(
    id: 'nursery-1',
    nurseryName: 'Green Leaf Nursery',
    city: 'Dubai',
    contactPhone: '+971500000000',
  ),
);

const _supplierPlant = AdminPlantListing(
  id: 'supplier-plant-1',
  plantName: 'Monstera',
  category: 'Indoor',
  specification: 'Large',
  availableQuantity: 3,
  wholesalePriceAed: 22,
  nursery: AdminNurserySummary(
    id: 'supplier-1',
    nurseryName: 'Supplier Nursery',
    city: 'Dubai',
  ),
);

const _rarePlant = AdminPlantListing(
  id: 'supplier-plant-2',
  plantName: 'Monstera',
  category: 'Indoor',
  specification: 'Medium',
  availableQuantity: 2,
  wholesalePriceAed: 20,
  nursery: AdminNurserySummary(
    id: 'supplier-2',
    nurseryName: 'Rare Plants Nursery',
    city: 'Sharjah',
  ),
);

const _farAwayPlant = AdminPlantListing(
  id: 'supplier-plant-3',
  plantName: 'Monstera',
  category: 'Indoor',
  specification: 'Small',
  availableQuantity: 5,
  wholesalePriceAed: 18,
  nursery: AdminNurserySummary(
    id: 'supplier-3',
    nurseryName: 'Far Away Nursery',
    city: 'Abu Dhabi',
  ),
);

const _pendingPlant = AdminPlantListing(
  id: 'pending-plant',
  plantName: 'Pending bougainvillea',
  category: 'Ornamental Shrubs',
  specification: 'Outdoor',
  availableQuantity: 12,
  approvalStatus: 'PENDING_APPROVAL',
  nursery: AdminNurserySummary(
    id: 'nursery-1',
    nurseryName: 'Green Leaf Nursery',
    city: 'Dubai',
  ),
);

const _approvedPendingPlant = AdminPlantListing(
  id: 'pending-plant',
  plantName: 'Pending bougainvillea',
  category: 'Ornamental Shrubs',
  specification: 'Outdoor',
  availableQuantity: 12,
  approvalStatus: 'APPROVED',
  nursery: AdminNurserySummary(
    id: 'nursery-1',
    nurseryName: 'Green Leaf Nursery',
    city: 'Dubai',
  ),
);

const _rejectedPendingPlant = AdminPlantListing(
  id: 'pending-plant',
  plantName: 'Pending bougainvillea',
  category: 'Ornamental Shrubs',
  specification: 'Outdoor',
  availableQuantity: 12,
  approvalStatus: 'REJECTED',
  nursery: AdminNurserySummary(
    id: 'nursery-1',
    nurseryName: 'Green Leaf Nursery',
    city: 'Dubai',
  ),
);
