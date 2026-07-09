# 迁移拆批计划 — Android → Flutter 全平台迁移（范围 v2）

> 阶段：第六阶段（migration-slicer）
> 范围：v2，仅「找书 → 管理书 → 文本阅读」核心链路。
> 目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu。
> 依据：前五阶段 18 份文档 + 范围变更 v2。
> 原则：不一次性全量重写；单 batch 聚焦单一模块；独立 review/test/回滚；高风险模块细拆；页面迁移须在引擎/数据层/平台抽象就绪后；每批五平台影响与验收；不把桌面留到最后；**不重新加入漫画/音频/视频/TTS/MediaSession/弹幕歌词**。
> Batch 编号：A 工程基础 / B 平台抽象 / C 数据层 / D 网络解析 / E JS 引擎 / F 规则引擎 / G 文本阅读器 / H WebView/Web 服务 / I 页面 / J 测试发布。

## 0. Out-of-scope 批次（skipped，不实现）
以下功能本轮不迁移，对应批次状态为 skipped（见 migration_progress.md）：
manga_engine 全部、audio service、video service、TtsService、MediaSessionService（无非音视频/非TTS用途）、弹幕/歌词、ReadMangaActivity、AudioPlayActivity、VideoPlayerActivity、TTS/听书/朗读页面、TTS progress/highlight EventChannel、独立音视频/朗读后台、漫画/音视频缓存、RSS 阅读、字典、规则订阅等非主链路。

## 1. 全局依赖与并行规则
- 串行主干：A1→A2→A3→A4（工程基础必须先）；C1→C2→C3→C6→C7→C8（数据库链）；E1→E2→E4→E5/E6/E7→E8→E9（JS 引擎链）；G1→G2→G3→G4/G5→G6→G7/G8/G9（阅读器链）。
- 可并行：B 阶段各 service（B1 后可并行 B2-B5）；D 阶段 D5/D6/D7-D11 可并行；E5/E6/E7 三个 JsExtensions 批可并行；H1 后 H3/H4/H8/H9 可并行；I 阶段各页面（前置就绪后）可并行。
- 阻塞：页面 I 阶段阻塞于 A/B/C/D/E/F/G/H 核心；J6 阻塞于 E9；J7 阻塞于 C9；J8 阻塞于 G10。

---

# A. 工程基础阶段

## A1 Flutter 工程骨架 + 五平台 enable
- 优先级：P0
- 目标：创建 Flutter 工程，启用 android/ios/windows/macos/linux，建立目录结构骨架。
- 前置条件：无。
- 涉及 Android 源文件：无（仅参考 app/build.gradle applicationId=io.legado.app）。
- 涉及 Flutter 目标文件：pubspec.yaml、lib/main.dart、android/ ios/ windows/ macos/ linux/。
- 需要读取的 migration_docs：flutter_architecture.md(§1 目录)、build_and_release_plan.md(§1)。
- 实现步骤：flutter create --platforms=android,ios,windows,macos,linux --org io.legado legado_app；按 flutter_architecture §1 建 lib/ 子目录（app/core/di/platform/data/network/rule_engine/js_engine/reader_engine/webview/web_service/features/domain/models/theme）；设 applicationId io.legado.app（Android，兼容原 ContentProvider authorities）。
- 禁止事项：不迁移业务代码；不启用 web；不改 Android 原项目。
- 验收标准：五平台 `flutter create` 成功；目录结构符合架构文档。
- 测试命令：`flutter --version`；`flutter config`；`flutter pub get`。
- Android 验收：android/ 目录可编译。iOS 验收：ios/ 目录存在。Windows/macOS/Linux 验收：对应目录存在且 desktop enable。
- 跨平台风险：低。
- 回滚边界：删除新建 Flutter 工程目录（不影响原 Android 项目）。
- 需要更新的文档：migration_progress.md。
- 完成后必须输出的总结：工程骨架建立，五平台目录就绪。
- 是否可并行：否（后续全依赖）。
- 依赖的 batch：无。阻塞的 batch：A2-A7、全部后续。

## A2 lint/analyze/test 基线
- 优先级：P0｜目标：analysis_options.yaml（pedantic+lints）、test 目录、CI lint 基线。
- 前置：A1。Android 源：无。Flutter 目标：analysis_options.yaml、test/。
- 读取：build_and_release_plan.md(§3)。步骤：配置 flutter_lints；设 `flutter analyze` 零 error 基线；建 test/ 与 integration_test/。
- 验收：`flutter analyze` 通过。测试命令：`flutter analyze`。
- 五平台验收：全平台 analyze 一致。风险：低。回滚：删除配置。
- 更新文档：migration_progress.md。总结：lint/test 基线就绪。
- 可并行：否。依赖 A1。阻塞 A3。

## A3 基础依赖（Riverpod+get_it+freezed/json_serializable/drift/dio）
- 优先级：P0｜目标：pubspec 基础依赖 + DI 骨架。
- 前置：A2。Android 源：app/build.gradle、libs.versions.toml。Flutter 目标：pubspec.yaml、lib/di/。
- 读取：flutter_architecture.md(§3,§10)、plugin_compatibility_matrix.md(保留 plugin 列表)。
- 步骤：加 riverpod/get_it/freezed/json_serializable/drift/dio/path_provider/file_picker 等核心依赖（按 v2 保留清单，**不加 media_kit/just_audio/audio_service/flutter_tts/video_player**）；建 di/ provider 与 get_it 注册骨架。
- 禁止：不加 out-of-scope plugin。验收：`flutter pub get` 成功；`flutter analyze` 通过。
- 测试命令：`flutter pub get`、`flutter analyze`。五平台验收：依赖解析五平台一致。
- 风险：中（plugin 版本兼容）。回滚：还原 pubspec。
- 更新：migration_progress.md。总结：依赖与 DI 骨架就绪。
- 可并行：否。依赖 A2。阻塞 A4 及后续。

## A4 目录结构与模块边界
- 优先级：P0｜目标：落地 lib/ 各模块包占位 + 模块边界 lint（业务层不依赖 platform）。
- 前置：A3。读取：flutter_architecture.md(§1,§2)、kotlin_dart_mapping.md(§11)。
- 步骤：建各模块占位文件；配置 import lint（core/rule_engine/js_engine/reader_engine 不得 import platform 实现）。
- 验收：模块边界 lint 规则生效。测试：`flutter analyze`。
- 五平台验收：纯 Dart 模块无平台依赖。风险：低。回滚：删除占位。
- 更新：migration_progress.md。总结：模块边界确立。
- 可并行：否。依赖 A3。阻塞 A5-A7、B 起。

## A5 主题/颜色/字体/assets
- 优先级：P0｜目标：迁移 colors/dimens/styles→ThemeData + assets(bg/font/textmate/web/defaultData/epub)。
- 前置：A4。Android 源：res/values/colors.xml、dimens.xml、styles.xml、assets/*。
- Flutter 目标：lib/theme/、assets/、pubspec assets。
- 读取：ui_parity_spec.md(§0 token)、page_mapping_table.md(§5 资源)、build_and_release_plan.md(§11)。
- 步骤：colors→ColorScheme；dimens→常量；AppTheme.Light/Dark→ThemeData；复制 assets（bg/font/textmate/web/defaultData/epub）；flutter_launcher_icons 五平台。
- 禁止：不迁移漫画/音视频相关资源（item_book_manga_*、video_layout_*、danmaku）。验收：Theme 切换正常；assets 加载。
- 测试命令：`flutter analyze`、widget test 加载 Theme。五平台验收：五平台字体/资源加载一致。
- 风险：中（VectorDrawable 转换 D25）。回滚：还原 assets。
- 更新：migration_progress.md、known_differences.md（VectorDrawable 待确认）。总结：主题/assets 就绪。
- 可并行：是（与 A6/A7 可并行）。依赖 A4。阻塞 I 阶段 UI。

## A6 响应式布局基础
- 优先级：P0｜目标：断点（compact/medium/expanded/large）+ LayoutBuilder 适配工具。
- 前置：A4。Android 源：无。Flutter 目标：lib/core/layout/。
- 读取：responsive_layout_rules.md(§1,§2)、desktop_behavior_spec.md(§1)。
- 步骤：实现 WindowWidthSizeClass 判断 + 响应式 Scaffold（NavBar/Rail/Drawer）；最大内容宽度约束。
- 验收：不同宽度断点切换正确。测试：widget test 断点。
- 五平台验收：五平台断点一致。风险：低。回滚：删除工具。
- 更新：migration_progress.md。总结：响应式基础就绪。
- 可并行：是（A5/A7）。依赖 A4。阻塞 I 阶段。

## A7 桌面窗口/键鼠/快捷键/右键/滚轮/focus 基础
- 优先级：P0｜目标：window_manager 窗口（最小尺寸/默认 1024×720/居中）+ 桌面输入基础（Shortcuts/Actions/ContextMenuController/Listener）。
- 前置：A4。Android 源：无。Flutter 目标：lib/app/window_setup.dart、lib/core/input/。
- 读取：desktop_behavior_spec.md(§1-§4,§12,§13)、responsive_layout_rules.md(§8)。
- 步骤：window_manager 初始化；最小 480×360；桌面快捷键框架（Ctrl+S/F/←/→/Esc 等）；右键菜单/滚轮/focus 工具；移动 no-op。
- 验收：桌面窗口尺寸/快捷键/右键生效；移动不受影响。测试：桌面手动 + widget test。
- 五平台验收：Windows/macOS/Linux 窗口与键鼠；Android/iOS no-op。风险：中（Wayland）。回滚：禁用桌面初始化。
- 更新：migration_progress.md、known_differences.md（D22 Wayland）。总结：桌面基础设施就绪。
- 可并行：是（A5/A6）。依赖 A4。阻塞 B4、I 阶段。

---

# B. 平台抽象基础阶段

## B1 PlatformInfoService / PathService
- 优先级：P0｜目标：device_info_plus/package_info_plus + path_provider 各平台目录。
- 前置：A3。Android 源：无。Flutter 目标：lib/platform/services/、impl/。
- 读取：platform_abstraction_plan.md(§1,§4)、platform_api_contract.md（无独立 Channel，经 plugin）、desktop_behavior_spec.md(§6)。
- 步骤：PlatformInfoService（版本/平台）；PathService（cache/download/export/backup/config/temp/books/legacyDbPath）。
- 验收：五平台路径返回正确。测试：`flutter test` 各平台路径断言。
- 五平台验收：A db 目录 / i 沙盒 / W AppData / m AppSupport / L XDG。风险：低。回滚：删除 service。
- 更新：migration_progress.md。总结：基础路径服务就绪。
- 可并行：否（B 阶段起点）。依赖 A3。阻塞 B2、C1、C9。

## B2 FileService / PermissionService
- 优先级：P0｜目标：文件读写/SAF/外部存储/拖拽 + 权限。
- 前置：B1。Android 源：utils/FileDoc.kt、FileUtils.kt、lib/permission/*、AndroidManifest(MANAGE_EXTERNAL_STORAGE)。
- Flutter 目标：lib/platform/services/file_service.dart、permission_service.dart、impl/。
- 读取：platform_abstraction_plan.md(§2,§3)、platform_api_contract.md(§5 legado/file_service)、platform_bridge_plan.md(C5)。
- 步骤：FileService 抽象（read/write/pick/importBooks/dragDrop）；Android SAF MethodChannel(legado/file_service)；PermissionService（storage/notifications/camera）；桌面 file_picker + 拖拽 EC(legado/file_service/drop)。
- 验收：Android SAF 读写；桌面文件选择/拖拽。测试：mock + 平台集成。
- 五平台验收：A SAF / i 沙盒 / W 路径 / m 书签 / L XDG。风险：高（SAF/路径 D13）。回滚：service 降级。
- 更新：migration_progress.md、known_differences.md。总结：文件/权限服务就绪。
- 可并行：是（B3/B5）。依赖 B1。阻塞 C9、I9、I12、I13。

## B3 ClipboardService / ShareService
- 优先级：P1｜目标：Clipboard 内置 + share_plus。
- 前置：B1。Android 源：无（对应 ShareUtils）。Flutter 目标：lib/platform/services/。
- 读取：platform_abstraction_plan.md(§5,Clipboard)、platform_bridge_plan.md(C15)。
- 步骤：ClipboardService（copy/paste）；ShareService（shareText/shareFile/saveFilePicker）。
- 验收：五平台复制/分享。测试：mock。
- 五平台验收：五平台 share_plus。风险：低。回滚：删除。
- 更新：migration_progress.md。总结：剪贴板/分享就绪。
- 可并行：是（B2/B4/B5）。依赖 B1。阻塞 I12。

## B4 WindowService / TrayService
- 优先级：P1｜目标：window_manager + tray_manager 桌面窗口/托盘；移动 no-op。
- 前置：A7。Android 源：无（WebTileService 桌面用托盘替代）。Flutter 目标：lib/platform/services/。
- 读取：platform_abstraction_plan.md(§14,§15)、platform_api_contract.md(§11,§12)、platform_bridge_plan.md(C12,C13)。
- 步骤：WindowService（setTitle/setSize/setMinSize/fullScreen/alwaysOnTop/onResize/onClose/saveState）；TrayService（setIcon/setMenu/onClick/minimizeToTray）；移动 no-op。
- 验收：桌面窗口/托盘；移动不受影响。测试：桌面集成。
- 五平台验收：W/m/L 窗口+托盘；A/i no-op。风险：中（Wayland 托盘 D22）。回滚：禁用。
- 更新：migration_progress.md、known_differences.md。总结：窗口/托盘就绪。
- 可并行：是（B2/B3/B5）。依赖 A7。阻塞 H8（Web 服务托盘）、I 阶段桌面。

## B5 DeepLinkService / FileAssociationService / ProcessTextService
- 优先级：P1｜目标：app_links（legado:// yuedu://）+ 文件关联 + 分享接收。
- 前置：B1。Android 源：AndroidManifest(OnLineImportActivity/FileAssociationActivity/SharedReceiverActivity)。
- Flutter 目标：lib/platform/services/、各平台原生配置。
- 读取：platform_abstraction_plan.md(§6,§16,§17)、platform_api_contract.md(§13 legado/app_link)、platform_bridge_plan.md(C14)。
- 步骤：注册 schemes/mimeTypes/fileExts；onDeepLink/onOpenFile/onProcessText Stream；五平台原生配置（Android Manifest/iOS Info.plist/W 注册表/m Info.plist/L .desktop）；PROCESS_TEXT 桌面降级（D44）。
- 验收：legado:// 导入；epub 打开；分享文本。测试：mock 注入。
- 五平台验收：五平台深链/文件关联。风险：中（PROCESS_TEXT 桌面）。回滚：移除注册。
- 更新：migration_progress.md、known_differences.md。总结：入口服务就绪。
- 可并行：是（B2/B3/B4）。依赖 B1。阻塞 I12。

## B6 NotificationService（限下载/Web 服务通知）
- 优先级：P1｜目标：flutter_local_notifications，两渠道（下载/Web），移除朗读渠道。
- 前置：A3。Android 源：App.kt(createNotificationChannels)、service/* 通知。
- Flutter 目标：lib/platform/services/notification_service.dart。
- 读取：platform_abstraction_plan.md(Notification)、platform_api_contract.md(§9)、platform_bridge_plan.md(C10)。
- 步骤：createChannel（download/web）；notify（进度/操作按钮）；onClick Stream；Android POST_NOTIFICATIONS 权限。
- 禁止：不建朗读/音视频渠道。验收：下载进度通知 + 点击跳转。
- 测试：mock。五平台验收：A 渠道 / i 授权 / W·m·L 通知中心。风险：中。回滚：禁用通知。
- 更新：migration_progress.md。总结：通知服务（下载/Web）就绪。
- 可并行：是。依赖 A3。阻塞 B7、I9。

## B7 BackgroundTaskService（限下载/缓存/Web 服务/导入导出）
- 优先级：P0｜目标：跨平台后台任务，任务类型限 cache/export/check/download/web/import_export。
- 前置：B6。Android 源：service/CacheBookService、ExportBookService、CheckSourceService、DownloadService、WebService。
- Flutter 目标：lib/platform/services/background_task_service.dart、impl/。
- 读取：platform_abstraction_plan.md(BackgroundTask)、platform_api_contract.md(§4 legado/background_task)、platform_bridge_plan.md(C4)。
- 步骤：startTask/cancel/query + onProgress EventChannel；Android 前台服务(dataSync)；iOS BGTask；桌面常驻进程+托盘。
- 禁止：不加 readAloud/audio/video 任务类型。验收：缓存任务进度事件 + 通知。
- 测试：mock 进度。五平台验收：A 前台服务 / i BGTask / W·m·L 常驻。风险：高（保活 D14）。回滚：任务降级前台。
- 更新：migration_progress.md、known_differences.md。总结：后台任务服务就绪。
- 可并行：否。依赖 B6。阻塞 I9、H8。

---

# C. 数据层阶段

## C1 drift 数据库骨架
- 优先级：P0｜目标：AppDatabase drift 类 + sqlite3_flutter_libs/ffi + schema export。
- 前置：B1。Android 源：data/AppDatabase.kt(version=89)。Flutter 目标：lib/data/db/app_database.dart。
- 读取：model_mapping_table.md(§6)、flutter_architecture.md(§6)。
- 步骤：建 drift AppDatabase；sqlite3_flutter_libs(移动)+ffi(桌面)；drift_dev schema export 配置；路径经 PathService。
- 验收：`flutter pub run drift_dev schema` 生成；DB 打开。测试：drift schema 单测。
- 五平台验收：五平台 DB 打开。风险：中。回滚：删除 DB 类。
- 更新：migration_progress.md。总结：DB 骨架就绪。
- 可并行：否。依赖 B1。阻塞 C2-C11。

## C2 核心表 schema
- 优先级：P0｜目标：核心表 Book/BookChapter/BookSource/BookGroup/Bookmark/Cache/Cookie/ReplaceRule/TxtTocRule/SearchBook/SearchKeyword/ReadRecord。
- 前置：C1。Android 源：data/entities/。Flutter 目标：lib/data/db/tables/。
- 读取：model_mapping_table.md(§1,§2)、android_inventory.md(§6)。
- 步骤：drift Table 类（字段/默认值/主键一一对应）；保留 Book.ReadConfig 的 ttsEngine/openCredits/closeCredits/splitLongChapter 字段兼容（UI 不暴露）；HttpTTS 表保留兼容定义（UI 不暴露）。
- 禁止：不删除混用字段（D45）。验收：schema 与原表结构对齐。
- 测试：schema 单测。五平台验收：五平台一致。风险：中。回滚：删除表。
- 更新：migration_progress.md、model_mapping_table.md。总结：核心表就绪。
- 可并行：否。依赖 C1。阻塞 C3。

## C3 剩余表 schema
- 优先级：P1｜目标：剩余实体表（BookChapterReview/BookSourcePart/BookProgress/DictRule（保留兼容）/KeyboardAssist/ReadRecordShow/ReplaceBook/RssArticle/RssReadRecord/RssSource/RssStar/RuleSub/Server/HttpTTS（兼容）+ 规则子实体 JSON 嵌套）。
- 前置：C2。Android 源：data/entities/*、entities/rule/*。Flutter 目标：lib/data/db/tables/。
- 读取：model_mapping_table.md(§3)、android_inventory.md(§6)。
- 步骤：剩余 Table；规则子实体（BookInfoRule/ContentRule/ExploreRule/SearchRule/TocRule/ReviewRule）作 BookSource JSON TypeConverter。
- 禁止：DictRule/Rss* 表若本轮 UI 不暴露，保留 schema 兼容但不建 Repository 入口（待确认是否本轮用）。验收：全部表 schema 对齐。
- 测试：schema 单测。五平台验收：一致。风险：中。回滚：删除表。
- 更新：migration_progress.md、model_mapping_table.md。总结：全部表就绪。
- 可并行：否。依赖 C2。阻塞 C4。

## C4 DAO batch 1
- 优先级：P0｜目标：核心 DAO（BookDao/BookChapterDao/BookSourceDao/BookGroupDao/BookmarkDao/CacheDao/CookieDao/ReplaceRuleDao/TxtTocRuleDao/SearchBookDao/SearchKeywordDao/ReadRecordDao）。
- 前置：C2。Android 源：data/dao/。Flutter 目标：lib/data/db/daos/。
- 读取：model_mapping_table.md(§5)、repository_mapping_table.md。
- 步骤：drift @DriftAccessor DAO，方法（insert/delete/update/get/byXxx/watch→Stream）一一对应；Flow→watch。
- 验收：CRUD + watch 单测。测试：drift 单测。
- 五平台验收：一致。风险：中。回滚：删除 DAO。
- 更新：migration_progress.md。总结：核心 DAO 就绪。
- 可并行：是（与 C6 TypeConverter）。依赖 C2。阻塞 F/I 阶段。

## C5 DAO batch 2
- 优先级：P1｜目标：剩余 DAO（BookChapterReview/BookSourcePart/DictRule/HttpTTS(兼容,无UI)/KeyboardAssists/RssArticle/RssReadRecord/RssSource/RssStar/RuleSub/Server）。
- 前置：C3。Android 源：data/dao/。Flutter 目标：lib/data/db/daos/。
- 读取：model_mapping_table.md(§5)。
- 步骤：剩余 DAO；HttpTTS DAO 保留兼容无 UI 入口。
- 验收：CRUD 单测。测试：drift 单测。五平台验收：一致。风险：低。回滚：删除。
- 更新：migration_progress.md。总结：全部 DAO 就绪。
- 可并行：是。依赖 C3。阻塞 I 阶段。

## C6 TypeConverter
- 优先级：P0｜目标：JSON/枚举/嵌套 TypeConverter（BookSource 规则、ReadConfig、List<String>、BookSourceType）。
- 前置：C2。Android 源：data/entities/BookSource.Converters 等。Flutter 目标：lib/data/db/converters/。
- 读取：model_mapping_table.md(§4)、kotlin_dart_mapping.md(§5)。
- 步骤：drift TypeConverter；freezed 嵌套 model（ReadConfig/规则子实体）。
- 验收：读写 JSON 字段往返一致。测试：单测。
- 五平台验收：一致。风险：中。回滚：删除 converter。
- 更新：migration_progress.md。总结：TypeConverter 就绪。
- 可并行：是（C4/C5）。依赖 C2。阻塞 C7。

## C7 Room v1-v89 migration 映射
- 优先级：P0｜目标：逐条翻译 Room ~34 迁移函数→drift Migration。
- 前置：C6。Android 源：data/DatabaseMigrations.kt、app/schemas/*.json。Flutter 目标：lib/data/db/migrations/。
- 读取：model_mapping_table.md(§6)、flutter_architecture.md(§6)、kotlin_dart_mapping.md(§5)。
- 步骤：逐条对照 app/schemas JSON 翻译迁移（addColumn/alterTable/SQL）；新装 onCreate 建最新 schema；onUpgrade 链。
- 禁止：不因功能砍掉而删字段。验收：迁移链 v1→v89 可执行。
- 测试：drift migration 单测。五平台验收：一致。风险：高（D33）。回滚：还原迁移。
- 更新：migration_progress.md、known_differences.md。总结：迁移链就绪。
- 可并行：否。依赖 C6。阻塞 C8。

## C8 schema diff / migration test
- 优先级：P0｜目标：drift schema export vs app/schemas JSON diff + verifySelfDart 迁移测试。
- 前置：C7。Flutter 目标：test/db/。
- 读取：model_mapping_table.md(§6)。
- 步骤：drift_dev schema 导出；对比 Room schema；迁移前后数据完整性测试。
- 验收：schema 对齐 + 迁移测试通过。测试：`flutter test test/db/`。
- 五平台验收：一致。风险：高。回滚：修迁移。
- 更新：migration_progress.md。总结：迁移验证通过。
- 可并行：否。依赖 C7。阻塞 C9。

## C9 LegacyDbImporter
- 优先级：P0｜目标：Android 老用户原 io.legado.app .db→drift 导入。
- 前置：B2、C8。Android 源：data/AppDatabase.kt。Flutter 目标：lib/data/db/legacy_importer.dart。
- 读取：model_mapping_table.md(§6,范围v2)、platform_bridge_plan.md(D45)、flutter_architecture.md(§6)。
- 步骤：PathService.legacyDbPath(A)→PermissionService 读权限→FileService 读 .db→字段映射导入 drift。
- 跳过策略：跳过/忽略纯漫画/音视频数据（按 Book.type 过滤跳过漫画书）；HttpTTS 表可选只读兼容或跳过；TTS 字段（ttsEngine 等）保留空；不因 out-of-scope 数据导致整体失败（按表过滤 + 缺失字段默认值）。
- 禁止：不导入朗读/TTS 设置值。验收：老库导入成功且核心数据完整。
- 测试：导入测试（样本 .db）。五平台验收：仅 Android 导入；其他跳过。风险：高（D45）。回滚：导入标记失败不覆盖。
- 更新：migration_progress.md、known_differences.md、model_mapping_table.md。总结：旧库导入就绪。
- 可并行：否。依赖 C8、B2。阻塞 J7。

## C10 SharedPreferences / settings
- 优先级：P0｜目标：AppConfig/ReadBookConfig/ThemeStore → shared_preferences + secure_storage(webdav 密码)。
- 前置：B1。Android 源：help/config/AppConfig.kt、ReadBookConfig.kt、PreferKey、res/xml/pref_*.xml。Flutter 目标：lib/data/prefs/。
- 读取：kotlin_dart_mapping.md(§5)、platform_capability_inventory.md(C2)。
- 步骤：PreferKey 常量一一对应；ReadBookConfig（排版/字体/字号/行距/段距/背景/夜间，移除 TTS 项）；secure_storage 敏感配置。
- 禁止：不迁移 TTS/音视频设置项。验收：键名/默认值一一对应；读写正确。
- 测试：单测。五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：配置层就绪。
- 可并行：是（C4-C8 期间）。依赖 B1。阻塞 G8、I14。

## C11 备份恢复数据兼容
- 优先级：P1｜目标：Backup/Restore（zip+AES）数据层 + WebDav 备份。
- 前置：C4、B2。Android 源：help/storage/Backup.kt、Restore.kt、BackupAES.kt、help/AppWebDav.kt、lib/webdav/*。Flutter 目标：lib/data/backup/、lib/data/webdav/。
- 读取：model_mapping_table.md(范围v2)、repository_mapping_table.md、platform_capability_inventory.md(C4,C5)。
- 步骤：BackupAES AES 对齐；zip 打包核心数据（跳过漫画/音视频/HttpTTS UI 数据）；WebDav 上传/下载（自研 dio+xml）。
- 禁止：不备份/恢复 TTS/音视频功能入口。验收：备份→恢复往返一致。
- 测试：单测。五平台验收：五平台一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：备份恢复就绪。
- 可并行：是。依赖 C4、B2。阻塞 I13。

---

# D. 网络与解析基础阶段

## D1 dio 网络骨架
- 优先级：P0｜目标：dio 客户端 + 基础 options（timeout/retry 策略）。
- 前置：A3。Android 源：help/http/OkHttpUtils.kt、HttpHelper.kt。Flutter 目标：lib/network/dio_client.dart。
- 读取：flutter_architecture.md(§7)、kotlin_dart_mapping.md(§4)。
- 步骤：Dio 单例；默认 timeout/retry；UA 默认。
- 验收：GET/POST 成功。测试：mock。
- 五平台验收：一致。风险：低。回滚：删除。
- 更新：migration_progress.md。总结：网络骨架就绪。
- 可并行：否。依赖 A3。阻塞 D2-D6、E5。

## D2 interceptor（header/user-agent/retry/timeout/log）
- 优先级：P0｜目标：dio Interceptor 链（Decompress/Exception/Log/Retry/Header/UA）。
- 前置：D1。Android 源：help/http/DecompressInterceptor.kt、OkHttpExceptionInterceptor.kt、OkhttpUncaughtExceptionHandler.kt。Flutter 目标：lib/network/interceptors/。
- 读取：flutter_architecture.md(§7)、kotlin_dart_mapping.md(§4)。
- 步骤：逐拦截器对齐；错误码映射。
- 验收：拦截器链生效。测试：mock。
- 五平台验收：一致。风险：中。回滚：移除拦截器。
- 更新：migration_progress.md。总结：拦截器就绪。
- 可并行：否。依赖 D1。阻塞 D3。

## D3 cookie 持久化
- 优先级：P0｜目标：dio_cookie_jar + drift CookieDao 持久化。
- 前置：C4、D1。Android 源：help/http/CookieManager.kt、CookieStore.kt、data/dao/CookieDao.kt。Flutter 目标：lib/network/cookie/。
- 读取：platform_capability_inventory.md(A3)、flutter_architecture.md(§7)。
- 步骤：CookieJar 持久化 drift；按域名。
- 验收：cookie 读写持久化。测试：单测。
- 五平台验收：一致。风险：低。回滚：内存 cookie。
- 更新：migration_progress.md。总结：cookie 就绪。
- 可并行：是（D2 后）。依赖 C4、D1。阻塞 E5、H5。

## D4 proxy/TLS/cleartext/ATS
- 优先级：P0｜目标：桌面代理环境变量 + cleartext/ATS 配置 + TLS。
- 前置：D1。Android 源：res/xml/network_security_config.xml、help/http/SSLHelper.kt。Flutter 目标：lib/network/、各平台原生配置。
- 读取：platform_target_matrix.md(§3.6)、known_differences.md(D17,D18)、build_and_release_plan.md。
- 步骤：桌面读 http_proxy/https_proxy 注入 dio；iOS Info.plist NSAllowsArbitraryLoads；Android cleartext；Cronet 默认退化 dio（D01）。
- 验收：代理/cleartext 各平台生效。测试：mock 代理。
- 五平台验收：A/i cleartext+ATS / 桌面代理。风险：中（D17,D18）。回滚：移除代理。
- 更新：migration_progress.md、known_differences.md。总结：网络平台差异就绪。
- 可并行：是。依赖 D1。阻塞 F。

## D5 crypto / encode
- 优先级：P0｜目标：pointycastle/encrypt 对齐 hutool-crypto + JsEncodeUtils + base64/hex。
- 前置：A3。Android 源：help/crypto/*、help/JsEncodeUtils.kt、help/JsExtensions.kt(加解密方法)。Flutter 目标：lib/network/crypto/。
- 读取：kotlin_dart_mapping.md(§4)、flutter_architecture.md(§7)。
- 步骤：AES/RSA/DES/3DES/MD5/SHA/HMAC/Base64/RC4 同名 API；JsEncodeUtils 对齐。
- 验收：算法输出与 hutool 一致（测试向量）。测试：单测。
- 五平台验收：纯 Dart 一致。风险：中（R13）。回滚：删除。
- 更新：migration_progress.md。总结：加解密就绪。
- 可并行：是（D2-D4）。依赖 A3。阻塞 E6。

## D6 AnalyzeUrl
- 优先级：P0｜目标：URL/请求规则解析（方法/headers/charset/json/body/编码/重试/并发率）。
- 前置：D1、D5。Android 源：model/analyzeRule/AnalyzeUrl.kt、CustomUrl.kt。Flutter 目标：lib/rule_engine/analyze_url.dart。
- 读取：repository_mapping_table.md、flutter_architecture.md(§5.1)。
- 步骤：解析书源 URL 规则→构造 dio 请求；ConcurrentRateLimiter。
- 验收：规则解析→请求构造正确。测试：单测（样本规则）。
- 五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：AnalyzeUrl 就绪。
- 可并行：否。依赖 D1、D5。阻塞 F1。

## D7 parser 抽象
- 优先级：P0｜目标：Parser 接口（按规则前缀 @css/@xpath/@json/@regex 分发）。
- 前置：A4。Android 源：model/analyzeRule/AnalyzeRule.kt。Flutter 目标：lib/rule_engine/parser/。
- 读取：flutter_architecture.md(§5.1)。
- 步骤：Parser abstract；分发逻辑。
- 验收：分发正确。测试：单测。五平台验收：一致。风险：低。回滚：删除。
- 更新：migration_progress.md。总结：parser 抽象就绪。
- 可并行：是。依赖 A4。阻塞 D8-D11。

## D8 JSoup parser
- 优先级：P0｜目标：html+csslib 实现 jsoup CSS 选择器/select/attr/text。
- 前置：D7。Android 源：model/analyzeRule/AnalyzeByJSoup.kt。Flutter 目标：lib/rule_engine/parser/jsoup_parser.dart。
- 读取：platform_capability_inventory.md(B2)、known_differences.md(D20)。
- 步骤：CSS 选择器语义对齐；不兼容项标记走 JS 兜底。
- 验收：样本规则解析正确。测试：单测。
- 五平台验收：纯 Dart 一致。风险：中（D20）。回滚：删除。
- 更新：migration_progress.md、known_differences.md。总结：JSoup parser 就绪。
- 可并行：是（D9/D10/D11）。依赖 D7。阻塞 F1。

## D9 XPath parser
- 优先级：P1｜目标：JsoupXpath 方言对齐。
- 前置：D7。Android 源：model/analyzeRule/AnalyzeByXPath.kt。Flutter 目标：lib/rule_engine/parser/xpath_parser.dart。
- 读取：known_differences.md(D20)。
- 步骤：自研 XPath 子集或找库；不兼容走 JS 兜底。
- 验收：样本 XPath 解析。测试：单测。
- 五平台验收：一致。风险：中（D20 方言）。回滚：删除。
- 更新：migration_progress.md、known_differences.md。总结：XPath parser 就绪。
- 可并行：是（D8/D10/D11）。依赖 D7。阻塞 F1。

## D10 JsonPath parser
- 优先级：P0｜目标：json_path 包对齐（$.. / 过滤器）。
- 前置：D7。Android 源：model/analyzeRule/AnalyzeByJSonPath.kt。Flutter 目标：lib/rule_engine/parser/jsonpath_parser.dart。
- 读取：platform_capability_inventory.md(B3)。
- 步骤：json_path 包 + 过滤器语义对齐。
- 验收：样本 JsonPath 解析。测试：单测。
- 五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：JsonPath parser 就绪。
- 可并行：是。依赖 D7。阻塞 F1。

## D11 Regex parser
- 优先级：P0｜目标：Dart RegExp 对齐 Java Pattern；不兼容走 JS 兜底。
- 前置：D7。Android 源：model/analyzeRule/AnalyzeByRegex.kt、RuleAnalyzer.kt。Flutter 目标：lib/rule_engine/parser/regex_parser.dart。
- 读取：known_differences.md(D20)。
- 步骤：RegExp；命名组等不兼容标记。
- 验收：样本正则解析。测试：单测。
- 五平台验收：一致。风险：中（D20）。回滚：删除。
- 更新：migration_progress.md、known_differences.md。总结：Regex parser 就绪。
- 可并行：是。依赖 D7。阻塞 F1。

---

# E. JS 引擎阶段（最高风险，细拆）

## E1 ScriptEngine 抽象
- 优先级：P0｜目标：ScriptEngine 抽象接口（eval/compile/call/bindObject/onLog），不绑平台。
- 前置：A4。Android 源：modules/rhino/*（com.script）、help/rhino/NativeBaseSource.kt。Flutter 目标：lib/js_engine/script_engine.dart。
- 读取：flutter_architecture.md(§5.1)、platform_bridge_plan.md(B,C1)、platform_api_contract.md(§1)。
- 步骤：abstract ScriptEngine + bindings；mock 实现可单测。
- 验收：接口 + mock 单测通过。测试：`flutter test`。
- 五平台验收：纯 Dart 接口。风险：高（D19）。回滚：删除。
- 更新：migration_progress.md。总结：ScriptEngine 抽象就绪。
- 可并行：否。依赖 A4。阻塞 E2-E9、F1。

## E2 flutter_js 五平台实测
- 优先级：P0｜目标：flutter_js 接入五平台，实测桌面（W/m/L）稳定性；失败则启动 fallback。
- 前置：E1。Android 源：无。Flutter 目标：lib/js_engine/impl/flutter_js_engine.dart。
- 读取：plugin_compatibility_matrix.md(§2)、platform_bridge_plan.md(B)、known_differences.md(D38)。
- 步骤：flutter_js 接入；五平台跑 eval 样例；记录实测结果；若桌面失败→设计自研 legado/js_engine MethodChannel+EventChannel fallback（不在此 batch 实现，标记）。
- 验收：五平台 eval 基本可用或记录失败 + fallback 方案。测试：五平台手动 eval。
- 五平台验收：A/i ✅；W/m/L 实测。风险：极高（D38）。回滚：fallback 桥。
- 更新：migration_progress.md、known_differences.md(D38)、risk_register.md(R1)、plugin_compatibility_matrix.md。总结：flutter_js 实测结论。
- 可并行：否。依赖 E1。阻塞 E3-E9。

## E3 JsExtensions 102 方法范围重判
- 优先级：P0｜目标：重判 102 方法，标记 out-of-scope（openVideoPlayer 等），保留找书/解析/网络/文件/加解密/编码/日志/规则调试/WebView 登录相关；确认 t2s/s2t 保留（简繁非 TTS）。
- 前置：E1。Android 源：help/JsExtensions.kt。Flutter 目标：文档/接口定义。
- 读取：platform_bridge_plan.md(A 分类表)、platform_api_contract.md(§15)、known_differences.md(D32)。
- 步骤：逐方法核对；out-of-scope 列表（openVideoPlayer）；保留列表；边界（Int64 用 String D35）。
- 禁止：不保留 openVideoPlayer/TTS/音视频宿主方法。验收：范围表明确。
- 测试：文档审查。五平台验收：一致。风险：高（D32）。回滚：修订表。
- 更新：migration_progress.md、known_differences.md、platform_api_contract.md。总结：JsExtensions 范围定案。
- 可并行：是（E2 期间）。依赖 E1。阻塞 E4-E7。

## E4 JsExtensions 接口分类
- 优先级：P0｜目标：按分类（网络/文件/加解密/编码/规则解析/日志/UI-WebView登录/系统信息/书源调试）定义 Dart 接口签名。
- 前置：E3。Android 源：help/JsExtensions.kt。Flutter 目标：lib/js_engine/js_extensions.dart。
- 读取：platform_bridge_plan.md(A)、kotlin_dart_mapping.md(§6)。
- 步骤：接口签名一一对应；同步/异步标注；Int64 String。
- 验收：接口完整。测试：接口编译。
- 五平台验收：一致。风险：高。回滚：删除。
- 更新：migration_progress.md。总结：JsExtensions 接口就绪。
- 可并行：否。依赖 E3。阻塞 E5-E7。

## E5 JsExtensions 实现 batch 1（网络/请求/响应/cookie）
- 优先级：P0｜目标：实现 ajax/ajaxAll/ajaxTestAll/connect/get/post/head + getCookie。
- 前置：E4、D1、D3。Android 源：help/JsExtensions.kt(网络类)。Flutter 目标：lib/js_engine/impl/。
- 读取：platform_api_contract.md(§1,§15)、platform_bridge_plan.md(A)。
- 步骤：JS 调 Dart 异步（Promise→Future）经 dio；超时/取消；Int64 String。
- 验收：样本 ajax/get/post 返回正确。测试：单测（mock dio）。
- 五平台验收：一致。风险：高（D34,D35）。回滚：删除。
- 更新：migration_progress.md、known_differences.md。总结：网络类宿主方法就绪。
- 可并行：是（E6/E7）。依赖 E4、D1、D3。阻塞 E8、F2。

## E6 JsExtensions 实现 batch 2（文件/路径/编码/加解密）
- 优先级：P0｜目标：cacheFile/downloadFile/importScript + base64*/hex*/strToBytes/bytesToStr/encodeURI/htmlFormat + 加解密（经 D5）。
- 前置：E4、B2、D5。Android 源：help/JsExtensions.kt(文件/编码/加解密类)。Flutter 目标：lib/js_engine/impl/。
- 读取：platform_api_contract.md(§15)、platform_bridge_plan.md(A)。
- 步骤：文件类经 FileService/CacheManager；编码/加解密经 D5；同步方法。
- 验收：样本方法输出正确。测试：单测。
- 五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：文件/编码/加解密类就绪。
- 可并行：是（E5/E7）。依赖 E4、B2、D5。阻塞 E8。

## E7 JsExtensions 实现 batch 3（规则解析/日志/调试/WebView 登录/系统信息）
- 优先级：P0｜目标：getSource/getTag/getWebViewUA/timeFormat*/t2s/s2t（简繁保留）+ 日志/调试输出 + webView*/startBrowser*/getVerificationCode（WebView 登录相关，经 H 阶段 WebViewService）。
- 前置：E4、D9(scripts)、H5（WebView bridge，可先 stub 待 H）。Android 源：help/JsExtensions.kt。Flutter 目标：lib/js_engine/impl/。
- 读取：platform_api_contract.md(§15)、platform_bridge_plan.md(A)、known_differences.md(D09)。
- 步骤：规则解析辅助；日志经 legado/js_engine/log EC；WebView 登录方法经 WebViewService（H 阶段，先接口 stub）；t2s/s2t 经简繁转换（移植）。
- 禁止：不实现 openVideoPlayer。验收：样本方法正确（WebView 类待 H5 完成后联调）。
- 测试：单测。五平台验收：一致（WebView 类桌面降级 D09）。风险：高。回滚：删除。
- 更新：migration_progress.md、known_differences.md。总结：剩余宿主方法就绪。
- 可并行：是（E5/E6）。依赖 E4。阻塞 E8、F8、H3。

## E8 JS 异步/异常/日志/超时/取消/Int64 精度
- 优先级：P0｜目标：完善异步协议（Promise↔Future）、异常封装（JS_*）、日志 EC、超时/取消、Int64 String 边界验证。
- 前置：E5、E6、E7。Flutter 目标：lib/js_engine/。
- 读取：platform_api_contract.md(§1,§15)、known_differences.md(D34,D35)。
- 步骤：异步宿主方法 resolveHostFn；JS_TIMEOUT/JS_SYNTAX/JS_RUNTIME 封装；取消 CancellableToken；Int64 往返测试。
- 验收：超时/取消/异常/Int64 用例通过。测试：单测。
- 五平台验收：一致。风险：高（D34,D35）。回滚：还原协议。
- 更新：migration_progress.md、known_differences.md。总结：JS 协议完善。
- 可并行：否。依赖 E5-E7。阻塞 E9、F。

## E9 JS 书源回归测试集
- 优先级：P0｜目标：典型书源 JS（defaultData/bookSources.json 样本）回归测试；异步/异常/Int64/日志/超时/取消。
- 前置：E8。Android 源：assets/defaultData/bookSources.json。Flutter 目标：test/js/。
- 读取：platform_bridge_plan.md、known_differences.md(D19)。
- 步骤：选取样本书源；执行 search/详情 JS 断言实体；不兼容项写差异。
- 验收：样本书源 JS 通过率记录。测试：`flutter test test/js/`。
- 五平台验收：五平台一致。风险：极高（D19 兼容性）。回滚：标记失败用例。
- 更新：migration_progress.md、known_differences.md(D19,D20)、risk_register.md(R1)。总结：JS 回归基线建立。
- 可并行：否。依赖 E8。阻塞 F、J6。

---

# F. 规则引擎阶段

## F1 AnalyzeRule 核心
- 优先级：P0｜目标：AnalyzeRule（setContent/getString/getStringList/getElement/getElements/put/get/evalJS/getSource/getTag），按前缀分发 parser。
- 前置：D6、D8-D11、E8。Android 源：model/analyzeRule/AnalyzeRule.kt、RuleAnalyzer.kt、RuleData.kt。Flutter 目标：lib/rule_engine/analyze_rule.dart。
- 读取：repository_mapping_table.md、flutter_architecture.md(§5.1)。
- 步骤：规则入口；分发 parser；evalJS 经 ScriptEngine；put/get 规则变量。
- 验收：样本规则解析正确。测试：单测。
- 五平台验收：一致。风险：高。回滚：删除。
- 更新：migration_progress.md。总结：AnalyzeRule 就绪。
- 可并行：否。依赖 D6、D8-D11、E8。阻塞 F2-F8。

## F2 WebBook 搜索
- 优先级：P0｜目标：WebBook.searchBook + BookList（搜索/发现列表）。
- 前置：F1。Android 源：model/webBook/WebBook.kt、BookList.kt。Flutter 目标：lib/rule_engine/web_book/。
- 读取：repository_mapping_table.md、flutter_architecture.md(§5.1)。
- 步骤：AnalyzeUrl→dio→AnalyzeRule 解析列表→SearchBook 实体。
- 验收：样本书源搜索返回列表。测试：单测（mock + 真实样本）。
- 五平台验收：一致。风险：高。回滚：删除。
- 更新：migration_progress.md。总结：搜索流程就绪。
- 可并行：是（F3 可并行）。依赖 F1。阻塞 F6、I3。

## F3 WebBook 详情
- 优先级：P0｜目标：BookInfo（详情）。
- 前置：F1。Android 源：model/webBook/BookInfo.kt。Flutter 目标：lib/rule_engine/web_book/。
- 读取：repository_mapping_table.md。
- 步骤：详情规则解析→Book 实体。
- 验收：样本书源详情正确。测试：单测。
- 五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：详情流程就绪。
- 可并行：是（F2/F4/F5）。依赖 F1。阻塞 I4。

## F4 WebBook 目录
- 优先级：P0｜目标：BookChapterList（目录）。
- 前置：F1。Android 源：model/webBook/BookChapterList.kt。Flutter 目标：lib/rule_engine/web_book/。
- 读取：repository_mapping_table.md。
- 步骤：目录规则解析→BookChapter 列表；分页/下一页。
- 验收：样本书源目录正确。测试：单测。
- 五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：目录流程就绪。
- 可并行：是。依赖 F1。阻塞 I5。

## F5 WebBook 正文
- 优先级：P0｜目标：BookContent（正文，含分页/下一页链式 + 替换规则 ContentProcessor）。
- 前置：F1、C4(ReplaceRule)。Android 源：model/webBook/BookContent.kt、help/book/ContentHelp.kt、ContentProcessor.kt。Flutter 目标：lib/rule_engine/web_book/、lib/help/content/。
- 读取：repository_mapping_table.md、flutter_architecture.md。
- 步骤：正文规则解析；ContentProcessor 替换规则；TextChapter。
- 验收：样本书源正文正确。测试：单测。
- 五平台验收：一致。风险：高。回滚：删除。
- 更新：migration_progress.md。总结：正文流程就绪。
- 可并行：是。依赖 F1、C4。阻塞 G3、I10。

## F6 SearchModel 多源并发
- 优先级：P0｜目标：多源并发搜索（Stream 合并 + ConcurrentRateLimiter）。
- 前置：F2。Android 源：model/webBook/SearchModel.kt。Flutter 目标：lib/rule_engine/web_book/search_model.dart。
- 读取：flutter_architecture.md(§3 状态)、repository_mapping_table.md。
- 步骤：多源并发 + 限流 + Stream 合并；取消传播（D34）。
- 验收：多源搜索结果流。测试：单测。
- 五平台验收：一致。风险：中（D34）。回滚：删除。
- 更新：migration_progress.md。总结：并发搜索就绪。
- 可并行：否。依赖 F2。阻塞 F7、I3。

## F7 搜索结果合并/去重/错误聚合
- 优先级：P1｜目标：结果合并/去重/源级错误聚合（不中断全局）。
- 前置：F6。Android 源：model/webBook/SearchModel.kt。Flutter 目标：lib/rule_engine/web_book/。
- 读取：flutter_architecture.md(§9)。
- 步骤：去重（书名+作者）；错误源标记；SourceResult。
- 验收：去重/错误聚合正确。测试：单测。
- 五平台验收：一致。风险：低。回滚：删除。
- 更新：migration_progress.md。总结：搜索结果处理就绪。
- 可并行：否。依赖 F6。阻塞 I3。

## F8 规则调试链路
- 优先级：P1｜目标：书源调试输出（Stream LogLine + 错误定位）。
- 前置：F2-F5、E8。Android 源：ui/book/source/debug/BookSourceDebugActivity.kt、web/socket/BookSourceDebugWebSocket.kt。Flutter 目标：lib/rule_engine/、lib/help/debug/。
- 读取：repository_mapping_table.md、platform_bridge_plan.md(书源调试类)。
- 步骤：调试执行→LogLine 流；错误行高亮定位。
- 验收：调试输出正确。测试：单测。
- 五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：调试链路就绪。
- 可并行：是。依赖 F2-F5、E8。阻塞 I7、H4。

---

# G. 文本阅读器阶段（最高工作量，细拆，不含 TTS）

## G1 reader_engine 基础实体
- 优先级：P0｜目标：TextChapter/TextParagraph/TextLine/TextPage/TextPos + column(TextColumn/TextHtmlColumn/ImageColumn/ReviewColumn/ButtonColumn) + LayoutResult。
- 前置：A4、F5。Android 源：ui/book/read/page/entities/*。Flutter 目标：lib/reader_engine/entities/。
- 读取：ui_parity_spec.md(阅读引擎结构)、flutter_architecture.md(§5.2)。
- 步骤：freezed 实体；与原结构一一对应。
- 验收：实体单测。测试：`flutter test`。
- 五平台验收：纯 Dart。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：阅读实体就绪。
- 可并行：否。依赖 A4、F5。阻塞 G2-G10。

## G2 TextMeasure / ZhLayout
- 优先级：P0｜目标：字体度量 + 中文排版（避头尾/标点压缩/断行/行距/段距/首行缩进）。
- 前置：G1、A5(字体)。Android 源：ui/book/read/page/provider/ZhLayout.kt、TextMeasure.kt、TextChapterLayout.kt。Flutter 目标：lib/reader_engine/provider/。
- 读取：ui_parity_spec.md(阅读重点1)、known_differences.md(D23,D37)。
- 步骤：dart:ui Paragraph + TextMeasure；ZhLayout 中文规则。
- 验收：样本文本排版正确（断行/标点）。测试：单测（排版快照）。
- 五平台验收：纯 Dart 一致。风险：高（D23,D37）。回滚：删除。
- 更新：migration_progress.md、known_differences.md。总结：排版引擎就绪。
- 可并行：否。依赖 G1。阻塞 G3。

## G3 TextPageFactory / ChapterProvider
- 优先级：P0｜目标：分页（按宽度/字号/行距计算页）+ ChapterProvider 组装。
- 前置：G2。Android 源：ui/book/read/page/provider/TextPageFactory.kt、ChapterProvider.kt、api/PageFactory.kt。Flutter 目标：lib/reader_engine/provider/。
- 读取：ui_parity_spec.md(阅读重点2-4)、flutter_architecture.md(§5.2)。
- 步骤：分页算法；章节→页列表；重排接口（供 G9）。
- 验收：分页正确 + 重排可触发。测试：单测。
- 五平台验收：一致。风险：高。回滚：删除。
- 更新：migration_progress.md。总结：分页就绪。
- 可并行：否。依赖 G2、F5。阻塞 G4-G6。

## G4 翻页 delegate batch 1（NoAnim / Horizontal / Scroll）
- 优先级：P0｜目标：3 种翻页 delegate。
- 前置：G3。Android 源：ui/book/read/page/delegate/NoAnimPageDelegate.kt、HorizontalPageDelegate.kt、ScrollPageDelegate.kt。Flutter 目标：lib/reader_engine/delegate/。
- 读取：ui_parity_spec.md(阅读引擎结构)、known_differences.md(D23)。
- 步骤：3 delegate；滚动模式保持位置。
- 验收：3 种翻页正确。测试：widget test。
- 五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：翻页 batch1 就绪。
- 可并行：是（G5）。依赖 G3。阻塞 G6。

## G5 翻页 delegate batch 2（Simulation / Cover / Slide）
- 优先级：P1｜目标：3 种翻页 delegate（仿真需贝塞尔+阴影着色器）。
- 前置：G3。Android 源：delegate/SimulationPageDelegate.kt、CoverPageDelegate.kt、SlidePageDelegate.kt。Flutter 目标：lib/reader_engine/delegate/。
- 读取：ui_parity_spec.md、known_differences.md(D23)。
- 步骤：仿真曲线+阴影；覆盖；滑动。
- 验收：3 种翻页正确。测试：widget test。
- 五平台验收：一致。风险：高（仿真参数待截图 D23）。回滚：删除。
- 更新：migration_progress.md、known_differences.md。总结：翻页 batch2 就绪。
- 可并行：是（G4）。依赖 G3。阻塞 G6。

## G6 ReadView Widget + CustomPainter
- 优先级：P0｜目标：ReadView/PageView Widget + CustomPainter 绘制（文字/图片/选区/高亮）。
- 前置：G4、G5。Android 源：ui/book/read/page/ReadView.kt、PageView.kt。Flutter 目标：lib/reader_engine/read_view.dart、page_view.dart。
- 读取：ui_parity_spec.md(§1)、flutter_architecture.md(§5.2)。
- 步骤：ReadView 接收手势/键盘/滚轮；PageView Canvas 绘制；菜单浮层（ReadMenu/SearchMenu）。
- 验收：渲染 + 翻页 + 菜单。测试：widget test + golden。
- 五平台验收：一致。风险：高（D29,D37）。回滚：删除。
- 更新：migration_progress.md。总结：阅读 Widget 就绪。
- 可并行：否。依赖 G4、G5。阻塞 G7-G10、I10。

## G7 选区 / 复制 / 书签 / 搜索定位高亮
- 优先级：P0｜目标：文本选区/光标/复制 + 书签 + 搜索定位高亮（**非 TTS**）。
- 前置：G6。Android 源：ui/book/read/page（cursor_left/right）、activity_book_read.xml、help/book/Bookmark。Flutter 目标：lib/reader_engine/selection/、highlight/。
- 读取：ui_parity_spec.md(§1 选区/高亮)、known_differences.md(D31)。
- 步骤：选区（触摸长按 + 桌面鼠标拖选/Shift）；浮动菜单（复制/搜索/书签）；书签；搜索定位高亮。
- 禁止：不实现朗读高亮（D31 朗读部分 Closed）。验收：选区/书签/搜索高亮正确。
- 测试：widget test。五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md、known_differences.md。总结：选区/书签/搜索高亮就绪。
- 可并行：是（G8/G9）。依赖 G6。阻塞 I10。

## G8 阅读设置 / 主题 / 夜间模式
- 优先级：P0｜目标：ReadBookConfig（字体/字号/行距/段距/背景/夜间）+ 阅读菜单 Dialog。
- 前置：G6、C10。Android 源：help/config/ReadBookConfig.kt、dialog_read_book_style/read_padding/read_bg_text。Flutter 目标：lib/features/read/、lib/theme/。
- 读取：ui_parity_spec.md(§1 阅读重点5-9)、responsive_layout_rules.md(§8.1)。
- 步骤：阅读设置 UI；主题/背景图/夜间遮罩；实时应用重排。
- 禁止：不迁移 TTS/朗读设置项（dialog_read_aloud/auto_read/simulated_reading 朗读部分）。验收：设置生效 + 重排。
- 测试：widget test。五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：阅读设置就绪。
- 可并行：是（G7/G9）。依赖 G6、C10。阻塞 I10、I14。

## G9 桌面键鼠 / 鼠标滚轮 / 窗口缩放重排
- 优先级：P0｜目标：桌面键盘翻页（←/→/Space/PageUp/Down）+ 滚轮 + 窗口缩放重排。
- 前置：G6、A7。Android 源：无（桌面新增）。Flutter 目标：lib/reader_engine/。
- 读取：desktop_behavior_spec.md(§12.1)、responsive_layout_rules.md(§8.1)、ui_parity_spec.md(阅读重点12-14)。
- 步骤：KeyEvent 翻页；PointerSignal 滚轮；WindowService.onResize→TextPageFactory.relayout。
- 验收：桌面键鼠/重排正确。测试：桌面手动 + widget test。
- 五平台验收：桌面生效；移动不受影响。风险：中。回滚：禁用桌面输入。
- 更新：migration_progress.md。总结：桌面阅读交互就绪。
- 可并行：是（G7/G8）。依赖 G6、A7。阻塞 I10、J8。

## G10 阅读器性能优化
- 优先级：P1｜目标：分页缓存/PaintPool/大章节性能/内存。
- 前置：G6。Android 源：help/PaintPool.kt。Flutter 目标：lib/reader_engine/。
- 读取：ui_parity_spec.md、flutter_architecture.md(§5.2)。
- 步骤：分页结果缓存；Paint 缓存；章节惰性分页。
- 验收：大章节流畅。测试：性能测试（J8）。
- 五平台验收：一致。风险：中。回滚：禁用缓存。
- 更新：migration_progress.md。总结：阅读器性能优化就绪。
- 可并行：否。依赖 G6。阻塞 J8。

---

# H. WebView / Web 服务阶段（仅书源登录/调试）

## H1 WebViewService 抽象
- 优先级：P0｜目标：WebViewService 抽象（loadUrl/evalJs/getCookies/setUA/setHeaders/intercept/forward/back/onProgress/onError/headlessLoad）。
- 前置：A4。Android 源：ui/widget/webview/*、help/http/BackstageWebView.kt。Flutter 目标：lib/webview/webview_service.dart。
- 读取：platform_abstraction_plan.md(WebView)、platform_api_contract.md(§2)、platform_bridge_plan.md(C2)。
- 步骤：abstract 接口；mock 可测。
- 验收：接口就绪。测试：接口编译。
- 五平台验收：一致。风险：高（D09,D39）。回滚：删除。
- 更新：migration_progress.md。总结：WebView 抽象就绪。
- 可并行：否。依赖 A4。阻塞 H2-H7。

## H2 flutter_inappwebview 五平台实测
- 优先级：P0｜目标：flutter_inappwebview 接入五平台，实测桌面 + headless；失败则标记 H7。
- 前置：H1。Android 源：无。Flutter 目标：lib/webview/impl/。
- 读取：plugin_compatibility_matrix.md(§5)、known_differences.md(D39,D40)。
- 步骤：接入 flutter_inappwebview；五平台加载/evalJs/cookie；记录桌面实测；失败→H7。
- 验收：五平台 WebView 基本可用或记录失败。测试：五平台手动。
- 五平台验收：A/i ✅；W/m/L 实测。风险：极高（D39,D40）。回滚：H7 fallback。
- 更新：migration_progress.md、known_differences.md、risk_register.md(R5)、plugin_compatibility_matrix.md。总结：WebView 实测结论。
- 可并行：否。依赖 H1。阻塞 H3-H7。

## H3 SourceLogin WebView
- 优先级：P0｜目标：书源登录 WebView（取 cookie 同步 dio）+ 验证码。
- 前置：H2、E7。Android 源：ui/login/SourceLoginActivity.kt、WebViewLoginFragment.kt、dialog_verification_code_view。Flutter 目标：lib/features/webview/login/。
- 读取：ui_parity_spec.md(§18)、platform_api_contract.md(§2)。
- 步骤：登录 WebView；JS 桥取 cookie→dio；验证码输入。
- 验收：登录取 cookie 成功。测试：手动 + mock。
- 五平台验收：移动 webview；桌面 PV/降级（D09）。风险：高。回滚：删除。
- 更新：migration_progress.md、known_differences.md。总结：书源登录就绪。
- 可并行：是（H4/H8）。依赖 H2、E7。阻塞 I11。

## H4 书源调试 WebView
- 优先级：P1｜目标：书源调试 WebView 入口（配合 F8）。
- 前置：H2、F8。Android 源：ui/book/source/debug/。Flutter 目标：lib/features/book_source/debug/。
- 读取：ui_parity_spec.md(§14)、platform_bridge_plan.md。
- 步骤：调试 WebView；输出联动 F8。
- 验收：调试 WebView 可用。测试：手动。
- 五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：调试 WebView 就绪。
- 可并行：是（H3/H8）。依赖 H2、F8。阻塞 I7。

## H5 cookie/header/JS bridge
- 优先级：P0｜目标：WebView cookie 同步 dio + header/UA + JS bridge（legado/webview）。
- 前置：H2、D3。Android 源：help/http/CookieManager.kt、ui/widget/webview/*。Flutter 目标：lib/webview/。
- 读取：platform_api_contract.md(§2)、platform_bridge_plan.md(C2)。
- 步骤：getCookies→dio cookie_jar；setUA/setHeaders；resolveJsBridge。
- 验收：cookie 双向同步。测试：手动 + mock。
- 五平台验收：一致。风险：中。回滚：禁用同步。
- 更新：migration_progress.md。总结：WebView bridge 就绪。
- 可并行：否。依赖 H2、D3。阻塞 H6、E7 联调。

## H6 BackstageWebView headless 实测
- 优先级：P1｜目标：无头 WebView 抓取（书源登录/动态抓取）；桌面 headless 实测。
- 前置：H5。Android 源：help/http/BackstageWebView.kt。Flutter 目标：lib/webview/backstage_webview.dart。
- 读取：platform_api_contract.md(§2 headlessLoad)、known_differences.md(D09,D40)。
- 步骤：headlessLoad；桌面不可用→WV_NOT_SUPPORTED 降级 dio+JS（D09）。
- 验收：移动 headless 抓取成功；桌面降级生效。测试：手动。
- 五平台验收：移动可用；桌面降级。风险：高（D09,D40）。回滚：降级。
- 更新：migration_progress.md、known_differences.md。总结：BackstageWebView 就绪（含降级）。
- 可并行：否。依赖 H5。阻塞 E7 联调、I11。

## H7 desktop WebView fallback PlatformView（仅实测失败时执行）
- 优先级：P1（条件触发）｜目标：仅当 H2 桌面失败时，自研 legado/webview_view PV（WebView2/WKWebView/WebKitGTK）。
- 前置：H2 失败。Android 源：无。Flutter 目标：lib/webview/impl/desktop/。
- 读取：platform_api_contract.md(§2 PV)、platform_bridge_plan.md(C2)、known_differences.md(D39)。
- 步骤：三平台 PV + legado/webview MC + legado/webview/events EC。
- 验收：桌面 PV 可用。测试：桌面手动。
- 五平台验收：W/m/L PV。风险：极高。回滚：flutter_inappwebview。
- 更新：migration_progress.md、known_differences.md、risk_register.md。总结：桌面 WebView fallback 就绪（若触发）。
- 可并行：否。依赖 H2 失败。阻塞 H3-H6 桌面联调。
- 注：若 H2 桌面成功，本 batch 标 skipped。

## H8 shelf Web 服务
- 优先级：P1｜目标：shelf HTTP 服务（NanoHTTPD 等价）+ 静态资源（assets/web Vue）。
- 前置：B7、A5。Android 源：web/HttpServer.kt、web/utils/AssetsWeb.kt、service/WebService.kt。Flutter 目标：lib/web_service/http_server.dart。
- 读取：flutter_architecture.md(§5.6)、platform_capability_inventory.md、known_differences.md(D21)。
- 步骤：shelf serve；绑定 127.0.0.1（局域网提示防火墙 D21）；静态 assets/web。
- 验收：浏览器访问控制台。测试：手动。
- 五平台验收：五平台 shelf。风险：中（D21 防火墙）。回滚：禁用服务。
- 更新：migration_progress.md、known_differences.md。总结：Web 服务就绪。
- 可并行：是（H9/H10/H11）。依赖 B7、A5。阻塞 H9、I 阶段。

## H9 WebSocket
- 优先级：P1｜目标：shelf_web_socket（书源/订阅源调试、搜索 WebSocket）。
- 前置：H8。Android 源：web/WebSocketServer.kt、web/socket/*。Flutter 目标：lib/web_service/websocket_server.dart。
- 读取：flutter_architecture.md(§5.6)。
- 步骤：WebSocket 端点；联动 F8 调试。
- 验收：WS 连接 + 调试输出。测试：手动。
- 五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：WebSocket 就绪。
- 可并行：是（H10/H11）。依赖 H8。阻塞 H10。

## H10 Web 控制台
- 优先级：P2｜目标：Vue 控制台（assets/web）集成 + 桌面内嵌 WebView 窗口（可选）。
- 前置：H8、H9。Android 源：assets/web/*。Flutter 目标：lib/web_service/。
- 读取：ui_parity_spec.md(§15)、build_and_release_plan.md(§11)。
- 步骤：静态资源路由；桌面可内嵌 WebView 窗口。
- 验收：控制台功能可用。测试：手动。
- 五平台验收：浏览器访问；桌面内嵌可选。风险：低。回滚：删除内嵌。
- 更新：migration_progress.md。总结：Web 控制台就绪。
- 可并行：是（H11）。依赖 H8、H9。阻塞 I11。

## H11 ExternalApiService
- 优先级：P1｜目标：ContentProvider 替代（Android 保留 + 桌面 HTTP/URL scheme）。
- 前置：H8。Android 源：api/ReaderProvider.kt、api/controller/*。Flutter 目标：lib/platform/services/external_api_service.dart。
- 读取：platform_abstraction_plan.md(ExternalApi)、platform_api_contract.md(§6)、platform_bridge_plan.md(C7)、known_differences.md(D10,D42)。
- 步骤：Android ContentProvider plugin；桌面复用 shelf HTTP API（/api/book 等）；legado/external_api MC+EC。
- 验收：外部调用返回数据。测试：mock + Android 集成。
- 五平台验收：A ContentProvider；桌面 HTTP。风险：高（D10,D42）。回滚：禁用对外 API。
- 更新：migration_progress.md、known_differences.md。总结：ExternalApi 就绪。
- 可并行：是。依赖 H8。阻塞 I 阶段。

---

# I. 页面迁移阶段（前置：A/B/C/D/E/F/G/H 核心就绪）

## I1 App shell / route
- 优先级：P0｜目标：go_router shell + 导航（NavBar/Rail/Drawer）+ 启动初始化（bootstrap）。
- 前置：A5、A6、A7、C10。Android 源：App.kt、ui/main/MainActivity.kt、activity_main.xml。Flutter 目标：lib/app/。
- 读取：ui_parity_spec.md(§5)、page_mapping_table.md、responsive_layout_rules.md(§8.4)。
- 步骤：bootstrap（对应 App.onCreate 非音视频部分）；go_router 路由表；Shell route 4 Tab（书架/发现/我的，移除 RSS Tab 或保留待确认）。
- 禁止：不迁移 RSS/音视频/TTS 入口。验收：启动→shell 显示。
- 测试：widget test。五平台验收：五平台 shell + 响应式导航。风险：中。回滚：删除路由。
- 更新：migration_progress.md、page_mapping_table.md。总结：shell 就绪。
- 可并行：否。依赖 A/B/C 核心。阻塞 I2-I15。

## I2 书架
- 优先级：P0｜目标：书架（网格/列表 + 分组 + 长按管理 + 配置 dialog）。
- 前置：I1、C4、B2。Android 源：ui/main/bookshelf/*、fragment_bookshelf*、item_bookshelf_*、dialog_bookshelf_config。Flutter 目标：lib/features/bookshelf/。
- 读取：ui_parity_spec.md(§6)、page_mapping_table.md、responsive_layout_rules.md(§8.4)。
- 步骤：BookshelfController（AsyncNotifier）；网格/列表自适应；分组；多选；拖拽排序。
- 验收：书架显示/打开书/管理。测试：widget test + golden。
- 五平台验收：响应式网格；桌面右键/双击。风险：中。回滚：删除。
- 更新：migration_progress.md、page_mapping_table.md。总结：书架就绪。
- 可并行：是（I3-I8）。依赖 I1、C4、B2。阻塞 I10（打开书）。

## I3 搜索页
- 优先级：P0｜目标：搜索（历史 + 多源并发结果 + 范围 dialog）。
- 前置：I1、F6、F7。Android 源：ui/book/search/SearchActivity.kt、view_search*、item_search*。Flutter 目标：lib/features/search/。
- 读取：ui_parity_spec.md(§10)、page_mapping_table.md。
- 步骤：SearchController；多源 Stream；历史；结果分组；桌面多源分栏。
- 验收：搜索→结果→详情。测试：widget test。
- 五平台验收：响应式；桌面分栏。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：搜索页就绪。
- 可并行：是。依赖 I1、F6、F7。阻塞 I4。

## I4 书籍详情页
- 优先级：P0｜目标：BookInfoActivity（详情 + 加书架 + 目录入口 + 换源 dialog）。
- 前置：I1、F3。Android 源：ui/book/info/BookInfoActivity.kt、activity_book_info.xml、dialog_book_change_source。Flutter 目标：lib/features/book_info/。
- 读取：ui_parity_spec.md、page_mapping_table.md。
- 步骤：BookInfoController；加书架；换源；目录入口。
- 验收：详情→加书架→目录。测试：widget test。
- 五平台验收：响应式。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：详情页就绪。
- 可并行：是。依赖 I1、F3。阻塞 I5、I10。

## I5 目录页
- 优先级：P0｜目标：TocActivity（目录/书签 Tab + 排序 + 搜索章节）。
- 前置：I1、F4。Android 源：ui/book/toc/TocActivity.kt、fragment_chapter_list、fragment_bookmark。Flutter 目标：lib/features/toc/。
- 读取：ui_parity_spec.md(§11)、page_mapping_table.md。
- 步骤：TocController；目录/书签；正反序；桌面阅读侧栏常驻。
- 验收：跳章正确。测试：widget test。
- 五平台验收：响应式（侧栏）。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：目录页就绪。
- 可并行：是。依赖 I1、F4。阻塞 I10。

## I6 书源管理页
- 优先级：P0｜目标：BookSourceActivity（列表 + 多选 + 批量导入/导出/校验/排序）。
- 前置：I1、C4、B7。Android 源：ui/book/source/manage/BookSourceActivity.kt、activity_book_source、item_book_source、dialog_check_source_config。Flutter 目标：lib/features/book_source/manage/。
- 读取：ui_parity_spec.md(§7)、page_mapping_table.md。
- 步骤：BookSourceController；多选；批量操作；校验（CheckSourceService via B7）。
- 验收：导入/校验/启用。测试：widget test。
- 五平台验收：响应式 master-detail；桌面右键。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：书源管理就绪。
- 可并行：是。依赖 I1、C4、B7。阻塞 I7。

## I7 书源编辑页
- 优先级：P0｜目标：BookSourceEditActivity（Tab 表单 + 代码编辑 + 调试）。
- 前置：I6、I8、F8、H4。Android 源：ui/book/source/edit/BookSourceEditActivity.kt、activity_book_source_edit、item_source_edit*、dialog_edit_code。Flutter 目标：lib/features/book_source/edit/。
- 读取：ui_parity_spec.md(§8 书源编辑重点)、page_mapping_table.md、responsive_layout_rules.md(§8.3)。
- 步骤：BookSourceEditController（表单状态）；Tab 规则字段；代码编辑（I8）；调试输出（F8）；Ctrl+S；桌面多栏。
- 验收：编辑/保存/调试。测试：widget test。
- 五平台验收：响应式多栏；桌面快捷键。风险：高（sora 降级 D24）。回滚：删除。
- 更新：migration_progress.md、known_differences.md。总结：书源编辑就绪。
- 可并行：否。依赖 I6、I8、F8、H4。阻塞 —。

## I8 代码编辑页
- 优先级：P0｜目标：CodeEditActivity（re_editor + textmate 高亮 + 搜索替换 + 桌面快捷键）。
- 前置：I1、A5(textmate)。Android 源：ui/code/CodeEditActivity.kt、activity_code_edit、assets/textmate。Flutter 目标：lib/features/code_edit/。
- 读取：ui_parity_spec.md(§13)、known_differences.md(D24)。
- 步骤：re_editor + textmate 主题加载；搜索/替换（find/replace/regex/prev/next/replaceAll）；Ctrl+F/H/Z；多栏。
- 验收：编辑/高亮/搜索替换。测试：widget test。
- 五平台验收：一致；桌面快捷键。风险：高（D24 sora 降级）。回滚：删除。
- 更新：migration_progress.md、known_differences.md。总结：代码编辑就绪。
- 可并行：是（与 I6）。依赖 I1、A5。阻塞 I7。

## I9 缓存/下载管理页（仅文本书相关）
- 优先级：P1｜目标：CacheActivity（缓存任务列表 + 进度 + 开始/暂停/导出）。
- 前置：I1、B7、B6。Android 源：ui/book/cache/CacheActivity.kt、activity_cache_book、item_download。Flutter 目标：lib/features/cache/。
- 读取：ui_parity_spec.md(§12)、page_mapping_table.md。
- 步骤：CacheController；任务进度（B7 EventChannel）；通知（B6）；导出。
- 验收：缓存/导出。测试：widget test。
- 五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：缓存管理就绪。
- 可并行：是。依赖 I1、B7、B6。阻塞 —。

## I10 ReadBookActivity 文本阅读页
- 优先级：P0｜目标：阅读页（接 reader_engine + 菜单 + 目录 + 进度 + 设置）。
- 前置：G6-G9、I5、F5、C10。Android 源：ui/book/read/ReadBookActivity.kt、activity_book_read、view_read_menu、view_search_menu。Flutter 目标：lib/features/read/。
- 读取：ui_parity_spec.md(§1,范围v2)、responsive_layout_rules.md(§8.1)、desktop_behavior_spec.md(§12.1)。
- 步骤：ReadBookController；ReadView 集成；菜单浮层；目录侧栏（桌面）；进度条；亮度（WindowService/平台）；阅读设置（G8）。
- 禁止：不集成 TTS/朗读（D31 朗读 Closed）。验收：打开书→翻页→目录→设置→桌面键鼠/重排。
- 测试：widget test + golden + 桌面手动。五平台验收：五平台阅读。风险：极高（D23,D37）。回滚：删除。
- 更新：migration_progress.md、page_mapping_table.md、known_differences.md。总结：阅读页就绪。
- 可并行：否。依赖 G6-G9、I5、F5、C10。阻塞 J4、J8。

## I11 WebView 登录/调试页
- 优先级：P1｜目标：SourceLoginActivity + 调试 WebView 入口。
- 前置：H3、H6、H4。Android 源：ui/login/SourceLoginActivity.kt、ui/browser/WebViewActivity.kt。Flutter 目标：lib/features/webview/。
- 读取：ui_parity_spec.md(§16,§18)、page_mapping_table.md。
- 步骤：登录页（H3）；调试入口（H4）；cookie 同步。
- 验收：登录/调试可用。测试：手动。
- 五平台验收：移动 WebView；桌面 PV/降级。风险：高（D09）。回滚：删除。
- 更新：migration_progress.md。总结：WebView 页就绪。
- 可并行：是。依赖 H3、H6、H4。阻塞 —。

## I12 文件关联 / 深链 / 分享 / 导入
- 优先级：P1｜目标：FileAssociationActivity/OnLineImportActivity/SharedReceiverActivity 入口 + 导入流程。
- 前置：B5、B2、I2。Android 源：ui/association/*、receiver/SharedReceiverActivity.kt。Flutter 目标：lib/features/association/。
- 读取：ui_parity_spec.md(§19-§22)、page_mapping_table.md、known_differences.md(D44)。
- 步骤：app_links 唤醒；文件关联导入；分享文本处理；PROCESS_TEXT 桌面降级。
- 验收：legado:// 导入；epub 打开；分享文本。测试：手动 + mock。
- 五平台验收：五平台入口。风险：中（D44）。回滚：删除。
- 更新：migration_progress.md。总结：入口就绪。
- 可并行：是。依赖 B5、B2、I2。阻塞 —。

## I13 备份恢复
- 优先级：P1｜目标：备份/恢复 UI（本地 + WebDav）。
- 前置：C11、I1。Android 源：help/storage/Backup.kt、dialog_webdav_server。Flutter 目标：lib/features/backup/。
- 读取：page_mapping_table.md、model_mapping_table.md(范围v2)。
- 步骤：备份/恢复；WebDav 配置；导入导出。
- 验收：备份→恢复往返。测试：手动。
- 五平台验收：一致。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：备份恢复 UI 就绪。
- 可并行：是。依赖 C11、I1。阻塞 —。

## I14 设置页（剔除漫画/音频/视频/TTS 设置）
- 优先级：P1｜目标：ConfigActivity（阅读设置 + 书源 + 备份 + 主题 + 其他，移除音视频/TTS 项）。
- 前置：I1、C10、G8。Android 源：ui/config/ConfigActivity.kt、res/xml/pref_*.xml。Flutter 目标：lib/features/config/。
- 读取：ui_parity_spec.md、responsive_layout_rules.md(§8.6)、known_differences.md(D26)。
- 步骤：Preference 组件重建；分类（阅读/书源/备份/主题/其他）；桌面双栏；移除音视频/TTS 设置。
- 验收：设置读写正确。测试：widget test。
- 五平台验收：响应式双栏。风险：中（D26）。回滚：删除。
- 更新：migration_progress.md。总结：设置页就绪。
- 可并行：是。依赖 I1、C10、G8。阻塞 —。

## I15 其余 P1/P2/P3 文本阅读链路页面
- 优先级：P2｜目标：BookInfoEditActivity、BookshelfManageActivity、ExploreShowActivity、SearchContentActivity、AllBookmarkActivity、ReplaceRuleActivity/ReplaceEditActivity、TxtTocRuleActivity、ImportBookActivity、RemoteBookActivity、AboutActivity、WelcomeActivity、QrCodeActivity(Web服务)、HandleFileActivity/FileManageActivity。
- 前置：I1 + 各依赖。Android 源：ui/ 各对应。Flutter 目标：lib/features/*。
- 读取：page_mapping_table.md、ui_parity_spec.md(§6)。
- 步骤：逐页迁移（按优先级）；每页独立 review/test。
- 禁止：不迁移 RSS/字典/规则订阅/漫画/音视频/TTS 页面。验收：各页功能可用。
- 测试：widget test。五平台验收：响应式。风险：中。回滚：删除单页。
- 更新：migration_progress.md、page_mapping_table.md。总结：链路页面就绪。
- 可并行：是（各页）。依赖 I1 + 各依赖。阻塞 —。

---

# J. 测试与发布阶段

## J1 Dart unit test
- 优先级：P0｜目标：core/rule_engine/js_engine/reader_engine/network/data 单测覆盖。
- 前置：各模块。Flutter 目标：test/。
- 读取：flutter_architecture.md(§11)、kotlin_dart_mapping.md(§11)。
- 步骤：逐模块单测；mock service。
- 验收：覆盖率达标。测试：`flutter test`。
- 五平台验收：一致。风险：低。回滚：删除测试。
- 更新：migration_progress.md。总结：单测就绪。
- 可并行：是。依赖各模块。阻塞 J5。

## J2 Widget test
- 优先级：P0｜目标：关键页面 widget test（书架/搜索/书源/阅读）。
- 前置：I 阶段。Flutter 目标：test/widget/。
- 读取：ui_parity_spec.md、page_mapping_table.md。
- 步骤：widget test + 状态验证。
- 验收：关键页通过。测试：`flutter test`。
- 五平台验收：一致。风险：低。回滚：删除。
- 更新：migration_progress.md。总结：widget test 就绪。
- 可并行：是。依赖 I 阶段。阻塞 J3。

## J3 Golden test
- 优先级：P1｜目标：关键页面 + 阅读器各状态 golden 基线。
- 前置：J2、A5(字体)。Flutter 目标：test/golden/。
- 读取：responsive_layout_rules.md。
- 步骤：golden 基线；固定字体/窗口尺寸；不随便更新。
- 验收：golden 通过。测试：`flutter test --golden`。
- 五平台验收：桌面固定环境。风险：中（渲染差异）。回滚：还原 golden。
- 更新：migration_progress.md。总结：golden 基线就绪。
- 可并行：否。依赖 J2。阻塞 J4。

## J4 Integration test（找书→加入书架→目录→正文→阅读）
- 优先级：P0｜目标：核心链路集成测试。
- 前置：I10、J2。Flutter 目标：integration_test/。
- 读取：page_mapping_table.md。
- 步骤：端到端流程；全状态（loading/empty/error/无网络/权限拒绝）。
- 验收：流程通过。测试：`flutter test integration_test/`。
- 五平台验收：移动 integration + 桌面 smoke。风险：中。回滚：删除。
- 更新：migration_progress.md。总结：集成测试就绪。
- 可并行：否。依赖 I10、J2。阻塞 J5。

## J5 五平台 smoke test
- 优先级：P0｜目标：五平台 build + 核心链路 smoke（启动/书架/书源导入/搜索/详情/目录/正文/阅读/设置/WebView登录/备份/文件导入/DB迁移）。
- 前置：J1、J4、I 阶段。Flutter 目标：scripts/smoke/。
- 读取：build_and_release_plan.md(§3,范围v2)。
- 步骤：五平台 build debug + smoke；桌面专项（窗口/键鼠/路径/托盘/Web防火墙）。
- 禁止：不测音视频/TTS/漫画。验收：五平台 smoke 通过。
- 测试：`flutter build <platform> --debug` + 运行。五平台验收：全平台。风险：中。回滚：修问题。
- 更新：migration_progress.md、known_differences.md。总结：五平台 smoke 通过。
- 可并行：否。依赖 J1、J4。阻塞 J10。

## J6 JS 书源兼容性测试
- 优先级：P0｜目标：扩 E9 回归集 + 五平台兼容性矩阵。
- 前置：E9。Flutter 目标：test/js/。
- 读取：known_differences.md(D19,D20)。
- 步骤：扩充书源样本；五平台跑；不兼容写差异。
- 验收：兼容性矩阵记录。测试：`flutter test test/js/`。
- 五平台验收：五平台一致。风险：极高（D19）。回滚：标记失败。
- 更新：migration_progress.md、known_differences.md、risk_register.md。总结：JS 兼容性矩阵就绪。
- 可并行：是。依赖 E9。阻塞 —。

## J7 Room v89 / LegacyDbImporter 测试
- 优先级：P0｜目标：迁移链 + 旧库导入测试（含跳过漫画/音视频/TTS 策略）。
- 前置：C8、C9。Flutter 目标：test/db/。
- 读取：model_mapping_table.md(范围v2)、known_differences.md(D45)。
- 步骤：v1→v89 迁移测试；旧库导入（跳过 out-of-scope 数据）验证。
- 验收：迁移/导入正确。测试：`flutter test test/db/`。
- 五平台验收：迁移一致；导入仅 Android。风险：高（D33,D45）。回滚：修迁移。
- 更新：migration_progress.md。总结：DB 迁移测试就绪。
- 可并行：是。依赖 C8、C9。阻塞 —。

## J8 阅读器性能测试
- 优先级：P1｜目标：分页/翻页/大章节/重排性能。
- 前置：G10、I10。Flutter 目标：test/perf/。
- 读取：ui_parity_spec.md、flutter_architecture.md(§5.2)。
- 步骤：大章节分页耗时；翻页帧率；重排耗时。
- 验收：性能达标。测试：性能脚本。
- 五平台验收：五平台性能。风险：中。回滚：优化。
- 更新：migration_progress.md。总结：阅读器性能达标。
- 可并行：是。依赖 G10、I10。阻塞 —。

## J9 启动/内存/包体测试
- 优先级：P1｜目标：启动耗时/内存/包体。
- 前置：J5。Flutter 目标：scripts/perf/。
- 读取：build_and_release_plan.md。
- 步骤：五平台启动/内存/包体测量。
- 验收：达标。测试：脚本。
- 五平台验收：五平台。风险：中。回滚：优化。
- 更新：migration_progress.md。总结：性能达标。
- 可并行：是。依赖 J5。阻塞 J10。

## J10 五平台 build
- 优先级：P0｜目标：五平台 release build。
- 前置：J5。Flutter 目标：CI。
- 读取：build_and_release_plan.md(§2,§4-§8)。
- 步骤：flutter build apk/aab/ipa/windows/macos/linux。
- 验收：五平台产物生成。测试：build 命令。
- 五平台验收：全平台产物。风险：中（签名/依赖）。回滚：修配置。
- 更新：migration_progress.md。总结：五平台 build 就绪。
- 可并行：否。依赖 J5。阻塞 J11。

## J11 签名/打包/发布/CI
- 优先级：P0｜目标：签名 + 打包 + CI matrix + 发布。
- 前置：J10。Flutter 目标：.github/workflows/、签名配置。
- 读取：build_and_release_plan.md(§4-§9,范围v2)。
- 步骤：Android keystore；iOS 签名；Windows MSIX/Inno；macOS DMG+公证；Linux AppImage/deb；CI matrix；自更新（UpdateService）。
- 验收：CI 五平台构建 + 产物发布。测试：CI。
- 五平台验收：全平台发布。风险：中。回滚：修 CI。
- 更新：migration_progress.md、build_and_release_plan.md。总结：发布就绪。
- 可并行：否。依赖 J10。阻塞 —。

---

## 附：风险/差异更新说明
本计划执行中若发现新风险/差异，更新 risk_register.md / known_differences.md / build_and_release_plan.md（按总控规则 10-11）。已知高风险实测点：E2（flutter_js 桌面）、H2（flutter_inappwebview 桌面+headless）、C7/C9（Room v89/旧库导入）、G2/G5（排版/仿真翻页）。
