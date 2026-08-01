import 'dart:io';

const directories = <String>[
  '.github/workflows',
  'docs/adr',
  'scripts',
  'tool',
  'assets/fonts',
  'assets/icons',
  'assets/images',
  'assets/translations',
  'lib/app/config',
  'lib/app/localization',
  'lib/app/router',
  'lib/app/theme',
  'lib/core/constants',
  'lib/core/errors',
  'lib/core/extensions',
  'lib/core/logging',
  'lib/core/network',
  'lib/core/result',
  'lib/core/storage',
  'lib/core/utils',
  'lib/core/widgets',
  'lib/features/home/data/datasources',
  'lib/features/home/data/dto',
  'lib/features/home/data/mappers',
  'lib/features/home/data/repositories',
  'lib/features/home/data/services',
  'lib/features/home/domain/entities',
  'lib/features/home/domain/repositories',
  'lib/features/home/domain/use_cases',
  'lib/features/home/presentation/pages',
  'lib/features/home/presentation/state',
  'lib/features/home/presentation/view_models',
  'lib/features/home/presentation/widgets',
  'test/app',
  'test/core',
  'test/features',
  'test/helpers',
  'integration_test',
];

const starterFiles = <String, String>{
  'assets/fonts/.gitkeep': '',
  'assets/icons/.gitkeep': '',
  'assets/images/.gitkeep': '',
  'lib/core/extensions/README.md':
      '# Extensions\n\nExtensions must not hide business logic.\n',
  'lib/core/utils/README.md':
      '# Utilities\n\nKeep utilities focused and feature-agnostic.\n',
};

void main(List<String> args) {
  final dryRun = args.contains('--dry-run');
  final force = args.contains('--force');
  final created = <String>[];
  final skipped = <String>[];
  final rejected = <String>[];

  for (final directory in directories) {
    final target = Directory(directory);
    if (target.existsSync()) {
      skipped.add(directory);
    } else {
      if (!dryRun) {
        target.createSync(recursive: true);
      }
      created.add(directory);
    }
  }

  for (final entry in starterFiles.entries) {
    final file = File(entry.key);
    if (file.existsSync() && file.readAsStringSync().isNotEmpty && !force) {
      rejected.add(entry.key);
      continue;
    }

    if (file.existsSync() && !force) {
      skipped.add(entry.key);
      continue;
    }

    if (!dryRun) {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(entry.value);
    }
    created.add(entry.key);
  }

  _printGroup('created', created);
  _printGroup('skipped', skipped);
  _printGroup('rejected', rejected);
}

void _printGroup(String label, List<String> values) {
  stdout.writeln('$label:');
  if (values.isEmpty) {
    stdout.writeln('  - none');
    return;
  }
  for (final value in values) {
    stdout.writeln('  - $value');
  }
}
