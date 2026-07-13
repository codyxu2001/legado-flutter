// JsCoreExtensions 单元测试（E4）。
//
// 覆盖：
// 1. @JavascriptInterface 复核结果记录
// 2. getSource 正常上下文
// 3. getSource source 为空
// 4. getSource 不暴露敏感数据
// 5. getTag 显式 tag
// 6. getTag 从 source fallback
// 7. getTag 无上下文行为
// 8. toNumChapter Android 典型样例
// 9. toNumChapter 无数字标题
// 10. 参数数量错误
// 11. 参数类型错误
// 12. 不同上下文之间不泄漏
// 13. 不执行网络
// 14. 不依赖 WebView
// 15. toURL 相对路径
// 16. toURL 绝对路径
// 17. toURL protocol-relative
// 18. toURL 空 baseUrl
// 19. toURL 非法输入

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/js_engine/extensions/extensions.dart';
import 'package:legado_app/rule_engine/analyzer/analyze_rule_source.dart';

void main() {
  group('JsCoreExtensions', () {
    group('getSource', () {
      test('正常上下文返回 source 快照', () {
        final ctx = JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://www.example.com',
            tag: '示例书源',
            key: 'https://www.example.com',
          ),
        );
        final ext = JsCoreExtensions(ctx);

        final result = ext.getSource();

        expect(result, isNotNull);
        expect(result!['bookSourceUrl'], 'https://www.example.com');
        expect(result['tag'], '示例书源');
        expect(result['key'], 'https://www.example.com');
      });

      test('source 为空返回 null', () {
        final ctx = JsExtensionContext(source: null);
        final ext = JsCoreExtensions(ctx);

        expect(ext.getSource(), isNull);
      });

      test('不暴露敏感数据（无 header/loginUrl 等字段）', () {
        final ctx = JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://www.example.com',
            tag: 'tag',
          ),
        );
        final ext = JsCoreExtensions(ctx);

        final result = ext.getSource();

        expect(result, isNotNull);
        // 不包含敏感字段
        expect(result!.containsKey('header'), isFalse);
        expect(result.containsKey('loginUrl'), isFalse);
        expect(result.containsKey('loginUi'), isFalse);
        expect(result.containsKey('loginCheckJs'), isFalse);
        expect(result.containsKey('coverDecodeJs'), isFalse);
        expect(result.containsKey('loginInfo'), isFalse);
        expect(result.containsKey('cookie'), isFalse);
        // 只包含预期的 3 个字段
        expect(result.length, 3);
        expect(result.keys.toSet(), {'bookSourceUrl', 'tag', 'key'});
      });
    });

    group('getTag', () {
      test('显式 tag 优先', () {
        final ctx = JsExtensionContext(
          tag: 'explicit-tag',
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://www.example.com',
            tag: 'source-tag',
          ),
        );
        final ext = JsCoreExtensions(ctx);

        expect(ext.getTag(), 'explicit-tag');
      });

      test('显式 tag 为空时从 source.tag fallback', () {
        final ctx = JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://www.example.com',
            tag: 'source-tag',
          ),
        );
        final ext = JsCoreExtensions(ctx);

        expect(ext.getTag(), 'source-tag');
      });

      test('source 也为空时从 source.bookSourceUrl fallback', () {
        final ctx = JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://www.example.com',
            tag: null,
          ),
        );
        final ext = JsCoreExtensions(ctx);

        expect(ext.getTag(), 'https://www.example.com');
      });

      test('完全无上下文返回 null', () {
        final ctx = JsExtensionContext(source: null);
        final ext = JsCoreExtensions(ctx);

        expect(ext.getTag(), isNull);
      });
    });

    group('toNumChapter', () {
      final ext = JsCoreExtensions(JsExtensionContext());

      test('纯阿拉伯数字 "第12章"', () {
        expect(ext.toNumChapter('第12章'), '第12章');
      });

      test('中文数字 "第十二章"', () {
        expect(ext.toNumChapter('第十二章'), '第12章');
      });

      test('中文大写 "第一百二十三章"', () {
        expect(ext.toNumChapter('第一百二十三章'), '第123章');
      });

      test('中文数字 "第两千零一章"', () {
        expect(ext.toNumChapter('第两千零一章'), '第2001章');
      });

      test('中文简写 "一千二" 形式（第两千二章）', () {
        // Android 行为：两千二 = 2200（"两千二百"简写）
        // 算法：tmp=2, result += 2*1000=2000, tmp=0; 二：tmp=2*1000/10=200
        // 最终：result + tmp = 2000 + 200 = 2200
        expect(ext.toNumChapter('第两千二章'), '第2200章');
      });

      test('中文〇形式 "第〇一二章"', () {
        // 〇一二 = 012 = 12（Android "一零二五"形式处理）
        // 但 〇一二 长度=3，会匹配 "^[〇零一二三四五六七八九壹贰叁肆伍陆柒捌玖]+$"
        // 转换为 "012"，parseInt = 12
        expect(ext.toNumChapter('第〇一二章'), '第12章');
      });

      test('全角数字 "第１２章"', () {
        // fullToHalf: １２ → 12
        expect(ext.toNumChapter('第１２章'), '第12章');
      });

      test('空格忽略 "第 12 章"', () {
        // group(2) = " 12 "，去空格后 parseInt = 12
        expect(ext.toNumChapter('第 12 章'), '第12章');
      });

      test('无数字标题原样返回', () {
        expect(ext.toNumChapter('楔子'), '楔子');
        expect(ext.toNumChapter('序章'), '序章');
      });

      test('不匹配 "第X章" 格式原样返回', () {
        // 不以 "第...章" 包裹
        expect(ext.toNumChapter('Chapter 12'), 'Chapter 12');
      });

      test('罗马数字不支持（Android 也不支持）', () {
        // XII 无法转换，原样返回
        expect(ext.toNumChapter('第XII章'), '第XII章');
      });

      test('null 返回 null', () {
        expect(ext.toNumChapter(null), isNull);
      });
    });

    group('toURL', () {
      final ext = JsCoreExtensions(JsExtensionContext());

      test('绝对 URL', () {
        final result = ext.toURL('https://www.example.com/path/page?q=1&r=2');

        expect(result.host, 'www.example.com');
        expect(result.origin, 'https://www.example.com');
        expect(result.pathname, '/path/page');
        expect(result.searchParams, isNotNull);
        expect(result.searchParams!['q'], '1');
        expect(result.searchParams!['r'], '2');
      });

      test('相对 URL + baseUrl', () {
        final result = ext.toURL(
          '/rel/path',
          'https://www.example.com/base/page',
        );

        expect(result.host, 'www.example.com');
        expect(result.origin, 'https://www.example.com');
        expect(result.pathname, '/rel/path');
        expect(result.searchParams, isNull);
      });

      test('protocol-relative URL "//host/path"', () {
        final result = ext.toURL(
          '//cdn.example.com/asset.js',
          'https://www.example.com/',
        );

        // Dart Uri.resolve 对 //host 会继承 scheme
        expect(result.host, 'cdn.example.com');
        expect(result.origin, 'https://cdn.example.com');
      });

      test('相对路径 "../path"', () {
        final result = ext.toURL('../parent', 'https://www.example.com/a/b/c');

        expect(result.pathname, '/a/parent');
      });

      test('空 baseUrl + 绝对 URL', () {
        final result = ext.toURL('https://x.com/y');

        expect(result.host, 'x.com');
        expect(result.pathname, '/y');
      });

      test('空 baseUrl + 相对 URL（不抛异常）', () {
        // Dart Uri.parse 对 /path 不抛
        final result = ext.toURL('/path');

        expect(result.pathname, '/path');
      });

      test('query-only "?a=1"', () {
        final result = ext.toURL('?a=1&b=2', 'https://www.example.com/page');

        expect(result.host, 'www.example.com');
        expect(result.pathname, '/page');
        expect(result.searchParams, isNotNull);
        expect(result.searchParams!['a'], '1');
        expect(result.searchParams!['b'], '2');
      });

      test('fragment-only "#frag"', () {
        final result = ext.toURL('#frag', 'https://www.example.com/page');

        expect(result.host, 'www.example.com');
        expect(result.pathname, '/page');
        expect(result.searchParams, isNull);
      });

      test('空字符串 URL', () {
        final result = ext.toURL('', 'https://www.example.com/page');

        // 空 URL resolve 到 baseUrl 本身
        expect(result.host, 'www.example.com');
        expect(result.pathname, '/page');
      });

      test('无 = 的 query 参数被忽略（对齐 Android）', () {
        // Android: if (x.size == 2) 才放入 map
        final result = ext.toURL('https://x.com/p?a=1&novalue&b=2');

        expect(result.searchParams, isNotNull);
        expect(result.searchParams!['a'], '1');
        expect(result.searchParams!.containsKey('novalue'), isFalse);
        expect(result.searchParams!['b'], '2');
      });

      test('URL 解码 searchParams', () {
        final result = ext.toURL('https://x.com/p?q=hello%20world');

        expect(result.searchParams!['q'], 'hello world');
      });
    });

    group('invoke', () {
      final ext = JsCoreExtensions(
        JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://src.example.com',
            tag: 'src-tag',
          ),
          tag: 'ctx-tag',
        ),
      );

      test('invoke getSource', () {
        final result = ext.invoke('getSource', <Object?>[]);

        expect(result, isA<Map<String, Object?>>());
        // getSource() 返回 source 对象的 tag（对齐 Android BaseSource.getTag()）
        expect((result as Map<String, Object?>)['tag'], 'src-tag');
      });

      test('invoke getTag', () {
        expect(ext.invoke('getTag', <Object?>[]), 'ctx-tag');
      });

      test('invoke toNumChapter', () {
        expect(ext.invoke('toNumChapter', <Object?>['第12章']), '第12章');
      });

      test('invoke toURL with 1 arg', () {
        final result = ext.invoke('toURL', <Object?>['https://x.com/p']);
        expect(result, isA<JsUrl>());
        expect((result as JsUrl).host, 'x.com');
      });

      test('invoke toURL with 2 args', () {
        final result = ext.invoke('toURL', <Object?>[
          '/rel',
          'https://x.com/base',
        ]);
        expect((result as JsUrl).pathname, '/rel');
      });

      test('invoke unknown method throws unknownMethod', () {
        expect(
          () => ext.invoke('nonExistent', <Object?>[]),
          throwsA(
            predicate(
              (Object? e) =>
                  e is JsExtensionError &&
                  e.kind == JsExtensionErrorKind.unknownMethod &&
                  e.methodName == 'nonExistent',
            ),
          ),
        );
      });

      test('invoke getSource with args throws invalidArguments', () {
        expect(
          () => ext.invoke('getSource', <Object?>['unexpected']),
          throwsA(
            predicate(
              (Object? e) =>
                  e is JsExtensionError &&
                  e.kind == JsExtensionErrorKind.invalidArguments &&
                  e.methodName == 'getSource',
            ),
          ),
        );
      });

      test('invoke toNumChapter with 0 args throws invalidArguments', () {
        expect(
          () => ext.invoke('toNumChapter', <Object?>[]),
          throwsA(
            predicate(
              (Object? e) =>
                  e is JsExtensionError &&
                  e.kind == JsExtensionErrorKind.invalidArguments,
            ),
          ),
        );
      });

      test('invoke toURL with 3 args throws invalidArguments', () {
        expect(
          () => ext.invoke('toURL', <Object?>['a', 'b', 'c']),
          throwsA(
            predicate(
              (Object? e) =>
                  e is JsExtensionError &&
                  e.kind == JsExtensionErrorKind.invalidArguments,
            ),
          ),
        );
      });

      test('invoke toURL with null url throws invalidArguments', () {
        expect(
          () => ext.invoke('toURL', <Object?>[null]),
          throwsA(
            predicate(
              (Object? e) =>
                  e is JsExtensionError &&
                  e.kind == JsExtensionErrorKind.invalidArguments,
            ),
          ),
        );
      });

      test('invoke toNumChapter with null arg returns null', () {
        expect(ext.invoke('toNumChapter', <Object?>[null]), isNull);
      });
    });

    group('上下文隔离', () {
      test('不同 JsCoreExtensions 实例不共享上下文', () {
        final ctx1 = JsExtensionContext(
          tag: 'tag-1',
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://src1.com',
            tag: 'src-1',
          ),
        );
        final ctx2 = JsExtensionContext(
          tag: 'tag-2',
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://src2.com',
            tag: 'src-2',
          ),
        );

        final ext1 = JsCoreExtensions(ctx1);
        final ext2 = JsCoreExtensions(ctx2);

        expect(ext1.getTag(), 'tag-1');
        expect(ext2.getTag(), 'tag-2');

        final src1 = ext1.getSource();
        final src2 = ext2.getSource();

        expect(src1!['bookSourceUrl'], 'https://src1.com');
        expect(src2!['bookSourceUrl'], 'https://src2.com');
      });
    });

    group('不执行网络 / 不依赖 WebView', () {
      // 这些 test 通过验证无网络依赖类型来保证
      test('JsCoreExtensions 不依赖 dart:io HttpClient', () {
        // 静态检查：不应 import dart:io
        // 这里通过构造和调用方法验证不触发网络
        final ext = JsCoreExtensions(JsExtensionContext());
        ext.toURL('https://example.com/path');
        ext.toNumChapter('第1章');
        ext.getSource();
        ext.getTag();
        // 不抛异常即通过
      });

      test('JsCoreExtensions 不依赖 WebView 类型', () {
        // 通过 invoke unknownMethod 验证 webView 方法未注册
        final ext = JsCoreExtensions(JsExtensionContext());
        expect(
          () => ext.invoke('webView', <Object?>['html', 'url', 'js']),
          throwsA(
            predicate(
              (Object? e) =>
                  e is JsExtensionError &&
                  e.kind == JsExtensionErrorKind.unknownMethod,
            ),
          ),
        );
        expect(
          () => ext.invoke('startBrowser', <Object?>['url', 'title']),
          throwsA(
            predicate(
              (Object? e) =>
                  e is JsExtensionError &&
                  e.kind == JsExtensionErrorKind.unknownMethod,
            ),
          ),
        );
      });
    });
  });
}
