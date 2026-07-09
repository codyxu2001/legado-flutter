# Android 项目盘点 — legado（阅读）

> 阶段：第一阶段 / Android 项目盘点（遵循 `android-source-inventory` skill）
> 目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu
> 说明：本文档只做事实盘点与初判，不写 Flutter 代码、不改 Android 代码、不执行迁移。无证据项标记“待确认”。

## 0. 项目概览

- 应用名：legado（阅读），开源书源/订阅源阅读器，支持文本、漫画、音频、视频。
- applicationId：`io.legado.app`（release/debug 后缀 `.release` / `.debug`）。
- 包名根：`io.legado.app`。
- minSdk 21 / targetSdk 36 / compileSdk 36 / Java 17 / Kotlin 2.3.10 / AGP 8.13.2。
- 源码规模：约 888 个 Kotlin 文件 + 88 个 Java 文件；3 个 Gradle 模块。
- 架构：MVVM + Repository + ViewModel + 协程/Flow + LiveEventBus；UI 以 View 体系 + ViewBinding 为主（无 Compose）。

## 1. Gradle 结构

| 项 | 值 | 源文件 |
|---|---|---|
| 项目名 | `legado` | settings.gradle |
| 模块 | `:app`、`:modules:book`、`:modules:rhino` | settings.gradle |
| 版本目录 | `gradle/libs.versions.toml`（统一管理依赖版本与插件别名） | gradle/libs.versions.toml |
| 插件（app） | android.application、kotlin.android、kotlin.parcelize、room、ksp、google-services | app/build.gradle |
| 插件（rhino/book） | android.library、kotlin.android | modules/*/build.gradle |
| buildSrc / convention plugins | 无 | — |
| productFlavors | 维度 `mode`，唯一 flavor `app`（占位 `APP_CHANNEL_VALUE=app`） | app/build.gradle |
| buildTypes | `release`（minify+shrinkResources，签名可选，applicationIdSuffix `.release`）、`debug`（`.debug`） | app/build.gradle |
| 签名 | 通过 `RELEASE_STORE_FILE` 等属性注入，V1–V4 全签名 | app/build.gradle |
| 版本号 | versionName=`3.<yy.MMddHH>`，versionCode=`10000+git提交数` | app/build.gradle |
| Cronet | 预置 `app/cronetlib/*.jar/.aar`，BuildConfig 注入版本号；运行期预下载 so（`Cronet.preDownload()`） | app/build.gradle、App.kt、help/http/Cronet.kt |
| 附加脚本 | `app/download.gradle`（`de.undercouch.download` 插件，用于下载 Cronet 等） | app/build.gradle |

### 模块职责

| 模块 | namespace | 职责 |
|---|---|---|
| `:app` | `io.legado.app` | 主应用：UI、数据、网络、规则引擎、服务、Web 服务、本地解析 |
| `:modules:book` | `me.ag2s` | 轻量书籍相关辅助（仅依赖 androidx.annotation） |
| `:modules:rhino` | `com.script` | JS 脚本引擎抽象层（javax.script 风格 API + Mozilla Rhino 1.8.1 实现），供书源规则执行 |

## 2. Android 入口与组件

### Application

- `io.legado.app.App`（`app/src/main/java/io/legado/app/App.kt`），`android:name=".App"`。
- onCreate 初始化顺序（异步 Coroutine）：日志→Cronet 预下载→通知渠道→LiveEventBus 配置→DefaultData.upVersion()→AppFreezeMonitor→DispatchersMonitor→`URL.setURLStreamHandlerFactory(ObsoleteUrlFactory)`→GMS TLS Provider（Android<Q）→Rhino 引擎注册（BookSource/RssSource/HttpTTS/规则类）→封面→清理过期缓存/搜索书/RuleBigData/BookHelp/Backup/ReadBookConfig→简繁转换预热→SourceHelp 排序→WebDav 同步阅读记录。
- attachBaseContext 包裹 `AppContextWrapper`。
- onConfigurationChanged 处理昼夜模式切换。
- 通知渠道：下载、朗读、Web 服务三渠道（Android O+）。

### 启动 Activity 与多图标

- 主入口 `WelcomeActivity`（exported，MAIN/LAUNCHER）。
- 7 个备选图标 Activity：`Launcher1`..`Launcher7`（默认 disabled，`<activity-alias>` 式多图标，由 `LauncherIconHelp` 启用切换）。
- 主界面 `MainActivity`（singleTask，configChanges 含 orientation/locale/uiMode）。

### 全部 Activity（42 个，源见 `ui/` 各子目录）

入口/外壳：WelcomeActivity、MainActivity、ConfigActivity。
阅读类：ReadBookActivity（文本）、ReadMangaActivity（漫画）、AudioPlayActivity（音频）、VideoPlayerActivity（视频）。
书籍管理：BookInfoActivity、BookInfoEditActivity、BookshelfManageActivity、TocActivity、SearchActivity、SearchContentActivity、CacheActivity、ExploreShowActivity、Bookmark/AllBookmarkActivity。
书源/规则：BookSourceActivity、BookSourceEditActivity、BookSourceDebugActivity、RssSourceActivity、RssSourceEditActivity、RssSourceDebugActivity、RuleSubActivity、ReplaceRuleActivity、ReplaceEditActivity、TxtTocRuleActivity、DictRuleActivity。
导入/远程：ImportBookActivity、RemoteBookActivity（+ BaseImportBookActivity）。
工具/其他：QrCodeActivity、CodeEditActivity、WebViewActivity、SourceLoginActivity、FileManageActivity、HandleFileActivity、AboutActivity、ReadRecordActivity、RssSortActivity、ReadRssActivity、RssFavoritesActivity。
关联/深链：OnLineImportActivity（深链 `legado://`、`yuedu://`）、FileAssociationActivity（文件关联 txt/json/epub/pdf/mobi/azw/azw3/zip/rar/7z）、VerificationCodeActivity、OpenUrlConfirmActivity、SharedReceiverActivity（PROCESS_TEXT/SEND 文字分享）。

### Fragment（25 个）

主要分布于各管理/列表页（书源管理、订阅源管理、书架、发现、配置各 Tab、阅读菜单等）。具体清单待 UI 阶段（android-ui-parity）逐一提取。标记：Fragment 全量清单“待确认”（需逐页提取）。

### Service（11 个，均前台服务）

| Service | foregroundServiceType | 职责 |
|---|---|---|
| CheckSourceService | dataSync | 书源校验 |
| CacheBookService | dataSync | 整本缓存下载 |
| ExportBookService | dataSync | 导出书籍 |
| WebService | dataSync | 内置 Web 服务（书源编辑/上传/调试） |
| WebTileService | dataSync | 快捷设置磁贴（QS Tile）切换 Web 服务 |
| TTSReadAloudService | mediaPlayback | 系统 TTS 朗读 |
| HttpReadAloudService | mediaPlayback | HTTP TTS 朗读（在线语音） |
| AudioPlayService | mediaPlayback | 有声书音频播放（ExoPlayer + MediaSession） |
| VideoPlayService | mediaPlayback | 视频播放（GSYVideoPlayer） |
| DownloadService | dataSync | 文件下载 |
| BaseReadAloudService | — | 朗读服务基类 |

### Receiver

- `MediaButtonReceiver`（exported，MEDIA_BUTTON，耳机线控/蓝牙按键）。
- `NetworkChangedListener`（网络变化）。
- `TimeBatteryReceiver`（时间/电量广播，朗读中定时）。
- `SharedReceiverActivity`（实为 Activity，承接文字分享）。

### Provider

- `ReaderProvider`（exported，authorities `${applicationId}.readerProvider`）：对外暴露书籍/书源/订阅源/替换规则的 ContentProvider API（供其他应用如“阅读”插件调用）。
- `androidx.core.content.FileProvider`（authorities `${applicationId}.fileProvider`，paths 见 `res/xml/file_paths.xml`）。

### Intent Filter / 深链 / 关联

- 深链：`legado://`、`yuedu://`（OnLineImportActivity）。
- 文件关联：txt/json/epub/pdf/mobi/azw/azw3/zip/rar/7z（FileAssociationActivity，按 mimeType 与 pathPattern 双匹配）。
- 文字分享：PROCESS_TEXT / SEND text/plain（SharedReceiverActivity）。
- `<queries>` 声明：VIEW（任意 scheme）、TTS_SERVICE、PROCESS_TEXT。

## 3. 页面与 UI

- UI 体系：纯 View 体系（XML layout + ViewBinding），**无 Jetpack Compose**。
- Activity 42 个 / Fragment 25 个（Fragment 清单“待确认”）。
- XML layout：216 个（`app/src/main/res/layout`）。
- 关键自定义控件目录：`ui/widget`（自定义 View 集合，含阅读翻页/排版控件等，清单待确认）。
- 阅读引擎：`ReadBookActivity` + 自定义翻页/排版 View（文本分页渲染、滚动/覆盖/仿真翻页等，待 UI 阶段细化）。
- 漫画阅读：`ReadMangaActivity`。
- 编辑器：`CodeEditActivity`（sora-editor，textmate 语法高亮，assets/textmate 主题/语言 JSON）。
- 视频播放：`VideoPlayerActivity`（GSYVideoPlayer + 弹幕 DanmakuFlameMaster）。
- 音频播放：`AudioPlayActivity` + `AudioPlayService`（media3 ExoPlayer + MediaSession）。
- WebView：`WebViewActivity`、`ReadRssActivity`（RSS 阅读）、`SourceLoginActivity`（书源登录）、`BackstageWebView`（后台 WebView 抓取/登录）。
- Markdown 渲染：markwon（RSS/说明文档等）。
- 二维码：`QrCodeActivity`（zxing-lite）。
- 颜色选择：colorpicker 库。

## 4. 资源

| 资源类型 | 数量/说明 | 路径 |
|---|---|---|
| drawable | 约 188 个文件 | res/drawable* |
| mipmap | 13 个（含多图标 launcher1..7） | res/mipmap* |
| values | arrays、array_values、attrs、colors、colors_material_design、dimens、ids、non_translat、strings、styles | res/values |
| font | 无 res/font；字体放 assets/font | — |
| animation/animator | “待确认”（数量未统计） | res/anim* |
| raw | silent_sound.mp3（静音占位，朗读/音频用） | res/raw |
| assets | 18PlusList、bg（背景图）、cronet.json、defaultData（内置书源/订阅源/TTS/字典/封面/主题/txt规则/键盘/直链上传 默认 JSON）、disclaimer、epub（导出 epub 模板）、font、LICENSE、privacyPolicy、storageHelp、textmate（编辑器语法）、updateLog、web（内置 Vue Web 控制台） | app/src/main/assets |
| xml | file_paths、network_security_config、各 pref_config_*（Preference XML）、pref_main、spen_remote_actions（三星 S Pen）、about | res/xml |

## 5. 架构

- 模式：MVVM（ViewModel + LiveData/Flow）+ Repository + UseCase（model 层 WebBook 等）。
- 异步：Kotlin 协程（kotlinx-coroutines 1.10.2），`Coroutine` 封装（help/coroutine），自定义 `DispatchersMonitor`、`AppFreezeMonitor`。
- 事件总线：LiveEventBus 1.8.14（`EventMessage`/`EventBus`）。
- DI：**无 Hilt/Dagger/Koin**，采用全局单例 + `appCtx`（splitties）+ `AppConfig` 静态访问。
- 状态：Flow/StateFlow + LiveEventBus + LiveData 混用。
- Preference：androidx.preference（XML 定义，`AppConfig`/`ReadBookConfig` 封装 SharedPreferences）。
- 主题：`lib/theme/ThemeStore` + `help/config/ThemeConfig`（昼夜模式、自定义主题、背景图）。

## 6. 数据层

### Room 数据库

- 数据库类：`AppDatabase`（`data/AppDatabase.kt`），schema 输出 `app/schemas`。
- 迁移：`DatabaseMigrations.kt`，约 34 个迁移函数（版本演进复杂，迁移逻辑需逐条对照）。
- 实体（27 个，`data/entities`）：Book、BookChapter、BookChapterReview、BookGroup、Bookmark、BookProgress、BookSource、BookSourcePart、BaseBook、Cache、Cookie、DictRule、HttpTTS、KeyboardAssist、ReadRecord、ReadRecordShow、ReplaceBook、ReplaceRule、RssArticle、BaseRssArticle、RssReadRecord、RssSource、BaseSource、RssStar、RuleSub、SearchBook、SearchKeyword、Server、TxtTocRule；规则子包 `entities/rule`（BookInfoRule、ContentRule、ExploreRule、SearchRule 等）。
- DAO（21 个，`data/dao`）：BookDao、BookChapterDao、BookGroupDao、BookmarkDao、BookSourceDao、CacheDao、CookieDao、DictRuleDao、HttpTTSDao、KeyboardAssistsDao、ReadRecordDao、ReplaceRuleDao、RssArticleDao、RssReadRecordDao、RssSourceDao、RssStarDao、RuleSubDao、SearchBookDao、SearchKeywordDao、ServerDao、TxtTocRuleDao。
- TypeConverters：实体内嵌（如 BookSource.Converters）。

### 本地存储 / KV

- SharedPreferences（`defaultSharedPreferences` + androidx.preference），键常量 `PreferKey`，封装于 `AppConfig` / `ReadBookConfig` / `ThemeStore`。
- 无 DataStore。
- 阅读配置：`ReadBookConfig`（排版、字体、间距、翻页、背景等，部分以 JSON 存 Preference）。

### 文件存储

- 书籍缓存/下载目录：受 `MANAGE_EXTERNAL_STORAGE` / `requestLegacyExternalStorage=true` 影响，使用外部存储；`BookHelp` 管理缓存目录与清理。
- `FileDoc`/`FileUtils` 抽象文件操作（含 SAF/DocumentFile，`androidx.documentfile`）。
- 备份：`Backup`/`Restore`（zip + AES 加密 `BackupAES`），可导出至 WebDav；`ImportOldData`。
- WebDav：`AppWebDav` + `lib/webdav`（自研 OkHttp 实现，非第三方库）。
- 字符集识别：`lib/icu4j`（移植自 ICU CharsetDetector）。

### 远程书籍

- `model/remote`：RemoteBook、RemoteBookManager、RemoteBookWebDav。
- 协议：**仅 WebDav**（自研 lib/webdav）。**未发现 FTP/SFTP/SMB**（待确认是否有计划支持）。

## 7. 网络层

- 客户端：OkHttp 5.3.2（`okHttpClient`，help/http/OkHttpUtils.kt）+ **Cronet**（Chromium 网络栈，预置 jar + 运行期下载 so，`lib/cronet/*`，`CronetInterceptor`/`CronetCoroutineInterceptor` 作为 OkHttp 拦截器接入）。
- 无 Retrofit（API 接口为手写，如 `api/CookieManagerInterface`）。
- 拦截器（help/http）：DecompressInterceptor（解压）、OkHttpExceptionInterceptor、OkhttpUncaughtExceptionHandler、CronetInterceptor；自定义 `AnalyzeUrl` 构造请求。
- Cookie：CookieManager/CookieStore + Room CookieDao（按域名持久化）。
- SSL/TLS：SSLHelper；GMS Conscrypt Provider（Android<Q 启用 TLS1.3）；`ObsoleteUrlFactory` 让 `java.net.URL` 走 OkHttp。
- 明文策略：`network_security_config.xml` 全局 `cleartextTrafficPermitted=true`，debug 额外信任 user 证书。
- 加密/签名：`help/crypto`、`JsEncodeUtils`、hutool-crypto（书源可用），供 JS 规则与请求加解密。
- 限流：`ConcurrentRateLimiter`（按书源 concurrentRate）。
- 书源驱动：`AnalyzeUrl`/`CustomUrl` 解析书源 URL 规则（方法/headers/charset/json/body/编码/重试等），`model/webBook` 执行搜索/详情/目录/正文/发现。

## 8. 规则引擎与 JS（核心）

### 选择器/解析（`model/analyzeRule`）

- `AnalyzeRule`：规则总入口，按 `@css/@xpath/@json/@regex` 等前缀分发。
- `AnalyzeByJSoup`（jsoup 1.16.2 + jsoupxpath 2.5.3）、`AnalyzeByXPath`、`AnalyzeByJSonPath`（json-path 2.10.0）、`AnalyzeByRegex`。
- `AnalyzeUrl`：URL/请求规则解析。
- `QueryTTF.java`：自定义字体反查（书源字体加密反制）。
- `RuleAnalyzer`/`RuleData`：规则token化与数据载体。

### WebBook 流程（`model/webBook`）

- WebBook（门面）、SearchModel（多源并发搜索）、BookList（搜索/发现列表）、BookInfo（详情）、BookChapterList（目录）、BookContent（正文，含分页/下一页链式）。

### 本地书籍解析（`model/localBook` + `lib/mobi`）

- 格式：TextFile（txt，含 txt 目录规则 `TxtTocRule`）、EpubFile（epub，libarchive 解压）、PdfFile（pdf 渲染）、UmdFile、MobiFile（+ lib/mobi：KF8/KF6/PDB，自研 mobi 解析）。
- 入口 `LocalBook`。

### RSS（`model/rss`）

- Rss、RssParserByRule（按订阅源规则解析）、RssParserDefault（标准 RSS/Atom）。

### JS 引擎（`modules:rhino`）

- 基于 Mozilla Rhino 1.8.1，封装为 javax.script 风格 `ScriptEngine`（`com.script.*`）。
- `RhinoWrapFactory` 注册 Java 对象桥（BookSource/RssSource/HttpTTS 桥为 `NativeBaseSource`，规则类只读）。
- `help/JsExtensions`：暴露给 JS 的扩展方法（请求、加解密、cookie、base64、html 解析、文件、缓存、源操作等）——书源 JS 可调用大量宿主能力。
- `help/rhino/NativeBaseSource`：JS 侧的 Source 对象实现。
- 协程桥：JS 可调 suspend/协程上下文（`setCoroutineContext`）。

### 内置 Web 服务（`web/`）

- `HttpServer`（NanoHTTPD 2.3.1）+ `WebSocketServer`（nanohttpd-websocket）：本地 HTTP/WebSocket 服务，提供 Web 控制台（assets/web，Vue）用于书源/订阅源编辑、上传书籍、书源调试（BookSourceDebugWebSocket、RssSourceDebugWebSocket、BookSearchWebSocket）。
- 由 `WebService`（前台服务）承载。

## 9. 平台能力清单（详见 platform_capability_inventory.md）

- 权限：INTERNET、WAKE_LOCK、READ_PHONE_STATE、ACCESS_NETWORK_STATE/WIFI_STATE、FOREGROUND_SERVICE(+mediaPlayback/dataSync)、REQUEST_IGNORE_BATTERY_OPTIMIZATIONS、DOWNLOAD_WITHOUT_NOTIFICATION、MODIFY_AUDIO_SETTINGS、POST_NOTIFICATIONS、REQUEST_INSTALL_PACKAGES、MANAGE_EXTERNAL_STORAGE、READ/WRITE_EXTERNAL_STORAGE、SYSTEM_ALERT_WINDOW。
- 通知：3 渠道（下载/朗读/Web），前台服务通知。
- TTS：系统 `TextToSpeech`（TTSReadAloudService）+ HTTP TTS（HttpReadAloudService，在线语音）。
- 媒体：media3 ExoPlayer（音频）、GSYVideoPlayer+media3 exo2（视频）、DanmakuFlameMaster（弹幕）、LyricViewX（椒盐歌词）、androidx.media（MediaSession/音频焦点）。
- WebView：androidx.webkit + BackstageWebView（登录/抓取/调试）。
- 二维码：zxing-lite（QrCodeActivity）。
- 文件选择/SAF：androidx.documentfile + 自定义 FileManage/HandleFile。
- 崩溃：自研 `CrashHandler`（写文件 + Toast），无 Crashlytics。
- 埋点/性能：Firebase Analytics + Performance（google-services 插件）。
- 更新：自研 `AppUpdate`（GitHub/Gitee release 检查）。
- 图像：Glide 5（+ SVG/AVIF/okhttp/recyclerview/compose 集成）、renderscript-intrinsics-replacement-toolkit（模糊）、PaintPool。
- 简繁转换：quick-chinese-transfer（ChineseUtils）。
- 压缩：libarchive（epub/zip 解压）。
- Markdown：markwon（core/tables/html/image-glide）。
- 编辑器：sora-editor（code/textmate）。
- 三星 S Pen：spen_remote_actions（ReadBookActivity/ReadMangaActivity）。
- 多图标：LauncherIconHelp（activity-alias 启用/禁用）。
- 阿里云盘：`lib/aliyun/ALiYun.kt`（直链上传/下载，待确认完整能力）。

## 10. 第三方 SDK / 依赖（关键）

| 依赖 | 用途 | 全平台关切 |
|---|---|---|
| OkHttp 5.3.2 | HTTP | Dart 有 dio/http，可平台无关替代 |
| Cronet（Chromium） | 高性能网络 | 仅 Android 预编译 so；桌面/iOS 需评估替代 |
| Mozilla Rhino 1.8.1 | JS 书源引擎 | 纯 Java，Dart 无直接等价；最大风险 |
| jsoup / JsoupXpath / json-path | HTML/JSON 解析 | Dart 有 html/parser 库，需逐 API 对照 |
| Room | 数据库 | Dart: drift/sqflite/isar |
| NanoHTTPD | 内置 Web 服务 | Dart: shelf；需重写 WebSocket |
| media3 / GSYVideoPlayer / Danmaku | 音视频/弹幕 | 桌面端音视频 plugin 兼容性风险高 |
| Glide | 图像加载 | Flutter: 自带 Image + cached_network_image |
| libarchive | 压缩 | Dart: archive 包 |
| sora-editor | 代码编辑 | 无 Flutter 等价，需自研或 CodeView 类 |
| zxing-lite | 二维码 | Flutter: mobile_scanner 等需查桌面支持 |
| Firebase | 埋点/性能 | iOS/Android only；桌面不可用 |
| hutool-crypto | 加解密 | Dart: pointycastle/crypto |
| quick-chinese-transfer | 简繁 | Dart: 需移植词典 |
| icu4j（移植） | 字符集识别 | Dart: 需移植或 charset_detector |
| splitties | Android 工具 | Android-only，需替换 |
| LiveEventBus | 事件总线 | Dart: 任选状态管理 |

## 11. 不确定 / 待确认项汇总

- Fragment 全量清单（25 个，未逐一列出路径）。
- `ui/widget` 自定义控件全集（阅读排版/翻页引擎细节）。
- res/anim 动画资源数量与用途。
- 远程书籍是否计划支持 FTP/SFTP/SMB（当前仅 WebDav）。
- `lib/aliyun/ALiYun.kt` 完整能力与鉴权方式。
- Cronet 在 release 包的具体打包方式与 so 体积。
- 部分 Service 内部行为细节（后台执行边界、保活策略）。
- 书源 JS 扩展（JsExtensions）完整方法清单（影响 JS 兼容性）。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。以下 Android 页面/模块/组件标记为 **不迁移（out of scope）**，仅保留索引，不进入 Flutter 迁移范围。原项目代码不删除。

## Out of scope（不迁移）
- 页面：ReadMangaActivity、AudioPlayActivity、VideoPlayerActivity。
- 模块/引擎：manga_engine（model/localBook 漫画部分、ui/book/manga/*）、audio service（service/AudioPlayService、help/exoplayer/*）、video service（service/VideoPlayService、ui/video/*、help/gsyVideo/*）、TtsService（service/TTSReadAloudService、service/HttpReadAloudService、service/BaseReadAloudService、help/TTS.kt）、MediaSessionService（仅服务音视频/TTS，不迁移）。
- 组件：DanmakuWidget/弹幕（help/gsyVideo/DanmakuAdapter、BiliDanmukuParser）、LyricView/歌词（LyricViewX）。
- 数据实体（纯专用）：HttpTTS（纯 HTTP TTS）——表保留兼容但不暴露 UI。
- 第三方 SDK（不再需要）：media3/GSYVideoPlayer/DanmakuFlameMaster/LyricViewX/media3-exoplayer。
- 与 TTS/音视频强绑定的 Service/Receiver/通知/快捷入口：TTSReadAloudService、HttpReadAloudService、AudioPlayService、VideoPlayService、WebTileService（QS 磁贴仅 Web 服务可保留入口）。

## 共享部分保留，功能入口不迁移
- `model/localBook/LocalBook.kt`：txt/epub/pdf/mobi/azw3/umd 文本解析保留；漫画分支不迁移。
- `data/entities/Book.ReadConfig`：ttsEngine/openCredits/closeCredits/splitLongChapter 字段保留兼容（旧数据），UI 不暴露。
- `help/JsExtensions.kt`：102 方法中 `openVideoPlayer`（视频）out-of-scope；其余（网络/文件/加解密/编码/cookie/WebView登录/简繁/时间/规则调试）保留。`t2s/s2t` 是简繁转换（quick-chinese-transfer），**非 TTS，保留**。
- `help/book/ContentHelp/ContentProcessor`：正文处理共享保留。
- 阅读高亮：朗读高亮（TTS 联动）out-of-scope；选区/书签/搜索定位高亮保留。

## 仍保留（核心链路）
书架(MainActivity/BooksFragment)、书源管理/编辑(BookSource/Edit)、搜索(SearchActivity)、详情(BookInfoActivity)、目录(TocActivity)、正文获取(WebBook/BookContent)、文本阅读(ReadBookActivity/reader_engine)、阅读设置、本地文本导入(ImportBookActivity)、备份恢复(Backup/Restore)、WebView 登录/调试(SourceLogin/BackstageWebView)、Web 服务(WebService/shelf)。
