// JsExtensions 调用错误模型（E4 + E5）。
//
// 对应 Android 端 Rhino / WebView JS bridge 中 JS 调用 JsExtensions 方法时
// 可能抛出的异常。Android 端未做错误分类，这里按 batch 要求做最小分类。
//
// E4 范围：
// - unknownMethod / invalidArguments / missingContext / conversionError
// - 错误消息不包含 Cookie、密码、敏感 header、全文内容
//
// E5 范围新增：
// - networkError / timeout / httpError / cookieError
// - 网络错误不暴露 Cookie/密码/Authorization/正文

/// JsExtensions 调用错误类型。
enum JsExtensionErrorKind {
  /// 未知方法名（catalog 中不存在或当前 batch 未实现）。
  unknownMethod,

  /// 参数数量或类型错误。
  invalidArguments,

  /// 缺少必需的上下文（如 getSource 时未注入 source）。
  missingContext,

  /// 值转换失败（如 toURL 无法解析 baseUrl）。
  conversionError,

  /// JS 运行时不可用（E5+ 才会触发，E4 不产生）。
  runtimeUnavailable,

  /// 网络请求失败（连接错误、DNS 失败等）。
  networkError,

  /// 请求超时。
  timeout,

  /// HTTP 错误（非 2xx 状态码）。
  httpError,

  /// Cookie 操作失败。
  cookieError,
}

/// JsExtensions 调用异常。
class JsExtensionError implements Exception {
  const JsExtensionError(
    this.kind,
    this.message, {
    this.methodName,
    this.cause,
  });

  final JsExtensionErrorKind kind;

  /// 错误消息（已脱敏，不含 Cookie/密码/敏感 header/全文内容）。
  final String message;

  /// 触发错误的方法名（如 getSource / toURL）。
  final String? methodName;

  /// 原始异常（仅日志，不序列化给 JS）。
  final Object? cause;

  @override
  String toString() {
    final m = methodName == null ? '' : ' method=$methodName';
    return 'JsExtensionError(${kind.name}$m): $message';
  }
}
