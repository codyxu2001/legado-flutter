# JS 引擎平台可用性

> E2 产出：flutter_js 五平台实测记录。
> 范围：仅记录 flutter_js / QuickJS / JavaScriptCore 可用性，不涉及 JsExtensions。

## flutter_js 0.8.7

- 包：`flutter_js: ^0.8.1`（实际解析 0.8.7）
- 运行时：
  - Android：QuickJS via Dart FFI
  - iOS：JavaScriptCore（系统内置）
  - macOS：JavaScriptCore（系统内置）
  - Windows：QuickJS via FFI
  - Linux：QuickJS via FFI

## E2 实测结论

| 平台 | 状态 | 验证方式 | 说明 |
|---|---|---|---|
| Linux | ✅ runtime 可加载 | flutter test + LIBQUICKJSC_TEST_PATH | flutter_js 自带预编译 libquickjs_c_bridge_plugin.so（x86-64），通过 LIBQUICKJSC_TEST_PATH 环境变量指向后 FFI 加载成功。QuickJsRuntime2 创建成功，eval 1+1=2、字符串拼接、JSON parse/stringify、function call、throw/error 全部真实通过。825 passed, 2 skipped（skip 为 runtime 可用时的不可用分支测试）。注：flutter build linux --debug 因 tray_manager 缺 ayatana-appindicator3-dev 失败，但不影响 flutter test 验证。 |
| Android | 🧪 未验证 | — | 当前 Linux 环境无 Android SDK/NDK |
| iOS | 🧪 未验证 | — | 当前 Linux 环境无法构建 iOS |
| macOS | 🧪 未验证 | — | 当前 Linux 环境无法构建 macOS |
| Windows | 🧪 未验证 | — | 当前 Linux 环境无法构建 Windows |

### Linux 验证环境配置

```bash
# flutter_js 自带预编译 .so，路径：
# ~/.pub-cache/hosted/pub.dev/flutter_js-<version>/linux/shared/libquickjs_c_bridge_plugin.so
# 测试时需设置环境变量（flutter test 会自动设 FLUTTER_TEST=true）：
export LIBQUICKJSC_TEST_PATH="/home/mi/.pub-cache/hosted/pub.dev/flutter_js-0.8.7/linux/shared/libquickjs_c_bridge_plugin.so"
flutter test
```

### Linux build 说明

`flutter build linux --debug` 因 tray_manager 缺少 `ayatana-appindicator3-dev`（无 .so 软链、无 .pc 文件）而构建失败。**这与 flutter_js 无关**——flutter_js 自带预编译 .so，仅 `flutter test` 即可验证 runtime。如需完整 Linux build，安装系统依赖：

```bash
sudo apt install -y libayatana-appindicator3-dev
```

## 接入架构

```
ScriptEngine（抽象接口）
├── FlutterJsScriptEngine（flutter_js 适配）
│   ├── eval / call / compile / bindObject / onLog / dispose
│   ├── probe() → ScriptEngineCapability
│   └── tryCreate() → FlutterJsScriptEngine? (null on FFI failure)
└── MockScriptEngine（测试用，内存存储）

ScriptEngineFactory
├── create(mode: auto) → 优先 flutter_js，不可用回退 mock
├── create(mode: flutterJs) → flutter_js，不可用回退 mock（forceFlutterJs=true 时抛异常）
├── create(mode: mock) → 强制 mock
└── probeCapability() → ScriptEngineCapability

ScriptEngineCapability
├── available: bool（runtime 可用且 eval 1+1=2）
├── platform: String
├── runtimeName: String（QuickJsRuntime2 / JavascriptCoreRuntime）
├── unavailableReason: String?（FFI 库缺失等）
└── probeResult: String?（eval 结果）
```

## 后续验证建议

1. **Linux**：安装 `ayatana-appindicator3-0.1`（`sudo apt install libayatana-appindicator3-dev`），重新 `flutter build linux --debug` 生成 .so，设置 `LIBQUICKJSC_TEST_PATH`，运行 `flutter test` 验证真实 JS 执行。
2. **Android**：在 Android Studio / Flutter 环境构建 APK，验证 QuickJS FFI 加载。
3. **iOS/macOS**：在 macOS 环境构建，验证 JavaScriptCore。
4. **Windows**：在 Windows 环境构建，验证 QuickJS FFI + PATH 配置。

## Fallback 方案

若某平台 flutter_js 不可用：
- ScriptEngineFactory auto 模式自动回退 MockScriptEngine（不执行真实 JS）
- 后续可自研 `legado/js_engine` 原生桥（MethodChannel + EventChannel）
- Dart 侧 ScriptEngine 接口不变，业务代码无感知

## E3 JsExtensions 范围重判

E3 完成了 JsExtensions / JsEncodeUtils 的范围重判与分批规划，产出 `lib/js_engine/extensions/` 目录。

### 方法总数
- JsExtensions.kt：67 唯一方法（102 含重载）
- JsEncodeUtils.kt：27 唯一方法（30 含重载）
- 总计：94 唯一方法 / 132 含重载

### 范围分布
| scope | 数量 | 说明 |
|---|---|---|
| inScope | 40 | MVP 主链路 |
| replacedByExistingService | 28 | 委托 D5/D3/D6 |
| requiresNetwork | 7 | 依赖 D1/D6 |
| requiresWebView | 6 | 依赖 H3/H5 |
| requiresCookie | 1 | 依赖 D3 |
| deferred | 8 | 字体/rar/7z |
| outOfScope | 1 | openVideoPlayer |

### 批次分布
| batch | 方法数 | 内容 |
|---|---|---|
| E4 | 4 | getSource/getTag/toNumChapter/toURL |
| E5 | 8 | ajax/ajaxAll/ajaxTestAll/connect/get/head/post/getCookie |
| E6 | 40+ | 文件/编码/加解密/压缩/时间/中文转换 |
| E7 | 13+ | 日志/调试/WebView/配置/UI/平台标识 |
| later | 8 | 字体/rar/7z |
| excluded | 1 | openVideoPlayer |

### 关键判定
- openVideoPlayer：outOfScope + excluded（MVP 不迁移音视频）
- t2s/s2t：inScope（中文繁简转换，非听书 TTS）
- JsEncodeUtils 全部：replacedByExistingService + 依赖 D5 CryptoService
- WebView 6 方法：requiresWebView + E7，依赖 H3/H5
- 字体/rar/7z 8 方法：deferred + later

## E4 JsExtensions core methods

E4 实现了 4 个 core methods，不依赖 flutter_js runtime，纯 Dart 实现。

### 实现文件
- `lib/js_engine/extensions/js_core_extensions.dart`：JsCoreExtensions 类
- `lib/js_engine/extensions/js_extension_context.dart`：JsExtensionContext
- `lib/js_engine/extensions/js_extension_error.dart`：错误模型
- `lib/js_engine/extensions/js_url.dart`：JsUrl

### 方法实现
| 方法 | Android 签名 | E4 行为 |
|---|---|---|
| getSource | `fun getSource(): BaseSource?` | 返回 map 快照（bookSourceUrl/bookSourceName/tag/key），不返回可调用对象 |
| getTag | `fun getTag(): String?` | 显式 tag > source.tag（= bookSourceName）> ruleName > null |
| toNumChapter | `fun toNumChapter(s: String?): String?` | 正则 `第(.+?)章` + stringToInt（支持中文数字，不支持罗马数字） |
| toURL | `fun toURL(url, baseUrl): JsURL` | 返回 JsUrl（host/origin/pathname/searchParams），使用 D6 getAbsoluteURL 统一 URL 解析 |

### @JavascriptInterface 复核结论
- 全仓库 114 个 @JavascriptInterface 注解
- E3 catalog 94 unique 方法无重复
- getSource/getTag/toURL 无 @JavascriptInterface 注解，但 Rhino 暴露所有 public 方法
- E3 catalog 分类正确，无需修正

### 调用协议
- `JsCoreExtensions.invoke(method, args)` 统一入口
- 错误分类：unknownMethod / invalidArguments / missingContext / conversionError
- 不直接绑定 flutter_js API

### E4-fix 修复内容
- getTag 对齐 Android `AnalyzeRule.getTag() = source?.getTag() ?: ruleName`
- AnalyzeRuleSource 新增 `bookSourceName` 字段
- AnalyzeRuleContext / JsExtensionContext 新增 `ruleName` 字段
- getSource 快照新增 `bookSourceName` 字段（4 字段：bookSourceUrl/bookSourceName/tag/key）
- source 快照增加安全 Proxy，仅兼容 `source.getTag()`；未知方法明确失败，敏感字段不进入快照
- toURL 改用 D6 `getAbsoluteURL` 统一 URL 解析（不再维护第二套规则）
- 差异记录：D108（安全快照 + getTag Proxy）/ D109（getTag fallback 已修复）/ D110（toURL 使用 D6 工具，缩小差异）/ D111（bookSourceName 字段新增）

### E5 依赖状态（校正）
- D1-D11 均已完成（不是 pending）
- D1：dio 网络骨架（done）
- D2：network interceptors（done）
- D3：CookieStore（done）
- D4：proxy/TLS/platform network（done）
- D6：AnalyzeUrl（done）
- E5 正确前置依赖已具备：D1/D2/D3/D4/D6 + E4 core/error protocol
- 真实网络集成测试尚未完成可作为风险，但基础 batch 已完成

### E5-E7 仍未实现
- E5：ajax/get/post/head/connect/ajaxAll/ajaxTestAll/getCookie（前置依赖已具备，可启动）
- E6：文件/编码/加解密 40+ 方法
- E7：日志/调试/WebView 13+ 方法
