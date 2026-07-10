// 书源并发率限制器。
//
// 对应原 Android `help/ConcurrentRateLimiter.kt`。
//
// 书源可配置并发率（concurrentRate），格式：
// - "N" — 每 N 毫秒允许 1 次访问
// - "N/M" — 每 M 毫秒允许 N 次访问
//
// 纯 Dart 实现，使用 Future.delayed 替代 Kotlin 的 delay/sleep。
// 不依赖 dart:io / package:flutter。

import 'dart:async';

/// 并发记录（对应 Kotlin `AnalyzeUrl.ConcurrentRecord`）。
class ConcurrentRecord {
  ConcurrentRecord({
    required this.time,
    required this.accessLimit,
    required this.interval,
    required this.frequency,
  });

  /// 本轮窗口起始时间（毫秒时间戳）。
  int time;

  /// 窗口内允许访问次数。
  final int accessLimit;

  /// 窗口时长（毫秒）。
  final int interval;

  /// 当前窗口已访问次数。
  int frequency;
}

/// 并发限制异常。
class ConcurrentException implements Exception {
  const ConcurrentException(this.message, {required this.waitTime});

  final String message;

  /// 需要等待的毫秒数。
  final int waitTime;

  @override
  String toString() => 'ConcurrentException: $message (wait ${waitTime}ms)';
}

/// 书源并发率限制器。
///
/// 对应 Kotlin `ConcurrentRateLimiter`。
///
/// 每个 [ConcurrentRateLimiter] 绑定一个书源 key 和并发率配置。
/// 调用 [withLimit] 时判断是否超出并发限制，超出则等待。
///
/// 全局记录表 [ConcurrentRateLimiter.records] 用于跨实例共享状态
/// （同一书源的多个 AnalyzeUrl 实例共享并发计数）。
class ConcurrentRateLimiter {
  ConcurrentRateLimiter({this.key, this.concurrentRate});

  /// 书源标识（对应 `source.getKey()`）。
  final String? key;

  /// 并发率配置字符串。
  ///
  /// 格式：
  /// - "0" 或空 → 不限制
  /// - "N" → 每 N 毫秒 1 次
  /// - "N/M" → 每 M 毫秒 N 次
  final String? concurrentRate;

  /// 全局并发记录表（对应 Kotlin `concurrentRecordMap`）。
  static final Map<String, ConcurrentRecord> records = {};

  /// 解析并发率字符串。
  ///
  /// 返回 (accessLimit, interval) 或 null（不限制/格式错误）。
  static ({int accessLimit, int interval})? parseRate(String rate) {
    final rateIndex = rate.indexOf('/');
    if (rateIndex > 0) {
      final accessLimit = int.tryParse(rate.substring(0, rateIndex));
      final interval = int.tryParse(rate.substring(rateIndex + 1));
      if (accessLimit == null ||
          interval == null ||
          accessLimit <= 0 ||
          interval <= 0) {
        return null;
      }
      return (accessLimit: accessLimit, interval: interval);
    }
    final n = int.tryParse(rate);
    if (n != null && n > 0) {
      return (accessLimit: 1, interval: n);
    }
    return null;
  }

  /// 更新全局并发率配置（对应 Kotlin `updateConcurrentRate`）。
  static void updateConcurrentRate(String key, String concurrentRate) {
    final parsed = parseRate(concurrentRate);
    records.compute(key, (current) {
      if (parsed == null) return current;
      return ConcurrentRecord(
        time: current?.time ?? DateTime.now().millisecondsSinceEpoch,
        accessLimit: parsed.accessLimit,
        interval: parsed.interval,
        frequency: current?.frequency ?? 0,
      );
    });
  }

  /// 清空全局记录表（测试用）。
  static void reset() => records.clear();

  /// 判断是否允许立即访问，返回需等待的毫秒数（0 表示可立即访问）。
  ///
  /// 对应 Kotlin `fetchStart`。
  int _fetchStart() {
    if (concurrentRate == null ||
        concurrentRate!.isEmpty ||
        concurrentRate == '0') {
      return 0;
    }
    final effectiveKey = key;
    if (effectiveKey == null) return 0;

    final parsed = parseRate(concurrentRate!);
    if (parsed == null) return 0;

    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = records[effectiveKey];

    if (existing == null) {
      records[effectiveKey] = ConcurrentRecord(
        time: now,
        accessLimit: parsed.accessLimit,
        interval: parsed.interval,
        frequency: 1,
      );
      return 0;
    }

    final nextTime = existing.time + existing.interval;
    if (now >= nextTime) {
      // 已过窗口，重置
      existing.time = now;
      existing.frequency = 1;
      return 0;
    }
    if (existing.frequency < existing.accessLimit) {
      existing.frequency++;
      return 0;
    }
    return nextTime - now;
  }

  /// 获取并发记录，必要时等待。
  ///
  /// 对应 Kotlin `getConcurrentRecord`。
  Future<ConcurrentRecord?> getConcurrentRecord() async {
    while (true) {
      final waitTime = _fetchStart();
      if (waitTime <= 0) {
        final k = key;
        return k == null ? null : records[k];
      }
      await Future<void>.delayed(Duration(milliseconds: waitTime));
    }
  }

  /// 在并发限制下执行 [block]。
  ///
  /// 对应 Kotlin `withLimit`。
  Future<T> withLimit<T>(Future<T> Function() block) async {
    await getConcurrentRecord();
    return block();
  }
}

/// Map 扩展：compute 方法（模拟 Kotlin ConcurrentHashMap.compute）。
extension on Map<String, ConcurrentRecord> {
  void compute(String key, ConcurrentRecord? Function(ConcurrentRecord?) fn) {
    final old = this[key];
    final result = fn(old);
    if (result == null) {
      remove(key);
    } else {
      this[key] = result;
    }
  }
}
