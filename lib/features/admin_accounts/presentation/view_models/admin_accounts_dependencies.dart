import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/repositories/admin_accounts_repository.dart';

final adminAccountsRepositoryProvider = Provider<AdminAccountsRepository>((
  ref,
) {
  throw StateError(
    'AdminAccountsRepository must be overridden by the app shell.',
  );
});
