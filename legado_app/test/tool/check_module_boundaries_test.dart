import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('check_module_boundaries barrel export check', () {
    test('js_engine barrel does not export impl', () {
      final file = File('lib/js_engine/js_engine.dart');
      expect(file.existsSync(), isTrue);
      final content = file.readAsStringSync();
      expect(
        content,
        isNot(contains('export \'impl/')),
        reason: 'js_engine barrel must not export impl/',
      );
      expect(
        content,
        isNot(contains('export \'impl\\')),
        reason: 'js_engine barrel must not export impl\\',
      );
    });

    test('js_engine barrel exports abstract/factory/capability', () {
      final file = File('lib/js_engine/js_engine.dart');
      final content = file.readAsStringSync();
      expect(content, contains('script_engine.dart'));
      expect(content, contains('script_engine_factory.dart'));
      expect(content, contains('script_engine_capability.dart'));
    });

    test('no barrel exports .g.dart', () {
      final barrels = [
        'lib/js_engine/js_engine.dart',
        'lib/rule_engine/rule_engine.dart',
        'lib/network/network.dart',
        'lib/data/database/database.dart',
      ];
      for (final path in barrels) {
        final file = File(path);
        if (!file.existsSync()) continue;
        final content = file.readAsStringSync();
        expect(
          content,
          isNot(contains('.g.dart\'')),
          reason: '$path must not export .g.dart',
        );
        expect(
          content,
          isNot(contains('.freezed.dart\'')),
          reason: '$path must not export .freezed.dart',
        );
      }
    });

    test('tool runs and exits 0', () {
      final result = Process.runSync('dart', [
        'run',
        'tool/check_module_boundaries.dart',
      ]);
      expect(
        result.exitCode,
        0,
        reason: 'boundary check should pass: ${result.stdout}',
      );
      expect((result.stdout as String).contains('OK'), isTrue);
    });
  });
}
