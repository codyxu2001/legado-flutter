# Flutter 架构设计 — Android → Flutter 全平台迁移

> 阶段：第四阶段（kotlin-to-dart-mapping + Flutter 最佳实践）
> 目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu
> 依据：前三阶段全部文档；关键事实：Room v89 / 27 实体 / 21 DAO / ~34 迁移函数；JsExtensions 102 方法；AnalyzeRule API；6 翻页 delegate 阅读引擎；WebtoonRecyclerView 漫画引擎。
> 规则：只设计架构，不写 Flutter 代码；业务层不依赖平台 API；不确定项标“待确认”。

## 1. 推荐目录结构

```
legado_flutter/
├── lib/
│   ├── main.dart                      # 入口（含桌面窗口/托盘初始化）
│   ├── app/                           # 应用层
│   │   ├── app.dart                   # MaterialApp/AppWidget
│   │   ├── router.dart                # go_router 路由表
│   │   ├── bootstrap.dart             # 启动初始化（对应 App.onCreate）
│   │   └── window_setup.dart          # 桌面窗口/托盘/单实例
│   ├── core/                          # 跨模块基础
│   │   ├── error/                     # AppException 层级、Result、错误码
│   │   ├── log/                       # 日志接口（LogUtils 等价）
│   │   ├── analytics/                 # 埋点抽象（Firebase 桌面替代）
│   │   ├── crash/                     # 崩溃收集
│   │   ├── result/                    # AsyncValue/Result/Either
│   │   ├── extensions/                # Dart 扩展
│   │   └── constants/                 # AppConst/PreferKey 等价
│   ├── di/                            # 依赖注入（Riverpod provider / get_it）
│   ├── platform/                      # 平台抽象层（核心：接口 + 实现）
│   │   ├── services/                  # Dart 抽象接口（见 §8）
│   │   └── impl/                      # 各平台实现（conditional import）
│   │       ├── android/ ios/ windows/ macos/ linux/
│   ├── data/                          # 数据层
│   │   ├── db/                        # drift 数据库（AppDatabase 等价）
│   │   │   ├── app_database.dart
│   │   │   ├── tables/                # 27 表（对应实体）
│   │   │   ├── daos/                  # 21 DAO
│   │   │   └── migrations/            # v1..v89 迁移
│   │   ├── prefs/                     # shared_preferences 封装（AppConfig/ReadBookConfig）
│   │   ├── backup/                    # 备份/恢复/AES（Backup/Restore 等价）
│   │   └── webdav/                    # 自研 webdav client
│   ├── network/                       # 网络层
│   │   ├── dio_client.dart            # dio + interceptors
│   │   ├── interceptors/              # Decompress/Cookie/Sign/Retry/Log
│   │   ├── cookie/                    # CookieJar 持久化
│   │   ├── crypto/                    # hutool-crypto 等价
│   │   └── analyze_url.dart           # AnalyzeUrl 等价
│   ├── rule_engine/                   # 书源规则引擎（核心）
│   │   ├── analyze_rule.dart          # AnalyzeRule 等价
│   │   ├── parser/                    # JSoup/XPath/JsonPath/Regex 解析器抽象
│   │   ├── web_book/                  # SearchModel/BookList/BookInfo/ChapterList/Content
│   │   ├── rss/                       # RssParserByRule/RssParserDefault
│   │   ├── local_book/                # txt/epub/pdf/mobi/azw3/umd 解析
│   │   ├── remote_book/               # WebDav 远程书
│   │   └── js/                        # JsExtensions + js_engine 桥
│   ├── js_engine/                     # JS 引擎抽象（独立包）
│   │   ├── script_engine.dart         # 抽象接口（不绑平台）
│   │   ├── js_extensions.dart         # 102 宿主方法等价 API
│   │   └── impl/                      # flutter_js / 各平台原生 bridge
│   ├── reader_engine/                 # 自绘阅读引擎（核心）
│   │   ├── read_view.dart             # ReadView 等价（Widget）
│   │   ├── page_view.dart             # PageView
│   │   ├── delegate/                  # 6 翻页 delegate（NoAnim/Horizontal/Scroll/Simulation/Cover/Slide）
│   │   ├── provider/                  # ZhLayout/TextChapterLayout/ChapterProvider/TextPageFactory/TextMeasure
│   │   ├── entities/                  # TextChapter/Paragraph/Line/Page/Pos + column
│   │   ├── selection/                 # 选区/光标
│   │   ├── highlight/                 # 朗读高亮
│   │   └── auto_pager.dart
│   ├── manga_engine/                  # 漫画引擎
│   │   ├── webtoon_view.dart
│   │   ├── layout_manager.dart
│   │   ├── adapter.dart
│   │   ├── transform/                 # Grayscale/Epaper
│   │   └── preload/                   # 预加载/缓存
│   ├── media/                         # 音视频
│   │   ├── audio/                     # AudioService（just_audio）
│   │   ├── video/                     # VideoService（media_kit）
│   │   ├── danmaku/                   # 弹幕自绘
│   │   ├── lyric/                     # 歌词自绘
│   │   └── media_session/             # MediaSession 抽象（MPRIS/SMTC/NowPlaying）
│   ├── webview/                       # WebView 抽象
│   │   ├── webview_service.dart       # 接口
│   │   ├── backstage_webview.dart     # BackstageWebView 等价
│   │   └── impl/                      # 移动 webview_flutter / 桌面 PV
│   ├── web_service/                   # 内置 Web 服务
│   │   ├── http_server.dart           # shelf（NanoHTTPD 等价）
│   │   ├── websocket_server.dart      # shelf_web_socket
│   │   └── controllers/               # Book/RssSource/ReplaceRule/BookSource controller
│   ├── features/                      # 功能/页面层（按业务域）
│   │   ├── bookshelf/                 # 书架（MainActivity Tab）
│   │   ├── explore/                   # 发现
│   │   ├── rss/                       # RSS
│   │   ├── mine/                      # 我的
│   │   ├── read/                      # 阅读（ReadBookActivity）
│   │   ├── manga/                     # 漫画
│   │   ├── audio/                     # 音频播放
│   │   ├── video/                     # 视频播放
│   │   ├── book_source/               # 书源管理/编辑/调试
│   │   ├── rss_source/                # 订阅源
│   │   ├── search/                    # 搜索
│   │   ├── toc/                       # 目录
│   │   ├── cache/                     # 缓存
│   │   ├── replace/                   # 替换规则
│   │   ├── dict/                      # 字典
│   │   ├── code_edit/                 # 代码编辑
│   │   ├── webview/                   # WebView/RSS 阅读/登录
│   │   ├── config/                    # 设置
│   │   ├── association/               # 文件关联/深链/分享入口
│   │   ├── file/                      # 文件管理
│   │   └── about/                     # 关于/记录
│   │       └── <feature>/
│   │           ├── pages/             # 页面 Widget
│   │           ├── widgets/           # 组件
│   │           ├── controllers/       # Notifier/Controller（ViewModel）
│   │           ├── states/            # State 定义
│   │           └── usecases/          # UseCase（可选）
│   ├── domain/                        # 跨 feature 的领域用例（可选）
│   ├── repositories/                  # Repository 实现见 §repository_mapping_table
│   ├── models/                        # 共享数据模型（model/dto/entity）
│   ├── theme/                         # ThemeData + ReadBookConfig + 自定义主题
│   └── l10n/                          # 国际化（strings.xml 等价）
├── assets/                            # bg/font/textmate/web/defaultData/epub
├── test/                              # 单测/widget test
├── integration_test/                  # 集成测试
└── <platform>/                        # android/ios/windows/macos/linux 原生壳
```

> feature 内按 pages/widgets/controllers/states/usecases 组织，避免业务逻辑进 Widget。reader_engine/manga_engine/js_engine/rule_engine 作为独立「引擎」包，平台无关、可单测。

## 2. Android 原架构 → Flutter 架构映射

| Android 层级 | Flutter 对应 | 保留的业务边界 | 拆分的平台能力 |
|---|---|---|---|
| MVVM（ViewModel+LiveData） | Riverpod Notifier + State | VM 状态/逻辑边界 | — |
| Repository | Repository（同边界保留） | 数据来源抽象 | 数据源平台差异 |
| Coroutine/Flow | Future/Stream + Notifier | 异步/流语义 | — |
| LiveEventBus | Riverpod 事件 provider / Stream | 跨页事件 | — |
| 全局单例（App/AppConfig） | Riverpod provider / get_it 单例 | 全局状态 | — |
| 无 DI 框架 | Riverpod（或 +get_it） | — | — |
| Room | drift | 实体/DAO/迁移边界 | DB 路径 |
| SharedPreferences | shared_preferences（AppConfig/ReadBookConfig） | KV 边界 | 路径 |
| OkHttp + Cronet | dio（+可选 native adapter） | 拦截器/cookie | Cronet 桌面降级 |
| Rhino JS | js_engine 抽象 + impl | JS 执行/JsExtensions | JS 运行时平台 |
| NanoHTTPD/WebSocket | shelf + shelf_web_socket | Web 服务 | 端口/防火墙 |
| Service（前台） | BackgroundTaskService 抽象 | 后台任务 | 前台服务/BGTask/常驻 |
| Receiver | EventChannel/Stream + 平台 | 事件接收 | 平台广播 |
| Provider（ContentProvider） | ExternalApiService 抽象 | 对外 API | IPC 方式 |
| Activity/Fragment | Page Widget + Route | 页面 | 返回栈/窗口 |

### 不应放进 Widget 的业务逻辑
- 书源规则解析、JS 执行、网络请求、分页排版、章节加载、搜索并发、缓存调度、播放控制、备份加解密、Web 服务路由。→ 全部在 engine/service/repository/controller 层。

### 不应平台耦合的核心逻辑（必须 pure Dart）
- rule_engine、reader_engine、manga_engine、js_engine 接口、models、repositories、domain usecases、web_service（shelf）。平台差异只到 platform/impl 层。

## 3. 状态管理选型

### 推荐：Riverpod（+ 部分 get_it 用于引擎单例）

理由：
1. 阅读器/书架/搜索/播放状态复杂，Riverpod 的 `AsyncNotifier`/`StateNotifier` 天然表达 loading/empty/error/success。
2. 编译期安全、可测、无 BuildContext 依赖（适合桌面多窗口/无 UI 的 service）。
3. provider 可注入 Repository/Service，平台实现经 conditional provider 注入。
4. LiveEventBus 的跨页事件用 `StreamProvider`/事件 provider 替代。
5. 引擎单例（js_engine/db/dio）用 get_it 或 Riverpod `Provider` 持有。

### State 类型定义
- 用 freezed 定义不可变 State（含 status enum + data + error）。
- 统一 `AsyncValue<T>` 表达异步（loading/data/error）；自定义 `PageState<T>` 含 empty/noNetwork/permissionDenied 扩展态。

### Controller/ViewModel 组织
- 每页面/功能一个 `AsyncNotifier`/`Notifier`（如 `BookshelfController extends AsyncNotifier<List<Book>>`）。
- 引擎/播放等长生命周期用 `ChangeNotifier`/`Notifier` + 自动 dispose 策略。

### Repository 注入
- `provider` 暴露 Repository，Controller 经 `ref.read(bookRepositoryProvider)` 注入；测试 override。

### 异步/错误/loading-empty-error-success 统一
- `AsyncValue` + 自定义 `UiState`（loading/empty/error/noNetwork/permissionDenied/success）；通用 `StateView`/`ErrorWidget`/`EmptyWidget`/`LoadingWidget` 组件。

### LiveEventBus 迁移
- 事件枚举 `EventBus`（对应 `EventMessage`）→ `StreamController` 广播 provider（`eventBusProvider`）；订阅方 `ref.listen`。

### 桌面多窗口/窗口生命周期
- 桌面多窗口状态用独立 ProviderContainer（per-window）或全局 provider + 窗口 id；窗口生命周期经 WindowService EventChannel 通知。

## 4. Kotlin/Java → Dart 映射规则（详见 kotlin_dart_mapping.md）

| Kotlin/Java | Dart |
|---|---|
| data class | class + ctor 默认值 + copyWith + ==/hashCode + fromJson/toJson（freezed/json_serializable） |
| sealed class/interface | sealed class + 工厂构造 / freezed union |
| enum（带属性） | enum + 扩展属性 / enhanced enum |
| nullable T? | T?（null-safety 保留） |
| 默认值 | 命名参数默认值 |
| suspend fun | Future<T>（标注调度/取消语义） |
| Flow/StateFlow/SharedFlow | Stream / StateNotifier / AsyncValue |
| LiveData | Notifier state / ValueListenable |
| CoroutineScope | 生命周期绑定 Controller/Service（dispose 取消） |
| Repository | abstract Repository + impl |
| UseCase | class with call() |
| ViewModel | Notifier/Controller |
| OkHttp interceptor | dio Interceptor |
| Retrofit interface | typed API client（手写，本项目无 Retrofit） |
| Room Entity/DAO/Migration | drift Table/DAO/migration |
| SharedPreferences/DataStore | shared_preferences / drift 配置表 |
| Service/Receiver/Provider | platform service/bridge + known_differences |
| Rhino JS | js_engine 抽象 + impl |
| NanoHTTPD | shelf |

## 5. 核心模块架构

### 5.1 书源规则引擎（rule_engine + js_engine）

**设计原则**：JS 引擎不绑平台；宿主 API 可测；书源兼容性最高优先；不兼容写 known_differences。

```
js_engine/
  ScriptEngine (abstract)        # eval/compile/call/bindings，不绑实现
  JsExtensions (abstract)        # 102 宿主方法接口（pure Dart 可测）
  impl/
    flutter_js_engine.dart       # flutter_js(QuickJS) 实现
    native_js_engine_*.dart      # 各平台原生 JS 桥（conditional import）

rule_engine/
  AnalyzeRule                    # setContent/getString/getStringList/getElement/getElements/put/get/evalJS/getSource/getTag
  Parser (abstract)              # parse(css/xpath/json/regex)
    JsoupParser / XPathParser / JsonPathParser / RegexParser
  AnalyzeUrl                     # URL/请求规则解析
  WebBook                        # search/bookList/bookInfo/chapterList/content/explore
  SearchModel                    # 多源并发搜索（Stream 合并）
  RssParser*                     # RSS 规则解析
  LocalBook*                     # 本地格式解析
```

- **JsExtensions 102 方法等价 API**：Dart 侧 `JsExtensions` 接口，实现注入 ScriptEngine + 依赖（dio、cookie、crypto、WebViewService、CacheManager、TtsService 等）。方法包括 ajax/ajaxAll/connect/webView/webViewGetSource/get/post/head/base64*/hex*/strToBytes/bytesToStr/cookie/cacheFile/downloadFile/t2s/s2t/htmlFormat/encodeURI/timeFormat/getVerificationCode/importScript/openVideoPlayer/startBrowser 等，全部一比一对齐签名。
- **流程**：WebBook.search → AnalyzeUrl 构造请求 → dio 发起 → AnalyzeRule 解析（按规则前缀选 Parser）→ JS 经 ScriptEngine 执行（宿主 API 经 JsExtensions）→ 返回实体。
- **并发控制**：ConcurrentRateLimiter（按源 concurrentRate）+ SearchModel 多源并发（Stream）。
- **错误处理**：源级错误不中断全局；返回 SourceResult（success/error）；调试输出经 Stream。
- **平台差异隔离**：webView* 方法依赖 WebViewService（移动/桌面差异）；其余纯 Dart。
- **兼容性**：建立书源 JS 回归测试集（取 defaultData/bookSources.json 样本）；不兼容项写 known_differences（D19/D20）。

### 5.2 阅读器引擎（reader_engine）—— 纯 Dart 自绘

分层（对应原 `ui/book/read/page`）：

| 组件 | 类型 | 职责 |
|---|---|---|
| ReadView | Widget | 顶层阅读 Widget，接收手势/键盘/滚轮，托管 PageView |
| PageView | Widget + CustomPainter | 页面渲染 Canvas |
| PageDelegate（6） | Controller | NoAnim/Horizontal/Scroll/Simulation/Cover/Slide 翻页动画 |
| TextChapterLayout/ZhLayout/ChapterProvider | pure Dart engine | 中文排版（避头尾/标点压缩/断行） |
| TextPageFactory/TextMeasure | pure Dart engine | 分页 + 字体度量 |
| TextChapter/Paragraph/Line/Page/Pos/column | model | 排版数据结构 |
| AutoPager | Controller | 自动翻页定时器 |
| Selection | pure Dart + Controller | 选区/光标 |
| Highlight | pure Dart + Controller | 朗读高亮 |
| ReaderRepository | Repository | 章节加载/缓存（接 webBook/localBook） |
| TtsService | platform service | TTS 联动 |
| 主题/夜间 | theme | ReadBookConfig |

- 纯 Dart：Layout/Measure/Provider/Delegate/Selection/Highlight/Column。
- CustomPainter：PageView 绘制（文字/图片/选区/高亮/仿真翻页阴影着色器）。
- Widget：ReadView/PageView/菜单浮层。
- Controller：PageDelegate/AutoPager/Selection。
- Platform service：TtsService（朗读联动）、WindowService（窗口缩放重排触发 TextPageFactory.relayout）。
- 桌面：键盘翻页（KeyEvent）、鼠标滚轮（Listener.onPointerSignal）、鼠标选区（拖选 + Shift）、窗口缩放重排（宽度变化→relayout）。

### 5.3 漫画引擎（manga_engine）

| 组件 | 类型 | 职责 |
|---|---|---|
| WebtoonView | Widget | 顶层（CustomScrollView + Sliver） |
| MangaLayoutManager | pure Dart | 布局（纵向 webtoon / 横向翻页 / 双页） |
| MangaAdapter | Controller | 数据绑定（MangaPage/Edge） |
| Transform | pure Dart | Grayscale/Epaper（ColorFiltered） |
| Preload | Controller | 预加载/缓存（cached_network_image） |
| 缩放/拖拽 | Widget/Controller | InteractiveViewer + 自定义手势 |
| 失败重试 | Controller | 图片加载失败重试 UI |

- 图片加载：cached_network_image + 缓存；预加载前后 N 页。
- 横向/纵向：LayoutManager 切换；双页模式按断点/配置。
- 桌面：滚轮连续滚动、键盘翻页、鼠标缩放（滚轮+Ctrl）、拖拽平移。

### 5.4 音视频模块（media）

```
media/
  AudioService (abstract)        # play/pause/seek/next/prev/speed/mode
    impl: just_audio + just_audio_media_kit(桌面)
  VideoService (abstract)        # 媒体播放控制
    impl: media_kit
  MediaSessionService (abstract) # 锁屏/系统媒体控制
    impl: audio_service(移动) / 自研(MPRIS/SMTC/NowPlaying)
  DanmakuWidget                  # 弹幕自绘
  LyricView                      # 歌词自绘
```
- 播放状态：MediaState（playing/paused/buffering/error/completed）+ 位置流。
- 进度状态：Stream<Duration>。
- 后台播放：移动 audio_service；桌面托盘常驻。
- MediaSession：移动 audio_service；桌面自研 bridge（Windows SMTC、macOS MPNowPlayingInfoCenter、Linux MPRIS）经 EventChannel 推送媒体键/状态。
- 弹幕/歌词：纯 Dart 自绘（DanmakuWidget 解析 B 站 XML；LyricView 解析 LRC）。

### 5.5 书源编辑与代码编辑

```
features/book_source/edit/
  controllers/ BookSourceEditController  # 表单状态（freezed State）
  widgets/ SourceFieldEditor / CodeEditorDialog
code_edit/
  CodeEditorService (abstract)    # 编辑器抽象（不绑 plugin）
    impl: re_editor + textmate 主题
  search_replace/                 # 搜索/替换状态机
  debug_output/                   # 调试输出 Stream
```
- 表单状态：freezed State（基础信息 + 各 Tab 规则字段 + dirty/saving/valid）。
- JS 编辑器：CodeDialog→CodeEditorService（re_editor + assets/textmate 主题加载）。
- 代码高亮：textmate JSON 复用。
- 搜索替换：find/replace/regex/prev/next/replaceAll 状态机。
- 调试输出：Stream<List<LogLine>>，错误行高亮定位。
- 桌面快捷键：Ctrl+S/F/H/Z（Shortcuts/Actions）。
- 多栏：expanded 基础信息/规则/调试三栏（LayoutBuilder）。
- 编辑器抽象：避免直接绑 re_editor，便于后续替换/自研。

### 5.6 WebView 与 Web 服务

```
webview/
  WebViewService (abstract)      # load/evalJs/getCookie/setUA/拦截/forward/back
    impl: webview_flutter(移动) / 桌面 PV(WebView2/WKWebView/WebKitGTK)
  BackstageWebView               # 无头抓取（移动可见/桌面降级）
  SourceLoginController          # 登录取 cookie
web_service/
  HttpServer (shelf)             # NanoHTTPD 等价
  WebSocketServer (shelf_web_socket)  # 书源/订阅源调试、搜索
  Controllers/                   # Book/BookSource/RssSource/ReplaceRule
  AssetsWeb                      # assets/web（Vue 控制台）复用
```
- 桌面 WebView PV 预留接口（PlatformView），实现经 MethodChannel。
- BackstageWebView：移动用可见/隐藏 WebView；桌面降级为 dio+JS 或可见 WebView 窗口（D09）。
- Vue 控制台：assets/web 复用；桌面可内嵌 WebView 窗口。
- 防火墙/端口：默认 127.0.0.1；局域网模式提示放行（D21）。

### 5.7 文件/导入导出/分享/深链

```
platform/services/
  FileService (abstract)         # 读写/导入/导出/SAF 抽象
  PathService (abstract)         # 缓存/下载/导出/备份/配置/临时路径
  ShareService (abstract)        # 分享文本/文件
  DeepLinkService (abstract)     # legado:// yuedu:// universal link
  FileAssociationService         # 文件类型注册/唤醒
  ProcessTextService             # PROCESS_TEXT 替代
data/backup/ BackupService       # zip+AES 备份/恢复
```
- Android SAF vs 桌面文件系统：FileService 抽象；Android 用 SAF/外部存储，桌面用路径。
- iOS sandbox / Linux XDG：PathService 各平台路径（见 desktop_behavior_spec §6）。
- PROCESS_TEXT：移动 receive_sharing_intent；桌面用剪贴板/URL scheme。

## 6. 数据库与存储架构

### 推荐：drift（+ sqlite3_flutter_libs / sqlite3 ffi）

- 27 实体 → drift Tables（字段/类型/默认值/TypeConverter 一一对应）。
- 21 DAO → drift DAO（@DriftAccessor），查询语义对齐。
- **Room migration → drift migration**：drift 支持 `MigrationStrategy` + `onCreate`/`onUpgrade`。Room v1..v89 的 ~34 迁移函数逐条翻译为 drift `migration`（`Migrator.alterTable/addColumn/insert/...`）。schema 基线用 app/schemas JSON 校验。
- **验证迁移正确性**：drift自带 schema 验证（`drift_dev schema`导出 + `verifySelfDart`）；写迁移单测对比 schema。
- **中间数据导入器**：需要。Android 老用户从原 SQLite 库导入 → 写一次性 `LegacyDbImporter`（读原 .db → 映射 → 写 drift），跨版本字段兼容。
- **Android 原库迁移到 Flutter 库**：首次启动检测原应用数据库路径（io.legado.app），读出 → 经 LegacyDbImporter 导入 drift 新库 → 标记完成。桌面/新装无此步骤。
- **路径**：
  - Android：app databases 目录
  - iOS/macOS：Application Support/databases（sandbox）
  - Windows：%APPDATA%\legado\databases
  - Linux：$XDG_DATA_HOME/legado/databases
- 配置：shared_preferences（AppConfig/ReadBookConfig/ThemeStore）；敏感配置（webdav 密码）用 flutter_secure_storage。
- 备份：BackupService（zip + AES，对应 BackupAES）。

## 7. 网络架构

- **选型**：dio（五平台纯 Dart，Interceptor 体系对齐 OkHttp）。
- **OkHttp interceptor 映射**：
  - DecompressInterceptor → dio Interceptor（自动解压 dio 内置 + 自定义）
  - CookieManager → dio_cookie_jar + 持久化（drift CookieDao）
  - OkHttpExceptionInterceptor → dio onError
  - 签名/加密 Interceptor → 自定义 dio Interceptor（crypto）
  - Log Interceptor → dio LogInterceptor + 自定义
- **Cronet 降级**：默认全平台 dio；若实测书源硬依赖，Android/iOS 用 cronet_http/native_dio_adapter，桌面降级写 known_differences（D01）。
- **CookieJar**：持久化到 drift CookieDao + dio_cookie_jar。
- **cleartext/ATS/HTTPS**：iOS Info.plist ATS 例外；Android network_security_config 等价（cleartext 允许）；桌面无限制。
- **代理**：桌面读取 http_proxy/https_proxy 环境变量注入 dio proxy（D18）；移动忽略。
- **TLS/证书**：用户证书经 PlatformService（证书库）；自签证书平台实现。
- **请求签名/加密**：crypto 包（pointycastle/encrypt）对齐 hutool-crypto + JsEncodeUtils。
- **retry/timeout/header/UA**：dio options + 自定义 Interceptor；书源 UA 由 AnalyzeUrl 驱动。
- **书源网络特殊行为**：AnalyzeUrl 解析方法/charset/json/body/编码/重试/并发率；ConcurrentRateLimiter。

## 8. 平台抽象方案（详见 platform_abstraction_plan.md）

19 个 service，每个：Dart 抽象接口 + 五平台实现 + plugin/Channel 标注 + 已知差异 + 测试方式。

```text
PlatformInfoService / PermissionService / FileService / PathService /
ShareService / DeepLinkService / NotificationService / MediaSessionService /
TtsService / WebViewService / JsEngineService / BackgroundTaskService /
ClipboardService / WindowService / TrayService / FileAssociationService /
ProcessTextService / ExternalApiService / UpdateService
```

## 9. 错误处理、日志、埋点

- **AppException 层级**：`AppException`（base）→ `NetworkException`/`SourceException`/`JsException`/`StorageException`/`ParseException`/`PermissionException`/`UnsupportedException`；含 code/message/cause/userMessage。
- **Result/AsyncValue**：Riverpod `AsyncValue` + 自定义 `Result<T>`（success/failure）用于 Repository；UI 用 `UiState`。
- **用户提示错误**：错误码 → 文案映射（errors.dart）；Toast/Snackbar/Dialog。
- **日志**：LogService 接口（LogUtils 等价）→ 实现：开发 console + 文件（externalCache/log）；级别 debug/info/warn/error。
- **网络日志**：dio LogInterceptor → 文件 + 调试页。
- **JS 调试日志**：ScriptEngine 经 Stream 输出 → BookSourceDebug 页。
- **书源调试日志**：WebBook 流式输出 LogLine。
- **崩溃收集**：Flutter `onError` + `PlatformDispatcher.onError` → 写文件 + Sentry。
- **Firebase 桌面替代**：AnalyticsService 抽象；移动 firebase_analytics；桌面 Sentry（性能）+ 自研/无埋点（D02）。

## 10. 依赖注入与模块边界

- **推荐**：Riverpod 为主（UI/Controller/Repository/Service provider）+ get_it 持有引擎单例（js_engine/db/dio/web_service，生命周期长、无 BuildContext）。
- **单例管理**：引擎单例 get_it；状态 Riverpod。
- **生命周期**：Riverpod autoDispose；引擎单例手动/应用级 dispose。
- **测试替换**：Riverpod override；get_it registerFactory/registerSingleton。
- **平台实现注入**：conditional import 选 impl；Riverpod provider 暴露抽象。
- **不同平台选择实现**：`defaultTargetPlatform`/conditional import；桌面 WindowService/TrayService 仅桌面注册。

## 11. 待确认
- JsExtensions 102 方法中 webView*/getVerificationCode/openVideoPlayer 等需 UI/WebView 的方法在桌面的降级细节。
- drift 迁移：Room v1..v89 每条迁移 SQL 细节（需逐条核对 DatabaseMigrations.kt）。
- LegacyDbImporter：原 Android .db 跨版本字段映射。
- JS 引擎选型最终方案（flutter_js 桌面 vs 自研原生桥）。
- reader_engine 仿真翻页曲线/阴影参数（需截图）。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。架构移除漫画/音频/视频/TTS/弹幕/歌词模块。

## 从架构移除（out-of-scope）
- `manga_engine/`：移除。
- `media/audio/`、`media/video/`：移除。
- `media/danmaku/`、`media/lyric/`、`media/media_session/`：移除（MediaSession 仅服务音视频/TTS）。
- `TtsService`：移除。
- BackgroundTaskService 中的朗读/音频/视频后台任务：移除；仅保留下载/缓存/导出/校验/Web 服务/导入导出。
- features 中 manga/audio/video/rss(read) 相关：移除（RSS 阅读非文本阅读链路，本轮不迁移；RSS 源管理若书源共用可保留待确认）。

## 保留/强化
- `reader_engine/`：仅文本阅读。移除 TTS 联动与朗读高亮；保留选区/书签/搜索定位高亮。
- `rule_engine/`、`js_engine/`、`JsExtensions`（102 方法）：保留；`openVideoPlayer` 标 out-of-scope。
- `webview/`：仅书源登录/调试（SourceLogin/BackstageWebView/调试入口）。
- `web_service/`：书源编辑/调试/导入导出。
- `platform/services` 中 FileService/PathService/WebViewService/BackgroundTaskService(非音视频)/NotificationService(下载/Web)/WindowService/TrayService/DeepLink/FileAssociation/ProcessText/ExternalApi/UpdateService/Clipboard/Share/Permission/PlatformInfo 保留；TtsService/MediaSessionService 移除。

## 状态管理调整
移除：漫画状态、音频播放状态、视频播放状态、TTS 状态、弹幕/歌词状态。
保留：书架、搜索、书源管理/编辑、规则调试、目录、正文加载、阅读器（纯文本）、下载/缓存、Web 服务、全局设置（移除音视频/TTS 设置项）。
