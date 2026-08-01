import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/app/auth/auth_status_provider.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/core/widgets/app_error_state.dart';
import 'package:green_warrior_app/core/widgets/app_exit_confirmation_dialog.dart';
import 'package:green_warrior_app/core/widgets/app_loading_state.dart';
import 'package:green_warrior_app/features/admin_accounts/admin_accounts_feature.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_user.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_role.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/auth_dependencies.dart';
import 'package:green_warrior_app/features/driver_jobs/driver_jobs_feature.dart';
import 'package:green_warrior_app/features/stock_exchange/stock_exchange_feature.dart';

class RoleHomePage extends ConsumerStatefulWidget {
  const RoleHomePage({super.key});

  @override
  ConsumerState<RoleHomePage> createState() => _RoleHomePageState();
}

class _RoleHomePageState extends ConsumerState<RoleHomePage> {
  late Future<AppResult<AuthUser>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadUser();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppResult<AuthUser>>(
      future: _future,
      builder: (context, snapshot) {
        final result = snapshot.data;
        if (result == null) {
          return const Scaffold(
            body: SafeArea(
              child: AppLoadingState(label: 'Opening workspace...'),
            ),
          );
        }
        return result.when(
          success: (user) {
            return switch (user.role) {
              UserRole.admin => AdminAccountsPage(onLogout: _confirmLogout),
              UserRole.driver => DriverJobsPage(onLogout: _confirmLogout),
              _ => StockExchangePage(onLogout: _confirmLogout),
            };
          },
          failure: (failure) {
            return Scaffold(
              body: SafeArea(
                child: AppErrorState(
                  message: failure.message,
                  retryLabel: 'Retry',
                  onRetry: () {
                    setState(() {
                      _future = _loadUser();
                    });
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<AppResult<AuthUser>> _loadUser() async {
    final result = await ref.read(authRepositoryProvider).getCurrentUser();
    if (result is AppFailureResult<AuthUser>) {
      ref.read(authStatusProvider.notifier).markUnauthenticated();
    }
    return result;
  }

  Future<void> _logout() async {
    final result = await ref.read(authRepositoryProvider).logout();
    if (!mounted) {
      return;
    }
    result.when(
      success: (_) {},
      failure: (failure) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.message)));
      },
    );
    ref.read(authStatusProvider.notifier).markUnauthenticated();
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showLogoutConfirmationDialog(context);
    if (shouldLogout && mounted) {
      await _logout();
    }
  }
}
