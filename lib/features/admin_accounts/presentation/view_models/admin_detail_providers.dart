import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_detail.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_accounts_dependencies.dart';

final adminPlantDetailProvider = FutureProvider.autoDispose
    .family<AppResult<AdminPlantListing>, String>((ref, plantId) {
      return ref.read(adminAccountsRepositoryProvider).loadPlantDetail(plantId);
    });

final adminNurseryDetailProvider = FutureProvider.autoDispose
    .family<AppResult<AdminNurseryDetail>, String>((ref, nurseryId) {
      return ref
          .read(adminAccountsRepositoryProvider)
          .loadNurseryDetail(nurseryId);
    });
