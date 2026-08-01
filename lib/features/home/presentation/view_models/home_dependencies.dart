import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/features/home/domain/repositories/home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  throw StateError('HomeRepository must be overridden by the app shell.');
});
