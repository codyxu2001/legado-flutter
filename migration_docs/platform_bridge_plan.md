# 平台桥接方案 — Platform Bridge Plan

> 阶段：第五阶段（flutter-platform-bridge）
> 目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu
> 依据：前四阶段全部文档 + 第五阶段实测搜索结论。
> 关键实测结论（2026/07）：
> - **flutter_js**：基于 QuickJS via FFI，知识上支持 Android/iOS/Windows/macOS/Linux（Web 不支持，本项目不需要）。桌面成熟度**待实测**。→ 首选 flutter_js 全平台，fallback 自研原生 JS 桥。
> - **桌面 WebView**：`flutter_inappwebview` 是最佳跨平台选项（Windows/macOS/Linux + headless webview），优于官方 webview_flutter。`webview_windows` 仅 Windows。→ 首选 flutter_inappwebview 五平台（含 headless BackstageWebView），桌面成熟度待实测，fallback 自研 PlatformView。
> - **media_kit**：五平台确认（libmpv 桌面 / ExoPlayer·AVPlayer 移动）。
> - **just_audio**：桌面经 just_audio_media_kit 支持。
> 规则：每个 service 按模板输出；Channel 命名 `legado/<service>`；不可确认标“待实测/待确认”。

## A. JsExtensions 102 方法分类表

> 源：`help/JsExtensions.kt`（102 方法）。Dart 侧 `JsExtensions` 接口须一比一对齐签名。分类用于桥契约设计。

| 类别 | 代表方法（共 102） | 桥类型 |
|---|---|---|
| 网络类 | ajax/ajaxAll/ajaxTestAll/connect/get/post/head | JS 调 Dart 异步（Promise→Future），经 dio |
| WebView 类 | webView/webViewGetSource/webViewGetOverrideUrl/startBrowser/startBrowserAwait/getVerificationCode/openVideoPlayer | JS 调 Dart 异步，经 WebViewService（桌面降级 D09） |
| 文件类 | cacheFile/downloadFile/importScript | JS 调 Dart 异步，经 FileService/CacheManager |
| 加解密类 | base64Encode/base64Decode(×4)/hexEncodeToString/hexDecodeToByteArray/hexDecodeToString/strToBytes(×2)/bytesToStr(×2) | 同步，纯 Dart（crypto） |
| 编码类 | encodeURI(×2)/htmlFormat | 同步，纯 Dart |
| 转换类 | t2s/s2t | 同步，纯 Dart（移植 quick-transfer） |
| 时间类 | timeFormatUTC/timeFormat | 同步，纯 Dart |
| 规则解析类 | （经 AnalyzeRule，非 JsExtensions 直接，但 evalJS 内可调 getString 等） | JS 调 Dart |
| Cookie 类 | getCookie(×2) | 同步/异步，经 CookieJar |
| 系统信息类 | getWebViewUA/getSource/getTag | 同步 |
| 日志类 | （AppLog.put 经 ajax/调试） | JS 调 Dart |
| UI/交互类 | openVideoPlayer/startBrowser(×4)/getVerificationCode | JS 调 Dart 异步，需 UI |
| 书源调试类 | （经 SourceHelp 调试输出 Stream） | JS→Dart EventChannel |

> 完整 102 方法清单与逐方法签名对照表在实现批次建立（标“待逐方法对齐”）。关键：异步方法（ajax/webView/get/post 等）必须 Promise↔Future 桥接；同步方法（加解密/编码）必须同步返回；Int64 参数（时间戳/group）用字符串经 JS 边界（D35）。

## B. JS 引擎选型矩阵

| 方案 | Android | iOS | Windows | macOS | Linux | 评估 |
|---|---|---|---|---|---|---|
| **flutter_js (QuickJS FFI)** | ✅ | ✅ | 🧪待实测 | 🧪待实测 | 🧪待实测 | 首选；全平台统一 QuickJS，行为一致性好；桌面 FFI 库成熟度待实测 |
| 自研原生 JS 桥（fallback） | ✅QuickJS | ✅JavaScriptCore | ✅QuickJS/Chakra | ✅JavaScriptCore | ✅QuickJS | flutter_js 桌面不可用时；需各平台原生实现 + MethodChannel |
| WebView 内执行 JS | ✅ | ✅ | ✅ | ✅ | ✅ | 备选（性能差、桥复杂），仅 WebView 场景 |

**决策**：
1. 首选 `flutter_js` 全平台统一 QuickJS（行为一致性最高，利于书源兼容）。
2. 实测若某桌面平台 flutter_js 不可用/不稳定 → 该平台 fallback 自研原生 JS 桥（`legado/js_engine` MethodChannel + EventChannel），保持 Dart 侧 `ScriptEngine` 接口不变。
3. JS 执行一律在平台线程，结果经 MethodChannel 回主 Isolate；宿主 API（JsExtensions）经 Dart 侧接口注入，JS 通过 `dart_fn` 桥回调 Dart。

## C. 每个 Platform Service 桥接方案（按模板）

### C1. JsEngineService

- 能力名称：JS 书源引擎执行 + JsExtensions 宿主桥
- Android 原始实现：RhinoScriptEngine（com.script）+ RhinoWrapFactory + NativeBaseSource + JsExtensions
- Android Flutter 实现：flutter_js（QuickJS）+ Dart JsExtensions impl
- iOS 实现：flutter_js
- Windows 实现：flutter_js（待实测）/ 自研 QuickJS 桥
- macOS 实现：flutter_js（待实测）/ 自研 JavaScriptCore 桥
- Linux/Ubuntu 实现：flutter_js（待实测）/ 自研 QuickJS 桥
- Dart 抽象 API：`ScriptEngine.eval(js, {bindings})/compile(script)/call(fn, args)/bindObject(name, obj)/onLog()`；`JsExtensions` 接口（102 方法）
- MethodChannel 名称：`legado/js_engine`（fallback 自研时；flutter_js 模式下直接 FFI 无 Channel）
- EventChannel 名称：`legado/js_engine/log`（日志/调试输出流）
- PlatformView 需求：无
- 请求参数 schema：`{op: eval|compile|call|bind, script?: String, fn?: String, args?: Array<Any>, bindings?: Map<String,Any>, timeout?: Int}`；Int64 用 String
- 返回结果 schema：`{ok: Bool, value: Any?, error: {code, message}?}`；Promise 经 `dart_fn` 桥异步返回
- 错误码：`JS_TIMEOUT` / `JS_SYNTAX` / `JS_RUNTIME` / `JS_HOST_FN_FAILED` / `JS_BIND_NOT_FOUND`
- 权限要求：无
- 生命周期要求：引擎实例随书源规则执行创建/缓存；应用退出释放
- 线程/并发要求：JS 执行在平台线程（或 FFI 隔离 Isolate）；并发书源各独立 context；超时取消经 CancellableToken
- 是否已有 plugin：是（flutter_js）
- plugin 支持平台：A/i/W/m/L（桌面待实测）
- 缺失平台：无（待实测确认）
- 自研 bridge 方案：flutter_js 桌面不可用时，`legado/js_engine` MC：eval/compile/call/bindObject；EC：log；各平台原生 JS runtime（A:QuickJS/JVM, i/m:JavaScriptCore, W:QuickJS, L:QuickJS）
- 降级方案：WebView 内执行 JS（仅 WebView 场景）
- 已知差异：JS 运行时行为差异（D19）、JsExtensions 102 方法（D32）、Int64 精度（D35）、协程桥（D34）
- 测试方式：JsExtensions 单测（mock ScriptEngine）+ 书源 JS 回归集（defaultData/bookSources.json 样本）
- smoke test：执行样本书源 search/详情 JS，断言返回实体

### C2. WebViewService

- 能力名称：WebView 加载/JS 桥/cookie/拦截/登录/无头抓取
- Android 原始实现：CustomWebView（androidx.webkit）+ BackstageWebView + WebViewActivity + SourceLoginActivity
- Android Flutter 实现：flutter_inappwebview（InAppWebView）
- iOS 实现：flutter_inappwebview（WKWebView）
- Windows 实现：flutter_inappwebview（WebView2）/ webview_windows
- macOS 实现：flutter_inappwebview（WKWebView）
- Linux/Ubuntu 实现：flutter_inappwebview（WebKitGTK）/ 自研 PV
- Dart 抽象 API：`WebViewService.loadUrl/evalJs/getCookies/setCookie/setUA/setHeaders/interceptRequest({shouldIntercept,handler})/forward/back/reload/onTitle/onProgress/onLoadError/headlessLoad()`
- MethodChannel 名称：`legado/webview`（自研 PV 时）
- EventChannel 名称：`legado/webview/events`（progress/title/error/urlChanged/console）
- PlatformView 需求：是（桌面若 flutter_inappwebview 不稳定则自研 PV）
- 请求参数 schema：`{method: loadUrl|evalJs|getCookies|..., url?: String, js?: String, headers?: Map, ua?: String}`；创建 PV：`{initialUrl, headers, ua, javaScriptEnabled, intercept}`
- 返回结果 schema：`{ok, value?, error?}`；cookies：`List<{name,value,domain,path,expires}>`
- 错误码：`WEBVIEW_LOAD_FAILED` / `WEBVIEW_JS_ERROR` / `WEBVIEW_TIMEOUT` / `WEBVIEW_NOT_SUPPORTED`
- 权限要求：网络；桌面 WebView2 Runtime（Windows）
- 生命周期要求：页面/对话框 dispose 时释放 WebView；headless 用完即销
- 线程/并发要求：JS 桥异步；cookie 同步到 dio
- 是否已有 plugin：是（flutter_inappwebview，五平台 + headless）
- plugin 支持平台：A/i/W/m/L（桌面待实测）
- 缺失平台：无（待实测）
- 自研 bridge 方案：flutter_inappwebview 桌面不稳定时，`legado/webview` PV：Windows WebView2、macOS WKWebView、Linux WebKitGTK；MC：loadUrl/evalJs/getCookies/intercept；EC：progress/title/error
- 降级方案：BackstageWebView 桌面降级为 dio+JS（D09）；SourceLogin 桌面用可见 WebView 窗口
- 已知差异：桌面 WebView 成熟度（D09）、cookie 同步、BackstageWebView 无头桌面降级
- 测试方式：移动集成（加载测试页/JS 桥/cookie）；桌面 smoke
- smoke test：加载 https 页面→evalJs 取 title→getCookies；BackstageWebView 抓取样本

### C3. MediaSessionService

- 能力名称：系统媒体控制（锁屏/媒体键/SMTC/NowPlaying/MPRIS）
- Android 原始实现：MediaSessionCompat + AudioFocus + MediaButtonReceiver
- Android Flutter 实现：audio_service
- iOS 实现：audio_service（MPRemoteCommandCenter）
- Windows 实现：自研 SMTC bridge
- macOS 实现：自研 MPNowPlayingInfoCenter bridge
- Linux/Ubuntu 实现：自研 MPRIS bridge
- Dart 抽象 API：`setMetadata({title,artist,artUri,duration,position})/setPlaybackState({state,position,speed})/onMediaKey()→Stream<MediaKey>`
- MethodChannel 名称：`legado/media_session`
- EventChannel 名称：`legado/media_session/events`（mediaKey: play/pause/next/prev/seek）
- PlatformView 需求：无
- 请求参数 schema：`{method: setMetadata|setPlaybackState, metadata?: {...}, state?: String, position?: Int(String), speed?: Double}`
- 返回结果 schema：`{ok}`
- 错误码：`MS_NOT_SUPPORTED` / `MS_PERMISSION_DENIED`
- 权限要求：iOS 后台 audio 模式；Android 前台媒体服务；桌面无
- 生命周期要求：随播放服务启停
- 线程/并发要求：状态更新主线程；事件流订阅
- 是否已有 plugin：是（audio_service，移动为主；桌面待确认）
- plugin 支持平台：A/i（桌面 🧪）
- 缺失平台：W/m/L（audio_service 桌面待确认→自研）
- 自研 bridge 方案：`legado/media_session` MC：setMetadata/setPlaybackState；EC：mediaKey；Windows SMTC、macOS MPNowPlayingInfoCenter+MPRemoteCommandCenter、Linux MPRIS（DBus）
- 降级方案：桌面无 MediaSession 则仅应用内控制 + 系统媒体键经 KeyEvent
- 已知差异：桌面实现差异（D12）
- 测试方式：mock 媒体键；桌面集成（锁屏/任务栏控制）
- smoke test：播放音频→系统媒体控制显示标题/封面→点媒体键回调

### C4. BackgroundTaskService

- 能力名称：跨平台后台任务（下载/缓存/导出/校验/朗读/音频/Web 服务）
- Android 原始实现：10 前台 Service + 通知
- Android Flutter 实现：自研前台服务 plugin + flutter_local_notifications
- iOS 实现：BGTaskScheduler + background modes（audio/processing）
- Windows 实现：常驻进程 + 托盘
- macOS 实现：常驻进程 + 托盘
- Linux/Ubuntu 实现：常驻进程 + 托盘
- Dart 抽象 API：`startTask({type, id, params})/cancel(id)/onProgress()→Stream<TaskProgress>/isRunning(id)`
- MethodChannel 名称：`legado/background_task`
- EventChannel 名称：`legado/background_task/events`（progress: {taskId, type, percent, message, state}）
- PlatformView 需求：无
- 请求参数 schema：`{method: startTask|cancel|query, taskId: String, type: cache|export|check|download|readAloud|audio|web, params?: Map}`
- 返回结果 schema：`{ok, taskId?}`
- 错误码：`BG_NOT_SUPPORTED` / `BG_PERMISSION_DENIED` / `BG_ALREADY_RUNNING`
- 权限要求：Android 前台服务类型权限；iOS 后台模式；Android 电池白名单（D05）
- 生命周期要求：任务独立生命周期；通知随任务；窗口关闭可转托盘
- 线程/并发要求：任务在后台 Isolate/平台线程；进度事件流
- 是否已有 plugin：部分（flutter_background_service/workmanager 移动；桌面无）
- plugin 支持平台：A/i（桌面 ❌）
- 缺失平台：W/m/L
- 自研 bridge 方案：`legado/background_task` MC：startTask/cancel/query；EC：progress；桌面常驻进程 + 托盘；Android 前台服务 plugin；iOS BGTask
- 降级方案：iOS 后台受限（朗读/音频后台 audio 模式；缓存/下载仅前台）→ 写差异
- 已知差异：前台服务/保活模型差异（D14）、iOS 后台受限
- 测试方式：mock 任务进度；平台后台测试
- smoke test：启动缓存任务→进度事件→通知→完成

### C5. FileService

- 能力名称：文件读写/SAF/外部存储/导入导出/拖拽
- Android 原始实现：FileDoc/FileUtils + SAF/DocumentFile + MANAGE_EXTERNAL_STORAGE
- Android Flutter 实现：file_picker/path_provider + 自研 SAF bridge
- iOS 实现：file_picker + 沙盒 + Security-Scoped Bookmark
- Windows 实现：file_picker + AppData + 文件系统
- macOS 实现：file_picker + Application Support + Bookmark
- Linux/Ubuntu 实现：file_picker + XDG + 文件系统
- Dart 抽象 API：`read/write/exists/delete/listDir/pickFile/pickDir/saveFile/importBooks()/dragDrop()→Stream<List<String>>`
- MethodChannel 名称：`legado/file_service`（SAF/拖拽/外部存储）
- EventChannel 名称：`legado/file_service/drop`（文件拖入路径列表）
- PlatformView 需求：无
- 请求参数 schema：`{method: read|write|exists|delete|listDir|pickFile|pickDir|saveFile|importBooks, path?: String, uri?: String(SAF), data?: String, mimeTypes?: Array, multiple?: Bool}`
- 返回结果 schema：`{ok, data?: String, path?: String, paths?: Array<String>, uri?: String}`
- 错误码：`FS_NOT_FOUND` / `FS_PERMISSION_DENIED` / `FS_IO` / `FS_UNSUPPORTED`
- 权限要求：Android MANAGE_EXTERNAL_STORAGE/SAF；iOS 无（沙盒）；macOS 沙盒 entitlement/书签；桌面无
- 生命周期要求：SAF uri 持久化权限；bookmark 持久化
- 线程/并发要求：大文件 IO 后台 Isolate
- 是否已有 plugin：是（file_picker/path_provider）
- plugin 支持平台：A/i/W/m/L
- 缺失平台：无（SAF/拖拽自研）
- 自研 bridge 方案：`legado/file_service` MC：SAF 授权/读写/外部存储路径；EC：drop；Android SAF、桌面拖拽
- 降级方案：SAF 仅 Android；桌面直接路径
- 已知差异：SAF/路径模型差异（D13）
- 测试方式：mock 文件系统；平台集成
- smoke test：pickFile→read→write→importBooks；桌面拖入文件

### C6. PathService

- 能力名称：平台目录路径
- Android 原始实现：appCtx.cacheDir/filesDir/externalStorage
- 各平台实现：path_provider（五平台）+ 平台特定
- Dart 抽象 API：`cacheDir/downloadDir/exportDir/backupDir/configDir/tempDir/booksDir()/legacyDbPath()`（旧库导入）
- MethodChannel 名称：无（path_provider）
- EventChannel 名称：无
- PlatformView 需求：无
- 请求参数 schema：`{dir: cache|download|export|backup|config|temp|books|legacyDb}`
- 返回结果 schema：`{path: String}`
- 错误码：`PATH_NOT_AVAILABLE`
- 权限要求：无（路径本身）
- 生命周期要求：无
- 线程/并发要求：无
- 是否已有 plugin：是（path_provider）
- plugin 支持平台：A/i/W/m/L
- 缺失平台：无
- 自研 bridge 方案：legacyDbPath（Android 原应用数据库路径）自研（仅 Android）
- 降级方案：无
- 已知差异：路径差异（D13）
- 测试方式：各平台断言路径
- smoke test：各 dir 返回非空且可写
- **LegacyDbImporter 依赖**：需 FileService/PathService/PermissionService 支持：Android 检测原 io.legado.app 数据库路径（PathService.legacyDbPath）→ PermissionService 读取权限 → FileService 读 .db → 导入 drift。桌面/新装跳过。

### C7. ExternalApiService

- 能力名称：对外 API（ContentProvider 替代）
- Android 原始实现：ReaderProvider（exported ContentProvider）+ api/controller/*
- Android Flutter 实现：保留 ContentProvider（自研 plugin 桥到 Dart）
- iOS 实现：URL scheme（受限）
- Windows 实现：本地 HTTP/WebSocket + 自定义协议
- macOS 实现：本地 HTTP/WebSocket + URL scheme
- Linux/Ubuntu 实现：本地 HTTP/WebSocket + DBus
- Dart 抽象 API：`registerRoutes()/handleQuery(api, params)/onExternalCall()→Stream`
- MethodChannel 名称：`legado/external_api`
- EventChannel 名称：`legado/external_api/calls`（外部调用事件）
- PlatformView 需求：无
- 请求参数 schema：`{method: query|operate, api: book|bookSource|rssSource|replaceRule, op: get|add|delete|update, params: Map}`
- 返回结果 schema：`{ok, data?}`
- 错误码：`EA_NOT_SUPPORTED` / `EA_INVALID` / `EA_PERMISSION`
- 权限要求：Android exported（声明）；桌面本地端口/防火墙
- 生命周期要求：随应用
- 线程/并发要求：请求并发处理
- 是否已有 plugin：否
- plugin 支持平台：无
- 缺失平台：全部（自研）
- 自研 bridge 方案：Android ContentProvider plugin；桌面复用 WebService（shelf）暴露等价 HTTP API；事件经 EC
- 降级方案：桌面经 WebService HTTP API（与 Web 控制台同端口）
- 已知差异：IPC 方式差异（D10）、iOS 受限
- 测试方式：mock 调用；Android ContentProvider 测试
- smoke test：外部应用/脚本调 books.get 返回数据

### C8. TtsService

- 能力名称：系统 TTS + HTTP TTS + 朗读联动
- Android 原始实现：TextToSpeech + TTSReadAloudService + HttpReadAloudService
- 各平台实现：flutter_tts（A:TextToSpeech / i:AVSpeech / m:NSSpeech / W:SAPI / L:speech-dispatcher）+ HTTP TTS（just_audio）
- Dart 抽象 API：`speak(text)/stop()/pause()/resume()/setSpeed/setPitch/setEngine/onProgress()→Stream/onBoundary()→Stream（朗读高亮）`
- MethodChannel 名称：`legado/tts`（flutter_tts 内部）
- EventChannel 名称：`legado/tts/progress`（utterance progress/boundary）
- PlatformView 需求：无
- 请求参数 schema：`{method: speak|stop|pause|resume|setSpeed|setPitch|setEngine, text?, speed?, pitch?, engine?, utteranceId?}`
- 返回结果 schema：`{ok, utteranceId?}`
- 错误码：`TTS_NOT_SUPPORTED` / `TTS_ENGINE_MISSING` / `TTS_FAILED`
- 权限要求：无（系统 TTS）；Linux 需 speech-dispatcher
- 生命周期要求：随朗读服务
- 线程/并发要求：队列顺序播放；boundary 事件流
- 是否已有 plugin：是（flutter_tts）
- plugin 支持平台：A/i/W/m/L
- 缺失平台：无
- 自研 bridge 方案：HTTP TTS 经 just_audio；boundary 高亮经 EC
- 降级方案：无 TTS 引擎→提示安装/HTTP TTS
- 已知差异：引擎/语速/断句差异（D11）、Linux 需 speech-dispatcher
- 测试方式：mock 进度/boundary；平台 TTS 测试
- smoke test：speak 文本→进度事件→boundary 高亮→stop

### C9. UpdateService

- 能力名称：应用更新检查/下载/安装
- Android 原始实现：AppUpdate（GitHub/Gitee）+ REQUEST_INSTALL_PACKAGES
- 各平台实现：Android APK 安装；iOS 仅提示（App Store）；Windows auto_updater/Inno；macOS Sparkle；Linux AppImage update/包管理提示
- Dart 抽象 API：`checkUpdate()/download(url)/install(file)/canSelfUpdate()`
- MethodChannel 名称：`legado/update`
- EventChannel 名称：`legado/update/progress`（下载进度）
- PlatformView 需求：无
- 请求参数 schema：`{method: check|download|install, url?, path?}`
- 返回结果 schema：`{ok, version?, url?, canSelfUpdate: Bool}`
- 错误码：`UPD_NOT_SUPPORTED` / `UPD_DOWNLOAD_FAILED` / `UPD_INSTALL_FAILED`
- 权限要求：Android REQUEST_INSTALL_PACKAGES；桌面无
- 生命周期要求：无
- 线程/并发要求：下载后台 + 进度流
- 是否已有 plugin：是（auto_updater macOS/Windows；移动自研）
- plugin 支持平台：W/m（auto_updater）；A 自研；i 仅提示；L AppImage
- 缺失平台：i（不可自更新）
- 自研 bridge 方案：`legado/update` MC：check/download/install；EC：progress
- 降级方案：iOS 跳 App Store；Linux 提示手动更新
- 已知差异：iOS 不可自更新（D06）
- 测试方式：mock 版本检查；平台安装测试
- smoke test：checkUpdate 返回新版→download→install（Android/桌面）

### C10. NotificationService

- 能力名称：通知（下载/播放/朗读/Web/后台任务）
- Android 原始实现：3 通知渠道 + 前台服务通知
- 各平台实现：flutter_local_notifications（A 渠道 / i 授权 / W toast·磁贴 / m 通知中心 / L libnotify）
- Dart 抽象 API：`createChannel(id,name)/notify({id,title,body,channel,actions,progress})/cancel(id)/onClick()→Stream`
- MethodChannel 名称：`legado/notification`（flutter_local_notifications 内部）
- EventChannel 名称：`legado/notification/events`（click/action）
- PlatformView 需求：无
- 请求参数 schema：`{method: createChannel|notify|cancel, id: Int, title?, body?, channel?, actions?: Array<String>, progress?: {percent, indeterminate}}`
- 返回结果 schema：`{ok}`
- 错误码：`NTF_PERMISSION_DENIED` / `NTF_CHANNEL_INVALID`
- 权限要求：Android POST_NOTIFICATIONS（API33+）/前台服务；iOS 授权；桌面无
- 生命周期要求：随任务/服务
- 线程/并发要求：无
- 是否已有 plugin：是（flutter_local_notifications）
- plugin 支持平台：A/i/W/m/L
- 缺失平台：无
- 自研 bridge 方案：action 按钮/点击跳转经 EC
- 降级方案：桌面无交互按钮→托盘菜单
- 已知差异：渠道/交互按钮/持久通知差异
- 测试方式：mock；平台通知测试
- smoke test：notify 下载进度→点击跳转→cancel

### C11. PermissionService

- 能力名称：运行时权限
- Android 原始实现：PermissionsCompat + PermissionActivity
- 各平台实现：permission_handler（移动）+ 桌面 entitlements/portal
- Dart 抽象 API：`request(permission)/shouldShowRationale()/openSettings()/check(permission)`
- MethodChannel 名称：`legado/permission`（桌面自研部分）
- EventChannel 名称：无
- PlatformView 需求：无
- 请求参数 schema：`{permission: storage|notifications|camera|microphone|batteryOptimization|overlay|install}`
- 返回结果 schema：`{granted: Bool, shouldShowRationale: Bool}`
- 错误码：`PERM_NOT_SUPPORTED`
- 权限要求：—
- 生命周期要求：无
- 线程/并发要求：无
- 是否已有 plugin：是（permission_handler）
- plugin 支持平台：A/i（桌面部分）
- 缺失平台：桌面（无运行时模型，部分自研）
- 自研 bridge 方案：macOS entitlements 静态；Linux portal（文件/相机）；Windows 摄像头能力
- 降级方案：桌面存储/网络/通知基本无需运行时申请
- 已知差异：权限模型差异（D05/D13）
- 测试方式：mock 授权/拒绝/永久拒绝
- smoke test：request notifications（移动）→granted
- **iOS/macOS Info.plist/entitlements**：iOS NSCameraUsageDescription/NSMicrophoneUsageDescription；macOS App Sandbox entitlements：com.apple.security.network.client/server、files.bookmarks.approved、camera、audio background mode。
- **Linux**：文件经 portal（xdg-desktop-portal）；相机设备权限；无统一运行时框架。

### C12. WindowService

- 能力名称：桌面窗口控制（移动 no-op）
- Android 原始实现：—（移动无）
- 各平台实现：window_manager（W/m/L）
- Dart 抽象 API：`setTitle/setSize/setMinSize/setFullScreen/alwaysOnTop/onResize()→Stream/onClose()→Stream/minimize()/restore()/saveState()/restoreState()`
- MethodChannel 名称：`legado/window`（window_manager 内部）
- EventChannel 名称：`legado/window/events`（resize/close/focus）
- PlatformView 需求：无
- 请求参数 schema：`{method: setTitle|setSize|setMinSize|setFullScreen|alwaysOnTop|minimize|restore, width?, height?, top?, title?}`
- 返回结果 schema：`{ok, width?, height?}`
- 错误码：`WIN_NOT_SUPPORTED`
- 权限要求：无
- 生命周期要求：应用级；窗口状态持久化
- 线程/并发要求：无
- 是否已有 plugin：是（window_manager）
- plugin 支持平台：W/m/L
- 缺失平台：A/i（移动 no-op）
- 自研 bridge 方案：移动 no-op 实现
- 降级方案：移动端该 service 为空实现
- 已知差异：移动无窗口概念
- 测试方式：桌面集成
- smoke test：setMinSize→resize 阻断→onResize 事件

### C13. TrayService

- 能力名称：系统托盘（桌面）
- Android 原始实现：—（QS 磁贴替代）
- 各平台实现：tray_manager（W/m/L）
- Dart 抽象 API：`setIcon/setMenu(items)/onClick()→Stream/minimizeToTray()`
- MethodChannel 名称：`legado/tray`（tray_manager 内部）
- EventChannel 名称：`legado/tray/events`（click/menuClick）
- PlatformView 需求：无
- 请求参数 schema：`{method: setIcon|setMenu|minimize, iconPath?, items?: Array<{id,label}>}`
- 返回结果 schema：`{ok}`
- 错误码：`TRAY_NOT_SUPPORTED`
- 权限要求：无
- 生命周期要求：应用级
- 线程/并发要求：无
- 是否已有 plugin：是（tray_manager/system_tray）
- plugin 支持平台：W/m/L
- 缺失平台：A/i
- 自研 bridge 方案：移动 no-op；Wayland 托盘受限（D22）→降级窗口
- 降级方案：Wayland 托盘不可用→不显示托盘，仅窗口
- 已知差异：Wayland 托盘（D22）、iOS 无托盘
- 测试方式：桌面集成
- smoke test：setIcon→setMenu→click 事件

### C14. DeepLinkService / FileAssociationService / ProcessTextService

- 能力名称：深链 / 文件关联 / 文字分享接收
- Android 原始实现：OnLineImportActivity（legado/yuedu）、FileAssociationActivity、SharedReceiverActivity（PROCESS_TEXT/SEND）
- 各平台实现：app_links（深链五平台）+ 各平台文件类型/URL scheme 注册；receive_sharing_intent（移动分享）+ 桌面自研
- Dart 抽象 API：`onDeepLink()→Stream<Link>/onOpenFile()→Stream<String>/onProcessText()→Stream<String>`
- MethodChannel 名称：`legado/app_link`（自研文件关联/PROCESS_TEXT 桌面）
- EventChannel 名称：`legado/app_link/events`（link/file/text）
- PlatformView 需求：无
- 请求参数 schema：`{method: register, schemes?: Array, mimeTypes?: Array, fileExts?: Array}`
- 返回结果 schema：`{ok}`
- 错误码：`LINK_NOT_SUPPORTED`
- 权限要求：Android exported；iOS Info.plist；桌面注册表/Info.plist/.desktop
- 生命周期要求：单实例唤醒
- 线程/并发要求：无
- 是否已有 plugin：是（app_links；receive_sharing_intent 移动）
- plugin 支持平台：A/i/W/m/L（深链）；分享移动为主
- 缺失平台：桌面 PROCESS_TEXT（自研/降级）
- 自研 bridge 方案：桌面文件关联/URL scheme 唤醒已实例；PROCESS_TEXT 桌面降级为剪贴板/URL scheme
- 降级方案：桌面 PROCESS_TEXT 无等价→接收分享文本经文件/URL（差异标记）
- 已知差异：universal link 仅 iOS/macOS；PROCESS_TEXT 仅 Android
- 测试方式：mock 注入
- smoke test：legado:// 导入书源→文件关联打开 epub→分享文本

### C15. ClipboardService / ShareService

- 能力名称：剪贴板 / 分享
- Android 原始实现：ClipboardManager + ACTION_SEND
- 各平台实现：Clipboard（内置，五平台）+ share_plus（五平台）+ 桌面拖拽/保存对话框
- Dart 抽象 API：`copy(text)/paste()→String?/shareText()/shareFile(path)/saveFilePicker()`
- MethodChannel 名称：无（内置/share_plus）；桌面拖拽经 `legado/file_service/drop`
- EventChannel 名称：无
- PlatformView 需求：无
- 请求参数 schema：`{method: copy|paste|shareText|shareFile|saveFile, text?, path?, mimeTypes?}`
- 返回结果 schema：`{ok, text?, path?}`
- 错误码：`CLIPBOARD_EMPTY` / `SHARE_FAILED`
- 权限要求：无（桌面拖拽/保存对话框）
- 生命周期要求：无
- 线程/并发要求：无
- 是否已有 plugin：是（share_plus；Clipboard 内置）
- plugin 支持平台：A/i/W/m/L
- 缺失平台：无
- 自研 bridge 方案：桌面文件保存对话框经 file_picker
- 降级方案：无
- 已知差异：桌面分享面板差异；拖拽导入
- 测试方式：mock
- smoke test：copy→paste→shareText

## D. 旧数据库导入能力边界（drift v89 / LegacyDbImporter）
- 需要 FileService（读原 .db）+ PathService（legacyDbPath）+ PermissionService（Android 存储权限）支持。
- 仅 Android 需导入（原 io.legado.app）；桌面/新装跳过。
- 导入器读原 SQLite → 字段映射 → 写 drift（不走 v1..v89 迁移链，直接映射到最新 schema）。
- 不在第五阶段写迁移代码（留实现批次）。

## E. 待实测项汇总（影响定案）
1. flutter_js 桌面（W/m/L）稳定性 → 决定 JsEngineService 是否 fallback 自研桥。
2. flutter_inappwebview 桌面（W/m/L）+ headless 稳定性 → 决定 WebViewService 是否自研 PV。
3. audio_service 桌面 MediaSession → 决定是否全自研 `legado/media_session`。
4. mobile_scanner 桌面 → 二维码降级。
5. flutter_avif 桌面 → AVIF 降级。
6. receive_sharing_intent 桌面 → PROCESS_TEXT 降级。
7. macOS 是否沙盒 → FileService/entitlements。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。bridge 调整如下。

## 移除/降级的 bridge
- **C8 TtsService**：移除（`legado/tts` Channel 废弃）。
- **C3 MediaSessionService**：移除（`legado/media_session` Channel 废弃，仅服务音视频/TTS）。
- 漫画 engine 桥接：移除。
- audio/video service 桥接：移除。
- 弹幕/歌词 bridge：移除。
- TTS progress/highlight EventChannel：移除。

## 保留的 bridge（核心链路）
C1 JsEngineService（最高优先，102 方法移除 openVideoPlayer，其余保留）、C2 WebViewService（仅书源登录/调试 + BackstageWebView）、C4 BackgroundTaskService（仅下载/缓存/导出/校验/Web/导入导出）、C5 FileService、C6 PathService、C7 ExternalApiService、C9 UpdateService、C10 NotificationService（下载/Web 两渠道）、C11 PermissionService、C12 WindowService、C13 TrayService、C14 DeepLink/FileAssociation/ProcessText、C15 Clipboard/Share。

## 旧库导入（D45）调整
LegacyDbImporter 仅导入核心链路数据；跳过/忽略 HttpTTS/漫画/音视频数据；Book.ReadConfig 的 TTS 字段保留兼容不暴露 UI。
