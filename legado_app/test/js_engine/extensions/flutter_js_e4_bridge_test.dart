import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/js_engine/impl/flutter_js_script_engine.dart';
import 'package:legado_app/rule_engine/rule_engine.dart';

void main() {
  final capability = FlutterJsScriptEngine.probe();
  final skipReason = capability.available
      ? false
      : 'Real flutter_js runtime unavailable: ${capability.unavailableReason}';

  group('E4 real flutter_js host bridge', () {
    late FlutterJsScriptEngine engine;

    setUp(() {
      engine = FlutterJsScriptEngine();
    });

    tearDown(() async {
      await engine.dispose();
    });

    test(
      'source snapshot and all E4 java methods execute in QuickJS',
      () async {
        const source = SimpleAnalyzeRuleSource(
          bookSourceUrl: 'https://books.example/source',
          bookSourceName: 'Example Source',
        );
        final rule = AnalyzeRule(
          AnalyzeRuleContext(source: source, scriptEngine: engine),
        )..setBaseUrl('https://books.example/dir/page.html');

        expect(
          await rule.evalJS('source.bookSourceUrl'),
          'https://books.example/source',
        );
        expect(await rule.evalJS('source.bookSourceName'), 'Example Source');
        expect(await rule.evalJS('source.getTag()'), 'Example Source');
        expect(await rule.evalJS('java.getTag()'), 'Example Source');
        expect(
          await rule.evalJS('java.getSource().bookSourceUrl'),
          'https://books.example/source',
        );
        expect(
          await rule.evalJS('java.getSource().bookSourceName'),
          'Example Source',
        );
        expect(await rule.evalJS('java.toNumChapter("第十二章")'), '第12章');
        expect(
          await rule.evalJS(
            'const u = java.toURL("../a", baseUrl); u.host + u.pathname;',
          ),
          'books.example/a',
        );
        expect(
          await rule.evalJS('Object.keys(source).sort().join(",")'),
          'bookSourceName,bookSourceUrl,key,tag',
        );
        expect(
          await rule.evalJS(
            '["header", "cookie", "password", "loginUrl", "loginJs"]'
            '.some((key) => Object.prototype.hasOwnProperty.call(source, key))'
            ' ? "sensitive" : "safe"',
          ),
          'safe',
        );
      },
    );

    test('unimplemented java methods fail explicitly', () async {
      final rule = AnalyzeRule(
        AnalyzeRuleContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://safe.example',
            bookSourceName: 'Safe Source',
          ),
          scriptEngine: engine,
        ),
      );

      await expectLater(
        rule.evalJS('java.ajax("https://example.com")'),
        throwsA(
          isA<AnalyzeRuleException>()
              .having(
                (error) => error.code,
                'code',
                AnalyzeRuleErrorCode.scriptError,
              )
              .having(
                (error) => error.message,
                'message',
                contains('java.ajax is not implemented'),
              ),
        ),
      );
      await expectLater(
        rule.evalJS('source.getHeaderMap()'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (error) => error.message,
            'message',
            contains('source.getHeaderMap is not implemented'),
          ),
        ),
      );
    });

    test('two rule contexts do not leak source or tag', () async {
      final first = AnalyzeRule(
        AnalyzeRuleContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://first.example',
            bookSourceName: 'First',
          ),
          scriptEngine: engine,
        ),
      );
      final second = AnalyzeRule(
        AnalyzeRuleContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://second.example',
            bookSourceName: 'Second',
          ),
          scriptEngine: engine,
        ),
      );

      expect(await first.evalJS('java.getTag()'), 'First');
      expect(
        await first.evalJS(
          'globalThis.previousJava = java; '
          'globalThis.previousSource = source; "saved"',
        ),
        'saved',
      );
      await expectLater(
        second.evalJS('previousJava.getTag()'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (error) => error.code,
            'code',
            AnalyzeRuleErrorCode.scriptError,
          ),
        ),
      );
      expect(await second.evalJS('source.getTag()'), 'Second');
      await expectLater(
        second.evalJS('previousSource.getTag()'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (error) => error.code,
            'code',
            AnalyzeRuleErrorCode.scriptError,
          ),
        ),
      );
      expect(await second.evalJS('java.getTag()'), 'Second');
      expect(
        await first.evalJS('java.getSource().bookSourceUrl'),
        'https://first.example',
      );
    });
  }, skip: skipReason);
}
