# 插件兼容性矩阵 — Android → Flutter 迁移

> 阶段：第二阶段（flutter-cross-platform-targets）
> 平台列：A=Android / i=iOS / W=Windows / m=macOS / L=Linux/Ubuntu
> 图例：✅ 官方支持 / ⚠️ 待确认或部分 / ❌ 不支持 / 🔁 经由另一包支持 / 🧪 需第五阶段实测
> 规则：不支持平台必须给替代/自研 bridge/降级/写入 known_differences。版本号省略，选型时取最新 stable。

## 1. 网络与协议

| 候选 plugin | A | i | W | m | L | 用途 | 缺失平台对策 |
|---|---|---|---|---|---|---|---|
| dio | ✅ | ✅ | ✅ | ✅ | ✅ | HTTP 客户端+拦截器（替代 OkHttp） | 纯 Dart，五平台 |
| dio_cookie_jar | ✅ | ✅ | ✅ | ✅ | ✅ | cookie 管理（替代 CookieStore） | 纯 Dart |
| (自研) webdav_client | ✅ | ✅ | ✅ | ✅ | ✅ | WebDav（替代自研 lib/webdav） | dio+xml 自研 |
| native_dio_adapter / cupertino_http | ✅ | ✅ | ✅ | ✅ | ✅ | 平台原生 HTTP 栈（可选，替代 Cronet） | 桌面用 native_dio_adapter(cronet 仅 A/i，桌面降级) |
| cronet_http | ✅ | ✅ | ❌ | ❌ | ❌ | Cronet | **桌面无**→整体退化为 dio，写入 known_differences |
| (自研) JsEncode/crypto | ✅ | ✅ | ✅ | ✅ | ✅ | 加解密（替代 hutool-crypto） | pointycastle+crypto 纯 Dart |

> Cronet 决策：经第一阶段判断，书源对 Cronet 硬依赖度待确认。默认方案：**全平台用 dio**，放弃 Cronet；若实测发现部分书源必须 Cronet 指纹，则 Android/iOS 用 cronet_http，桌面降级并写入 known_differences。

## 2. JS 引擎（核心）

> 第五阶段实测结论（2026/07）：**flutter_js** 基于 QuickJS via FFI，知识上支持 Android/iOS/Windows/macOS/Linux。桌面成熟度**待实测**。首选 flutter_js 全平台统一 QuickJS（行为一致性高，利于书源兼容）；fallback 自研 `legado/js_engine` 原生 JS 桥。
>
> E2 实测结论（2026/07/10，partial platform validation）：已接入 flutter_js 0.8.7 + FlutterJsScriptEngine + capability 探测 + factory。**Linux runtime 已真实加载并执行 JS**：通过 `LIBQUICKJSC_TEST_PATH` 指向 flutter_js 0.8.7 预编译 `libquickjs_c_bridge_plugin.so`，QuickJsRuntime2 创建成功，eval 1+1=2 / 字符串拼接 / JSON parse/stringify / function call / throw/error 全部真实通过，881 passed 2 skipped。Android/iOS/macOS/Windows 未在当前 Linux 环境构建，待对应平台环境验证。注：`flutter build linux --debug` 仍受 tray_manager 缺 ayatana-appindicator3-dev 系统依赖影响（与 flutter_js runtime 无关，flutter test 已验证 runtime 可用）。

| 候选 plugin | A | i | W | m | L | 用途 | 缺失平台对策 |
|---|---|---|---|---|---|---|---|
| flutter_js (QuickJS FFI) | 🧪 | 🧪 | 🧪 | 🧪 | ✅runtime | JS 书源引擎首选 | **桌面待实测**；不支持→自研 `legado/js_engine` 桥。E2 已接入代码，Linux runtime 已真实验证通过；Linux `flutter build linux` 仍受 tray_manager 系统依赖影响（非 flutter_js 问题） |
| (自研 bridge) JS 引擎 | ✅ | ✅ | ✅ | ✅ | ✅ | 各平台原生 JS 运行时 fallback | A:QuickJS/JVM; i/m:JavaScriptCore; W:QuickJS; L:QuickJS。统一 MC+EC |
| (备选) WebView JS | ✅ | ✅ | ✅ | ✅ | ✅ | 仅 WebView 场景 | 性能差，桥复杂 |

### P2 四平台插件 smoke 准备（2026/07/14）

可执行入口：`integration_test/platform_plugin_smoke_test.dart`。该入口真实执行：

1. `flutter_js` production/auto runtime 创建及 `6 * 7 = 42`。
2. `shared_preferences` 写入、读取、删除 round trip。
3. `flutter_secure_storage` 写入、读取、删除 round trip。

| 平台 | 注册/配置静态检查 | 实测状态 | 执行命令 | 额外验收点 |
|---|---|---|---|---|
| Android | 三类插件均在 GeneratedPluginRegistrant | pending | `flutter test integration_test/platform_plugin_smoke_test.dart -d <android-device-id>` | release ABI、EncryptedSharedPreferences、应用重启后读取 |
| iOS | 三类插件均在 GeneratedPluginRegistrant | pending | `flutter test integration_test/platform_plugin_smoke_test.dart -d <ios-device-id>` | 真机签名、Keychain entitlement、冷启动读取 |
| macOS | 三类插件均在 GeneratedPluginRegistrant.swift；Debug/Release 已按锁定插件要求配置 keychain-access-groups | pending | `flutter test integration_test/platform_plugin_smoke_test.dart -d macos` | sandbox/Keychain 实际授权、universal architecture |
| Windows | flutter_js/SecureStorage 有原生注册；SharedPreferences 使用 federated Dart 实现 | pending | `flutter test integration_test/platform_plugin_smoke_test.dart -d windows` | x64/arm64 DLL 打包、DPAPI、安装包环境读取 |

当前 Linux 的 QuickJS 测试结果不得替代以上四个平台。只有在对应目标平台执行入口并保存日志后，才能把该平台从 `pending` 改为 verified。

> **JS 引擎决策（最大阻塞点）**：
> - 首选 flutter_js 全平台；若桌面实测不支持，则自研 `script_engine` plugin：移动端 flutter_js、桌面各平台原生 JS（JavaScriptCore on macOS/iOS、QuickJS/V8 on Windows/Linux），经统一 Dart 接口 + MethodChannel 调用。
> - 无论选型，`JsExtensions` 宿主 API 必须 Dart 侧重写并一比一注入 JS（请求/加解密/cookie/html/json/regex/源操作/文件/缓存/base64/编码）。
> - 第五阶段产出 `platform_api_contract.md`（JS↔Dart 桥契约）。

## 3. 数据与存储

| 候选 plugin | A | i | W | m | L | 用途 | 缺失平台对策 |
|---|---|---|---|---|---|---|---|
| drift | ✅ | ✅ | ✅ | ✅ | ✅ | 数据库（替代 Room），编译期 SQL+迁移 | 纯 Dart + sqlite3 |
| sqlite3_flutter_libs | ✅ | ✅ | ✅ | ✅ | ✅ | sqlite 原生库 | 五平台 |
| sqlite3 (ffi) | ✅ | ✅ | ✅ | ✅ | ✅ | 桌面/测试 ffi | 桌面用 ffi，移动用 libs |
| shared_preferences | ✅ | ✅ | ✅ | ✅ | ✅ | KV（替代 SharedPreferences） | 五平台 |
| flutter_secure_storage | ✅ | ✅ | ✅ | ✅ | ⚠️ | 敏感配置（WebDAV 密码，C10） | A:EncryptedSharedPreferences; i:Keychain; W:DPAPI; m:Keychain; L:libsecret(需 libsecret-1-dev + gnome-keyring/kwalletd5) |
| path_provider | ✅ | ✅ | ✅ | ✅ | ✅ | 平台目录 | 五平台 |
| file_picker | ✅ | ✅ | ✅ | ✅ | ✅ | 文件选择（替代 SAF 选择） | 五平台 |
| (自研) FileService | ✅ | ✅ | ✅ | ✅ | ✅ | 存储路径/SAF/外部存储抽象 | A:SAF+外部存储; i:沙盒; W:AppData; m:AppSupport; L:XDG |
| share_plus | ✅ | ✅ | ✅ | ✅ | ✅ | 分享（替代 PROCESS_TEXT/SEND） | 五平台 |
| archive | ✅ | ✅ | ✅ | ✅ | ✅ | 压缩解压（替代 libarchive） | zip/tar 纯 Dart；rar/7z ⚠️→差异 |

## 4. 媒体与朗读

| 候选 plugin | A | i | W | m | L | 用途 | 缺失平台对策 |
|---|---|---|---|---|---|---|---|
| media_kit + media_kit_video | ✅ | ✅ | ✅ | ✅ | ✅ | 视频/音频播放（替代 GSY/ExoPlayer） | libmpv 桌面，ExoPlayer/AVPlayer 移动 |
| media_kit_libs_*_video/audio | ✅ | ✅ | ✅ | ✅ | ✅ | 平台原生解码库 | 五平台分别引入 |
| just_audio | ✅ | ✅ | 🔁 | 🔁 | 🔁 | 音频播放（HTTP TTS/有声书） | 桌面经 just_audio_media_kit |
| just_audio_media_kit | — | — | ✅ | ✅ | ✅ | just_audio 桌面后端 | Linux 需 libmpv |
| audio_service | ✅ | ✅ | 🧪 | 🧪 | 🧪 | MediaSession/锁屏控制/后台音频 | **桌面待确认**→自研 bridge(MPRIS/SMTC/NowPlaying) |
| flutter_tts | ✅ | ✅ | ✅ | ✅ | ✅ | 系统 TTS（替代 TextToSpeech） | A:SAPI? i:AVSpeech m:NSSpeech L:speech-dispatcher |
| (自研) DanmakuWidget | ✅ | ✅ | ✅ | ✅ | ✅ | 弹幕（替代 DanmakuFlameMaster） | 自绘+B站XML解析 |
| (自研) LyricView | ✅ | ✅ | ✅ | ✅ | ✅ | 歌词（替代 LyricViewX） | LRC+自绘 |

> 音频后台决策：移动端 audio_service 处理 MediaSession+后台；桌面若 audio_service 不支持，自研 `media_session` bridge（Windows SMTC、macOS MPNowPlayingInfoCenter、Linux MPRIS），经 EventChannel 推送媒体键/播放状态。

## 5. UI 与编辑

> 第五阶段实测结论更新（2026/07）：桌面 WebView 首选 **flutter_inappwebview**（五平台 + headless，覆盖 BackstageWebView），优于 webview_flutter。桌面成熟度待实测，fallback 自研 PlatformView（见 platform_bridge_plan C2）。

| 候选 plugin | A | i | W | m | L | 用途 | 缺失平台对策 |
|---|---|---|---|---|---|---|---|
| flutter_inappwebview | ✅ | ✅ | 🧪 | 🧪 | 🧪 | WebView（RSS/登录/BackstageWebView headless）首选 | **桌面待实测**；不支持→自研 PV(WebView2/WKWebView/WebKitGTK) |
| webview_flutter | ✅ | ✅ | ❌ | ❌ | ❌ | WebView 备选 | **桌面无**→用 flutter_inappwebview |
| webview_windows | — | — | ✅ | — | — | Windows WebView2 备选 | 仅 Windows |
| (macOS 自研) WKWebView PV | — | — | — | ✅ | — | macOS WebView fallback | 自研 |
| (Linux 自研) WebKitGTK PV | — | — | — | — | ✅ | Linux WebView fallback | 自研（分发需 webkit2gtk） |
| flutter_svg | ✅ | ✅ | ✅ | ✅ | ✅ | SVG（替代 androidsvg） | 五平台 |
| cached_network_image | ✅ | ✅ | ✅ | ✅ | ✅ | 图像加载缓存（替代 Glide） | 五平台 |
| flutter_avif / avif 系 | ✅ | ✅ | 🧪 | 🧪 | 🧪 | AVIF 解码 | **桌面待确认**→不支持则写差异 |
| flutter_markdown | ✅ | ✅ | ✅ | ✅ | ✅ | Markdown（替代 markwon） | 五平台 |
| re_editor / code_text_field | ✅ | ✅ | ✅ | ✅ | ✅ | 代码编辑（替代 sora-editor） | 功能弱于 sora，需自研 textmate 主题；或降级 |
| mobile_scanner | ✅ | ✅ | 🧪 | 🧪 | 🧪 | 二维码扫描（替代 zxing-lite） | **桌面待确认**→降级文件导入 |
| qr_flutter | ✅ | ✅ | ✅ | ✅ | ✅ | 二维码生成 | 五平台 |
| flex_color_picker / colorpicker | ✅ | ✅ | ✅ | ✅ | ✅ | 颜色选择（替代 colorpicker） | 五平台 |
| (自研) 阅读排版引擎 | ✅ | ✅ | ✅ | ✅ | ✅ | 文本阅读翻页排版 | Canvas 自绘，五平台 |

> WebView 决策：移动端 webview_flutter；桌面三平台自研 PlatformView（Windows: webview_windows 或自封装 WebView2；macOS: WKWebView；Linux: WebKitGTK），统一 Dart 接口 + MethodChannel（JS 桥/cookie/请求拦截/UA）。BackstageWebView 无头抓取桌面需无头模式或降级为 dio+JS。

## 6. 平台系统能力

| 候选 plugin | A | i | W | m | L | 用途 | 缺失平台对策 |
|---|---|---|---|---|---|---|---|
| flutter_local_notifications | ✅ | ✅ | ✅ | ✅ | ✅ | 通知（替代 3 渠道） | 五平台 |
| (自研) BackgroundService | ✅ | ✅ | ✅ | ✅ | ✅ | 前台服务/后台任务（缓存/导出/校验/下载/Web） | A:前台服务; i:BGTask; 桌面:常驻进程+托盘 |
| flutter_background_service | ✅ | ✅ | 🧪 | 🧪 | 🧪 | 后台服务 | 桌面待确认→自研常驻进程 |
| workmanager | ✅ | ✅ | ❌ | ❌ | ❌ | 后台任务 | 仅移动；桌面自研 |
| tray_manager / system_tray | ✅ | — | ✅ | ✅ | ✅ | 系统托盘（替代 QS 磁贴/前台通知） | 五平台（iOS 无托盘，移动用通知） |
| window_manager | — | — | ✅ | ✅ | ✅ | 桌面窗口控制（尺寸/置顶/最小尺寸） | 桌面三平台 |
| bitsdojo_window | — | — | ✅ | ✅ | ✅ | 窗口定制（可选） | 桌面三平台 |
| desktop_multi_window / multi_window | — | — | ✅ | ✅ | ✅ | 多窗口/悬浮播放器 | 桌面三平台 |
| package_info_plus | ✅ | ✅ | ✅ | ✅ | ✅ | 版本信息 | 五平台 |
| url_launcher | ✅ | ✅ | ✅ | ✅ | ✅ | 打开外部链接 | 五平台 |
| uni_links / app_links | ✅ | ✅ | ✅ | ✅ | ✅ | deep link（legado://,yuedu://,universal link） | 五平台 |
| receive_sharing_intent | ✅ | ✅ | ⚠️ | ⚠️ | ⚠️ | 接收分享（PROCESS_TEXT/SEND） | 桌面待确认→自研 |
| permission_handler | ✅ | ✅ | ⚠️ | ⚠️ | ⚠️ | 运行时权限 | 桌面权限模型不同，部分无对应 |
| install_plugin / (自研) | ✅ | ❌ | ✅ | ✅ | ✅ | 安装更新包 | iOS 不可自更新→AppStore |
| auto_updater / sparkle | — | — | ✅ | ✅ | ✅ | 桌面自更新 | 桌面三平台；iOS/App Store |
| firebase_analytics / firebase_perf | ✅ | ✅ | ❌ | ❌ | ❌ | 埋点/性能 | **桌面无**→抽象+替代 |
| sentry_flutter | ✅ | ✅ | ✅ | ✅ | ✅ | 崩溃/性能（桌面 Firebase 替代） | 五平台 |
| device_info_plus | ✅ | ✅ | ✅ | ✅ | ✅ | 设备信息 | 五平台 |
| connectivity_plus | ✅ | ✅ | ✅ | ✅ | ✅ | 网络状态（替代 NetworkChangedListener） | 五平台 |
| battery_plus | ✅ | ✅ | ✅ | ✅ | ✅ | 电池（替代 TimeBatteryReceiver 部分） | 五平台 |
| (自研) shelf + shelf_web_socket | ✅ | ✅ | ✅ | ✅ | ✅ | 内置 Web 服务（替代 NanoHTTPD） | 纯 Dart |
| pdfrx / pdf_render | ✅ | ✅ | ✅ | ✅ | ✅ | PDF 渲染（替代 PdfRenderer） | pdfium 桌面支持 |
| (自研) mobi/epub parser | ✅ | ✅ | ✅ | ✅ | ✅ | mobi/azw3/epub 解析（移植 lib/mobi） | 纯 Dart |
| quick_transfer (移植) | ✅ | ✅ | ✅ | ✅ | ✅ | 简繁转换（替代 quick-chinese-transfer） | 词典移植 |
| (自研) charset detector | ✅ | ✅ | ✅ | ✅ | ✅ | 字符集识别（移植 icu4j） | 纯 Dart |

## 7. 状态管理与架构（替代 LiveEventBus/全局单例）

| 候选 | 五平台 | 用途 |
|---|---|---|
| riverpod | ✅ | 状态管理+DI（替代全局单例+部分 LiveEventBus） |
| get_it | ✅ | 服务定位（可选） |
| go_router | ✅ | 路由（替代 42 Activity 导航） |
| rxdart / Stream | ✅ | 事件总线（替代 LiveEventBus） |
| freezed / json_serializable | ✅ | 数据模型（替代 data class + Gson） |

## 8. 必须自研 bridge 的能力汇总
1. JS 引擎统一接口（若 flutter_js 桌面不支持）。
2. 桌面 WebView PlatformView（Windows/macOS/Linux 三平台）。
3. 桌面 MediaSession（MPRIS/SMTC/NowPlaying）。
4. BackgroundService 跨平台后台（前台服务/BGTask/桌面常驻进程）。
5. FileService 路径与 SAF 抽象。
6. ContentProvider 对外 API 的跨平台 IPC 替代。
7. 阅读排版/翻页引擎、弹幕、歌词、代码编辑器（自绘/自研）。
8. 多图标、QS 磁贴、S Pen 等 Android 增强功能的平台差异化处理。

## 9. 必须写入 known_differences 的能力
- Cronet 桌面缺失（默认退化 dio）。
- Firebase 桌面缺失（替代 Sentry/自研）。
- QS 磁贴仅 Android（桌面托盘替代）。
- S Pen 仅三星 Android。
- 电池优化白名单仅 Android。
- iOS 不可应用内自更新。
- rar/7z 解压若 archive 不支持。
- AVIF 桌面解码若不支持。
- BackstageWebView 无头抓取桌面降级。
- ContentProvider 对外 API 桌面 IPC 差异。

## 10. 待确认（第五阶段实测）
flutter_js 桌面、webview_flutter 桌面现状、mobile_scanner 桌面、audio_service 桌面、flutter_avif 桌面、receive_sharing_intent 桌面、各 plugin 最低 OS 版本。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。以下 plugin 从推荐依赖移除（无其他功能依赖）。

## 移除的 plugin（不再需要）
| plugin | 原用途 | 移除原因 |
|---|---|---|
| media_kit / media_kit_video / media_kit_libs_* | 视频/音频播放 | 音视频不迁移 |
| just_audio / just_audio_media_kit | 音频播放/HTTP TTS | 音频/TTS 不迁移 |
| audio_service | MediaSession/后台音频 | MediaSession 不迁移 |
| flutter_tts | 系统 TTS | TTS/朗读不迁移 |
| video_player | 视频播放 | 视频不迁移 |
| DanmakuFlameMaster 等价 | 弹幕 | 弹幕不迁移 |
| LyricViewX 等价 | 歌词 | 歌词不迁移 |
| 漫画阅读专用图库/Photoview | 漫画缩放 | 漫画不迁移 |
| renderscript 模糊(音频背景) | 音频背景模糊 | 音频不迁移（阅读模糊若需可保留待确认） |

## 保留的 plugin（核心链路）
dio/dio_cookie_jar、drift/sqlite3_flutter_libs、shared_preferences/path_provider/file_picker、flutter_inappwebview(书源登录/调试)、flutter_js(JS 引擎,待实测)、shelf/shelf_web_socket(Web 服务)、flutter_local_notifications(下载/Web)、window_manager/tray_manager(桌面)、app_links(深链)、share_plus/Clipboard、permission_handler、package_info_plus/device_info_plus/connectivity_plus/battery_plus、qr_flutter(Web服务二维码生成)、mobile_scanner(Web服务扫码,待桌面)、pdfrx(本地pdf)、archive(本地书解压)、flutter_svg/cached_network_image/flutter_markdown、re_editor(代码编辑)、sentry_flutter(崩溃/性能)、auto_updater(桌面更新)、riverpod/get_it/freezed/json_serializable/go_router。

## 保留原因说明
- mobile_scanner/qr_flutter：Web 服务导入书源需扫码（保留）。
- pdfrx：本地 pdf 文本阅读导入（保留）。
- flutter_markdown：书源说明/帮助文档（保留）。
- renderscript 模糊：仅阅读背景模糊若需要可保留（待确认），音频背景模糊移除。
