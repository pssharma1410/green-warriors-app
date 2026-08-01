import 'dart:io';

void main(List<String> args) {
  if (args.contains('--help') || args.contains('-h')) {
    _printHelp();
    return;
  }

  final name = _readOption(args, '--name');
  final root = _readOption(args, '--root') ?? Directory.current.path;
  final dryRun = args.contains('--dry-run');
  final withDomain = args.contains('--with-domain');
  final withRepository = args.contains('--with-repository');
  final withService = args.contains('--with-service');
  final withRoute = args.contains('--with-route');

  if (name == null || !_isValidFeatureName(name)) {
    stderr.writeln('Invalid or missing --name. Use lower_snake_case.');
    exitCode = 64;
    return;
  }

  final className = _className(name);
  final basePath = '$root/lib/features/$name';
  final files = <String, String>{
    '$basePath/${name}_feature.dart':
        "export 'presentation/pages/${name}_page.dart';\n",
    '$basePath/presentation/state/${name}_state.dart':
        '''
class ${className}State {
  const ${className}State({this.isLoading = false});

  final bool isLoading;

  ${className}State copyWith({bool? isLoading}) {
    return ${className}State(isLoading: isLoading ?? this.isLoading);
  }
}
''',
    '$basePath/presentation/view_models/${name}_view_model.dart':
        '''
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/features/$name/presentation/state/${name}_state.dart';

final ${_camelName(name)}ViewModelProvider =
    NotifierProvider<${className}ViewModel, ${className}State>(
  ${className}ViewModel.new,
);

class ${className}ViewModel extends Notifier<${className}State> {
  @override
  ${className}State build() => const ${className}State();
}
''',
    '$basePath/presentation/pages/${name}_page.dart':
        '''
import 'package:flutter/material.dart';

class ${className}Page extends StatelessWidget {
  const ${className}Page({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SafeArea(child: SizedBox.shrink()));
  }
}
''',
    '$basePath/presentation/widgets/README.md':
        '# $className Widgets\n\nKeep widgets declarative and focused.\n',
    '$root/test/features/$name/presentation/${name}_view_model_test.dart':
        '''
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/features/$name/presentation/view_models/${name}_view_model.dart';

void main() {
  test('${className}ViewModel starts with idle state', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(${_camelName(name)}ViewModelProvider).isLoading, isFalse);
  });
}
''',
  };

  if (withDomain || withRepository) {
    files['$basePath/domain/entities/${name}_entity.dart'] =
        '''
class ${className}Entity {
  const ${className}Entity({required this.id});

  final String id;
}
''';
  }

  if (withRepository) {
    files['$basePath/domain/repositories/${name}_repository.dart'] =
        '''
import 'package:green_warrior_app/features/$name/domain/entities/${name}_entity.dart';

abstract interface class ${className}Repository {
  Future<${className}Entity?> findById(String id);
}
''';
  }

  if (withService) {
    files['$basePath/data/services/README.md'] =
        '# $className Services\n\nWrap external systems here when needed.\n';
  }

  if (withRoute) {
    stdout.writeln(
      'Route requested. Add route names, paths, and GoRoute registration in lib/app/router.',
    );
  }

  final paths = files.keys.toList()..sort();
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) {
      stderr.writeln('Skipped existing file: ${_relative(root, path)}');
      continue;
    }
    if (!dryRun) {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(files[path]!);
    }
    stdout.writeln('Created ${_relative(root, path)}');
  }
}

String? _readOption(List<String> args, String name) {
  final index = args.indexOf(name);
  if (index == -1 || index + 1 >= args.length) {
    return null;
  }
  return args[index + 1];
}

bool _isValidFeatureName(String name) {
  return RegExp(r'^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$').hasMatch(name) &&
      !name.contains('..') &&
      !name.contains('/') &&
      !name.contains(r'\');
}

String _className(String name) {
  return name
      .split('_')
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join();
}

String _camelName(String name) {
  final className = _className(name);
  return '${className[0].toLowerCase()}${className.substring(1)}';
}

String _relative(String root, String path) {
  final prefix = root.endsWith(Platform.pathSeparator)
      ? root
      : '$root${Platform.pathSeparator}';
  return path.startsWith(prefix) ? path.substring(prefix.length) : path;
}

void _printHelp() {
  stdout.writeln('''
Scaffold a feature-first Flutter feature.

Usage:
  dart run tool/scaffold_feature.dart --name authentication [options]

Options:
  --name <feature_name>   lower_snake_case feature name
  --with-domain          add a starter domain entity
  --with-repository      add a domain repository contract
  --with-service         add a data/services README
  --with-route           print route registration reminder
  --dry-run              print files without writing
  --root <path>          target project root, useful for tests
  --help                 show this help
''');
}
