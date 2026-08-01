import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/theme/app_colors.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/core/widgets/app_content_frame.dart';
import 'package:green_warrior_app/core/widgets/app_error_state.dart';
import 'package:green_warrior_app/core/widgets/app_loading_state.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/state/admin_accounts_state.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_accounts_view_model.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_detail_providers.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/widgets/admin_detail_widgets.dart';

class AdminPlantDetailPage extends ConsumerWidget {
  const AdminPlantDetailPage({required this.plantId, super.key});

  final String plantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(adminPlantDetailProvider(plantId));
    final isDeciding = ref.watch(
      adminAccountsViewModelProvider.select(
        (state) => state.status == AdminAccountsStatus.deciding,
      ),
    );
    final detailResult = detail.asData?.value;
    final pendingListing = detailResult is AppSuccess<AdminPlantListing>
        ? detailResult.value
        : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Plant details')),
      body: SafeArea(
        child: detail.when(
          loading: () => const AppLoadingState(label: 'Loading plant details.'),
          error: (error, stackTrace) => AppErrorState(
            message: 'Could not load plant details.',
            retryLabel: 'Retry',
            onRetry: () => ref.invalidate(adminPlantDetailProvider(plantId)),
          ),
          data: (result) => result.when(
            success: (plant) => _PlantDetailBody(plant: plant),
            failure: (failure) => AppErrorState(
              message: failure.message,
              retryLabel: 'Retry',
              onRetry: () => ref.invalidate(adminPlantDetailProvider(plantId)),
            ),
          ),
        ),
      ),
      bottomNavigationBar: pendingListing?.approvalStatus == 'PENDING_APPROVAL'
          ? _ListingApprovalActions(
              isDeciding: isDeciding,
              onApprove: () => _decideListing(context, ref, approve: true),
              onReject: () => _decideListing(context, ref, approve: false),
            )
          : null,
    );
  }

  Future<void> _decideListing(
    BuildContext context,
    WidgetRef ref, {
    required bool approve,
  }) async {
    final notifier = ref.read(adminAccountsViewModelProvider.notifier);
    final succeeded = approve
        ? await notifier.approveListing(plantId)
        : await notifier.rejectListing(plantId);
    if (succeeded && context.mounted && context.canPop()) {
      context.pop();
    }
  }
}

class _PlantDetailBody extends StatelessWidget {
  const _PlantDetailBody({required this.plant});

  final AdminPlantListing plant;

  @override
  Widget build(BuildContext context) {
    final imageUrls = plant.photoUrls.isEmpty
        ? <String>[if (plant.photoUrl != null) plant.photoUrl!]
        : plant.photoUrls;
    final colorScheme = Theme.of(context).colorScheme;
    return ListView(
      children: <Widget>[
        AppContentFrame(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AdminPhotoGallery(urls: imageUrls),
              const SizedBox(height: AppSpacing.lg),
              Text(
                plant.plantName,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                [plant.category, plant.specification]
                    .whereType<String>()
                    .where((value) => value.isNotEmpty)
                    .join(' · '),
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  _DetailChip(
                    icon: Icons.inventory_2_outlined,
                    label: '${plant.availableQuantity} in stock',
                  ),
                  if (plant.wholesalePriceAed != null)
                    _DetailChip(
                      icon: Icons.payments_outlined,
                      label:
                          'AED ${plant.wholesalePriceAed!.toStringAsFixed(2)}',
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: <Widget>[
                      AdminInfoRow(
                        label: 'Nursery',
                        value: plant.nursery?.nurseryName ?? '-',
                        icon: Icons.storefront_outlined,
                      ),
                      AdminInfoRow(
                        label: 'City',
                        value: plant.nursery?.city ?? '-',
                        icon: Icons.place_outlined,
                      ),
                      AdminInfoRow(
                        label: 'Added',
                        value: adminFormatDate(plant.createdAt),
                        icon: Icons.calendar_today_outlined,
                      ),
                      AdminInfoRow(
                        label: 'Last updated',
                        value: adminFormatDate(plant.updatedAt),
                        icon: Icons.update,
                      ),
                    ],
                  ),
                ),
              ),
              if (plant.notes != null && plant.notes!.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Card(
                  color: AppColors.surfaceWarm,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(
                      plant.notes!,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ListingApprovalActions extends StatelessWidget {
  const _ListingApprovalActions({
    required this.isDeciding,
    required this.onApprove,
    required this.onReject,
  });

  final bool isDeciding;
  final Future<void> Function() onApprove;
  final Future<void> Function() onReject;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Listing approval',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Approve to publish this listing to the nursery network, or reject it.',
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            if (isDeciding)
              const Center(child: CircularProgressIndicator())
            else
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        onReject();
                      },
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        onApprove();
                      },
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: AppColors.success, size: 18),
          const SizedBox(width: AppSpacing.xs),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
