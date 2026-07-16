import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/database_connection.dart';
import 'package:legado_app/js_engine/impl/flutter_js_script_engine.dart';
import 'package:legado_app/js_engine/js_engine.dart';
import 'package:legado_app/network/network.dart';
import 'package:legado_app/rule_engine/rule_engine.dart';

class LocalServer {
  LocalServer(this.server);
  final HttpServer server;
  int active = 0;
  int maxActive = 0;
  int cancelled = 0;
  String get base => 'http://127.0.0.1:${server.port}';

  static Future<LocalServer> start() async {
    final value = LocalServer(
      await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
    );
    value.server.listen(value.handle);
    return value;
  }

  Future<void> handle(HttpRequest request) async {
    active++;
    if (active > maxActive) maxActive = active;
    try {
      if (request.uri.path == '/delay') {
        await Future<void>.delayed(
          Duration(
            milliseconds: int.parse(request.uri.queryParameters['ms'] ?? '20'),
          ),
        );
      }
      if (request.uri.path == '/redirect') {
        request.response
          ..statusCode = HttpStatus.found
          ..headers.set(HttpHeaders.locationHeader, '/echo?redirected=1');
      } else if (request.uri.path == '/next-url') {
        request.response.write('$base/echo?nested=ok');
      } else if (request.uri.path == '/latin1') {
        request.response
          ..headers.contentType = ContentType(
            'text',
            'plain',
            charset: 'iso-8859-1',
          )
          ..add(latin1.encode('café'));
      } else if (request.uri.path.startsWith('/charset/') ||
          request.uri.path.startsWith('/charset-auto/')) {
        final name = request.uri.pathSegments.last;
        final fixtures = <String, List<int>>{
          'utf-8': const [228, 184, 173, 230, 150, 135],
          'gbk': const [214, 208, 206, 196],
          'gb18030': const [149, 50, 130, 54],
          'big5': const [164, 164, 164, 229],
        };
        if (request.uri.path.startsWith('/charset/')) {
          request.response.headers.set(
            'Content-Type',
            'text/plain; charset=$name',
          );
        } else {
          request.response.headers.set(
            'Content-Type',
            'application/octet-stream',
          );
        }
        request.response.add(fixtures[name]!);
      } else if (request.uri.path.startsWith('/malformed/')) {
        final name = request.uri.pathSegments.last;
        final fixtures = <String, List<int>>{
          'utf-8': const [0xE4, 0xB8],
          'gbk': const [0x81],
          'gb18030': const [0x81, 0x30, 0x81],
          'big5': const [0x81],
        };
        request.response
          ..headers.set('Content-Type', 'text/plain; charset=$name')
          ..add(fixtures[name]!);
      } else if (request.uri.path == '/unknown-charset') {
        request.response
          ..headers.set('Content-Type', 'text/plain; charset=x-unknown')
          ..add(const [65]);
      } else if (request.uri.path == '/binary') {
        request.response
          ..headers.contentType = ContentType.binary
          ..add(const <int>[0, 255, 16]);
      } else if (request.uri.path == '/set-cookie') {
        request.response
          ..headers.add(
            HttpHeaders.setCookieHeader,
            'session=e5-cookie; Path=/',
          )
          ..write('set');
      } else if (request.uri.path == '/status') {
        request.response
          ..statusCode = int.parse(request.uri.queryParameters['code']!)
          ..write('status-body');
      } else {
        final body = await utf8.decoder.bind(request).join();
        request.response
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({
              'method': request.method,
              'query': request.uri.queryParameters,
              'body': body,
              'header': request.headers.value('x-e5'),
              'cookie': request.headers.value(HttpHeaders.cookieHeader),
              'contentType': request.headers.contentType?.toString(),
              'rawQuery': request.uri.query,
            }),
          );
      }
      try {
        await request.response.close();
      } on Object {
        cancelled++;
      }
    } finally {
      active--;
    }
  }

  Future<void> close() => server.close(force: true);
}

class CancellationRecorder extends Interceptor {
  int cancelled = 0;

  @override
  void onError(DioException error, ErrorInterceptorHandler handler) {
    if (error.type == DioExceptionType.cancel) cancelled++;
    handler.next(error);
  }
}

class PendingBridge implements ScriptHostBridge {
  final started = Completer<void>();
  int cancelled = 0;

  @override
  Set<String> get methodNames => const {'wait'};
  @override
  Set<String> get asyncMethodNames => const {'wait'};
  @override
  void cancelAsyncInvocations(String reason) {
    cancelled++;
  }

  @override
  Object? invokeForJs(String method, List<Object?> args) =>
      throw UnsupportedError('async only');
  @override
  Future<Object?> invokeForJsAsync(String method, List<Object?> args) {
    if (!started.isCompleted) started.complete();
    return Completer<Object?>().future;
  }
}

void main() {
  final capability = FlutterJsScriptEngine.probe();
  final skip = capability.available
      ? false
      : 'Real QuickJS unavailable: ${capability.unavailableReason}';

  group('E5 real QuickJS local HTTP', () {
    late LocalServer server;
    late AppDatabase database;
    late CookieStore cookies;
    late Dio dio;
    late CancellationRecorder cancellationRecorder;
    late ScriptEngine engine;
    late AnalyzeRule rule;

    setUp(() async {
      server = await LocalServer.start();
      database = AppDatabase(openInMemoryDatabaseConnection());
      cookies = CookieStore(database.cookieDao);
      dio = createDio(cookieStore: cookies, maxRetries: 0);
      cancellationRecorder = CancellationRecorder();
      dio.interceptors.insert(0, cancellationRecorder);
      engine = const ScriptEngineFactory().create();
      rule = AnalyzeRule(
        AnalyzeRuleContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'http://source.invalid',
            bookSourceName: 'E5',
            enabledCookieJar: true,
            headerMap: {'X-E5': 'source'},
          ),
          baseUrl: server.base,
          scriptEngine: engine,
          networkClient: dio,
          cookieStore: cookies,
          networkConcurrency: 2,
        ),
      );
    });

    tearDown(() async {
      await engine.dispose();
      dio.close(force: true);
      await database.close();
      await server.close();
    });

    test('GET POST HEAD redirect non-2xx and headers', () async {
      final get = await rule.evalJS(
        'java.get("${server.base}/echo?q=1", {"X-E5":"js"}).then('
        '(r) => JSON.stringify([r.statusCode, JSON.parse(r.body).query.q, '
        'JSON.parse(r.body).header]))',
      );
      expect(jsonDecode(get as String), [200, '1', 'js']);
      expect(
        await rule.evalJS(
          'java.post("${server.base}/echo", "raw", {}).then('
          '(r) => JSON.parse(r.body).body)',
        ),
        'raw',
      );
      expect(
        jsonDecode(
          await rule.evalJS(
                'java.head("${server.base}/echo", {}).then('
                '(r) => JSON.stringify([r.statusCode, r.body]))',
              )
              as String,
        ),
        [200, ''],
      );
      expect(
        await rule.evalJS('java.ajax("${server.base}/redirect")'),
        contains('"redirected":"1"'),
      );
      final status = await rule.evalJS(
        'java.connect("${server.base}/status?code=503").then('
        '(r) => JSON.stringify([r.code, r.body]))',
      );
      expect(jsonDecode(status as String), [503, 'status-body']);
      await expectLater(
        rule.evalJS('java.get("${server.base}/status?code=404", {})'),
        throwsA(isA<AnalyzeRuleException>()),
      );
    });

    test(
      'AnalyzeUrl JavaScript form JSON charset timeout and cookies',
      () async {
        final inline = await rule.evalJS(
          r'''java.ajax("{{baseUrl + '/echo?inline=1'}}")''',
        );
        expect(inline, contains('"inline":"1"'));

        final option = jsonEncode({
          'js': "result + '?option=1'",
          'bodyJs': 'JSON.parse(result).query.option',
        });
        final optionUrl = '${server.base}/echo,$option';
        expect(await rule.evalJS('java.ajax(${jsonEncode(optionUrl)})'), '1');

        final form = jsonEncode({'method': 'POST', 'body': 'a=hello world'});
        final formUrl = '${server.base}/echo,$form';
        expect(
          await rule.evalJS('java.ajax(${jsonEncode(formUrl)})'),
          contains('a=hello+world'),
        );

        final jsonBody = jsonEncode({
          'method': 'POST',
          'body': {'kind': 'json'},
        });
        final jsonUrl = '${server.base}/echo,$jsonBody';
        expect(
          await rule.evalJS('java.ajax(${jsonEncode(jsonUrl)})'),
          contains(r'\"kind\":\"json\"'),
        );

        expect(await rule.evalJS('java.ajax("${server.base}/latin1")'), 'café');
        final binary = jsonEncode({'type': 'binary'});
        expect(
          await rule.evalJS(
            'java.ajax(${jsonEncode('${server.base}/binary,$binary')})',
          ),
          '00ff10',
        );
        await rule.evalJS('java.ajax("${server.base}/set-cookie")');
        expect(
          await rule.evalJS('java.ajax("${server.base}/echo")'),
          contains('session=e5-cookie'),
        );
        expect(
          await rule.evalJS('java.getCookie("${server.base}/echo", "session")'),
          'e5-cookie',
        );
        expect(
          await rule.evalJS('java.ajax("${server.base}/delay?ms=100", 10)'),
          contains('timeout'),
        );
        final failure = await rule.evalJS(
          'java.ajax("http://127.0.0.1:1/x?password=secret")',
        );
        expect(failure, isNot(contains('password=secret')));
      },
    );

    test('ajaxAll has bounded ordered workers and partial failures', () async {
      final urls = List.generate(
        20,
        (index) => '${server.base}/delay?ms=${30 - index}&n=$index',
      );
      final ordered = await rule.evalJS(
        'java.ajaxAll(${jsonEncode(urls)}).then((items) => '
        'items.map((item) => JSON.parse(item.body).query.n).join(","))',
      );
      expect(ordered, List.generate(20, (index) => '$index').join(','));
      expect(server.maxActive, lessThanOrEqualTo(2));

      final partialUrls = [
        '${server.base}/echo?n=1',
        'http://127.0.0.1:1/fail',
        '${server.base}/echo?n=3',
      ];
      final partial = await rule.evalJS(
        'java.ajaxTestAll(${jsonEncode(partialUrls)}, 1000).then('
        '(items) => JSON.stringify(items.map((item) => '
        '[item.code, item.callTime, item.isSuccessful])))',
      );
      final partialValues = jsonDecode(partial as String) as List<dynamic>;
      expect(partialValues[0], [200, isA<int>(), true]);
      expect(partialValues[1], [200, -4, true]);
      expect(partialValues[2], [200, isA<int>(), true]);
    });

    test(
      'Android default-source synchronous E5 scripts run unchanged',
      () async {
        // Shape copied from defaultData/bookSources.json.
        final connectScript =
            "var json = java.connect('${server.base}/echo?book=1').body()\n"
            'var j = JSON.parse(json)\n'
            'JSON.stringify(j.query)';
        expect(jsonDecode(await rule.evalJS(connectScript) as String), {
          'book': '1',
        });
        final responseApi = await rule.evalJS(
          "var r = java.connect('${server.base}/echo?api=1');"
          'r.putCallTime(77);'
          'JSON.stringify([r.code(), r.callTime(), r.raw().code, '
          'r.raw.code, r.errorBody()])',
        );
        expect(jsonDecode(responseApi as String), [200, 77, 200, 200, null]);

        // Shape copied from defaultData/coverRule.json.
        final urls = [
          '${server.base}/echo?source=one',
          '${server.base}/echo?source=two',
        ];
        final allScript =
            'var [rr1, rr2] = java.ajaxAll(${jsonEncode(urls)})'
            '.map(r => r.body());\n'
            'JSON.stringify([JSON.parse(rr1).query.source, '
            'JSON.parse(rr2).query.source])';
        expect(jsonDecode(await rule.evalJS(allScript) as String), [
          'one',
          'two',
        ]);

        final ajaxScript =
            "var body = java.ajax('${server.base}/echo?ajax=ok')\n"
            'JSON.parse(body).query.ajax';
        expect(await rule.evalJS(ajaxScript), 'ok');

        await rule.evalJS('java.ajax("${server.base}/set-cookie")');
        final cookieScript =
            "var cookie = java.getCookie('${server.base}/echo', 'session')\n"
            'cookie';
        expect(await rule.evalJS(cookieScript), 'e5-cookie');
      },
    );

    test(
      'AST compatibility preserves complex Android script semantics',
      () async {
        expect(
          await rule.evalJS(
            'JSON.parse(java.ajax(java.ajax("${server.base}/next-url")))'
            '.query.nested',
          ),
          'ok',
        );
        expect(
          await rule.evalJS(
            'function f(){ return java.ajax("${server.base}/echo?fn=ok"); }'
            'JSON.parse(f()).query.fn',
          ),
          'ok',
        );
        expect(
          await rule.evalJS(
            '["one","two"].map(x => java.ajax('
            '"${server.base}/echo?arrow=" + x))'
            '.map(x => JSON.parse(x).query.arrow).join(",")',
          ),
          'one,two',
        );
        expect(
          await rule.evalJS(
            r'`${JSON.parse(java.ajax("' +
                server.base +
                r'/echo?template=ok")).query.template}!`',
          ),
          'ok!',
        );
        expect(
          await rule.evalJS(
            'const f = java.ajax; JSON.parse(f('
            '"${server.base}/echo?alias=ok")).query.alias',
          ),
          'ok',
        );
        expect(
          await rule.evalJS(
            'JSON.parse(java["ajax"]('
            '"${server.base}/echo?computed=ok")).query.computed',
          ),
          'ok',
        );
        expect(
          await rule.evalJS(
            'JSON.stringify([false && java.ajax("${server.base}/echo?bad=1"),'
            'true || java.ajax("${server.base}/echo?bad=2"),'
            'true ? JSON.parse(java.ajax("${server.base}/echo?ternary=ok"))'
            '.query.ternary : "bad"])',
          ),
          '[false,true,"ok"]',
        );
        expect(
          await rule.evalJS(
            'try { java.get("http://127.0.0.1:1/fail", {}); "bad"; } '
            'catch (e) { "caught"; }',
          ),
          'caught',
        );
        expect(
          await rule.evalJS(
            'const id = x => x\nid\n(java.ajax('
            '"${server.base}/echo?asi=ok"))',
          ),
          contains('"asi":"ok"'),
        );
        expect(
          await rule.evalJS(
            '(async () => await java.ajax('
            '"${server.base}/echo?await=ok"))()',
          ),
          contains('"await":"ok"'),
        );
        expect(
          await rule.evalJS(
            'java.ajax("${server.base}/echo?then=ok")'
            '.then(x => JSON.parse(x).query.then)',
          ),
          'ok',
        );
        final order = await rule.evalJS(
          'JSON.stringify(['
          'JSON.parse(java.ajax("${server.base}/delay?ms=30&order=first"))'
          '.query.order,'
          'JSON.parse(java.ajax("${server.base}/delay?ms=1&order=second"))'
          '.query.order])',
        );
        expect(order, '["first","second"]');
        await expectLater(
          rule.evalJS('const callbacks = [java.ajax]; callbacks.length'),
          throwsA(
            isA<AnalyzeRuleException>().having(
              (error) => error.message,
              'message',
              contains('unsupportedSyntax'),
            ),
          ),
        );
        await expectLater(
          rule.evalJS(
            'const f = java.ajax; function shadow(f) { return f(1); } '
            'shadow(x => x)',
          ),
          throwsA(
            isA<AnalyzeRuleException>().having(
              (error) => error.message,
              'message',
              contains('unsupportedSyntax'),
            ),
          ),
        );
      },
    );

    test('UTF-8 Latin1 GBK GB18030 and Big5 decode without fallback', () async {
      expect(
        await rule.evalJS('java.ajax("${server.base}/charset/utf-8")'),
        '中文',
      );
      expect(await rule.evalJS('java.ajax("${server.base}/latin1")'), 'café');
      expect(
        await rule.evalJS('java.ajax("${server.base}/charset/gbk")'),
        '中文',
      );
      expect(
        await rule.evalJS('java.ajax("${server.base}/charset/gb18030")'),
        '𠀀',
      );
      expect(
        await rule.evalJS('java.ajax("${server.base}/charset/big5")'),
        '中文',
      );

      final unknown = await rule.evalJS(
        'java.ajax("${server.base}/unknown-charset")',
      );
      expect(unknown, contains('charset decoding failed'));
    });

    test('StrResponse methods match Android safe wrappers', () async {
      final response = await rule.evalJS(
        'var r = java.connect("${server.base}/status?code=503");'
        'JSON.stringify(['
        'r.body(), r.code(), r.message(), r.isSuccessful(), r.errorBody(),'
        'r.headers().get("content-type"),'
        'r.headers().values("content-type").length,'
        'r.headers().names().has("content-type"),'
        'r.headers().toMultimap()["content-type"].length,'
        'r.raw().code, r.raw.code])',
      );
      final values = jsonDecode(response as String) as List<dynamic>;
      expect(values[0], 'status-body');
      expect(values[1], 503);
      expect(values[3], isFalse);
      expect(values[4], isNull);
      expect(values.sublist(6), [1, true, 1, 503, 503]);

      final failed = await rule.evalJS(
        'var r = java.connect("http://127.0.0.1:1/fail");'
        'JSON.stringify([r.code(), r.isSuccessful(), r.errorBody(),'
        'r.raw().code, r.body().length > 0])',
      );
      expect(jsonDecode(failed as String), [200, true, null, 200, true]);
    });

    test(
      'headerless detection and malformed bytes follow Android semantics',
      () async {
        for (final entry in const <String, String>{
          'utf-8': '中文',
          'gbk': '中文',
          'gb18030': '𠀀',
          'big5': '中文',
        }.entries) {
          expect(
            await rule.evalJS(
              'java.ajax("${server.base}/charset-auto/${entry.key}")',
            ),
            entry.value,
            reason: entry.key,
          );
        }
        for (final name in const ['utf-8', 'gbk', 'gb18030', 'big5']) {
          final value = await rule.evalJS(
            'java.ajax("${server.base}/malformed/$name")',
          );
          expect(value, contains('�'), reason: name);
        }
      },
    );

    test('structured POST bodies use JSON and strings remain raw', () async {
      Future<Map<String, dynamic>> post(
        String body, [
        String headers = '{}',
      ]) async {
        final response = await rule.evalJS(
          'java.post("${server.base}/echo", $body, $headers).body()',
        );
        return jsonDecode(response as String) as Map<String, dynamic>;
      }

      final map = await post('{"name":"value"}');
      expect(map['body'], '{"name":"value"}');
      expect(map['contentType'], contains('application/json'));

      final nested = await post('{"outer":{"items":[1,null,3]}}');
      expect(jsonDecode(nested['body'] as String), {
        'outer': {
          'items': [1, null, 3],
        },
      });

      final list = await post('[1,{"two":2},null]');
      expect(jsonDecode(list['body'] as String), [
        1,
        {'two': 2},
        null,
      ]);

      final nullBody = await post('null');
      expect(nullBody['body'], '');

      final raw = await post(jsonEncode('raw text'));
      expect(raw['body'], 'raw text');

      final form = await post(
        jsonEncode('a=hello+world'),
        '{"Content-Type":"application/x-www-form-urlencoded"}',
      );
      expect(form['body'], 'a=hello+world');
      expect(
        form['contentType'],
        contains('application/x-www-form-urlencoded'),
      );
    });

    test(
      'runtime dispose cancels real Dio requests and rejects evaluation',
      () async {
        final slowUrls = List.generate(
          6,
          (index) => '${server.base}/delay?ms=2000&dispose=$index',
        );
        final evaluation = rule.evalJS(
          'java.ajaxAll(${jsonEncode(slowUrls)}).map(r => r.body())',
        );
        final queuedRule = AnalyzeRule(
          AnalyzeRuleContext(
            source: const SimpleAnalyzeRuleSource(
              bookSourceUrl: 'http://queued.invalid',
              bookSourceName: 'E5 queued',
            ),
            baseUrl: server.base,
            scriptEngine: engine,
            networkClient: dio,
            cookieStore: cookies,
          ),
        );
        Object? queuedError;
        final queuedSettled = queuedRule
            .evalJS('java.ajax("${server.base}/delay?ms=2000&queued=1")')
            .then<void>(
              (_) => fail('queued evaluation unexpectedly succeeded'),
              onError: (Object error) {
                queuedError = error;
              },
            );
        final waitUntil = DateTime.now().add(const Duration(seconds: 2));
        while (server.active == 0 && DateTime.now().isBefore(waitUntil)) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
        expect(server.active, greaterThan(0));

        Object? evaluationError;
        final settled = evaluation.then<void>(
          (_) => fail('disposed evaluation unexpectedly succeeded'),
          onError: (Object error) {
            evaluationError = error;
          },
        );
        final stopwatch = Stopwatch()..start();
        await engine.dispose().timeout(const Duration(seconds: 1));
        stopwatch.stop();
        expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
        await settled;
        await queuedSettled;
        expect(queuedError, isA<AnalyzeRuleException>());
        expect(evaluationError, isA<AnalyzeRuleException>());
        expect(cancellationRecorder.cancelled, greaterThanOrEqualTo(2));
        final drainedUntil = DateTime.now().add(const Duration(seconds: 3));
        while (server.active != 0 && DateTime.now().isBefore(drainedUntil)) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
        expect(server.active, 0);
      },
    );

    test('timeout and channel completion cancel real slow requests', () async {
      final timeoutBody = await rule.evalJS(
        'java.connect("${server.base}/delay?ms=1000", null, 20).body()',
      );
      expect(timeoutBody, contains('timeout'));

      final result = await rule.evalJS(
        'java.connect("${server.base}/delay?ms=1000")'
        '.then(() => "late").catch(() => null); '
        'java.ajax("${server.base}/echo?channel=done")',
      );
      expect(result, contains('"channel":"done"'));

      final cancelledUntil = DateTime.now().add(const Duration(seconds: 1));
      while (cancellationRecorder.cancelled < 2 &&
          DateTime.now().isBefore(cancelledUntil)) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(cancellationRecorder.cancelled, greaterThanOrEqualTo(2));
    });

    test('unimplemented later-batch method fails explicitly', () async {
      await expectLater(
        rule.evalJS('java.downloadFile("x")'),
        throwsA(
          isA<AnalyzeRuleException>().having(
            (error) => error.message,
            'message',
            contains('not implemented'),
          ),
        ),
      );
    });
  }, skip: skip);

  group('E5 pending Promise lifecycle', () {
    test('dispose rejects one and multiple pending Promises', () async {
      for (final script in [
        'java.wait()',
        'Promise.all([java.wait(), java.wait()])',
      ]) {
        final engine = const ScriptEngineFactory().create();
        final bridge = PendingBridge();
        final evaluation = engine.eval(script, hostBridge: bridge);
        await bridge.started.future.timeout(const Duration(seconds: 2));
        await engine.dispose();
        final result = await evaluation.timeout(const Duration(seconds: 2));
        expect(result.isFailure, isTrue);
        expect(result.error!.message, contains('runtimeUnavailable'));
      }
    });

    test('dispose cancels running and rejects queued evaluation', () async {
      final engine = const ScriptEngineFactory().create();
      final runningBridge = PendingBridge();
      final queuedBridge = PendingBridge();
      final running = engine.eval('java.wait()', hostBridge: runningBridge);
      await runningBridge.started.future.timeout(const Duration(seconds: 2));
      final queued = engine.eval('java.wait()', hostBridge: queuedBridge);

      await engine.dispose().timeout(const Duration(seconds: 1));
      final results = await Future.wait([running, queued]);
      expect(results, everyElement(isA<ScriptResult>()));
      expect(
        results,
        everyElement(predicate<ScriptResult>((r) => r.isFailure)),
      );
      expect(
        results.map((result) => result.error?.code),
        everyElement(ScriptErrorCode.runtimeUnavailable),
      );
      expect(runningBridge.cancelled, 1);
      expect(queuedBridge.started.isCompleted, isFalse);
      expect(queuedBridge.cancelled, 0);
    });

    test('timeout clears pending request before dispose', () async {
      final engine = const ScriptEngineFactory().create();
      final result = await engine.eval(
        'java.wait()',
        hostBridge: PendingBridge(),
        timeout: const Duration(milliseconds: 30),
      );
      expect(result.error?.code, ScriptErrorCode.timeout);
      await engine.dispose().timeout(const Duration(seconds: 2));
    });
  }, skip: skip);
}
