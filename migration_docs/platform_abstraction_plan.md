# 平台抽象方案 — Platform Services

> 阶段：第四阶段
> 目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu
> 原则：业务层只依赖 Dart 抽象接口；平台实现经 conditional import / Riverpod provider 注入；每个 service 注明 plugin/Channel/差异/测试。
> 详细桥接契约在第五阶段 `platform_api_contract.md`。

## 总体模式
- `platform/services/<service>.dart`：abstract 接口（pure Dart，可单测）。
- `platform/impl/<platform>/<service>_impl.dart`：实现。
- 注册：Riverpod provider 按 `defaultTargetPlatform`/conditional import 返回实现；测试 override。
- 需要 plugin 的：标注 plugin；需 Channel 的：MethodChannel（请求-响应）/EventChannel（事件流）/PlatformView（嵌入原生视图）。

## 1. PlatformInfoService
- 接口：`appVersion / packageName / osVersion / deviceModel / isDesktop / isMobile`
- 实现：Android(plugin)、iOS、Windows、macOS、Linux 全用 `device_info_plus` + `package_info_plus`。
- plugin：device_info_plus/package_info_plus（五平台）。
- Channel：无。
- 差异：无。
- 测试：override 返回固定值。

## 2. PermissionService
- 接口：`requestStorage()/requestNotifications()/requestCamera()/shouldShowRationale()/openSettings()`
- 实现：Android `permission_handler`；iOS Info.plist；桌面基本无运行时权限（macOS 沙盒 entitlements 静态）。
- plugin：permission_handler（移动为主，桌面部分）。
- Channel：桌面部分自研（macOS 摄像头 entitlement）。
- 差异：桌面无 Android 运行时弹窗模型（D05/D13）。
- 测试：mock 授权/拒绝/永久拒绝。

## 3. FileService
- 接口：`read/write/exists/delete/listDir/pickFile/pickDir/saveFile/importBooks()`，含 SAF 抽象。
- 实现：Android SAF/外部存储（MANAGE_EXTERNAL_STORAGE）/DocumentFile；iOS 沙盒 + UIDocumentPicker；Windows AppData/文件系统；macOS Application Support/Security-Scoped Bookmarks；Linux XDG/文件系统。
- plugin：file_picker、path_provider、（Android SAF 自研 bridge）。
- Channel：Android SAF（MethodChannel）；桌面文件选择器经 file_picker。
- 差异：SAF 仅 Android；路径模型差异（D13）。
- 测试：mock 文件系统；平台集成测试。

## 4. PathService
- 接口：`cacheDir/downloadDir/exportDir/backupDir/configDir/tempDir/booksDir()`（对应 desktop_behavior_spec §6）。
- 实现：path_provider（五平台）+ 平台特定（XDG/Application Support/AppData）。
- plugin：path_provider。
- Channel：无。
- 差异：路径差异（D13）。
- 测试：各平台断言路径。

## 5. ShareService
- 接口：`shareText()/shareFile()/receiveShared()`
- 实现：移动 share_plus + receive_sharing_intent；桌面自研（系统分享面板/URL scheme）。
- plugin：share_plus（五平台）；receive_sharing_intent（移动）。
- Channel：桌面接收分享自研。
- 差异：桌面 receive_sharing_intent 待确认。
- 测试：mock。

## 6. DeepLinkService
- 接口：`registerScheme(legado/yuedu)/onLink()/handleUniversalLink()`
- 实现：app_links（五平台）+ 各平台 URL scheme 注册。
- plugin：app_links。
- Channel：无（plugin 封装）。
- 差异：universal link 仅 iOS/macOS；桌面 URL scheme。
- 测试：mock link 注入。

## 7. NotificationService
- 接口：`createChannel()/notify()/cancel()/onNotificationClick()`
- 实现：flutter_local_notifications（五平台）。
- plugin：flutter_local_notifications。
- Channel：内部。
- 差异：Android 通知渠道；iOS/macOS 授权；桌面 libnotify/通知中心。
- 测试：mock。

## 8. MediaSessionService
- 接口：`setMetadata()/setPlaybackState()/onMediaKey()（play/pause/next/prev）`
- 实现：Android MediaSession（audio_service）；iOS remoteControl（audio_service）；Windows SMTC 自研；macOS MPNowPlayingInfoCenter 自研；Linux MPRIS 自研。
- plugin：audio_service（移动）；桌面自研 MethodChannel+EventChannel。
- Channel：桌面 MC/EC。
- 差异：桌面实现差异（D12）。
- 测试：mock 媒体键事件。

## 9. TtsService
- 接口：`speak()/stop()/pause()/setSpeed()/setPitch()/onProgress()/availableEngines()`
- 实现：flutter_tts（五平台：Android SAPI→TextToSpeech、iOS AVSpeech、macOS NSSpeech、Windows SAPI、Linux speech-dispatcher）。
- plugin：flutter_tts。
- Channel：内部。
- 差异：引擎/语速/断句差异（D11）。
- 测试：mock 进度回调。

## 10. WebViewService
- 接口：`loadUrl()/evalJs()/getCookies()/setUA()/setHeaders()/interceptRequest()/forward()/back()/onTitle()/onProgress()`
- 实现：移动 webview_flutter；桌面自研 PlatformView（Windows WebView2/webview_windows、macOS WKWebView、Linux WebKitGTK）。
- plugin：webview_flutter（移动）；桌面自研 PV。
- Channel：MC（JS 桥/cookie/拦截）+ EC（进度/标题）+ PV（嵌入）。
- 差异：桌面 PV 自研；BackstageWebView 桌面降级（D09）。
- 测试：mock；移动集成测试。

## 11. JsEngineService
- 接口：`eval()/compile()/call()/bindObject()/onLog()`（不绑实现）
- 实现：flutter_js（QuickJS）为主；桌面若不支持→自研原生 JS 桥（JavaScriptCore on macOS/iOS、QuickJS/V8 on Windows/Linux）。
- plugin：flutter_js 或自研。
- Channel：自研桥 MC+EC。
- 差异：JS 运行时行为差异（D19）。
- 测试：JsExtensions 单测 + 书源 JS 回归集。

## 12. BackgroundTaskService
- 接口：`startTask(type)/cancel(id)/onProgress()/isRunning()`（缓存/导出/校验/下载/Web）
- 实现：Android 前台服务（自研 plugin）；iOS BGTaskScheduler；Windows/macOS/Linux 常驻进程 + 托盘。
- plugin：flutter_background_service/workmanager（移动）；桌面自研常驻。
- Channel：MC+EC。
- 差异：前台服务/保活模型差异（D14）。
- 测试：mock 任务状态。

## 13. ClipboardService
- 接口：`copy()/paste()/hasText()`
- 实现：五平台 Clipboard（Flutter 内置）。
- plugin：无（内置）。
- Channel：无。
- 差异：无。
- 测试：mock。

## 14. WindowService
- 接口：`setTitle()/setSize()/setMinSize()/setFullScreen()/alwaysOnTop()/onResize()/onClose()/minimizeToTray()`
- 实现：window_manager（Windows/macOS/Linux）。
- plugin：window_manager。
- Channel：内部。
- 差异：移动无窗口概念；桌面窗口行为（desktop_behavior_spec §1）。
- 测试：桌面集成。

## 15. TrayService
- 接口：`setIcon()/setMenu()/onClick()/minimizeToTray()`
- 实现：tray_manager/system_tray（Windows/macOS/Linux）。
- plugin：tray_manager。
- Channel：内部。
- 差异：iOS 无托盘；Wayland 托盘受限（D22）。
- 测试：桌面集成。

## 16. FileAssociationService
- 接口：`registerTypes()/onOpenFile()`（txt/epub/pdf/mobi/azw3/zip/rar/7z）
- 实现：Android Manifest（静态）；iOS UTType（Info.plist）；Windows 注册表；macOS CFBundleDocumentTypes；Linux .desktop MimeTypes。运行期接收：app_links/平台事件。
- plugin：app_links + 平台原生。
- Channel：MC+EC（唤醒已实例）。
- 差异：注册方式差异（无功能差异）。
- 测试：mock 文件打开事件。

## 17. ProcessTextService
- 接口：`onProcessText()/onSendText()`
- 实现：移动 receive_sharing_intent（PROCESS_TEXT/SEND）；桌面剪贴板/URL scheme 自研。
- plugin：receive_sharing_intent；桌面自研。
- Channel：桌面 MC+EC。
- 差异：桌面无 PROCESS_TEXT，降级（D 标记）。
- 测试：mock。

## 18. ExternalApiService
- 接口：对应 ReaderProvider 对外 API（书籍/书源/订阅源/替换规则 查询/操作）
- 实现：Android ContentProvider（自研 plugin 保留）；iOS/macOS URL scheme；Windows 协议/命名管道；Linux DBus。
- plugin：自研。
- Channel：MC（IPC）。
- 差异：IPC 方式差异（D10）。
- 测试：mock 调用。

## 19. UpdateService（补充）
- 接口：`checkUpdate()/download()/install()/canSelfUpdate()`
- 实现：Android REQUEST_INSTALL_PACKAGES；iOS 仅提示（App Store）；Windows/macOS/Linux auto_updater/Sparkle/AppImage update。
- plugin：auto_updater/自研。
- Channel：MC（安装）。
- 差异：iOS 不可自更新（D06）。
- 测试：mock 版本检查。

## 平台实现矩阵（service × 平台 是否需自研）

| Service | A | i | W | m | L | 自研重点 |
|---|---|---|---|---|---|---|
| FileService | SAF bridge | 沙盒 | 路径 | 书签 | XDG | Android SAF |
| WebViewService | plugin | plugin | PV | PV | PV | 桌面三平台 PV |
| MediaSessionService | audio_service | audio_service | SMTC | NowPlaying | MPRIS | 桌面三平台 |
| JsEngineService | flutter_js | flutter_js | 原生桥 | JSC | 原生桥 | 桌面 JS 运行时 |
| BackgroundTaskService | 前台服务 | BGTask | 常驻 | 常驻 | 常驻 | 桌面常驻+iOS BGTask |
| ExternalApiService | ContentProvider | URL scheme | 协议 | URL scheme | DBus | 全平台 IPC |
| UpdateService | install | 仅提示 | auto_updater | Sparkle | AppImage | 桌面三平台 |
| ProcessTextService | receive_sharing | receive_sharing | 自研 | 自研 | 自研 | 桌面自研 |

## 测试方式总则
- 每个 service 接口可在无平台 plugin 下用 mock 实现单测（业务层测试）。
- 平台实现做集成测试（移动 emulator / 桌面本地运行）。
- 关键 service（JS/WebView/MediaSession/File）建立回归用例。

## 待确认
- flutter_js 桌面实际支持（决定 JsEngineService 是否全自研）。
- receive_sharing_intent 桌面（决定 ProcessTextService 桌面方案）。
- macOS 是否沙盒（影响 FileService/entitlements）。
- 桌面 ContentProvider 替代 IPC 选型（URL scheme vs DBus vs 命名管道）。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。19 个 service 调整如下。

## 移除的 service
- **TtsService**：移除（TTS/朗读不迁移）。
- **MediaSessionService**：移除（仅服务音视频/TTS）。

## 保留的 service（核心链路）
PlatformInfoService、PermissionService、FileService、PathService、ShareService、DeepLinkService、NotificationService（仅下载/Web/缓存通知）、WebViewService（仅书源登录/调试）、JsEngineService、BackgroundTaskService（仅下载/缓存/导出/校验/Web/导入导出）、ClipboardService、WindowService、TrayService、FileAssociationService、ProcessTextService、ExternalApiService、UpdateService。

> NotificationService：通知渠道从「下载/朗读/Web」三渠道收敛为「下载/Web」两渠道（朗读渠道移除）。
> BackgroundTaskService：移除 readAloud/audio/video 任务类型，保留 cache/export/check/download/web/import_export。
> WindowService：移除朗读浮窗置顶；保留阅读全屏/Web 调试窗口置顶。
