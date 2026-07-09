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
