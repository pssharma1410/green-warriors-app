import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/router/route_names.dart';
import 'package:green_warrior_app/app/theme/app_colors.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/core/widgets/app_content_frame.dart';
import 'package:green_warrior_app/core/widgets/app_error_state.dart';
import 'package:green_warrior_app/core/widgets/app_loading_state.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_detail.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_detail_providers.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/widgets/admin_detail_widgets.dart';

class AdminNurseryDetailPage extends ConsumerWidget {
  const AdminNurseryDetailPage({required this.nurseryId, super.key});

  final String nurseryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(adminNurseryDetailProvider(nurseryId));
    return Scaffold(
      appBar: AppBar(title: const Text('Nursery details')),
      body: SafeArea(
        child: detail.when(
          loading: () =>
              const AppLoadingState(label: 'Loading nursery details.'),
          error: (error, stackTrace) => AppErrorState(
            message: 'Could not load nursery details.',
            retryLabel: 'Retry',
            onRetry: () =>
                ref.invalidate(adminNurseryDetailProvider(nurseryId)),
          ),
          data: (result) => result.when(
            success: (nursery) => _NurseryDetailBody(nursery: nursery),
            failure: (failure) => AppErrorState(
              message: failure.message,
              retryLabel: 'Retry',
              onRetry: () =>
                  ref.invalidate(adminNurseryDetailProvider(nurseryId)),
            ),
          ),
        ),
      ),
    );
  }
}

class _NurseryDetailBody extends StatelessWidget {
  const _NurseryDetailBody({required this.nursery});

  final AdminNurseryDetail nursery;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListView(
      children: <Widget>[
        AppContentFrame(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                color: AppColors.surfaceWarm,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        nursery.nurseryName,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AdminInfoRow(
                        label: 'Phone',
                        value: nursery.contactPhone ?? '-',
                        icon: Icons.call_outlined,
                      ),
                      AdminInfoRow(
                        label: 'Address',
                        value: [nursery.addressLine, nursery.city]
                            .whereType<String>()
                            .where((value) => value.isNotEmpty)
                            .join(', '),
                        icon: Icons.place_outlined,
                      ),
                      AdminInfoRow(
                        label: 'Added',
                        value: adminFormatDate(nursery.createdAt),
                        icon: Icons.calendar_today_outlined,
                      ),
                      AdminInfoRow(
                        label: 'Last updated',
                        value: adminFormatDate(nursery.updatedAt),
                        icon: Icons.update,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Inventory',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '${nursery.inventory.length}',
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (nursery.inventory.isEmpty)
                const _EmptyInventory()
              else
                ...nursery.inventory.map(
                  (plant) => _NurseryPlantTile(
                    plant: plant,
                    onTap: () => context.pushNamed(
                      RouteNames.adminPlantDetail,
                      pathParameters: <String, String>{'plantId': plant.id},
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NurseryPlantTile extends StatelessWidget {
  const _NurseryPlantTile({required this.plant, required this.onTap});

  final AdminPlantListing plant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.success.withValues(alpha: 0.12),
          child: const Icon(Icons.local_florist, color: AppColors.success),
        ),
        title: Text(
          plant.plantName,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          [
            plant.category,
            plant.specification,
          ].whereType<String>().where((value) => value.isNotEmpty).join(' · '),
          style: TextStyle(color: colorScheme.onSurfaceVariant),
        ),
        trailing: Text(
          '${plant.availableQuantity}',
          style: const TextStyle(fontWeight: FontWeight.w800),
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
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        border: Border.all(color: AppColors.outlineWarm),
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: const Text(
        'No inventory found for this nursery.',
        style: TextStyle(color: AppColors.textMuted),
      ),
    );
  }
}
