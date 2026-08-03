import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_summary.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_match_line.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request_match.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/state/admin_stock_match_finder_state.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_accounts_dependencies.dart';

final adminStockMatchFinderViewModelProvider = NotifierProvider.autoDispose
    .family<AdminStockMatchFinderViewModel, AdminStockMatchFinderState, String>(
      AdminStockMatchFinderViewModel.new,
    );

class AdminStockMatchFinderViewModel
    extends Notifier<AdminStockMatchFinderState> {
  AdminStockMatchFinderViewModel(this.requestId);

  final String requestId;

  @override
  AdminStockMatchFinderState build() => const AdminStockMatchFinderState();

  Future<void> load() async {
    state = state.copyWith(status: AdminStockMatchFinderStatus.loading);
    final repository = ref.read(adminAccountsRepositoryProvider);

    final requestResult = await repository.loadStockRequestDetail(requestId);
    if (requestResult is AppFailureResult<AdminStockRequest>) {
      state = state.copyWith(
        status: AdminStockMatchFinderStatus.failure,
        errorMessage: requestResult.failure.message,
      );
      return;
    }

    final request = (requestResult as AppSuccess<AdminStockRequest>).value;
    final inventoryResult = await repository.loadPlantInventory();
    if (inventoryResult is AppFailureResult<List<AdminPlantListing>>) {
      state = state.copyWith(
        status: AdminStockMatchFinderStatus.failure,
        request: request,
        errorMessage: inventoryResult.failure.message,
      );
      return;
    }

    final listings = _sortedEligibleSupplierListings(
      (inventoryResult as AppSuccess<List<AdminPlantListing>>).value,
      request,
    );

    state = state.copyWith(
      status: AdminStockMatchFinderStatus.ready,
      request: request,
      listings: listings,
      nurseries: _nurseriesFromListings(listings),
      selectedNurseryIds: const <String>{},
      selectedQuantities: const <String, int>{},
      searchQuery: '',
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setNurseryFilter(Set<String> nurseryIds) {
    final selectedQuantities = Map<String, int>.of(state.selectedQuantities);
    selectedQuantities.removeWhere((listingId, _) {
      final listing = state.listings
          .where((listing) => listing.id == listingId)
          .firstOrNull;
      if (listing == null || nurseryIds.isEmpty) {
        return false;
      }
      final nurseryId = listing.nursery?.id;
      return nurseryId == null || !nurseryIds.contains(nurseryId);
    });
    state = state.copyWith(
      selectedNurseryIds: Set<String>.unmodifiable(nurseryIds),
      selectedQuantities: selectedQuantities,
    );
  }

  void clearNurseryFilter() {
    state = state.copyWith(selectedNurseryIds: const <String>{});
  }

  void setQuantity(String listingId, int quantity) {
    if (state.isFullyMatched) {
      state = state.copyWith(
        errorMessage: 'This request is already fully matched.',
      );
      return;
    }
    final listing = state.listings
        .where((listing) => listing.id == listingId)
        .firstOrNull;
    if (listing == null) {
      return;
    }
    final upperBound = state.maxSelectableQuantityFor(listing);
    final normalized = quantity.clamp(0, upperBound).toInt();
    final next = Map<String, int>.of(state.selectedQuantities);
    if (normalized == 0) {
      next.remove(listingId);
    } else {
      next[listingId] = normalized;
    }
    state = state.copyWith(selectedQuantities: next);
  }

  Future<bool> submit() async {
    if (state.isFullyMatched) {
      state = state.copyWith(
        errorMessage: 'This request is already fully matched.',
      );
      return false;
    }
    final matches = state.selectedQuantities.entries
        .where((entry) => entry.value > 0)
        .map(
          (entry) =>
              AdminStockMatchLine(listingId: entry.key, quantity: entry.value),
        )
        .toList();
    if (matches.isEmpty) {
      state = state.copyWith(errorMessage: 'Select at least one stock match.');
      return false;
    }

    state = state.copyWith(status: AdminStockMatchFinderStatus.submitting);
    final result = await ref
        .read(adminAccountsRepositoryProvider)
        .matchStockRequest(requestId, matches);
    return result.when(
      success: (savedMatches) {
        final selectedQuantities = state.selectedQuantities;
        state = state.copyWith(
          status: AdminStockMatchFinderStatus.ready,
          request: _updatedRequestAfterMatch(savedMatches),
          listings: _listingsAfterMatching(selectedQuantities),
          matches: savedMatches,
          selectedQuantities: const <String, int>{},
        );
        return true;
      },
      failure: (failure) {
        state = state.copyWith(
          status: AdminStockMatchFinderStatus.ready,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  List<AdminPlantListing> _listingsAfterMatching(
    Map<String, int> selectedQuantities,
  ) {
    return state.listings
        .map((listing) {
          final matchedQuantity = selectedQuantities[listing.id] ?? 0;
          if (matchedQuantity == 0) {
            return listing;
          }
          final availableQuantity = listing.availableQuantity - matchedQuantity;
          return AdminPlantListing(
            id: listing.id,
            plantName: listing.plantName,
            category: listing.category,
            availableQuantity: availableQuantity < 0 ? 0 : availableQuantity,
            specification: listing.specification,
            wholesalePriceAed: listing.wholesalePriceAed,
            photoUrl: listing.photoUrl,
            photoUrls: listing.photoUrls,
            notes: listing.notes,
            approvalStatus: listing.approvalStatus,
            createdAt: listing.createdAt,
            updatedAt: listing.updatedAt,
            nursery: listing.nursery,
          );
        })
        .where((listing) => listing.availableQuantity > 0)
        .toList();
  }

  AdminStockRequest? _updatedRequestAfterMatch(
    List<AdminStockRequestMatch> savedMatches,
  ) {
    final request = state.request;
    if (request == null) {
      return null;
    }
    final matchedQuantity = savedMatches.fold<int>(
      0,
      (sum, match) => sum + match.quantity,
    );
    return request.copyWith(
      matchedQuantity: matchedQuantity,
      status: matchedQuantity >= request.quantity
          ? 'MATCHED'
          : 'PARTIALLY_MATCHED',
    );
  }

  List<AdminPlantListing> _sortedEligibleSupplierListings(
    List<AdminPlantListing> inventory,
    AdminStockRequest request,
  ) {
    final requestingNurseryId = request.requestingNursery?.id;
    final listings =
        inventory.where((listing) {
          if (listing.availableQuantity <= 0) {
            return false;
          }
          return requestingNurseryId == null ||
              listing.nursery?.id != requestingNurseryId;
        }).toList()..sort((left, right) {
          final leftScore = _matchScore(left, request);
          final rightScore = _matchScore(right, request);
          if (leftScore != rightScore) {
            return rightScore.compareTo(leftScore);
          }
          final leftPrice = left.wholesalePriceAed ?? double.maxFinite;
          final rightPrice = right.wholesalePriceAed ?? double.maxFinite;
          return leftPrice.compareTo(rightPrice);
        });
    return List<AdminPlantListing>.unmodifiable(listings);
  }

  int _matchScore(AdminPlantListing listing, AdminStockRequest request) {
    var score = 0;
    if (listing.plantName.toLowerCase() == request.plantName.toLowerCase()) {
      score += 10;
    }
    if (listing.category.toLowerCase() == request.category.toLowerCase()) {
      score += 3;
    }
    final listingSpecification = listing.specification;
    final requestSpecification = request.specification;
    if (listingSpecification != null &&
        requestSpecification != null &&
        listingSpecification.toLowerCase() ==
            requestSpecification.toLowerCase()) {
      score += 2;
    }
    return score;
  }

  List<AdminNurserySummary> _nurseriesFromListings(
    List<AdminPlantListing> listings,
  ) {
    final nurseriesById = <String, AdminNurserySummary>{};
    for (final listing in listings) {
      final nursery = listing.nursery;
      if (nursery != null) {
        nurseriesById.putIfAbsent(nursery.id, () => nursery);
      }
    }
    return List<AdminNurserySummary>.unmodifiable(nurseriesById.values);
  }
}
