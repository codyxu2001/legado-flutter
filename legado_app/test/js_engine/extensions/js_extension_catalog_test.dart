import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/js_engine/extensions/extensions.dart';

void main() {
  group('jsExtensionCatalog', () {
    test('catalog is not empty', () {
      expect(jsExtensionCatalog, isNotEmpty);
    });

    test('covers 94 unique methods (67 JsExtensions + 27 JsEncodeUtils)', () {
      expect(jsExtensionCatalog.length, 94);
    });

    test('method names are unique', () {
      final names = jsExtensionCatalog.map((i) => i.name).toList();
      expect(
        names.toSet().length,
        names.length,
        reason: 'duplicate method names in catalog',
      );
    });

    test(
      'every item has non-empty name, signature, category, reason, targetBatch',
      () {
        for (final item in jsExtensionCatalog) {
          expect(item.name, isNotEmpty);
          expect(item.androidSignature, isNotEmpty);
          expect(item.category, isNotEmpty);
          expect(item.reason, isNotEmpty);
          expect(item.targetBatch, isNotEmpty);
        }
      },
    );

    test('every item has a scope and priority', () {
      for (final item in jsExtensionCatalog) {
        expect(item.scope, isNotNull);
        expect(item.priority, isNotNull);
      }
    });
  });

  group('out-of-scope methods', () {
    test('openVideoPlayer is outOfScope and excluded', () {
      final item = itemByName('openVideoPlayer')!;
      expect(item.scope, JsExtensionScope.outOfScope);
      expect(item.priority, JsExtensionPriority.excluded);
      expect(item.targetBatch, 'excluded');
    });

    test('out-of-scope methods are not assigned to E4-E7', () {
      for (final item in itemsForScope(JsExtensionScope.outOfScope)) {
        expect(
          item.targetBatch,
          isNot(anyOf('E4', 'E5', 'E6', 'E7')),
          reason:
              '${item.name} is outOfScope but assigned to ${item.targetBatch}',
        );
      }
    });
  });

  group('cookie methods', () {
    test('getCookie requiresCookie and depends on D3', () {
      final item = itemByName('getCookie')!;
      expect(item.scope, JsExtensionScope.requiresCookie);
      expect(item.priority, JsExtensionPriority.e5CookieNetwork);
      expect(item.dependencies, contains('D3'));
      expect(item.targetBatch, 'E5');
    });
  });

  group('crypto/encode methods', () {
    test('md5Encode replacedByExistingService and depends on D5', () {
      final item = itemByName('md5Encode')!;
      expect(item.scope, JsExtensionScope.replacedByExistingService);
      expect(item.dependencies, contains('D5'));
      expect(item.replacement, contains('CryptoService'));
    });

    test('aesEncodeToString replacedByExistingService and depends on D5', () {
      final item = itemByName('aesEncodeToString')!;
      expect(item.scope, JsExtensionScope.replacedByExistingService);
      expect(item.dependencies, contains('D5'));
    });

    test('base64Encode replacedByExistingService and depends on D5', () {
      final item = itemByName('base64Encode')!;
      expect(item.scope, JsExtensionScope.replacedByExistingService);
      expect(item.dependencies, contains('D5'));
    });

    test('all JsEncodeUtils methods depend on D5', () {
      final cryptoItems = jsExtensionCatalog
          .where((i) => i.category == 'crypto')
          .toList();
      expect(cryptoItems.length, greaterThan(20));
      for (final item in cryptoItems) {
        expect(
          item.dependencies,
          contains('D5'),
          reason: '${item.name} (crypto) should depend on D5',
        );
      }
    });
  });

  group('network methods', () {
    test('ajax requiresNetwork and depends on D6/D1', () {
      final item = itemByName('ajax')!;
      expect(item.scope, JsExtensionScope.requiresNetwork);
      expect(item.priority, JsExtensionPriority.e5CookieNetwork);
      expect(item.dependencies, containsAll(<String>['D6', 'D1']));
      expect(item.targetBatch, 'E5');
    });

    test('connect/ajaxAll/ajaxTestAll all in E5', () {
      for (final name in <String>['connect', 'ajaxAll', 'ajaxTestAll']) {
        final item = itemByName(name)!;
        expect(item.targetBatch, 'E5', reason: '$name should be in E5');
        expect(item.priority, JsExtensionPriority.e5CookieNetwork);
      }
    });
  });

  group('WebView methods', () {
    test('webView methods are not in E4 or E5', () {
      for (final name in <String>[
        'webView',
        'webViewGetSource',
        'webViewGetOverrideUrl',
        'startBrowser',
        'startBrowserAwait',
        'getVerificationCode',
      ]) {
        final item = itemByName(name)!;
        expect(
          item.targetBatch,
          isNot(anyOf('E4', 'E5')),
          reason: '$name should not be in E4/E5',
        );
        expect(item.scope, JsExtensionScope.requiresWebView);
        expect(item.dependencies, anyOf(contains('H3'), contains('H5')));
      }
    });
  });

  group('E4-E7 batch coverage', () {
    test('E4 has candidate methods', () {
      expect(itemsForBatch('E4'), isNotEmpty);
    });

    test('E5 has candidate methods', () {
      expect(itemsForBatch('E5'), isNotEmpty);
    });

    test('E6 has candidate methods', () {
      expect(itemsForBatch('E6'), isNotEmpty);
    });

    test('E7 has candidate methods', () {
      expect(itemsForBatch('E7'), isNotEmpty);
    });

    test('E4 contains source context methods', () {
      final names = itemsForBatch('E4').map((i) => i.name).toSet();
      expect(
        names,
        containsAll(<String>['getSource', 'getTag', 'toNumChapter', 'toURL']),
      );
    });

    test('E5 contains network + cookie methods', () {
      final names = itemsForBatch('E5').map((i) => i.name).toSet();
      expect(
        names,
        containsAll(<String>[
          'ajax',
          'ajaxAll',
          'ajaxTestAll',
          'connect',
          'get',
          'head',
          'post',
          'getCookie',
        ]),
      );
    });

    test('E6 contains file/encoding/crypto methods', () {
      final names = itemsForBatch('E6').map((i) => i.name).toSet();
      expect(
        names,
        containsAll(<String>[
          'cacheFile',
          'downloadFile',
          'readFile',
          'readTxtFile',
          'base64Encode',
          'base64Decode',
          'md5Encode',
          'aesEncodeToString',
          'encodeURI',
          'htmlFormat',
          'timeFormat',
          't2s',
          's2t',
        ]),
      );
    });

    test('E7 contains log/config/WebView methods', () {
      final names = itemsForBatch('E7').map((i) => i.name).toSet();
      expect(
        names,
        containsAll(<String>[
          'log',
          'toast',
          'longToast',
          'webView',
          'startBrowser',
          'getReadBookConfig',
          'openUrl',
          'randomUUID',
        ]),
      );
    });
  });

  group('TTS/RSS/dict/media exclusion', () {
    test('no TTS/RSS/dict/media methods in E4-E7', () {
      for (final item in jsExtensionCatalog) {
        if (item.targetBatch == 'excluded') continue;
        expect(
          item.category,
          isNot(anyOf('video', 'tts', 'rss', 'dict', 'audio')),
          reason:
              '${item.name} (${item.category}) should not be in ${item.targetBatch}',
        );
      }
    });

    test('openVideoPlayer is the only excluded method', () {
      final excluded = itemsForPriority(JsExtensionPriority.excluded);
      expect(excluded.length, 1);
      expect(excluded.first.name, 'openVideoPlayer');
    });
  });

  group('query helpers', () {
    test('itemsForScope returns correct items', () {
      final outOfScope = itemsForScope(JsExtensionScope.outOfScope);
      expect(outOfScope.length, 1);
      expect(outOfScope.first.name, 'openVideoPlayer');
    });

    test('itemsForPriority returns correct items', () {
      final e4 = itemsForPriority(JsExtensionPriority.e4Core);
      expect(e4, isNotEmpty);
      for (final item in e4) {
        expect(item.targetBatch, 'E4');
      }
    });

    test('itemByName returns null for unknown', () {
      expect(itemByName('nonexistent'), isNull);
    });
  });

  group('t2s/s2t', () {
    test('t2s is inScope (not TTS listening)', () {
      final item = itemByName('t2s')!;
      expect(item.scope, JsExtensionScope.inScope);
      expect(item.reason, contains('非听书 TTS'));
    });

    test('s2t is inScope', () {
      final item = itemByName('s2t')!;
      expect(item.scope, JsExtensionScope.inScope);
    });
  });
}
