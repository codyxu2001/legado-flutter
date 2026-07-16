/// JsExtensions 范围重判与分类目录（E3）+ core methods（E4）+ network methods（E5）。
///
/// Barrel export。导出：
/// - catalog / scope（E3）
/// - core methods（E4）：JsCoreExtensions + JsExtensionContext + JsUrl + errors
/// - network methods（E5）：JsNetworkExtensions
///
/// 不导出 platform impl（/impl/、generated 文件）。
library;

export 'composite_script_host_bridge.dart';
export 'js_core_extensions.dart';
export 'js_extension_catalog.dart';
export 'js_extension_context.dart';
export 'js_extension_error.dart';
export 'js_extension_scope.dart';
export 'js_network_extensions.dart';
export 'js_url.dart';
