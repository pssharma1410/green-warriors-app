import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/app/auth/auth_status_provider.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/core/widgets/app_loading_state.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_session.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/auth_dependencies.dart';

/// Shown only while [authStatusProvider] is [AuthStatus.unknown], i.e.
/// briefly on cold start before the router decides where to send the user.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      _bootstrapSession();
    });
  }

  Future<void> _bootstrapSession() async {
    final result = await ref.read(authRepositoryProvider).refresh();
    if (!mounted) {
      return;
    }
    final notifier = ref.read(authStatusProvider.notifier);
    if (result is AppSuccess<AuthSession>) {
      notifier.markAuthenticated();
      return;
    }
    notifier.markUnauthenticated();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(child: AppLoadingState(label: 'Opening GreenWarriors...')),
    );
  }
}
