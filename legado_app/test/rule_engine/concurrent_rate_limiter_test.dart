// ConcurrentRateLimiter 单元测试。
//
// 对应原 Android ConcurrentRateLimiter.kt。

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/rule_engine/concurrent_rate_limiter.dart';

void main() {
  setUp(() {
    ConcurrentRateLimiter.reset();
  });

  group('parseRate', () {
    test('单值格式 "N" → 每 N 毫秒 1 次', () {
      final result = ConcurrentRateLimiter.parseRate('500');
      expect(result, isNotNull);
      expect(result!.accessLimit, 1);
      expect(result.interval, 500);
    });

    test('分数格式 "N/M" → 每 M 毫秒 N 次', () {
      final result = ConcurrentRateLimiter.parseRate('3/1000');
      expect(result, isNotNull);
      expect(result!.accessLimit, 3);
      expect(result.interval, 1000);
    });

    test('"0" → 不限制（null）', () {
      expect(ConcurrentRateLimiter.parseRate('0'), isNull);
    });

    test('空字符串 → null', () {
      expect(ConcurrentRateLimiter.parseRate(''), isNull);
    });

    test('格式错误 → null', () {
      expect(ConcurrentRateLimiter.parseRate('abc'), isNull);
      expect(ConcurrentRateLimiter.parseRate('/1000'), isNull);
      expect(ConcurrentRateLimiter.parseRate('0/0'), isNull);
      expect(ConcurrentRateLimiter.parseRate('-1/100'), isNull);
    });
  });

  group('withLimit - 无限制', () {
    test('concurrentRate 为 null 直接执行', () async {
      final limiter = ConcurrentRateLimiter(key: 'src1', concurrentRate: null);
      var executed = false;
      final result = await limiter.withLimit(() async {
        executed = true;
        return 42;
      });
      expect(executed, isTrue);
      expect(result, 42);
    });

    test('concurrentRate 为 "0" 直接执行', () async {
      final limiter = ConcurrentRateLimiter(key: 'src2', concurrentRate: '0');
      final result = await limiter.withLimit(() async => 'ok');
      expect(result, 'ok');
    });

    test('concurrentRate 为空字符串直接执行', () async {
      final limiter = ConcurrentRateLimiter(key: 'src3', concurrentRate: '');
      final result = await limiter.withLimit(() async => true);
      expect(result, isTrue);
    });

    test('key 为 null 直接执行', () async {
      final limiter = ConcurrentRateLimiter(key: null, concurrentRate: '500');
      final result = await limiter.withLimit(() async => 1);
      expect(result, 1);
    });
  });

  group('withLimit - 有限制', () {
    test('首次访问立即执行', () async {
      final limiter = ConcurrentRateLimiter(
        key: 'rate-src1',
        concurrentRate: '1000',
      );
      final start = DateTime.now().millisecondsSinceEpoch;
      await limiter.withLimit(() async => null);
      final elapsed = DateTime.now().millisecondsSinceEpoch - start;
      expect(elapsed < 100, isTrue);
    });

    test('窗口内第 2 次访问需等待（单值模式）', () async {
      final limiter = ConcurrentRateLimiter(
        key: 'rate-src2',
        concurrentRate: '200',
      );
      await limiter.withLimit(() async => null);
      // 第 2 次应等待约 200ms
      final start = DateTime.now().millisecondsSinceEpoch;
      await limiter.withLimit(() async => null);
      final elapsed = DateTime.now().millisecondsSinceEpoch - start;
      expect(elapsed >= 150, isTrue, reason: '应等待至少 150ms，实际 $elapsed ms');
    });

    test('分数模式 N/M 窗口内允许 N 次', () async {
      final limiter = ConcurrentRateLimiter(
        key: 'rate-src3',
        concurrentRate: '3/1000',
      );
      // 前 3 次应立即执行
      for (var i = 0; i < 3; i++) {
        final start = DateTime.now().millisecondsSinceEpoch;
        await limiter.withLimit(() async => null);
        final elapsed = DateTime.now().millisecondsSinceEpoch - start;
        expect(elapsed < 50, isTrue, reason: '第 ${i + 1} 次不应等待');
      }
      // 第 4 次需等待
      final start = DateTime.now().millisecondsSinceEpoch;
      await limiter.withLimit(() async => null);
      final elapsed = DateTime.now().millisecondsSinceEpoch - start;
      expect(elapsed >= 100, isTrue, reason: '第 4 次应等待，实际 $elapsed ms');
    });
  });

  group('updateConcurrentRate', () {
    test('更新全局并发率配置', () {
      ConcurrentRateLimiter.updateConcurrentRate('global-src', '5/2000');
      expect(ConcurrentRateLimiter.records.containsKey('global-src'), isTrue);
      final record = ConcurrentRateLimiter.records['global-src']!;
      expect(record.accessLimit, 5);
      expect(record.interval, 2000);
    });

    test('格式错误不更新', () {
      ConcurrentRateLimiter.records['bad-src'] = ConcurrentRecord(
        time: 0,
        accessLimit: 1,
        interval: 100,
        frequency: 0,
      );
      ConcurrentRateLimiter.updateConcurrentRate('bad-src', 'xxx');
      // 原记录应保留
      final record = ConcurrentRateLimiter.records['bad-src']!;
      expect(record.interval, 100);
    });
  });

  group('ConcurrentException', () {
    test('toString 包含消息和等待时间', () {
      const e = ConcurrentException('测试', waitTime: 500);
      expect(e.toString(), contains('测试'));
      expect(e.toString(), contains('500'));
      expect(e.waitTime, 500);
    });
  });
}
