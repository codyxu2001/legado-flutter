/// JsExtensions 方法范围与优先级分类（E3）。
///
/// 本文件只定义范围重判的元数据，不实现任何 JsExtensions 方法。
/// 用于 E4-E7 实现分批规划，以及 F1 AnalyzeRule / H5 WebView 的依赖标记。
library;

/// JsExtensions 方法的范围分类。
///
/// 对齐 E3 batch 目标：判断每个方法是否属于文本阅读主链路。
enum JsExtensionScope {
  /// 属于 MVP 文本阅读主链路，必须在 E4-E7 中实现。
  inScope,

  /// 属于 MVP 但可延后到 MVP 后期或 MVP+1 实现，不阻塞主链路验证。
  deferred,

  /// 不属于 MVP 范围（TTS / RSS / 字典 / 规则订阅 / 漫画 / 音视频 / 弹幕 / 歌词 /
  /// 完整 MediaSession），不实现。
  outOfScope,

  /// Flutter 侧已有等价服务（D3 CookieStore / D5 CryptoService / D6 AnalyzeUrl /
  /// D1 dio / B2 storage），E4-E7 实现时直接委托，不重复造轮子。
  replacedByExistingService,

  /// 依赖 H5 WebView / BackstageWebView，在 E4-E7 中不直接实现，
  /// 标记后由 H3/H5 阶段补齐。
  requiresWebView,

  /// 依赖 D1/D6 网络层，E5 实现时委托 AnalyzeUrl / dio。
  requiresNetwork,

  /// 依赖 D3 CookieStore，E5 实现时委托。
  requiresCookie,

  /// 依赖 Flutter drift 数据库，E4-E7 中按需注入 DAO。
  requiresDatabase,
}

/// JsExtensions 方法的实现批次优先级。
///
/// 对齐 migration_plan.md 的 E4-E7 分批：
/// - E4：接口分类（core 宿主上下文 / 源信息 / 工具方法）
/// - E5：网络 / cookie（依赖 D1/D3/D6）
/// - E6：文件 / 编码 / 加解密（依赖 B2/D5）
/// - E7：解析 / 日志 / 调试 / WebView 登录（依赖 F1/H3）
enum JsExtensionPriority {
  /// E4 core：源上下文 / 源信息 / 工具方法（getSource/getTag/toURL/toNumChapter 等）。
  e4Core,

  /// E5 网络 + cookie：ajax/connect/get/head/post/getCookie（依赖 D1/D3/D6）。
  e5CookieNetwork,

  /// E6 文件 + 编码 + 加解密：cacheFile/downloadFile/readFile/base64/aes/des/
  /// hex/encodeURI/htmlFormat/strToBytes/bytesToStr/timeFormat/t2s/s2t/
  /// 压缩/archive（依赖 B2/D5）。
  e6RuleBridge,

  /// E7 兼容性 + 调试 + WebView 登录：webView*/startBrowser/getVerificationCode/
  /// log/toast/openUrl/randomUUID/androidId/queryTTF/replaceFont/importScript
  /// （依赖 F1/H3）。
  e7Compatibility,

  /// 延后到 MVP 后期或 MVP+1，不阻塞 E4-E7。
  later,

  /// 排除：out-of-scope，不实现。
  excluded,
}

/// JsExtensions 方法分类目录条目。
///
/// 每个条目描述一个 Android JsExtensions / JsEncodeUtils 方法的范围判定。
class JsExtensionCatalogItem {
  const JsExtensionCatalogItem({
    required this.name,
    required this.androidSignature,
    required this.category,
    required this.scope,
    required this.priority,
    required this.dependencies,
    required this.reason,
    required this.targetBatch,
    this.replacement,
  });

  /// 方法名（与 Android 侧 fun 名称一致，不含重载）。
  final String name;

  /// Android 侧方法签名摘要（用于核对，不完全复制 Kotlin 签名）。
  final String androidSignature;

  /// 功能分类（网络 / cookie / 文件 / 加解密 / 编码 / 时间 / WebView /
  /// 压缩 / 字体 / UI / 配置 / 日志 / 源上下文 / 工具 / 视频 / 浏览器）。
  final String category;

  /// 范围分类。
  final JsExtensionScope scope;

  /// 实现优先级 / 批次。
  final JsExtensionPriority priority;

  /// 依赖列表（D1/D3/D5/D6/E1/E2/F1/H3/H5/B2/C10 等）。
  final List<String> dependencies;

  /// Flutter 侧替代实现（若 replacedByExistingService）。
  final String? replacement;

  /// 范围判定的理由。
  final String reason;

  /// 目标实现批次（E4/E5/E6/E7/later/excluded）。
  final String targetBatch;
}
