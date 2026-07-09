/// 应用基础异常类型。
///
/// 后续 batch 在此层级下派生具体异常
/// （NetworkException/SourceException/JsException/StorageException/
/// ParseException/PermissionException/UnsupportedException）。
/// 当前仅占位，不迁移 Android 错误码。
class AppException implements Exception {
  const AppException(this.message, {this.cause, this.stackTrace});

  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => 'AppException: $message';
}
