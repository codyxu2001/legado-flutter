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
      } else if (request.uri.path == '/latin1') {
        request.response
          ..headers.contentType = ContentType(
            'text',
            'plain',
            charset: 'iso-8859-1',
          )
          ..add(latin1.encode('café'));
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
            }),
          );
      }
      await request.response.close();
    } finally {
      active--;
    }
  }

  Future<void> close() => server.close(force: true);
}

class PendingBridge implements ScriptHostBridge {
  final started = Completer<void>();

  @override
  Set<String> get methodNames => const {'wait'};
  @override
  Set<String> get asyncMethodNames => const {'wait'};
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
    late ScriptEngine engine;
    late AnalyzeRule rule;

    setUp(() async {
      server = await LocalServer.start();
      database = AppDatabase(openInMemoryDatabaseConnection());
      cookies = CookieStore(database.cookieDao);
      dio = createDio(cookieStore: cookies, maxRetries: 0);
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
      expect(partialValues[1], [200, -4, false]);
      expect(partialValues[2], [200, isA<int>(), true]);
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
