# 平台服务（batch B1）

> 范围 v2：找书 → 管理书 → 文本阅读。平台：Android/iOS/Windows/macOS/Linux。
> 依据：`migration_docs/platform_abstraction_plan.md`、`desktop_behavior_spec.md §6`、`build_and_release_plan.md`。

## 1. PlatformInfoService 职责
- 应用信息：appName/packageName/version/buildNumber（package_info_plus）。
- 平台判断：isAndroid/isIOS/isWindows/isMacOS/isLinux/isDesktop/isMobile/isDebugMode（dart:io + kDebugMode）。
- 系统/设备：platformName/osVersion/deviceModel（device_info_plus）。
- 文件：`services/platform_info_service.dart`（抽象）、`impl/platform_info/platform_info_service_impl.dart`、`impl/platform_info/fake_platform_info_service.dart`。

## 2. PathService 职责
提供五平台统一语义目录 + `ensureCoreDirectories()`。
- appSupportDir / appDocumentsDir / cacheDir / tempDir / configDir
- booksDir（本地文本书导入）
- downloadsDir（文本书缓存/下载，不含音视频/漫画）
- exportsDir（导出）
- backupsDir（备份恢复）
- webServiceDir（Web 服务运行时辅助资源）
- databaseDir（drift）
- legacyDbImportDir（旧库导入暂存）
- legacyDbPath（旧 Android 库路径，可空）
- 文件：`services/path_service.dart`（抽象）、`impl/path/path_service_impl.dart`、`impl/path/fake_path_service.dart`。

## 3. 五平台路径语义
| 目录 | Android | iOS | Windows | macOS | Linux |
|---|---|---|---|---|---|
| appSupport | support | support | %APPDATA%\legado | ~/Library/Application Support/legado | $XDG_DATA_HOME/legado |
| appDocuments | documents | documents | %APPDATA%\legado | ~/Documents | $XDG_DATA_HOME/legado |
| cache | cache | cache | %LOCALAPPDATA% | ~/Library/Caches | $XDG_CACHE_HOME |
| temp | cache | cache | %TEMP% | $TMPDIR | /tmp |
| config | support（无独立 config） | support | support | support | support（XDG_CONFIG_HOME 待确认） |
| books | documents/books | documents/books | documents/books | documents/books | documents/books |
| downloads | documents/downloads | documents/downloads | 系统下载 | ~/Downloads | $XDG_DOWNLOAD_DIR |
| exports | documents/exports | documents/exports | documents/exports | documents/exports | documents/exports |
| backups | support/backups | support/backups | support/backups | support/backups | support/backups |
| webService | support/web | support/web | support/web | support/web | support/web |
| database | support/databases | support/databases | support/databases | support/databases | support/databases |
| legacyDbImport | cache/legacy_import | cache/legacy_import | cache/legacy_import | cache/legacy_import | cache/legacy_import |

> 注：path_provider 在 Linux 不直接区分 XDG_CONFIG_HOME，configDir 暂用 support（已标记待确认）。

## 4. legacyDbPath 的边界
- 仅 Android 相关（原 io.legado.app 数据库）。
- 本 batch 返回 null（仅预留）。
- 实际路径定位与读取权限由 FileService（B2）+ PermissionService + LegacyDbImporter（C9）处理。
- 其他平台始终 null。

## 5. 留到后续 batch 的能力
- FileService（SAF/外部存储/读写/拖拽）→ B2。
- Android SAF 权限 + 文件选择器 → B2。
- LegacyDbImporter（旧库导入/数据映射/跳过 out-of-scope）→ C9。
- 备份恢复（zip+AES/WebDav）→ C11 / I13。
- drift 数据库表/DAO → C1-C5。
- Web 服务（shelf）→ H8。

## 6. 如何在后续模块中依赖 service 抽象
- 经 DI：`getIt<PlatformInfoService>()` / `getIt<PathService>()`。
- 经 Riverpod：`ref.read(getItProvider).<...>()`（app_providers）。
- 业务层只 import `core/platform/services/*` 抽象，**禁止直接 import `core/platform/impl/*`**。
- 测试用 fake 实现（FakePlatformInfoService / FakePathService）override DI。

## 7. 禁止直接 import platform impl
- domain/rule_engine/js_engine/reader_engine/features 不得 import `core/platform/impl/**`。
- 边界由 `tool/check_module_boundaries.dart`（features 禁 platform/impl）+ 模块约定保证。
- impl 仅由 DI（core/di）引用并注入。

---

## B2 补充：FileService / PermissionService

### FileService 职责
基于 path 的文件读写/选择/导入导出（file_picker + dart:io）。详见 `docs/file_permission_services.md`。

### PermissionService 职责
storage/notification/camera 权限（permission_handler）；桌面 notRequired。详见 `docs/file_permission_services.md`。

### 文件类型范围
允许：txt/epub/pdf/mobi/azw3/azw/umd/zip/json/backup/数据库候选。
out-of-scope：漫画/音频/视频/歌词/TTS/弹幕/RSS/字典/规则订阅专用文件。

### Android SAF 边界
基础用 file_picker；SAF 特有能力预留 MethodChannel `legado/file_service`（原生实现留 B2 子任务/C9）。

### legacyDbPath 边界
`getLegacyDbCandidatePath()` 仅 Android 返回候选路径（无权直接读）；实际导入由 LegacyDbImporter（C9）。

### 桌面文件拖拽边界
FileDropService 抽象预留 EventChannel `legado/file_service/drop`；真实拖拽留 I12。

### 留到后续 batch
LegacyDbImporter（C9）、备份恢复（C11/I13）、文件导入导出 UI（I12/I13）、epub/pdf 解析（F5）、书源导入业务（I6）、SAF 原生 channel（B2 子任务/C9）、桌面拖拽（I12）。

---

## B3 补充：ClipboardService / ShareService

### ClipboardService 职责
copyText/pasteText/hasText/clear（Flutter Clipboard）。详见 `docs/clipboard_share_services.md`。

### ShareService 职责
shareText/shareFile/shareFiles/shareUri（share_plus）；saveFileToUserSelectedLocation 复用 FileService.saveFile。详见 `docs/clipboard_share_services.md`。

### share_plus 五平台语义
移动系统分享面板；桌面分享能力有限，文件分享优先用 saveFileToUserSelectedLocation。

### 桌面端分享边界
桌面 shareText/shareUri 行为有限；文件分享用 saveFileToUserSelectedLocation（file_picker saveFile）替代。

### saveFileToUserSelectedLocation 与 FileService 关系
委托 FileService.saveFile，不重复实现保存对话框。

### out-of-scope 分享类型
音频/视频/漫画图片/TTS/歌词/弹幕/RSS/字典/规则订阅专用分享不服务。

---

## B4 补充：WindowService / TrayService

### TrayService 职责
TrayService 提供桌面系统托盘能力：初始化、销毁、设置图标、设置 tooltip、设置基础菜单、显示菜单，以及托盘图标/菜单点击事件。抽象位于 `services/tray_service.dart`，桌面实现基于 `tray_manager`，移动端为 no-op。

### WindowService 新增能力
WindowService 在 A7 基础窗口能力上补充：
- 关闭窗口拦截（window_manager `setPreventClose` + WindowListener）。
- `minimizeToTray()`：保存窗口状态并隐藏窗口。
- `restoreFromTray()`：显示并聚焦窗口。
- `isCloseToTrayEnabled()` / `setCloseToTrayEnabled()`：持久化关闭到托盘开关。
- `setTrayService()`：挂接托盘左键点击恢复窗口。

### WindowService 与 TrayService 边界
- WindowService 管窗口生命周期；TrayService 管系统托盘和托盘事件。
- TrayService 不接页面路由，不创建业务菜单。
- WindowService 不管理后台任务，不代表下载/缓存/Web 服务正在运行。

### 关闭到托盘语义
关闭到托盘仅代表桌面窗口隐藏、进程继续存在；它不是音频/视频/TTS 后台播放，也不是完整 BackgroundTaskService。真正的下载、缓存、导入导出、Web 服务后台生命周期留给 B7。

### 移动端 no-op
Android/iOS 无系统托盘和桌面窗口概念；TrayService/WindowService 对应方法可调用但不产生平台行为。

### Linux / Wayland 降级
Linux 托盘依赖桌面环境 StatusNotifier/AppIndicator 支持；Wayland 下可能不可用。降级策略：托盘不可用时只保留普通窗口、快捷键和应用内入口，真实桌面 smoke test 留到 J5。

### 本批不包含
不包含音频、视频、TTS、MediaSession、朗读控制托盘菜单、真实业务菜单、页面路由、后台任务和 Web 服务实现。详见 `docs/tray_window_services.md`。

---

## B5 补充：DeepLinkService / FileAssociationService / ProcessTextService

### DeepLinkService 职责
接收 deep link / scheme link / 外部 URL 唤起事件，并解析为 `AppDeepLink`。当前支持 unknown、bookSource、book、search、backup、webService 类型。只解析和分发事件，不做业务跳转、不导入书源、不执行搜索、不启动 Web 服务。

### FileAssociationService 职责
接收系统“用本应用打开文件”的事件，并解析为 `FileOpenRequest`。当前支持 txt/epub/pdf/mobi/azw3/azw/umd/zip/json/backup/db/sqlite/sqlite3 等主链路候选类型。只做事件接收和分类，不复制文件、不导入书籍、不解析 epub/pdf、不导入备份、不导入数据库。

### ProcessTextService 职责
接收 Android ACTION_PROCESS_TEXT / ACTION_SEND 文本处理事件，并解析为 `ProcessTextRequest`。iOS/Windows/macOS/Linux 当前 no-op。只统一外部文本事件，不执行搜索、不创建书源、不打开页面。

### 平台边界
- Android：Flutter 工程 MainActivity 配置 ACTION_VIEW、ACTION_PROCESS_TEXT，并通过 `legado/app_link` / `legado/app_link/events` 输出统一事件。
- iOS/macOS：声明 `legado` / `yuedu` URL scheme 和基础 document types；业务处理留 I12。
- Windows/Linux：运行期 service 已预留；URL protocol、文件关联注册表、`.desktop` MimeTypes 等安装期配置留 J11。

### generated plugin registrant
`app_links` 可能触发 Flutter 自动更新 generated plugin registrant；只保留自动生成的必要 diff，不手写无关 generated 内容。

### out-of-scope 类型
漫画图片包、音频、视频、歌词、弹幕、TTS 文件、RSS/字典/规则订阅专用文件均不建立本批专用处理。详见 `docs/deep_link_file_association_process_text.md`。

---

## B6 补充：NotificationService

### NotificationService 职责
NotificationService 提供下载、Web 服务、通用任务状态通知抽象。抽象位于 `services/notification_service.dart`，真实实现基于 `flutter_local_notifications`，测试实现位于 `impl/notification/fake_notification_service.dart`，不支持平台降级到 no-op。

### 渠道范围
仅保留 `download`、`webService`、`taskStatus` 三类语义；Android channel id 分别为 `legado_download`、`legado_web_service`、`legado_task_status`。不创建朗读、TTS、音频、视频、MediaSession、漫画、歌词、弹幕渠道。

### 权限边界
app 启动可调用 `initialize()`，只初始化插件和 Android channels，不请求通知权限、不展示通知。通知权限由 `PermissionService.requestNotificationPermission()` 统一委托，后续功能在用户动作触发时再申请。

### DI / Provider / Barrel
`service_locator.dart` 注册 `NotificationService`；`app_dependencies.dart` 启动时调用 `initialize()`；`app_providers.dart` 暴露 `notificationServiceProvider`；`core.dart` 仅导出抽象和模型，不导出 impl。

### 平台配置
Android Flutter 工程仅新增 `POST_NOTIFICATIONS` 权限。B6 未新增 foreground service、媒体、朗读、音视频或 WebView 配置。真实通知 smoke test 留到后续五平台 smoke。

详见 `docs/notification_service.md`。

---

## B7 补充：BackgroundTaskService

### BackgroundTaskService 职责
BackgroundTaskService 提供 app 内长任务注册、状态流转、进度快照、事件流和通知联动基础。抽象位于 `services/background_task_service.dart`，当前真实实现为内存状态机，测试实现位于 `impl/background_task/fake_background_task_service.dart`。

### 支持的任务类型
当前仅作为分类标签：`download`、`webService`、`cache`、`check`、`importFile`、`exportFile`、`importExport`、`backup`、`restore`、`legacyDbImport`、`generic`。这些类型不包含真实下载器、Web 服务、备份恢复或旧库导入逻辑。

### 任务状态机与进度
状态包含 `pending`、`running`、`paused`、`completed`、`failed`、`cancelled`。进度模型包含 `current`、`total`、`percent`、`message`、`indeterminate`；`total <= 0`、未知总量或 indeterminate 时 `percent` 为 null。

### NotificationService 映射
`download` 映射到下载通知，`webService` 映射到 Web 服务通知，其余任务映射到 `taskStatus`。`initialize()` 和 `registerTask()` 不展示通知；只有 start/update/complete/fail/cancel 等状态变化才可能触发通知。通知权限仍由 B6 NotificationService/PermissionService 边界管理。

### 平台边界
当前 BackgroundTaskService 不是系统级后台执行框架，不接 WorkManager/background_fetch/flutter_background_service，不保证 app 关闭后任务继续运行。Android/iOS/Windows/macOS/Linux 语义均为 app 内状态管理；系统级后台能力留后续专门 batch 评估。

### 后续 batch
真实下载器、缓存任务、Web 服务、导入导出、备份恢复和 LegacyDbImporter 均留后续对应 batch。本批明确不包含音频/视频/TTS 后台播放、MediaSession、漫画下载和系统级后台保活。

详见 `docs/background_task_service.md`。

---

## C1 补充：Database / PathService 接入

### DatabaseConnectionFactory 职责
DatabaseConnectionFactory 位于 `lib/data/database/database_connection.dart`，负责根据 `PathService.databaseDir()` 打开正式 drift 数据库连接，文件名为 `legado_flutter.sqlite`。测试使用 `openInMemoryDatabaseConnection()`，不依赖真实用户文件或旧 Android 数据库。

### 五平台路径策略
数据库目录继续沿用 B1 PathService 的 `databaseDir`：Android/iOS/Windows/macOS/Linux 均落在 app support 语义下的 `databases` 目录。data/database 层可以使用 `dart:io` 与 `drift/native.dart`，因为 Web 不在目标平台。

### legacyDbPath 边界
C1 不读取 `legacyDbPath()`，不接旧 Android 数据库路径，不执行 LegacyDbImporter。Room v89 兼容和旧库导入留后续 C batch。

详见 `docs/database.md`。

---

## D4 补充：PlatformNetworkConfig（proxy / TLS / cleartext / ATS）

### PlatformNetworkConfig 职责
PlatformNetworkConfig 提供跨平台的代理、TLS、cleartext、ATS 配置能力。抽象位于 `services/platform_network_config.dart`，真实实现位于 `impl/platform_network/platform_network_config_impl.dart`，测试 fake 位于 `impl/platform_network/fake_platform_network_config.dart`。

### 代理配置（D18）
- 桌面端（Windows/macOS/Linux）：读取 `HTTPS_PROXY` > `HTTP_PROXY` > `ALL_PROXY` 环境变量（大小写兼容），经 `ProxyConfig.tryParse` 解析为 Android 风格字符串 `(http|socks4|socks5)://(host):(port)(@user@pass)?`。
- 移动端（Android/iOS）：返回 null（对齐 Android 不读环境变量行为）。
- `ProxyConfig` 模型位于 `lib/network/proxy_config.dart`，解析正则对齐 Android `HttpHelper.getProxyClient`（端口 `\d{2,5}`）。

### TLS 配置
- 默认 `TlsConfig.defaultConfig`（信任所有证书，对齐 Android `SSLHelper.unsafeTrustManager`）。
- dio 通过 `IOHttpClientAdapter.createHttpClient` 注入 `badCertificateCallback = (_, _, _) => true`。
- 书源常用自签名证书，信任所有证书是书源兼容的刚需。

### cleartext / ATS 配置
- Android：`android/app/src/main/res/xml/network_security_config.xml`（`cleartextTrafficPermitted=true`）+ AndroidManifest `usesCleartextTraffic=true` + `networkSecurityConfig` 引用。
- iOS：`ios/Runner/Info.plist` 的 `NSAppTransportSecurity`（`NSAllowsArbitraryLoads=true` + `NSAllowsArbitraryLoadsInWebContent=true`）。
- 桌面：无限制。

### DI 集成
- `service_locator.dart`：`PlatformNetworkConfig` 注册为 singleton；`Dio` lazy 注册时自动注入 `resolvedSystemProxy` + `tlsConfig`。
- `app_providers.dart`：暴露 `platformNetworkConfigProvider`。

### 留到后续 batch
- cookie 持久化（D3）、AnalyzeUrl（D6）、Cronet（D01，待 F 阶段实测）、五平台真实网络请求 smoke test（J5）。

详见 `docs/platform_services.md` 本节 + `migration_docs/known_differences.md` D17/D18。
