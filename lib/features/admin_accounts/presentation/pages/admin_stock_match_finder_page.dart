import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/app/theme/app_colors.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/core/widgets/app_error_state.dart';
import 'package:green_warrior_app/core/widgets/app_loading_state.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_summary.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/state/admin_stock_match_finder_state.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_stock_match_finder_view_model.dart';

const double _matchTextSm = 11;
const double _matchTextMd = 12.5;
const double _matchTextLg = 14;
const double _matchTextXl = 18;

class AdminStockMatchFinderPage extends ConsumerStatefulWidget {
  const AdminStockMatchFinderPage({required this.requestId, super.key});

  final String requestId;

  @override
  ConsumerState<AdminStockMatchFinderPage> createState() =>
      _AdminStockMatchFinderPageState();
}

class _AdminStockMatchFinderPageState
    extends ConsumerState<AdminStockMatchFinderPage> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref
          .read(
            adminStockMatchFinderViewModelProvider(widget.requestId).notifier,
          )
          .load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = adminStockMatchFinderViewModelProvider(widget.requestId);
    final state = ref.watch(provider);

    ref.listen(provider, (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    });

    final notifier = ref.read(provider.notifier);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: switch (state.status) {
        AdminStockMatchFinderStatus.initial ||
        AdminStockMatchFinderStatus.loading => const SafeArea(
          child: AppLoadingState(label: 'Loading candidate sources.'),
        ),
        AdminStockMatchFinderStatus.failure => SafeArea(
          child: AppErrorState(
            message: state.errorMessage ?? 'Could not load candidate sources.',
            retryLabel: 'Retry',
            onRetry: () => notifier.load(),
          ),
        ),
        AdminStockMatchFinderStatus.ready ||
        AdminStockMatchFinderStatus.submitting => _MatchStockScreen(
          state: state,
          onFilterChanged: notifier.setNurseryFilter,
          onQuantityChanged: notifier.setQuantity,
          onSubmit: () async {
            final saved = await notifier.submit();
            if (saved && context.mounted) {
              final isFullyMatched = ref.read(provider).isFullyMatched;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isFullyMatched
                        ? 'Stock fully matched.'
                        : 'Stock match saved.',
                  ),
                ),
              );
              if (isFullyMatched && Navigator.of(context).canPop()) {
                Navigator.of(context).pop(true);
              }
            }
          },
        ),
      },
    );
  }
}

class _MatchStockScreen extends StatelessWidget {
  const _MatchStockScreen({
    required this.state,
    required this.onFilterChanged,
    required this.onQuantityChanged,
    required this.onSubmit,
  });

  final AdminStockMatchFinderState state;
  final ValueChanged<Set<String>> onFilterChanged;
  final void Function(String listingId, int quantity) onQuantityChanged;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {
    final request = state.request;
    final listings = _prioritizeListings(state.filteredListings, request);
    final selectedListing = _selectedListing(
      listings,
      state.selectedQuantities,
    );
    final isFullyMatched = state.isFullyMatched;
    return Column(
      children: <Widget>[
        _MatchStockHeader(
          request: request,
          onFilter: () async {
            final selected = await _showNurseryFilterSheet(
              context: context,
              nurseries: state.nurseries,
              selectedNurseryIds: state.selectedNurseryIds,
            );
            if (selected != null) {
              onFilterChanged(selected);
            }
          },
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
            children: <Widget>[
              const _AdminOnlyWarning(),
              const SizedBox(height: 18),
              if (isFullyMatched)
                const _AlreadyMatchedNotice()
              else ...<Widget>[
                Text(
                  'CANDIDATE SOURCES · ${listings.length}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: _matchTextMd,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 12),
                if (listings.isEmpty)
                  const _EmptyInventory()
                else
                  ...listings.map(
                    (listing) => _CandidateSourceCard(
                      listing: listing,
                      request: request,
                      quantity: state.selectedQuantities[listing.id] ?? 0,
                      maxQuantity: state.maxSelectableQuantityFor(listing),
                      onQuantityChanged: (quantity) =>
                          onQuantityChanged(listing.id, quantity),
                    ),
                  ),
                const SizedBox(height: 12),
                _PriceNote(
                  request: request,
                  selectedListing: selectedListing ?? listings.firstOrNull,
                ),
              ],
            ],
          ),
        ),
        _SubmitBar(
          selectedTotal: state.selectedTotal,
          remainingQuantity: state.remainingQuantity,
          isFullyMatched: isFullyMatched,
          isBusy: state.isBusy,
          onSubmit: onSubmit,
        ),
      ],
    );
  }

  List<AdminPlantListing> _prioritizeListings(
    List<AdminPlantListing> listings,
    AdminStockRequest? request,
  ) {
    if (request == null) {
      return listings;
    }
    return List<AdminPlantListing>.of(listings)..sort((left, right) {
      final leftScore = _matchScore(left, request);
      final rightScore = _matchScore(right, request);
      if (leftScore != rightScore) {
        return rightScore.compareTo(leftScore);
      }
      final leftPrice = left.wholesalePriceAed ?? double.maxFinite;
      final rightPrice = right.wholesalePriceAed ?? double.maxFinite;
      return leftPrice.compareTo(rightPrice);
    });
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

  AdminPlantListing? _selectedListing(
    List<AdminPlantListing> listings,
    Map<String, int> selectedQuantities,
  ) {
    for (final listing in listings) {
      if ((selectedQuantities[listing.id] ?? 0) > 0) {
        return listing;
      }
    }
    return null;
  }
}

class _MatchStockHeader extends StatelessWidget {
  const _MatchStockHeader({required this.request, required this.onFilter});

  final AdminStockRequest? request;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final stockRequest = request;
    return Container(
      color: AppColors.operatorHeader,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 86,
          child: Row(
            children: <Widget>[
              const SizedBox(width: 16),
              IconButton(
                tooltip: 'Back',
                constraints: const BoxConstraints.tightFor(
                  width: 40,
                  height: 40,
                ),
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.chevron_left,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      stockRequest == null
                          ? 'Request'
                          : '${_shortRequestCode(stockRequest.id)} · ${stockRequest.plantName} × ${stockRequest.quantity}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: _matchTextSm,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Match stock',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: _matchTextXl,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Filter by nursery',
                constraints: const BoxConstraints.tightFor(
                  width: 40,
                  height: 40,
                ),
                padding: EdgeInsets.zero,
                onPressed: onFilter,
                icon: const Icon(
                  Icons.filter_alt_outlined,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlreadyMatchedNotice extends StatelessWidget {
  const _AlreadyMatchedNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        border: Border.all(color: AppColors.success, width: 1.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'This request is fully matched. No further matching changes are allowed.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.authPrimary,
          fontSize: _matchTextMd,
          fontWeight: FontWeight.w800,
          height: 1.3,
        ),
      ),
    );
  }
}

class _AdminOnlyWarning extends StatelessWidget {
  const _AdminOnlyWarning();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        border: Border.all(color: AppColors.operatorAction, width: 1.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Admin-only view — these names are never revealed to the requesting nursery.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.authPrimary,
          fontSize: _matchTextMd,
          fontWeight: FontWeight.w800,
          height: 1.2,
        ),
      ),
    );
  }
}

class _CandidateSourceCard extends StatelessWidget {
  const _CandidateSourceCard({
    required this.listing,
    required this.request,
    required this.quantity,
    required this.maxQuantity,
    required this.onQuantityChanged,
  });

  final AdminPlantListing listing;
  final AdminStockRequest? request;
  final int quantity;
  final int maxQuantity;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    final selected = quantity > 0;
    final nursery = listing.nursery;
    final price = listing.wholesalePriceAed;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: selected ? AppColors.authPrimary : AppColors.outlineWarm,
          width: selected ? 2 : 1.4,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      nursery?.nurseryName ?? 'Source nursery',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.authPrimary,
                        fontSize: _matchTextLg,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _sourceLocation(nursery),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: _matchTextMd,
                        fontWeight: FontWeight.w600,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SupplyPill(
                      label:
                          listing.availableQuantity >=
                              (request?.quantity ?? listing.availableQuantity)
                          ? 'In good supply'
                          : 'Available',
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  const Text(
                    'wholesale',
                    style: TextStyle(
                      color: Color(0xFF9D958B),
                      fontSize: _matchTextSm,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    price == null ? 'AED —' : 'AED ${price.round()}',
                    style: const TextStyle(
                      color: AppColors.authPrimary,
                      fontSize: _matchTextLg,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (selected)
                    const Icon(
                      Icons.check,
                      color: AppColors.authPrimary,
                      size: 18,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${listing.availableQuantity} available',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: _matchTextSm,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _EditableQuantityStepper(
                quantity: quantity,
                maxQuantity: maxQuantity,
                onChanged: onQuantityChanged,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditableQuantityStepper extends StatefulWidget {
  const _EditableQuantityStepper({
    required this.quantity,
    required this.maxQuantity,
    required this.onChanged,
  });

  final int quantity;
  final int maxQuantity;
  final ValueChanged<int> onChanged;

  @override
  State<_EditableQuantityStepper> createState() =>
      _EditableQuantityStepperState();
}

class _EditableQuantityStepperState extends State<_EditableQuantityStepper> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.quantity.toString());
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant _EditableQuantityStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quantity != oldWidget.quantity &&
        !_focusNode.hasFocus &&
        _controller.text != widget.quantity.toString()) {
      _controller.text = widget.quantity.toString();
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus && _controller.text.trim().isEmpty) {
      _setQuantity(0);
    }
  }

  void _setQuantity(int value) {
    final upperBound = widget.maxQuantity < 0 ? 0 : widget.maxQuantity;
    final normalized = value.clamp(0, upperBound).toInt();
    final nextText = normalized.toString();
    if (_controller.text != nextText) {
      _controller.text = nextText;
      _controller.selection = TextSelection.collapsed(offset: nextText.length);
    }
    widget.onChanged(normalized);
  }

  void _handleTextChanged(String value) {
    if (value.trim().isEmpty) {
      return;
    }
    final parsed = int.tryParse(value);
    if (parsed != null) {
      _setQuantity(parsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.outlineWarm, width: 1.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            tooltip: 'Decrease',
            constraints: const BoxConstraints.tightFor(width: 32, height: 34),
            padding: EdgeInsets.zero,
            onPressed: widget.quantity == 0
                ? null
                : () => _setQuantity(widget.quantity - 1),
            icon: const Icon(Icons.remove, size: 16),
          ),
          SizedBox(
            width: 36,
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.authPrimary,
                fontSize: _matchTextMd,
                fontWeight: FontWeight.w900,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: _handleTextChanged,
              onSubmitted: (value) => _setQuantity(int.tryParse(value) ?? 0),
            ),
          ),
          IconButton(
            tooltip: 'Increase',
            constraints: const BoxConstraints.tightFor(width: 32, height: 34),
            padding: EdgeInsets.zero,
            onPressed: widget.quantity >= widget.maxQuantity
                ? null
                : () => _setQuantity(widget.quantity + 1),
            icon: const Icon(Icons.add, size: 16),
          ),
        ],
      ),
    );
  }
}

class _SupplyPill extends StatelessWidget {
  const _SupplyPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.authPrimary,
          fontSize: _matchTextSm,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}

class _PriceNote extends StatelessWidget {
  const _PriceNote({required this.request, required this.selectedListing});

  final AdminStockRequest? request;
  final AdminPlantListing? selectedListing;

  @override
  Widget build(BuildContext context) {
    final nurseryName = request?.requestingNursery?.nurseryName ?? 'requester';
    final price = selectedListing?.wholesalePriceAed;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text.rich(
        TextSpan(
          children: <InlineSpan>[
            TextSpan(text: 'Buyer-facing price to $nurseryName: '),
            TextSpan(
              text: price == null ? 'AED —' : 'AED ${price.round()}',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            const TextSpan(
              text:
                  '\n(network price — identical regardless of which source is chosen).',
            ),
          ],
        ),
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: _matchTextMd,
          fontWeight: FontWeight.w600,
          height: 1.35,
        ),
      ),
    );
  }
}

class _SubmitBar extends StatelessWidget {
  const _SubmitBar({
    required this.selectedTotal,
    required this.remainingQuantity,
    required this.isFullyMatched,
    required this.isBusy,
    required this.onSubmit,
  });

  final int selectedTotal;
  final int remainingQuantity;
  final bool isFullyMatched;
  final bool isBusy;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.outlineWarm)),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton.icon(
            onPressed: isBusy || isFullyMatched || selectedTotal == 0
                ? null
                : onSubmit,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.operatorAction,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.operatorAction.withValues(
                alpha: 0.45,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: _matchTextLg,
                fontWeight: FontWeight.w900,
              ),
            ),
            icon: isBusy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check, size: 18),
            label: Text(
              isFullyMatched ? 'Fully matched' : 'Confirm match & dispatch',
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyInventory extends StatelessWidget {
  const _EmptyInventory();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        border: Border.all(color: AppColors.outlineWarm),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Text(
        'No nurseries match the current filter.',
        style: TextStyle(color: AppColors.textMuted),
      ),
    );
  }
}

Future<Set<String>?> _showNurseryFilterSheet({
  required BuildContext context,
  required List<AdminNurserySummary> nurseries,
  required Set<String> selectedNurseryIds,
}) {
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    showDragHandle: true,
    builder: (context) {
      var draftIds = Set<String>.of(selectedNurseryIds);
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return SafeArea(
            child: FractionallySizedBox(
              heightFactor: 0.72,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Filter by nursery',
                      style: TextStyle(
                        fontSize: _matchTextLg,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (nurseries.isEmpty)
                      const Expanded(
                        child: Center(child: Text('No nurseries available.')),
                      )
                    else
                      Expanded(
                        child: ListView(
                          children: nurseries
                              .map(
                                (nursery) => CheckboxListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: draftIds.contains(nursery.id),
                                  title: Text(nursery.nurseryName),
                                  subtitle: Text(
                                    [nursery.city, nursery.contactPhone]
                                        .whereType<String>()
                                        .where((value) => value.isNotEmpty)
                                        .join(' · '),
                                  ),
                                  onChanged: (checked) {
                                    setSheetState(() {
                                      draftIds = Set<String>.of(draftIds);
                                      if (checked ?? false) {
                                        draftIds.add(nursery.id);
                                      } else {
                                        draftIds.remove(nursery.id);
                                      }
                                    });
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: <Widget>[
                        TextButton(
                          onPressed: () =>
                              Navigator.of(context).pop(const <String>{}),
                          child: const Text('Clear'),
                        ),
                        const Spacer(),
                        FilledButton(
                          onPressed: () => Navigator.of(
                            context,
                          ).pop(Set<String>.unmodifiable(draftIds)),
                          child: const Text('Apply'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

String _shortRequestCode(String id) {
  if (id.length <= 4) {
    return 'REQ-${id.toUpperCase()}';
  }
  return 'REQ-…${id.substring(id.length - 4).toUpperCase()}';
}

String _sourceLocation(AdminNurserySummary? nursery) {
  final city = nursery?.city;
  if (city == null || city.isEmpty) {
    return 'Network source';
  }
  return city;
}
