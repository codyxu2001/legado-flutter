import 'dart:developer' as developer;

/// 基础日志封装。
///
/// 当前仅转发到 `dart:developer` log；不接入 Sentry/Firebase（后续 batch）。
/// 不使用 print（遵守 A2 lint avoid_print 规则）。
class AppLogger {
  const AppLogger();

  void debug(String message, {Object? error, StackTrace? stackTrace}) =>
      _log(message, level: 500, error: error, stackTrace: stackTrace);

  void info(String message, {Object? error, StackTrace? stackTrace}) =>
      _log(message, level: 800, error: error, stackTrace: stackTrace);

  void warning(String message, {Object? error, StackTrace? stackTrace}) =>
      _log(message, level: 900, error: error, stackTrace: stackTrace);

  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      _log(message, level: 1000, error: error, stackTrace: stackTrace);

  void _log(
    String message, {
    required int level,
    Object? error,
    StackTrace? stackTrace,
  }) => developer.log(
    message,
    level: level,
    name: 'legado',
    error: error,
    stackTrace: stackTrace,
  );
}
