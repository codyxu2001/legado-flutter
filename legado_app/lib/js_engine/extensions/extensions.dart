/// JsExtensions 范围重判与分类目录（E3）+ core methods 实现（E4）。
///
/// Barrel export。导出：
/// - catalog / scope（E3）
/// - core methods（E4）：JsCoreExtensions + JsExtensionContext + JsUrl + errors
///
/// 不导出 platform impl（/impl/、generated 文件）。
library;

// E4 core methods
export 'js_core_extensions.dart';
// E3 catalog / scope
export 'js_extension_catalog.dart';
export 'js_extension_context.dart';
export 'js_extension_error.dart';
export 'js_extension_scope.dart';
export 'js_url.dart';
