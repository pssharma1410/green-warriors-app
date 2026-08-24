import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/router/route_names.dart';
import 'package:green_warrior_app/app/theme/app_colors.dart';
import 'package:green_warrior_app/core/widgets/app_error_state.dart';
import 'package:green_warrior_app/core/widgets/app_loading_state.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/state/admin_stock_match_state.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_stock_match_view_model.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/widgets/admin_detail_widgets.dart';

const double _operatorDetailTextSm = 11;
const double _operatorDetailTextMd = 12.5;
const double _operatorDetailTextLg = 14;
const double _operatorDetailTextXl = 18;

class AdminStockMatchPage extends ConsumerStatefulWidget {
  const AdminStockMatchPage({required this.requestId, super.key});

  final String requestId;

  @override
  ConsumerState<AdminStockMatchPage> createState() =>
      _AdminStockMatchPageState();
}

class _AdminStockMatchPageState extends ConsumerState<AdminStockMatchPage> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref
          .read(adminStockMatchViewModelProvider(widget.requestId).notifier)
          .load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = adminStockMatchViewModelProvider(widget.requestId);
    final state = ref.watch(provider);

    ref.listen(provider, (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: switch (state.status) {
        AdminStockMatchStatus.initial || AdminStockMatchStatus.loading =>
          const SafeArea(child: AppLoadingState(label: 'Loading request.')),
        AdminStockMatchStatus.failure => SafeArea(
          child: AppErrorState(
            message: state.errorMessage ?? 'Could not load request.',
            retryLabel: 'Retry',
            onRetry: () => ref.read(provider.notifier).load(),
          ),
        ),
        AdminStockMatchStatus.ready ||
        AdminStockMatchStatus.submitting => _RequestDetailBody(
          state: state,
          onRetry: () => ref.read(provider.notifier).load(),
          onFindMatch: () async {
            final matched = await context.pushNamed<bool>(
              RouteNames.adminStockMatchFinder,
              pathParameters: <String, String>{'requestId': widget.requestId},
            );
            if (matched == true && context.mounted) {
              await ref.read(provider.notifier).load();
            }
          },
        ),
      },
    );
  }
}

class _RequestDetailBody extends StatelessWidget {
  const _RequestDetailBody({
    required this.state,
    required this.onRetry,
    required this.onFindMatch,
  });

  final AdminStockMatchState state;
  final VoidCallback onRetry;
  final Future<void> Function() onFindMatch;

  @override
  Widget build(BuildContext context) {
    final request = state.request;
    if (request == null) {
      return SafeArea(
        child: AppErrorState(
          message: 'Stock request is unavailable.',
          retryLabel: 'Retry',
          onRetry: onRetry,
        ),
      );
    }
    final isFullyMatched = _isFullyMatched(request);
    return Column(
      children: <Widget>[
        _OperatorRequestHeader(request: request),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 18),
            children: <Widget>[
              _RequestingNurseryCard(request: request),
              const SizedBox(height: 14),
              if (_hasReferencePhoto(request)) ...<Widget>[
                _ReferencePhotoCard(request: request),
                const SizedBox(height: 14),
              ],
              _RequestNeedCard(request: request),
              const SizedBox(height: 14),
              _MatchProgressCard(request: request),
              const SizedBox(height: 14),
              const _AnonymityNote(),
            ],
          ),
        ),
        isFullyMatched
            ? const _MatchedBar()
            : _FindMatchBar(onFindMatch: onFindMatch),
      ],
    );
  }
}

class _OperatorRequestHeader extends StatelessWidget {
  const _OperatorRequestHeader({required this.request});

  final AdminStockRequest request;

  @override
  Widget build(BuildContext context) {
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
                      '${_statusLabel(request.status)} · ${_matchProgressLabel(request)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: _operatorDetailTextMd,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _shortRequestCode(request.id),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: _operatorDetailTextXl,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReferencePhotoCard extends StatelessWidget {
  const _ReferencePhotoCard({required this.request});

  final AdminStockRequest request;

  @override
  Widget build(BuildContext context) {
    return _OperatorCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'REFERENCE PHOTO',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: _operatorDetailTextSm,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 12),
          AdminReferencePhoto(
            key: const ValueKey('admin-request-reference-photo'),
            url: request.referencePhotoUrl,
            height: 220,
          ),
        ],
      ),
    );
  }
}

class _MatchProgressCard extends StatelessWidget {
  const _MatchProgressCard({required this.request});

  final AdminStockRequest request;

  @override
  Widget build(BuildContext context) {
    return _OperatorCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'MATCH PROGRESS',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: _operatorDetailTextSm,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 12),
          _NeedRow(
            label: 'Matched',
            value: '${request.matchedQuantity}/${request.quantity} plants',
          ),
          _NeedRow(
            label: 'Remaining',
            value: '${_remainingQuantity(request)} plants',
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _RequestingNurseryCard extends StatelessWidget {
  const _RequestingNurseryCard({required this.request});

  final AdminStockRequest request;

  @override
  Widget build(BuildContext context) {
    final nursery = request.requestingNursery;
    return _OperatorCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'REQUESTED BY',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: _operatorDetailTextSm,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            nursery?.nurseryName ?? 'Requesting nursery',
            style: const TextStyle(
              color: AppColors.authPrimary,
              fontSize: _operatorDetailTextLg,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            [nursery?.city, nursery?.contactPhone == null ? null : 'Verified']
                .whereType<String>()
                .where((value) => value.isNotEmpty)
                .join(' · '),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: _operatorDetailTextMd,
              fontWeight: FontWeight.w600,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestNeedCard extends StatelessWidget {
  const _RequestNeedCard({required this.request});

  final AdminStockRequest request;

  @override
  Widget build(BuildContext context) {
    return _OperatorCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'WHAT THEY NEED',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: _operatorDetailTextSm,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          _NeedRow(label: 'Plant', value: _plantDisplayName(request)),
          _NeedRow(label: 'Quantity', value: '${request.quantity} plants'),
          _NeedRow(
            label: 'Size',
            value: request.specification?.isNotEmpty ?? false
                ? request.specification!
                : 'Not specified',
          ),
          _NeedRow(
            label: 'Required by',
            value: _formatShortDate(request.requiredBy),
          ),
          _NeedRow(
            label: 'Notes',
            value: request.notes?.isNotEmpty ?? false
                ? request.notes!
                : request.deliveryNote?.isNotEmpty ?? false
                ? request.deliveryNote!
                : '—',
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _NeedRow extends StatelessWidget {
  const _NeedRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.outlineWarm)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: _operatorDetailTextMd,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppColors.authPrimary,
                fontSize: _operatorDetailTextMd,
                fontWeight: FontWeight.w900,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnonymityNote extends StatelessWidget {
  const _AnonymityNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text(
        'The requesting nursery is shown here. Source nurseries are revealed only on the next screen, and never to Al Manara.',
        style: TextStyle(
          color: AppColors.textMuted,
          fontSize: _operatorDetailTextMd,
          fontWeight: FontWeight.w600,
          height: 1.35,
        ),
      ),
    );
  }
}

class _OperatorCard extends StatelessWidget {
  const _OperatorCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.outlineWarm, width: 1.4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }
}

class _FindMatchBar extends StatelessWidget {
  const _FindMatchBar({required this.onFindMatch});

  final Future<void> Function() onFindMatch;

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
            onPressed: () => onFindMatch(),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.operatorAction,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: _operatorDetailTextLg,
                fontWeight: FontWeight.w900,
              ),
            ),
            icon: const Icon(Icons.search, size: 19),
            label: const Text('Find stock match'),
          ),
        ),
      ),
    );
  }
}

class _MatchedBar extends StatelessWidget {
  const _MatchedBar();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.outlineWarm)),
        ),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surfaceWarm,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Text(
            'Fully matched · no further changes allowed',
            style: TextStyle(
              color: AppColors.authPrimary,
              fontSize: _operatorDetailTextLg,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

String _plantDisplayName(AdminStockRequest request) {
  final spec = request.specification?.trim();
  if (spec == null || spec.isEmpty) {
    return request.plantName;
  }
  return '${request.plantName} · $spec';
}

String _shortRequestCode(String id) {
  if (id.length <= 4) {
    return 'REQ-${id.toUpperCase()}';
  }
  return 'REQ-…${id.substring(id.length - 4).toUpperCase()}';
}

String _statusLabel(String status) {
  return switch (status) {
    'NEW' => 'New',
    'PARTIALLY_MATCHED' => 'Matching',
    'MATCHED' => 'Matched',
    'STOCK_LOCATED' => 'Stock located',
    'AWAITING_COLLECTION' => 'Awaiting collection',
    'IN_TRANSIT' || 'DISPATCHED' => 'In transit',
    'COMPLETED' => 'Done',
    'CANCELLED' => 'Cancelled',
    _ => 'New',
  };
}

int _remainingQuantity(AdminStockRequest request) {
  final remaining = request.quantity - request.matchedQuantity;
  return remaining < 0 ? 0 : remaining;
}

bool _isFullyMatched(AdminStockRequest request) {
  return request.status == 'MATCHED' || _remainingQuantity(request) == 0;
}

bool _hasReferencePhoto(AdminStockRequest request) {
  final url = request.referencePhotoUrl?.trim();
  return url != null && url.isNotEmpty;
}

String _matchProgressLabel(AdminStockRequest request) {
  if (_isFullyMatched(request)) {
    return 'matched';
  }
  final remaining = _remainingQuantity(request);
  return remaining == request.quantity
      ? 'unmatched'
      : '$remaining still needed';
}

String _formatShortDate(DateTime? date) {
  if (date == null) {
    return 'Thu, 4 Jun';
  }
  const weekdays = <int, String>{
    DateTime.monday: 'Mon',
    DateTime.tuesday: 'Tue',
    DateTime.wednesday: 'Wed',
    DateTime.thursday: 'Thu',
    DateTime.friday: 'Fri',
    DateTime.saturday: 'Sat',
    DateTime.sunday: 'Sun',
  };
  const months = <int, String>{
    1: 'Jan',
    2: 'Feb',
    3: 'Mar',
    4: 'Apr',
    5: 'May',
    6: 'Jun',
    7: 'Jul',
    8: 'Aug',
    9: 'Sep',
    10: 'Oct',
    11: 'Nov',
    12: 'Dec',
  };
  return '${weekdays[date.weekday]}, ${date.day} ${months[date.month]}';
}
