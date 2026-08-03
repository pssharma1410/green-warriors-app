import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_summary.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request_match.dart';

enum AdminStockMatchFinderStatus {
  initial,
  loading,
  ready,
  submitting,
  failure,
}

class AdminStockMatchFinderState {
  const AdminStockMatchFinderState({
    this.status = AdminStockMatchFinderStatus.initial,
    this.request,
    this.listings = const <AdminPlantListing>[],
    this.nurseries = const <AdminNurserySummary>[],
    this.selectedNurseryIds = const <String>{},
    this.selectedQuantities = const <String, int>{},
    this.matches = const <AdminStockRequestMatch>[],
    this.searchQuery = '',
    this.errorMessage,
  });

  final AdminStockMatchFinderStatus status;
  final AdminStockRequest? request;
  final List<AdminPlantListing> listings;
  final List<AdminNurserySummary> nurseries;
  final Set<String> selectedNurseryIds;
  final Map<String, int> selectedQuantities;
  final List<AdminStockRequestMatch> matches;
  final String searchQuery;
  final String? errorMessage;

  bool get isBusy =>
      status == AdminStockMatchFinderStatus.loading ||
      status == AdminStockMatchFinderStatus.submitting;

  int get selectedTotal =>
      selectedQuantities.values.fold<int>(0, (sum, value) => sum + value);

  int get remainingQuantity {
    final stockRequest = request;
    if (stockRequest == null) {
      return 0;
    }
    final remaining = stockRequest.quantity - stockRequest.matchedQuantity;
    return remaining < 0 ? 0 : remaining;
  }

  bool get isFullyMatched {
    final stockRequest = request;
    return stockRequest != null &&
        (stockRequest.status == 'MATCHED' || remainingQuantity == 0);
  }

  int maxSelectableQuantityFor(AdminPlantListing listing) {
    final stockRequest = request;
    if (stockRequest == null) {
      return listing.availableQuantity;
    }
    final existing = selectedQuantities[listing.id] ?? 0;
    final remainingForListing = remainingQuantity - (selectedTotal - existing);
    if (remainingForListing <= 0) {
      return 0;
    }
    return listing.availableQuantity < remainingForListing
        ? listing.availableQuantity
        : remainingForListing;
  }

  bool get hasNurseryFilter => selectedNurseryIds.isNotEmpty;

  List<AdminPlantListing> get filteredListings {
    final normalizedSearch = searchQuery.trim().toLowerCase();
    return listings.where((listing) {
      if (hasNurseryFilter &&
          !selectedNurseryIds.contains(listing.nursery?.id)) {
        return false;
      }
      if (normalizedSearch.isEmpty) {
        return true;
      }
      final searchableText = <String>[
        listing.plantName,
        listing.category,
        if (listing.specification != null) listing.specification!,
        if (listing.nursery?.nurseryName != null) listing.nursery!.nurseryName,
        if (listing.nursery?.city != null) listing.nursery!.city!,
      ].join(' ').toLowerCase();
      return searchableText.contains(normalizedSearch);
    }).toList();
  }

  List<AdminNurserySummary> get selectedNurseries {
    return nurseries
        .where((nursery) => selectedNurseryIds.contains(nursery.id))
        .toList();
  }

  AdminStockMatchFinderState copyWith({
    AdminStockMatchFinderStatus? status,
    AdminStockRequest? request,
    List<AdminPlantListing>? listings,
    List<AdminNurserySummary>? nurseries,
    Set<String>? selectedNurseryIds,
    Map<String, int>? selectedQuantities,
    List<AdminStockRequestMatch>? matches,
    String? searchQuery,
    String? errorMessage,
  }) {
    return AdminStockMatchFinderState(
      status: status ?? this.status,
      request: request ?? this.request,
      listings: listings ?? this.listings,
      nurseries: nurseries ?? this.nurseries,
      selectedNurseryIds: selectedNurseryIds ?? this.selectedNurseryIds,
      selectedQuantities: selectedQuantities ?? this.selectedQuantities,
      matches: matches ?? this.matches,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }
}
