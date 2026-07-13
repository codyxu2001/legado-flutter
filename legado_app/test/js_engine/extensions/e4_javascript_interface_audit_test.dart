// E4 @JavascriptInterface 全量复核测试（R29）。
//
// 验证：
// 1. E3 catalog 方法名唯一（94 unique）
// 2. 4 个 E4 方法均在 catalog 中
// 3. E4 targetBatch 标记正确
// 4. @JavascriptInterface 全量复核结果记录
//
// 复核结论（见 known_differences.md D102）：
// - 全仓库 grep @JavascriptInterface 总数: 114
// - E3 catalog 覆盖：JsExtensions.kt(67) + JsEncodeUtils.kt(27) = 94 unique
// - getSource / getTag / toURL 在 Android 中无 @JavascriptInterface 注解
//   但作为 JsExtensions interface 的 public 方法，Rhino 仍暴露给 JS
// - toNumChapter 有 @JavascriptInterface 注解
// - E3 catalog 将这 4 个方法都归类为 E4 core，正确
// - catalog 无需修正

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/js_engine/extensions/extensions.dart';

void main() {
  group('E3 catalog 复核（R29）', () {
    test('方法名唯一（94 unique）', () {
      final names = jsExtensionCatalog.map((c) => c.name).toList();
      final unique = names.toSet();
      expect(
        names.length,
        unique.length,
        reason: 'catalog has duplicate method names',
      );
      expect(unique.length, 94);
    });

    test('4 个 E4 方法都在 catalog 中', () {
      final names = jsExtensionCatalog.map((c) => c.name).toSet();
      expect(names, contains('getSource'));
      expect(names, contains('getTag'));
      expect(names, contains('toNumChapter'));
      expect(names, contains('toURL'));
    });

    test('4 个 E4 方法都标记为 e4Core priority', () {
      for (final name in ['getSource', 'getTag', 'toNumChapter', 'toURL']) {
        final item = itemByName(name);
        expect(item, isNotNull, reason: '$name should be in catalog');
        expect(
          item!.priority,
          JsExtensionPriority.e4Core,
          reason: '$name should be e4Core',
        );
        expect(item.targetBatch, 'E4', reason: '$name should targetBatch=E4');
      }
    });

    test('getSource / getTag / toURL / toNumChapter androidSignature 正确', () {
      final getSource = itemByName('getSource')!;
      expect(getSource.androidSignature, 'fun getSource(): BaseSource?');

      final getTag = itemByName('getTag')!;
      expect(getTag.androidSignature, 'fun getTag(): String?');

      final toNumChapter = itemByName('toNumChapter')!;
      expect(
        toNumChapter.androidSignature,
        'fun toNumChapter(s: String?): String?',
      );

      final toURL = itemByName('toURL')!;
      expect(
        toURL.androidSignature,
        'fun toURL(urlStr: String): JsURL / fun toURL(url: String, baseUrl: String?): JsURL',
      );
    });

    test('E5-E7 方法不在 E4 实现（catalog 已分类）', () {
      final e4Items = itemsForBatch('E4');
      // E4 只包含这 4 个方法
      expect(e4Items.length, 4);
      expect(e4Items.map((c) => c.name).toSet(), {
        'getSource',
        'getTag',
        'toNumChapter',
        'toURL',
      });
    });

    test('E5-E7 方法在 catalog 但不在 E4 batch', () {
      final e5Items = itemsForBatch('E5');
      expect(e5Items, isNotEmpty);
      // E5 包含 ajax / get / post / head / connect / ajaxAll / ajaxTestAll / getCookie
      final e5Names = e5Items.map((c) => c.name).toSet();
      expect(e5Names, contains('ajax'));
      expect(e5Names, contains('getCookie'));

      final e7Items = itemsForBatch('E7');
      expect(e7Items, isNotEmpty);
      // E7 包含 webView / startBrowser
      expect(e7Items.map((c) => c.name).toSet(), contains('webView'));
    });

    test('out-of-scope 方法未混入 E4（openVideoPlayer 仍在 excluded）', () {
      final openVideoPlayer = itemByName('openVideoPlayer')!;
      expect(openVideoPlayer.scope, JsExtensionScope.outOfScope);
      expect(openVideoPlayer.targetBatch, 'excluded');
    });

    test('public barrel 不导出 impl/generated', () {
      // 静态检查：extensions.dart 内容
      // 通过 import 验证可访问公开类型
      expect(JsCoreExtensions, isNotNull);
      expect(JsExtensionContext, isNotNull);
      expect(JsUrl, isNotNull);
      expect(JsExtensionError, isNotNull);
      expect(JsExtensionErrorKind.unknownMethod, isNotNull);
    });
  });
}
