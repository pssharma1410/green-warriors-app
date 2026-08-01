import 'dart:io';

const packagePrefix = 'package:green_warrior_app/';

Future<void> main(List<String> args) async {
  final root = _readOption(args, '--root') ?? Directory.current.path;
  final rootDirectory = Directory(root);
  if (!rootDirectory.existsSync()) {
    stderr.writeln('Root does not exist: $root');
    exitCode = 2;
    return;
  }

  final violations = <Violation>[];
  final dartFiles =
      _scannedDirectories(rootDirectory)
          .expand((dir) => dir.listSync(recursive: true))
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => !_isGenerated(file.path))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  for (final file in dartFiles) {
    _inspectFile(rootDirectory, file, violations);
  }

  if (violations.isEmpty) {
    stdout.writeln('Architecture validation passed.');
    return;
  }

  stderr.writeln('Architecture validation failed:');
  for (final violation in violations) {
    stderr.writeln('${violation.path}:${violation.line}: ${violation.message}');
  }
  exitCode = 1;
}

void _inspectFile(Directory root, File file, List<Violation> violations) {
  final relativePath = _relativePath(root.path, file.path);
  final lines = file.readAsLinesSync();

  for (var index = 0; index < lines.length; index += 1) {
    final lineNumber = index + 1;
    final line = lines[index];
    final trimmed = line.trimLeft();

    if (trimmed.startsWith('import ') && !_isValidImportLine(trimmed)) {
      violations.add(
        Violation(
          relativePath,
          lineNumber,
          'Unable to parse import; architecture validation cannot trust this file.',
        ),
      );
      continue;
    }

    final importUri = _readImportUri(trimmed);
    if (importUri != null) {
      _inspectImport(relativePath, lineNumber, importUri, violations);
    }

    if (_isFeaturePath(relativePath) &&
        (line.contains('Dio(') || line.contains('ApiClient('))) {
      violations.add(
        Violation(
          relativePath,
          lineNumber,
          'Features must not construct Dio or the central ApiClient directly.',
        ),
      );
    }
  }
}

void _inspectImport(
  String sourcePath,
  int line,
  String importUri,
  List<Violation> violations,
) {
  final targetPath = _packageImportToPath(importUri);

  if (_isCorePath(sourcePath) &&
      targetPath?.startsWith('lib/features/') == true) {
    violations.add(
      Violation(sourcePath, line, 'Core must not import from features.'),
    );
  }

  if (_isDomainPath(sourcePath)) {
    final importsFlutter =
        importUri.startsWith('package:flutter') ||
        importUri.startsWith('package:flutter_riverpod') ||
        importUri.startsWith('package:dio') ||
        importUri.startsWith('package:flutter_secure_storage');
    final importsLayer =
        targetPath != null &&
        (targetPath.contains('/presentation/') ||
            targetPath.contains('/data/'));

    if (importsFlutter || importsLayer) {
      violations.add(
        Violation(
          sourcePath,
          line,
          'Domain must remain pure Dart and cannot import Flutter, plugins, data, or presentation.',
        ),
      );
    }
  }

  if (_isDataPath(sourcePath) &&
      targetPath != null &&
      targetPath.contains('/presentation/')) {
    violations.add(
      Violation(sourcePath, line, 'Data must not import presentation.'),
    );
  }

  if (_isPresentationPath(sourcePath)) {
    final directInfrastructureImport =
        importUri.startsWith('package:dio') ||
        importUri.startsWith('package:flutter_secure_storage') ||
        (targetPath != null &&
            (targetPath.contains('/data/dto/') ||
                targetPath.contains('/data/datasources/') ||
                targetPath.contains('/data/repositories/') ||
                targetPath.contains('/data/services/')));

    if (directInfrastructureImport) {
      violations.add(
        Violation(
          sourcePath,
          line,
          'Presentation must not import DTOs, data implementations, Dio, or storage plugins directly.',
        ),
      );
    }
  }

  final sourceFeature = _featureName(sourcePath);
  final targetFeature = targetPath == null ? null : _featureName(targetPath);
  if (sourceFeature != null &&
      targetFeature != null &&
      sourceFeature != targetFeature &&
      (targetPath!.contains('/data/') ||
          targetPath.contains('/presentation/'))) {
    violations.add(
      Violation(
        sourcePath,
        line,
        'Features must not import another feature internal data or presentation file.',
      ),
    );
  }
}

/// Only scans this project's own Dart source (lib/test/tool). Walking the
/// full project root would also descend into ios/android/build/.dart_tool,
/// which can contain third-party .dart files (e.g. CocoaPods' symlinked
/// plugin examples under ios/.symlinks once `pod install` has run) that
/// this tool has no business validating.
Iterable<Directory> _scannedDirectories(Directory root) {
  return <String>['lib', 'test', 'tool']
      .map((name) => Directory('${root.path}/$name'))
      .where((dir) => dir.existsSync());
}

String? _readOption(List<String> args, String name) {
  final index = args.indexOf(name);
  if (index == -1 || index + 1 >= args.length) {
    return null;
  }
  return args[index + 1];
}

String? _readImportUri(String line) {
  final match = RegExp(r'''^import\s+['"]([^'"]+)['"]''').firstMatch(line);
  return match?.group(1);
}

bool _isValidImportLine(String line) {
  return RegExp(
    r'''^import\s+['"][^'"]+['"](\s+as\s+\w+)?(\s+show\s+[\w,\s]+)?(\s+hide\s+[\w,\s]+)?;''',
  ).hasMatch(line);
}

String? _packageImportToPath(String uri) {
  if (!uri.startsWith(packagePrefix)) {
    return null;
  }
  return 'lib/${uri.substring(packagePrefix.length)}';
}

bool _isGenerated(String path) {
  return path.endsWith('.g.dart') ||
      path.endsWith('.freezed.dart') ||
      path.contains('/generated/');
}

bool _isCorePath(String path) => path.startsWith('lib/core/');

bool _isFeaturePath(String path) => path.startsWith('lib/features/');

bool _isDomainPath(String path) => path.contains('/domain/');

bool _isDataPath(String path) => path.contains('/data/');

bool _isPresentationPath(String path) => path.contains('/presentation/');

String? _featureName(String path) {
  final match = RegExp(r'^lib/features/([^/]+)/').firstMatch(path);
  return match?.group(1);
}

String _relativePath(String root, String path) {
  final normalizedRoot = root.endsWith(Platform.pathSeparator)
      ? root
      : '$root${Platform.pathSeparator}';
  if (path.startsWith(normalizedRoot)) {
    return path.substring(normalizedRoot.length).replaceAll('\\', '/');
  }
  return path.replaceAll('\\', '/');
}

final class Violation {
  const Violation(this.path, this.line, this.message);

  final String path;
  final int line;
  final String message;
}
