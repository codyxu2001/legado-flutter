import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/js_engine/extensions/extensions.dart';

void main() {
  group('JsExtensionScope', () {
    test('has 8 scope values', () {
      expect(JsExtensionScope.values.length, 8);
    });

    test(
      'includes inScope, outOfScope, requiresWebView, requiresNetwork, requiresCookie',
      () {
        expect(JsExtensionScope.values, contains(JsExtensionScope.inScope));
        expect(JsExtensionScope.values, contains(JsExtensionScope.outOfScope));
        expect(
          JsExtensionScope.values,
          contains(JsExtensionScope.requiresWebView),
        );
        expect(
          JsExtensionScope.values,
          contains(JsExtensionScope.requiresNetwork),
        );
        expect(
          JsExtensionScope.values,
          contains(JsExtensionScope.requiresCookie),
        );
      },
    );
  });

  group('JsExtensionPriority', () {
    test('has 6 priority values', () {
      expect(JsExtensionPriority.values.length, 6);
    });

    test(
      'includes e4Core, e5CookieNetwork, e6RuleBridge, e7Compatibility, later, excluded',
      () {
        expect(
          JsExtensionPriority.values,
          contains(JsExtensionPriority.e4Core),
        );
        expect(
          JsExtensionPriority.values,
          contains(JsExtensionPriority.e5CookieNetwork),
        );
        expect(
          JsExtensionPriority.values,
          contains(JsExtensionPriority.e6RuleBridge),
        );
        expect(
          JsExtensionPriority.values,
          contains(JsExtensionPriority.e7Compatibility),
        );
        expect(JsExtensionPriority.values, contains(JsExtensionPriority.later));
        expect(
          JsExtensionPriority.values,
          contains(JsExtensionPriority.excluded),
        );
      },
    );
  });

  group('JsExtensionCatalogItem', () {
    test('constructs with required fields', () {
      const item = JsExtensionCatalogItem(
        name: 'test',
        androidSignature: 'fun test()',
        category: 'test',
        scope: JsExtensionScope.inScope,
        priority: JsExtensionPriority.e4Core,
        dependencies: <String>['D1'],
        reason: 'test reason',
        targetBatch: 'E4',
      );

      expect(item.name, 'test');
      expect(item.scope, JsExtensionScope.inScope);
      expect(item.priority, JsExtensionPriority.e4Core);
      expect(item.dependencies, <String>['D1']);
      expect(item.replacement, isNull);
    });

    test('constructs with optional replacement', () {
      const item = JsExtensionCatalogItem(
        name: 'md5',
        androidSignature: 'fun md5(str: String): String',
        category: 'crypto',
        scope: JsExtensionScope.replacedByExistingService,
        priority: JsExtensionPriority.e6RuleBridge,
        dependencies: <String>['D5'],
        replacement: 'CryptoService.md5Encode',
        reason: '委托 D5',
        targetBatch: 'E6',
      );

      expect(item.replacement, 'CryptoService.md5Encode');
    });
  });
}
