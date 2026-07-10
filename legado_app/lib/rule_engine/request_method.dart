// HTTP 请求方法枚举。
//
// 对应原 Android `help/http/RequestMethod.kt`。
// 范围 v2：仅 GET/POST/HEAD（书源搜索/正文抓取所需）。

/// 书源请求方法。
///
/// AnalyzeUrl 解析 `UrlOption.method` 时使用。
enum RequestMethod {
  /// GET 请求（默认）。
  get,

  /// POST 请求（表单/JSON body）。
  post,

  /// HEAD 请求（仅获取响应头）。
  head;

  /// 从字符串解析方法（大小写不敏感）。
  ///
  /// 对应 Kotlin `when (it.uppercase()) { "POST" -> POST; "HEAD" -> HEAD; else -> GET }`。
  /// 未知值回退到 [get]。
  static RequestMethod fromString(String? value) {
    if (value == null) return RequestMethod.get;
    switch (value.toUpperCase()) {
      case 'POST':
        return RequestMethod.post;
      case 'HEAD':
        return RequestMethod.head;
      default:
        return RequestMethod.get;
    }
  }
}
