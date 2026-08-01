import 'package:flutter_riverpod/flutter_riverpod.dart';

final environmentInfoProvider = Provider<EnvironmentInfo>((ref) {
  return const EnvironmentInfo(name: 'development');
});

class EnvironmentInfo {
  const EnvironmentInfo({required this.name});

  final String name;
}
