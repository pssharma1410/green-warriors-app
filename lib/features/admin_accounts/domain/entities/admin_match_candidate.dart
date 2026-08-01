class AdminMatchCandidate {
  const AdminMatchCandidate({
    required this.listingId,
    required this.nurseryId,
    required this.nurseryName,
    required this.plantName,
    required this.category,
    required this.availableQuantity,
    this.specification,
    this.wholesalePriceAed,
    this.photoUrl,
  });

  final String listingId;
  final String nurseryId;
  final String nurseryName;
  final String plantName;
  final String category;
  final String? specification;
  final int availableQuantity;
  final double? wholesalePriceAed;
  final String? photoUrl;
}
