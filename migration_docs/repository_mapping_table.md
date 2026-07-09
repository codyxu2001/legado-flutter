# Repository 映射表 — Android → Flutter

> 阶段：第四阶段
> 覆盖：原 Repository/UseCase/ViewModel/Manager/Help 类 → Flutter Repository/Service/Controller。
> 原则：保留业务边界；平台差异经抽象；不绑平台；方法签名/返回语义对齐。
> 源：help/、model/、service/、data/dao。

## 1. 数据/仓库层映射

| Android 类 | 源 | Flutter Repository/Service | 边界保留 | 平台差异 |
|---|---|---|---|---|
| AppDatabase + DAOs | data/ | AppDatabase（drift）+ 21 DAO | 实体/查询边界 | DB 路径 |
| appDb 扩展函数 | data/ | Repository 薄封装 | — | — |
| BookHelp | help/book/BookHelp.kt | BookRepository | 书籍缓存/清理 | FileService（路径） |
| BookExtensions | help/book/ | BookRepository 方法 | — | — |
| BookChapterExtensions | help/book/ | BookChapterRepository | — | — |
| BookContent / ContentHelp / ContentProcessor | help/book/ | ContentRepository | 正文处理/替换规则 | — |
| SourceHelp | help/source/ | BookSourceRepository + RssSourceRepository | 源管理/排序/校验 | — |
| SourceVerificationHelp | help/source/ | BookSourceRepository | 校验 | BackgroundTaskService |
| BookSourceExtensions/RssSourceExtensions/BaseSourceExtensions | help/source/ | Repository 方法 | — | — |
| CacheManager | help/CacheManager.kt | CacheRepository | 键值缓存（带过期） | — |
| AppWebDav | help/AppWebDav.kt | WebDavRepository | WebDav 同步 | 纯 Dart（dio+xml） |
| Backup / Restore / BackupAES / BackupConfig | help/storage/ | BackupRepository | 备份/恢复/AES | FileService |
| ImportOldData | help/storage/ | LegacyImporter | 旧数据导入 | — |
| DefaultData | help/DefaultData.kt | DefaultDataRepository | 内置默认源（assets/defaultData） | — |
| RuleBigDataHelp | help/ | RuleBigDataRepository | 规则大数据 | — |
| RuleComplete | help/ | RuleCompleteService | 规则补全 | — |
| ReplaceAnalyzer | help/ | ReplaceRepository | 替换分析 | — |

## 2. 规则引擎层映射

| Android 类 | 源 | Flutter | 说明 |
|---|---|---|---|
| AnalyzeRule | model/analyzeRule/AnalyzeRule.kt | AnalyzeRule（rule_engine） | 规则总入口；setContent/getString/getStringList/getElement/getElements/put/get/evalJS |
| AnalyzeByJSoup | model/analyzeRule/ | JsoupParser | html+csslib |
| AnalyzeByXPath | model/analyzeRule/ | XPathParser | JsoupXpath 方言对齐 |
| AnalyzeByJSonPath | model/analyzeRule/ | JsonPathParser | json_path 包 |
| AnalyzeByRegex | model/analyzeRule/ | RegexParser | Dart RegExp |
| AnalyzeUrl / CustomUrl | model/analyzeRule/ | AnalyzeUrl | 请求规则解析 |
| RuleAnalyzer / RuleData | model/analyzeRule/ | RuleAnalyzer | 规则 token 化 |
| QueryTTF | model/analyzeRule/QueryTTF.java | QueryTtf | TTF 字形反查（移植） |
| WebBook | model/webBook/WebBook.kt | WebBook | 门面 |
| BookList | model/webBook/ | BookListRepository | 搜索/发现列表 |
| BookInfo | model/webBook/ | BookInfoRepository | 详情 |
| BookChapterList | model/webBook/ | BookChapterListRepository | 目录 |
| BookContent | model/webBook/ | BookContentRepository | 正文 |
| SearchModel | model/webBook/SearchModel.kt | SearchRepository | 多源并发搜索（Stream 合并） |
| Rss / RssParserByRule / RssParserDefault | model/rss/ | RssRepository | RSS 解析 |
| LocalBook / EpubFile/MobiFile/PdfFile/TextFile/UmdFile + lib/mobi | model/localBook/ + lib/mobi | LocalBookRepository | 本地格式解析（移植） |
| RemoteBook / RemoteBookManager / RemoteBookWebDav | model/remote/ | RemoteBookRepository | WebDav 远程书 |
| RhinoScriptEngine + com.script.* | modules/rhino/ | ScriptEngine 抽象 + impl | JS 引擎 |
| NativeBaseSource | help/rhino/ | NativeBaseSource | JS 侧 Source 桥 |
| JsExtensions | help/JsExtensions.kt | JsExtensions（接口）+ impl | 102 宿主方法 |
| JsEncodeUtils | help/JsEncodeUtils.kt | JsEncodeUtils | 加解密 |
| RegexJsExtensions | help/ | RegexJsExtensions | 正则扩展 |

## 3. 服务/平台层映射（→ platform service，见 platform_abstraction_plan）

| Android | Flutter Service | 说明 |
|---|---|---|
| TTSReadAloudService / HttpReadAloudService / BaseReadAloudService / TTS | TtsService + AudioReadController | 朗读 |
| AudioPlayService | AudioService + MediaSessionService | 音频 |
| VideoPlayService / help/gsyVideo | VideoService + MediaSessionService | 视频 |
| CacheBookService | CacheBookService（BackgroundTaskService） | 缓存 |
| CheckSourceService | CheckSourceService | 校验 |
| ExportBookService | ExportBookService | 导出 |
| DownloadService | DownloadService | 下载 |
| WebService / WebTileService | WebService（shelf）+ TrayService | Web 服务 |
| MediaButtonReceiver | MediaSessionService（EventChannel） | 媒体键 |
| NetworkChangedListener | ConnectivityService | 网络变化 |
| TimeBatteryReceiver | BatteryService + TimeService | 时间/电量 |
| ReaderProvider | ExternalApiService | 对外 API |
| CrashHandler | CrashService（core/crash） | 崩溃 |
| AppUpdate/AppUpdateGitHub/AppUpdateGitee | UpdateService | 更新 |
| LauncherIconHelp | LauncherIconService | 多图标 |
| AppFreezeMonitor / DispatchersMonitor | PerformanceMonitor | 性能监控 |
| BackstageWebView | WebViewService | 无头 WebView |
| BookCover | CoverRepository | 封面生成 |
| GlideImageGetter / help/glide | ImageService | 图像（cached_network_image） |
| ExoPlayerHelper / InputStreamDataSource | （并入 AudioService） | — |
| MediaHelp | MediaService | 媒体工具 |

## 4. Help 工具类映射

| Android | Flutter | 层 |
|---|---|---|
| Coroutine | AsyncUtils（Future/Stream + Isolate） | core |
| ExecutorService | Isolate 池 / compute | core |
| IntentData / IntentHelp | Router args + Service dispatch | app/router |
| LifecycleHelp | WidgetsBindingObserver / Riverpod | app |
| LayoutManager | LayoutHelper | widget |
| PaintPool | PaintCache（reader_engine） | reader_engine |
| TextViewTagHandler | HtmlTextWidget | widget |
| MediaHelp | MediaService | media |
| ConcurrentRateLimiter | ConcurrentRateLimiter（pure Dart） | core |
| LogUtils | LogService | core/log |
| ChineseUtils | ChineseConverter（移植 quick-transfer） | core |
| FileUtils / FileDoc | FileService | platform |
| DirectLinkUpload | DirectLinkService | data |

## 5. ViewModel → Controller 映射（关键页面）

| Android ViewModel | 源 | Flutter Controller（Riverpod Notifier） | 状态 |
|---|---|---|---|
| ReadBookViewModel | book/read/ | ReadBookController | 章节加载/分页/进度/朗读 |
| ReadMangaViewModel | book/manga/ | ReadMangaController | 漫画加载/滚动/缩放 |
| MainViewModel | main/ | BookshelfController/ExploreController/RssController/MyController | 各 Tab |
| BookSourceViewModel | book/source/manage/ | BookSourceController | 列表/多选/过滤 |
| BookSourceEditViewModel | book/source/edit/ | BookSourceEditController | 表单/JS/调试 |
| SearchModel/SearchActivity VM | book/search/ | SearchController | 多源并发搜索 |
| TocViewModel | book/toc/ | TocController | 目录/书签 |
| CacheViewModel | book/cache/ | CacheController | 缓存任务 |
| AudioPlayViewModel | book/audio/ | AudioPlayController | 播放/进度/歌词 |
| VideoPlayerViewModel | video/ | VideoPlayerController | 播放/弹幕/选集 |
| RssSourceViewModel | rss/source/manage/ | RssSourceController | 列表/多选 |
| RssArticlesViewModel | rss/article/ | RssArticlesController | 条目列表 |
| ReadRssViewModel | rss/read/ | ReadRssController | RSS 阅读 |
| ConfigViewModel | config/ | ConfigController | 设置 |
| BookInfoViewModel | book/info/ | BookInfoController | 详情 |
| ImportBookViewModel | book/import/ | ImportBookController | 导入 |
| CodeEditViewModel | code/ | CodeEditController | 代码编辑 |
| AboutViewModel | about/ | AboutController | 关于/记录 |
| BookshelfManageViewModel | book/manage/ | BookshelfManageController | 管理 |
| ReplaceRuleViewModel | replace/ | ReplaceRuleController | 替换规则 |
| TxtTocRuleViewModel | book/toc/rule/ | TxtTocRuleController | txt 规则 |
| DictRuleViewModel | dict/rule/ | DictRuleController | 字典规则 |
| RuleSubViewModel | rss/subscription/ | RuleSubController | 规则订阅 |

## 6. 业务边界保留原则
- Repository 方法签名/返回类型与原一致（Future/Stream 对齐 suspend/Flow）。
- UseCase 边界保留（WebBook 流程、ContentProcessor、SearchModel）。
- ViewModel→Controller 状态语义一致（loading/empty/error/success/noNetwork/permissionDenied）。
- 不把规则解析/网络/排版/播放逻辑放进 Widget。

## 7. 待确认
- 部分 ViewModel 完整状态字段（需逐个提取）。
- Service 内部状态机（朗读/缓存/下载进度）详细映射。
- help/ 下未列出的工具类全集。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。以下 Repository/Service/ViewModel 标 out-of-scope。

## Out-of-scope
- ReadMangaViewModel/ReadMangaController、AudioPlayViewModel/AudioPlayController、VideoPlayerViewModel/VideoPlayerController。
- AudioService、VideoService、MediaSessionService、TtsService、AudioReadController。
- RssRepository/RssParser（RSS 非文本阅读链路，本轮不迁移；若书源共用解析可保留待确认）。
- 弹幕/歌词 Repository。
- 朗读/听书相关 Help（TTS、BaseReadAloudService 等）。
- gsyVideo/exoplayer Help。

## 保留（核心链路）
BookRepository、BookChapterRepository、ContentRepository、BookSourceRepository、RssSourceRepository(若书源共用)、CacheRepository、WebDavRepository、BackupRepository、LegacyImporter、DefaultDataRepository、RuleBigDataRepository、ReplaceRepository、LocalBookRepository(仅文本格式)、RemoteBookRepository、AnalyzeRule/WebBook/SearchModel/RssParser(若保留)、ScriptEngine/JsExtensions、WebViewService(书源登录/调试)、WebService、ExternalApi、WindowService/TrayService、BackgroundTaskService(下载/缓存/导出/校验/Web/导入导出)、FileService/PathService、NotificationService(下载/Web)、UpdateService。
ViewModel：ReadBookController(纯文本)、BookshelfController、SearchController、BookSourceController/EditController、TocController、CacheController、BookInfoController、ImportBookController、CodeEditController、ConfigController(移除音视频/TTS 项)、WebView/Login 控制器。
