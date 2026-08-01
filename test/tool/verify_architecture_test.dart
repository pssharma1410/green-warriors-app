import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fails when core imports a feature', () async {
    final temp = Directory.systemTemp.createTempSync('architecture_test_');
    addTearDown(() => temp.deleteSync(recursive: true));

    final file = File('${temp.path}/lib/core/bad.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        "import 'package:green_warrior_app/features/home/home_feature.dart';\n",
      );

    expect(file.existsSync(), isTrue);

    // Platform.resolvedExecutable resolves to the flutter_tester engine
    // binary under `flutter test`, not a usable `dart` executable — invoke
    // `dart` from PATH instead.
    final result = await Process.run('dart', <String>[
      'run',
      'tool/verify_architecture.dart',
      '--root',
      temp.path,
    ]);

    expect(result.exitCode, isNonZero);
    expect(result.stderr.toString(), contains('Core must not import'));
  });
}
