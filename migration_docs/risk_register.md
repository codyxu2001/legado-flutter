# 风险登记表 — Android 到 Flutter 全平台迁移

> 阶段：第一阶段（android-source-inventory）
> 评级：极高 / 高 / 中 / 低。所有项来源为实际源码勘察；无证据项标“待确认”。

## 极高风险

### R1. JS 书源引擎（Mozilla Rhino）迁移
- 描述：书源/订阅源/HttpTTS 的核心逻辑用 JavaScript 编写，由 Mozilla Rhino（JVM）执行。`help/JsExtensions.kt` 向 JS 暴露大量宿主 API（HTTP 请求、加解密、cookie、html/json/regex 解析、源操作、文件、缓存、base64、时间、编码转换等），`RhinoWrapFactory` 把 Java 对象桥为 JS 对象，`NativeBaseSource` 提供源上下文，且支持协程桥。
- 影响：迁移后若 JS 执行行为或 JsExtensions API 不一比一对齐，**全部现有书源 JS 规则失效**，这是 legado 的核心资产。
- 五平台：Rhino 纯 Java 仅 JVM；Dart 侧需选 JS 运行时（flutter_js/QuickJS、JavaScriptCore、V8），各平台运行时行为差异大。
- 缓解：在第五阶段（flutter-platform-bridge）专项设计 JS 引擎桥，逐方法对齐 JsExtensions；建立 JS 规则兼容性测试集。
- 状态：待确认（JsExtensions 完整方法清单、RhinoWrapFactory 语义细节需进一步提取）。E2 已接入 flutter_js 0.8.7 + FlutterJsScriptEngine + capability 探测 + factory auto/mock 回退；**Linux runtime 已真实加载并执行 JS**（通过 LIBQUICKJSC_TEST_PATH 指向 flutter_js 0.8.7 预编译 libquickjs_c_bridge_plugin.so，QuickJsRuntime2 创建成功，eval 1+1=2 / 字符串拼接 / JSON parse/stringify / function call / throw/error 全部真实通过，881 passed 2 skipped）；Android/iOS/macOS/Windows 待对应平台环境验证；`flutter build linux --debug` 仍受 tray_manager 缺 ayatana-appindicator3-dev 系统依赖影响（与 flutter_js 无关）。

### R2. Cronet 网络栈
- 描述：使用 Chromium Cronet（预编译 so，Android 专有打包）作为 OkHttp 拦截器，提供 HTTP/2、QUIC、TLS 行为。
- 影响：桌面（Windows/macOS/Linux）无官方 Cronet；部分书源可能依赖其 TLS 指纹/QUIC 行为才能访问。
- 五平台：Android ✅；iOS ⚠️；Windows/macOS/Linux ❌。
- 缓解：评估书源是否真正依赖 Cronet 特性；若否，整体退化为 dio（HTTP/2 由各平台原生提供）；若是，桌面需 TLS 指纹模拟或保留差异。写入 known_differences。
- 状态：待确认（书源对 Cronet 的实际依赖度）。
- D2 记录：dio 拦截器链（Decompress/Exception/Log/Retry/Header）已就绪，退化方案（全平台 dio）基础能力已具备；Cronet 依赖度仍待 F 阶段书源实测确认。
- D4 记录：dio 的 TLS/proxy/cleartext/ATS 平台兼容抽象已就绪（IOHttpClientAdapter + badCertificateCallback + findProxy + Android network_security_config + iOS ATS）。全平台退化方案基础能力完整；Cronet 依赖度仍待 F 阶段书源实测确认。

### R3. Room 34 条数据库迁移
- 描述：AppDatabase 含 27 实体、21 DAO、约 34 条迁移函数、TypeConverters、嵌套规则实体。
- 影响：迁移逻辑错一条即导致老用户数据丢失/崩溃；TypeConverters（JSON/枚举/嵌套）语义需重建。
- 五平台：drift + sqflite_common_ffi 全平台可，但迁移逻辑移植量大。
- 缓解：以 app/schemas JSON 为校验基线；逐条移植迁移；建立数据库升级集成测试。
- 状态：待确认（每条迁移细节需逐个核对）。

### R4. 桌面端音视频与 MediaSession
- 描述：音频用 media3 ExoPlayer + MediaSession + 音频焦点 + WIFI 锁 + 前台服务；视频用 GSYVideoPlayer + 弹幕 + 悬浮播放器。
- 影响：just_audio/audioplers/video_player 桌面支持成熟度不一；锁屏/系统媒体控制（MPRIS/SMTC/NowPlaying）、悬浮窗（iOS 受限）需各平台 bridge。
- 五平台：移动 ✅；桌面 ⚠️。
- 缓解：视频统一用 media_kit（libmpv，桌面支持好）；音频用 just_audio + audio_service + 平台 MediaSession bridge；悬浮播放器移动端 PiP、桌面多窗口。
- 状态：待确认（各 plugin 桌面实测）。

### R5. WebView 桌面端
- 描述：WebView 用于 RSS 阅读、书源登录、BackstageWebView（无头抓取/验证码/登录）、SourceLoginActivity。
- 影响：webview_flutter 桌面 backend 不成熟；无头 WebView 抓取在桌面需 WebView2/WKWebKit/WebKitGTK 自研。
- 五平台：移动 ✅；桌面 ⚠️。
- 缓解：移动端 webview_flutter；桌面端 platform view 自研（WebView2/WKWebView/WebKitGTK）+ JS 桥/cookie/请求拦截 bridge。
- 状态：待确认。

## 高风险

### R6. 前台服务 / 后台执行 / 保活
- 描述：10 个前台 Service（缓存/导出/校验/Web/朗读/音频/视频/下载），依赖 Android 前台服务类型、电池白名单、WIFI 锁。
- 影响：iOS 后台受限严重；桌面无前台服务概念（常驻进程+托盘）。朗读/缓存/下载在后台被杀风险。
- 五平台：差异极大。
- 缓解：抽象 BackgroundService；移动端用后台任务 plugin + 通知；桌面用托盘常驻进程。写入 known_differences。
- 状态：待确认（各 Service 内部行为与保活策略）。

### R7. 文件存储路径模型差异
- 描述：Android 用 MANAGE_EXTERNAL_STORAGE / SAF / DocumentFile / requestLegacyExternalStorage；书籍缓存、下载、导出、备份目录均依赖外部存储。
- 影响：iOS 沙盒、macOS Application Support、Windows AppData、Linux XDG 路径模型完全不同；SAF/DocumentFile 桌面无对应。
- 五平台：路径与权限差异大。
- 缓解：抽象 FileService；各平台路径策略；权限流程平台化。
- 状态：待确认（具体目录与清理逻辑）。

### R8. ContentProvider 对外 API
- 描述：ReaderProvider（exported）暴露书籍/书源/订阅源/替换规则 API 供其他应用调用。
- 影响：桌面无 ContentProvider 等价；跨应用 IPC 需重新设计。
- 五平台：仅 Android 原生模型。
- 缓解：抽象 ProviderApiService；Android 保留 ContentProvider，其他平台 URL scheme/DBus/协议。写入 known_differences。
- 状态：待确认（对外 API 调用方有哪些）。

### R9. Firebase 埋点/性能
- 描述：Firebase Analytics + Performance（google-services）。
- 影响：官方不支持 Windows/macOS/Linux。
- 五平台：仅 Android/iOS。
- 缓解：抽象 AnalyticsService；移动 Firebase，桌面自研/Sentry/Matomo。写入 known_differences。
- 状态：待确认（埋点事件清单与上报字段）。

### R10. 本地书籍格式解析（mobi/azw3/pdf）
- 描述：mobi/azw3 用自研 lib/mobi（KF8/KF6/PDB）；pdf 用 Android PdfRenderer。
- 影响：mobi 解析需 Java→Dart 移植；pdf 渲染桌面需 pdfium plugin。
- 五平台：pdf 桌面需 plugin。
- 缓解：mobi 移植；pdf 用 pdfrx/pdf_render（pdfium 桌面支持）。
- 状态：待确认（lib/mobi 解析完整性与边界）。

### R11. 自定义阅读排版/翻页引擎
- 描述：文本阅读的自研排版（中文断行/避头尾/标点压缩/分页）+ 翻页动画（仿真/覆盖/滑动）+ PaintPool。
- 影响：工作量大，需 Dart Canvas 自研；字体度量/分页一致性影响阅读体验。
- 五平台：纯 Dart 可，但工作量大。
- 缓解：作为独立大模块专项设计；建立排版回归测试。
- 状态：待确认（ui/widget 控件全集与翻页参数）。

## 中风险

### R12. HTML/XPath/JsonPath/Regex 解析对齐
- 描述：jsoup CSS、JsoupXpath 方言、json-path、Java Pattern 正则。
- 影响：部分书源规则依赖方言特性，Dart 库可能不兼容。
- 缓解：html+csslib+json_path 包 + 不兼容项走 JS 引擎兜底。
- 状态：D8 JSoupParser 已实现（html package），CSS selector 子集正常；JSoup 扩展 selector 方言差异见 [D65]；规则拆分简化见 [D64]，F1 修复。D9 XPathParser 已实现（xpath_selector_html_parser），`[@attr]`/`[@attr!=""]` 谓词不支持待 JS 兜底。D10 JsonPathParser 已实现（json_path 包），readValues 统一返回扁平迭代器（见 [D66]）。D11 RegexParser 已实现（Dart RegExp），编译失败抛 ParserException 走 JS 兜底。

### R13. 加解密 API 对齐（hutool-crypto）
- 描述：JS 书源通过 JsExtensions 调 hutool-crypto 加解密。
- 影响：算法/签名一比一对齐，否则加密书源失效。
- 缓解：pointycastle/encrypt 封装同名 API。
- 状态：待确认（JsExtensions 暴露的加解密方法全集）。

### R14. 代码编辑器（sora-editor）
- 描述：书源/规则编辑用 sora-editor（textmate 高亮/补全/折叠）。
- 影响：Flutter 无等价编辑器。
- 缓解：re_editor + 自研 textmate 主题加载；或降级为简化高亮。
- 状态：待确认（编辑功能实际使用范围）。

### R15. 二维码桌面端
- 描述：zxing-lite 扫码 + 生成。
- 影响：桌面摄像头扫码 plugin 支持不全。
- 缓解：mobile_scanner（查桌面）；生成用 qr_flutter；桌面可降级文件导入。
- 状态：待确认。

### R16. AVIF 解码
- 描述：Glide + AVIF 集成。
- 影响：AVIF 桌面解码支持待确认。
- 缓解：评估 avif 平台支持；不支持则标记 known_differences。
- 状态：待确认。

### R17. 简繁转换与字符集识别移植
- 描述：quick-chinese-transfer（词典 + fixT2sDict）、icu4j 移植（CharsetDetector）。
- 影响：词典/识别逻辑需移植。
- 缓解：移植词典与算法到 Dart。
- 状态：待确认（词典数据量与修正表）。

### R18. 多图标 / QS 磁贴 / S Pen 等平台增强
- 描述：LauncherIconHelp、WebTileService、spen_remote_actions。
- 影响：仅特定平台支持，桌面/iOS 无等价。
- 缓解：平台 bridge；不支持平台标记 known_differences（非核心）。
- 状态：待确认。

### R19. 悬浮播放器（SYSTEM_ALERT_WINDOW）
- 描述：FloatingPlayer 悬浮视频。
- 影响：iOS 受限；桌面需置顶窗口。
- 缓解：移动 PiP；桌面 desktop_multi_window 置顶。
- 状态：待确认。

### R20. 自更新机制
- 描述：AppUpdate（GitHub/Gitee）+ REQUEST_INSTALL_PACKAGES。
- 影响：iOS 不可自更新；桌面自更新方案各异。
- 缓解：平台化更新方案；iOS 走 App Store。
- 状态：待确认。

## 低风险

### R21. 事件总线 / DI / 协程
- LiveEventBus→Stream/状态管理；全局单例→get_it/riverpod；协程→Future/Stream。五平台纯 Dart。
### R22. Markdown / 颜色选择 / 模糊 / 静音
- flutter_markdown、自建 colorpicker、ImageFilter.blur、asset。五平台纯 Dart。
### R23. 内置 Web 服务
- NanoHTTPD→shelf + web_socket_channel；Vue 前端复用。五平台纯 Dart。
### R24. WebDav / 阿里云盘
- 自研 HTTP 客户端重写。五平台纯 Dart。
### R25. 崩溃收集
- 自研 CrashHandler→Flutter onError + 写文件。五平台纯 Dart。

### R-D10-1. json_path 包桌面兼容性
- 描述：D10 引入 `json_path: ^0.7.4` 纯 Dart 包，理论五平台支持，但未在 Windows/macOS/Linux 实测。
- 影响：若桌面平台有不兼容，JsonPath 解析会失败。
- 五平台：A ✅ / i ✅ / W 🧪 / m 🧪 / L 🧪
- 缓解：json_path 是纯 Dart 包（无 FFI/平台依赖），五平台应一致。如发现问题，替换为其他纯 Dart JSONPath 实现或自研。
- 状态：待 J 阶段实测确认。
- D10 记录：已在本 worktree 的 Linux 环境下 `flutter test` 通过（443/443），Linux 兼容性已验证。

## 待确认项汇总（需后续阶段补证）

- JsExtensions 完整方法清单与 JS 桥语义。
- RhinoWrapFactory / NativeBaseSource 协程桥细节。
- Fragment 全量清单（25 个路径）。
- ui/widget 自定义控件全集（阅读排版/翻页引擎参数）。
- 34 条 Room 迁移逐条逻辑。
- res/anim 动画资源。
- 远程书籍是否计划 FTP/SFTP/SMB（现仅 WebDav）。
- lib/aliyun 完整能力与鉴权。
- 各 Service 后台执行/保活策略细节。
- 书源对 Cronet 的实际依赖度。
- 桌面端 plugin（audio/video/webview/qr/avif/pdf）实测支持情况（留待第二/五阶段验证）。

---

# 范围变更 v2 风险重评（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减：移除漫画/音频/视频/TTS/弹幕/歌词。下方为风险重评。历史风险保留，仅标注关闭/降级。

## 关闭/降级的风险（Closed by scope reduction）
| 风险 | 原评级 | 新状态 | 原因 |
|---|---|---|---|
| R4 桌面音视频与 MediaSession | 极高 | **Closed** | 音视频不迁移 |
| R5 WebView 桌面 | 极高 | **降级为高** | 仅书源登录/调试场景需要，非全功能 |
| D11/D12/D15/D27/D28/D31(朗读部分) 对应风险 | 高 | Closed | 漫画/音视频/TTS 不迁移 |
| 漫画缓存/预加载、音视频缓存、独立朗读后台 | — | Closed | 不迁移 |

## 新 P0 高风险（聚焦新范围）
1. **R1 JS 书源引擎（Rhino→flutter_js/原生桥）+ JsExtensions 102 方法**——最高优先。新范围只保留找书/解析/网络/文件/加解密/编码/日志/规则调试/WebView登录相关宿主方法；`openVideoPlayer` 标记 out-of-scope。
2. **reader_engine 自绘文本阅读器**——最高工作量。仅文本阅读：排版/分页/翻页/滚动/章节/进度/亮度/字体/字号/行距/段距/背景/夜间/选区/书签/搜索定位高亮/桌面键鼠/窗口缩放重排。**TTS 联动与朗读高亮移除**；选区/书签/搜索定位高亮保留。
3. **R3 Room v89 / drift migration / LegacyDbImporter**——27 实体/21 DAO/~34 迁移。HttpTTS（纯 TTS）表保留兼容但不暴露 UI；Book.ReadConfig 的 ttsEngine/openCredits/closeCredits/splitLongChapter 字段保留兼容不暴露 UI。LegacyDbImporter：导入旧库时跳过/忽略纯漫画/音视频数据（按表过滤），HttpTTS 表可选只读兼容，避免迁移失败。
   - C1 记录：本批只建立 drift skeleton，Flutter 新库 schemaVersion=1，未迁移 Room v89 表结构，未读取旧 Android 数据库，未实现 LegacyDbImporter。R3 风险仍保留给后续 C7/C8/C9 或计划指定批次。
   - C2 记录：已新增文本阅读主链路核心表，Flutter 新库 schemaVersion=2；仍未迁移 Room v89 全量表，未读取旧 Android 数据库，未实现 LegacyDbImporter。原 Android 位标记分组、正文文件缓存、章节表名差异已在 `database_schema.md` 记录，R3 风险继续保留给后续 C 批次。
   - C6 记录：已实现 typed TypeConverter（规则子实体 freezed 模型 + BookSourceType 枚举 + ReadConfig），JSON 行为对齐 Gson（`include_if_null: false`），旧 `"null"` 字符串安全降级。仍未迁移 Room v89 迁移链，未实现 LegacyDbImporter。R3 风险继续保留给 C7-C9。
4. **WebView / BackstageWebView（仅书源登录/调试）**——flutter_inappwebview 桌面 headless 待实测。
5. **FileService / PathService**——SAF/sandbox/AppData/XDG + legacyDbPath。
6. **BackgroundTaskService（仅下载/缓存/Web 服务/导入导出）**——非音视频/TTS 任务。
7. **Web 服务 / ExternalApi**——书源编辑/调试/导入导出。
8. **书源编辑器 / 代码编辑器**——sora→re_editor + textmate。
9. **网络兼容性**——cookie/proxy/TLS/cleartext/ATS + AnalyzeUrl + crypto 对齐。
   - D6 记录：AnalyzeUrl 抽象 + 基础解析模型已就绪（method/header/body/charset/retry/webView 等）；E5 review 已接入真实 QuickJS evaluator；getSubDomain 简化差异单独保留；UTF-8、ISO-8859-1、GBK、GB18030、Big5 的请求编码和响应解码已真实验证。ConcurrentRateLimiter 已就绪。

## 仍有效风险（保留）
R2 Cronet（待确认书源依赖度，默认退化 dio）、R6 前台服务/保活（仅下载/缓存/Web）、R7 文件路径、R8 ContentProvider、R9 Firebase 桌面、R10 本地书格式(txt/epub/pdf/mobi/azw3)、R11 阅读排版(=reader_engine)、R12-R20 中网络/解析/加解密/编辑器/二维码/AVIF封面/简繁/字符集/平台增强/悬浮(移除)/自更新/R21-R25。

---

## C4 DAO batch 1 风险更新（2026-07-10）

### R3 Room v89 / drift migration
- 当前状态：C4 实现 15 个核心 DAO（C1 AppMetadataDao + C4 15 个），覆盖文本阅读主链路全部表的 CRUD/watch/scope。
- 未触及：Room v89 全量表结构迁移（C7）、schema diff/migration test（C8）、LegacyDbImporter（C9）、旧 Android 数据库读取。
- 新增子风险 R3.4：C4 与 C6（TypeConverter）并行开发时，C6 若修改 `database_type_converters.dart`，会导致 C4 的 generated 文件（`app_database.g.dart`）需要重新生成。合并 C4+C6 时必须重新运行 `dart run build_runner build`，否则 generated 文件与 type converters 不一致。
- 缓解：合并 C4/C6 后立即运行 build_runner；CI 中加入 build_runner 一致性检查。

### 新增子风险 R26. drift API 使用约定（低）
- 描述：C4 实现中确认 drift 有若干 API 使用约定（见 known_differences D48-D51）：数据类复数转单数命名、`insertOnConflictUpdate` 不支持非主键 UNIQUE、`BoolIntConverter` where 需用 int 字面量、DAO `delete` 方法名冲突。
- 影响：后续 C5 DAO batch 2、Repository 层、UI 层开发者需遵循这些约定，否则会重复踩坑。
- 缓解：已在 `docs/database.md` 和 `known_differences.md` 记录；C5 实现时复核。
- 状态：已确认（C4 实现）。

## D3 cookie 持久化风险更新（2026-07-10）

### R27. eTLD+1 域名提取近似（低）
- 描述：D3 `getSubDomain` 用 ~30 条常见两段 TLD 后缀表做 eTLD+1 近似，非完整 PublicSuffixDatabase（见 known_differences D57）。
- 影响：极少数非常见 ccTLD 二级域 cookie 域名归类可能与 Android 不一致；不影响主链路读写。
- 缓解：如需完整对齐，后续引入 `public_suffix` 包；当前覆盖主链路常见书源域名。
- 状态：已确认（D3 实现）。

### R28. cookie 未用 dio_cookie_jar，自定义实现（低）
- 描述：D3 未引入 `dio_cookie_jar`，改用自定义 `CookieInterceptor` + `CookieStore` 对齐 Android 按域名存合并字符串模型（见 known_differences D58）。
- 影响：H5 WebView cookie 双向同步时，需在 D3 CookieStore 与 WebView cookie 之间适配；标准 CookieJar 语义（path 隔离/SameSite）暂不支持（见 D59）。
- 缓解：H5 实现时评估是否引入 `dio_cookie_jar` 适配层；当前 D3 CookieStore 提供 getCookie/setCookie/removeCookie API 供 E5/H5 调用。
- 状态：已确认（D3 实现）。

### R29. JsExtensions 方法覆盖完整性（E3 catalog）
- 描述：E3 catalog 覆盖 94 唯一方法（67 JsExtensions + 27 JsEncodeUtils），但 Android 侧可能存在 JsExtensions/JsEncodeUtils 之外的 @JavascriptInterface 方法（如 NativeBaseSource / SourceVerificationHelp 中的桥接方法）未被 catalog 收录。
- 影响：E4-E7 实现时可能发现遗漏方法，需补 catalog。
- 五平台：五平台
- 缓解：E4 开始实现前，重新 grep `@JavascriptInterface` 全量核对。
- 状态：待确认（E4 开始前复核）。

### R30. JsExtensions createSign 需 D5 扩展
- 描述：Android `JsEncodeUtils.createSign(algorithm)` 创建签名器，D5 CryptoService 当前未实现 Sign 抽象。catalog 标记 `inScope` + `E6` + 依赖 D5，但 D5 需补 Sign。
- 影响：E6 实现 createSign 时 D5 需扩展 Sign 抽象。
- 五平台：五平台
- 缓解：E6 开始前在 D5 补 Sign 抽象，或 E6 中直接实现。
- 状态：待确认（E6 开始前确认 D5 Sign）。

### R31. JsExtensions WebView 方法依赖 H5 桌面成熟度
- 描述：E3 将 webView/webViewGetSource/webViewGetOverrideUrl/startBrowser/startBrowserAwait/getVerificationCode 6 方法标记 `requiresWebView` + `E7`，依赖 H5 flutter_inappwebview 桌面桥。H5 桌面 WebView 成熟度待实测（plugin_compatibility_matrix.md 标 🧪）。
- 影响：E7 实现时若 H5 桌面 WebView 不支持，需自研 PlatformView fallback。
- 五平台：桌面风险高
- 缓解：H5 阶段优先验证桌面 WebView，fallback 自研 PV。
- 状态：待确认（H5 实测后更新）。

### R37. AnalyzeRule Android 方言兼容性（F1/F1-fix）
- 描述：F1 AnalyzeRule 规则预处理与原 Android 存在差异（见 known_differences.md [D84]）。F1-fix 已修复关键 4 项（{{...}} 内嵌 JS 异步执行、@put value 求值、{{@css:...}} 内嵌规则递归求值、getStringList Regex 模式语义），剩余 9 项保留。
- 影响（F1-fix 后）：含 {{...}} 内嵌 JS 和 @put 动态值的书源规则现已可正确解析；剩余差异（嵌套 {{...}}、嵌套 @put JSON 转义、$N + ## 切分顺序、HTML4 实体、规则缓存、redirectUrl）影响范围较窄，需真实书源验证。
- 五平台：五平台一致（Dart 实现）。
- 缓解：F2-F8 WebBook 实现时验证真实书源规则兼容性；F8 调试链路提供规则执行诊断；嵌套 {{...}} 需重构 regex 为 balanced matcher（若真实书源需要）。
- 状态：部分缓解（F1-fix 修复 4/13 项；剩余 9 项需 F2-F8 + E4-E7 持续验证）。

### R32. LegacyDbImporter bookmarks bookUrl lookup 依赖 books 先导入（C9）
- 描述：C9 bookmarks 特殊转换按 `(bookName, bookAuthor)` 在已导入的 `books` 表中查找 `book_url`。这依赖 books 表在 bookmarks 之前导入（由 `legacyRoomSchema` 顺序保证：books 是第 1 张表，bookmarks 是第 10 张表）。若未来调整 schema 顺序或并行导入，bookmarks 可能找不到匹配书籍。
- 影响：若 books 导入失败或顺序错误，所有 bookmarks 都会被跳过（记录 field loss）。
- 五平台：五平台（仅数据导入逻辑）
- 缓解：schema 顺序硬编码为 books 在 bookmarks 之前；C9 测试覆盖了 bookmarks 在 books 之后导入的场景。
- 状态：已确认（C9 实现，低风险）。

### R33. LegacyDbImporter 未在真实用户数据库上验证（C9）
- 描述：C9 使用临时 SQLite fixture 测试，未在真实用户 Room v89 数据库上验证。真实数据库可能存在 fixture 未覆盖的数据变体（如 NULL 值、异常类型、部分缺失列）。C9-fix 保留了此风险，并增加了非破坏性导入策略的测试覆盖（10 个新测试）。
- 影响：真实导入时可能遇到 fixture 未覆盖的类型转换错误。
- 五平台：五平台
- 缓解：C9 的 `_coerceInt` 辅助函数处理了 int/String/num 类型转换；C9-fix 的 COALESCE 策略确保 legacy null 不覆盖目标库已有值；J7 阶段可用真实数据库（如有）补充集成测试。WAL sidecar 和损坏数据库场景留到 J7。
- 状态：待确认（J7 阶段补充真实数据库测试）。

### R34. LegacyDbImporter replace_rules 内容指纹幂等性边缘字段（C9-fix2）
- 描述：C9-fix2 为 `replace_rules` 实现了内容指纹预检查幂等性，覆盖所有 legacy-mapped 业务字段（name, group, pattern, replacement, scope, exclude_scope, scope_title, scope_content, enabled, is_regex, timeout_millisecond, sort_order）。如果未来 drift schema 为 replace_rules 新增字段且该字段未纳入指纹，重复导入可能因新字段值不同而误判为不同规则。
- 影响：仅当 replace_rules schema 扩展且指纹未同步更新时可能发生。当前 12 个业务字段已全部覆盖。
- 五平台：五平台（仅导入逻辑）
- 缓解：C9-fix2 测试覆盖了 3 次导入幂等性、相同规则跳过、不同规则分别导入、已有规则不被覆盖。如未来扩展 replace_rules schema，需同步更新 `_importReplaceRules` 中的指纹列。
- 状态：已确认（C9-fix2 实现，低风险，R34 原"不幂等"风险已消除）。

### R35. LegacyDbImporter book_group_members 位掩码语义依赖（C9-fix3）
- 描述：C9-fix3 从 legacy `Book.group` 位掩码派生 `book_group_members`。位掩码语义依据原 Android `BookGroupDao.kt` 和 `BookAdapter.kt` 代码：`book.group & group.groupId > 0` 表示归属。如果原 Android 在其他地方有额外的分组逻辑（如特殊分组计算），C9-fix3 不会覆盖。
- 影响：仅影响用户自定义分组（groupId > 0）。特殊分组（负 ID）由 book type 运行时计算，不在位掩码中。
- 五平台：五平台（仅导入逻辑）
- 缓解：C9-fix3 测试覆盖了单分组、多分组、未分组、重复导入、已有关联保留、未知位 warning。未知位记录到报告的 fieldLossWarnings。
- 状态：已确认（C9-fix3 实现，低风险）。

### R36. LegacyDbImporter reading_progress 字段不完整恢复（C9-fix3）
- 描述：C9-fix3 从 legacy Book 阅读字段派生 `reading_progress`，但 legacy 无 `chapterUrl`、`pageIndex`、`pageCount`、`progress` 字段。这些字段在导入时设为 null 或默认值 0。如果 Flutter 阅读器依赖这些字段，导入后的进度可能不完整。
- 影响：恢复章节索引和页内字符位置；不恢复 page 级别进度和 chapter URL。
- 五平台：五平台（仅导入逻辑）
- 缓解：C9-fix3 测试覆盖了字段映射、无阅读数据跳过、重复导入幂等、目标更新保护、无效索引 warning。不完整的字段记录在 D101。
- 状态：已确认（C9-fix3 实现，低风险，字段丢失已文档化）。

### R38. flutter_secure_storage Linux libsecret 系统依赖（C10）
- 描述：C10 敏感配置（WebDAV 密码）使用 `flutter_secure_storage` 9.2.2 持久化。Linux 后端依赖 libsecret：编译期需 `libsecret-1-dev`，运行期需 `gnome-keyring` 或 `kwalletd5` 服务。当前 Linux 开发环境未确认是否已安装这些系统依赖，且不擅自 sudo 安装（硬规则）。
- 影响：Linux 桌面用户若无 keyring 服务，WebDAV 密码无法持久化，WebDAV 备份/同步功能不可用。Android/iOS/Windows/macOS 不受影响（平台原生 keychain/DPAPI）。
- 五平台：Linux 高风险；其余平台低风险。
- 缓解：`FlutterSecureSettingsStore._probeAvailability` 通过尝试读取探测 key 判定可用性，不可用时抛 `SettingsException.secureUnavailable`，不降级为明文；UI 层捕获后提示用户。文档记录系统依赖（plugin_compatibility_matrix.md + settings.md）。J5 阶段补充 Linux runtime smoke。
- 状态：代码支持五平台；Linux runtime smoke 待 J5。

### R39. ReadBookConfig JSON 序列化兼容性（C10）
- 描述：C10 `ReadBookConfig` 以 JSON 字符串存入 `SharedPreferences`（key=`readStyleSelect` 索引 + 配置名映射）。原 Android `ReadBookConfig` 使用 Gson 序列化，字段名/类型与 Flutter `dart:convert` 可能存在边缘差异（如 int/double 类型推断、null 处理）。
- 影响：旧 Android 用户迁移后，若 ReadBookConfig JSON 含 Gson 特有格式（如 `"null"` 字符串、浮点 int），Flutter `fromJson` 需正确处理。
- 五平台：五平台（仅配置解析）
- 缓解：`ReadBookConfig.fromJson` 对每个字段进行类型检查 + 范围 clamp + 默认值回退（如 `clampInt`/`clampDouble`/`strOr`/`boolOr`），非法值不导致启动失败；测试覆盖非法值回退场景。
- 状态：已确认（C10 实现，非法值回退测试通过）。

### R40. shared_preferences 平台后端差异（C10）
- 描述：C10 普通配置使用 `shared_preferences` 2.5.5。五平台后端不同：Android=SharedPreferences XML、iOS=NSUserDefaults、Windows/macOS=JSON file、Linux=JSON file。原 Android 仅用 SharedPreferences XML。
- 影响：跨平台配置文件格式/位置不同，但 API 一致；不影响功能。跨平台配置迁移（如从 Android 备份恢复到桌面）需注意格式转换（C11 备份恢复 batch 处理）。
- 五平台：五平台一致 API，后端不同。
- 缓解：`SettingsStore` 抽象屏蔽平台差异；feature/domain 层不直接接触 `SharedPreferences` 类型；`FakeSettingsStore` 供 CI 单测使用。
- 状态：已确认（C10 实现，低风险）。

### R41. getSource 返回 map 快照限制 JS 方法调用（E4）
- 描述：Android `getSource()` 返回 BaseSource 对象。Flutter 使用安全冻结快照和逐执行上下文 Proxy；常见 E4 调用 `source.getTag()` 已兼容，其他 source 方法不在本轮扩展。
- 影响：安全字段和 `source.getTag()` 可用；E5-E7 方法在实现前明确失败。
- 五平台：五平台
- 缓解：Proxy 仅白名单 `getTag`，捕获当前 host channel 并在执行后注销；未知方法明确抛错，测试覆盖敏感字段和跨上下文隔离。
- 状态：P2 常见调用已关闭；E6-E7 API 仍按计划 pending（差异记录在 D108/D111）

### R42. getTag fallback 错误（E4-fix 已修复）
- 描述：E4 原实现中 `getTag()` 的 fallback 顺序错误地使用 `source.bookSourceUrl` 替代 Android 的 `ruleName`，导致当 source 为 null 且 ruleName 非空时行为与 Android 不一致。
- 影响：E4 原实现可能在 source 为 null 时返回错误的 tag（bookSourceUrl 而非 ruleName）。E4-fix 已修复此问题。
- 五平台：五平台
- 缓解：E4-fix 对齐 Android `AnalyzeRule.getTag() = source?.getTag() ?: ruleName`，新增 `AnalyzeRuleContext.ruleName` 和 `JsExtensionContext.ruleName` 字段，新增 `AnalyzeRuleSource.bookSourceName` 字段。测试覆盖了所有 fallback 路径。
- 状态：已修复（E4-fix 实现，差异记录在 D109，原风险已消除）

### R43. dio 自动 JSON 解析与 ResponseType.plain 行为差异（E5）
- 描述：dio 设置 `ResponseType.plain` 旨在返回 String body，但在某些 dio 版本/配置下，当响应 `Content-Type: application/json` 时仍可能自动解析为 Map/List。E5 通过 `_extractResponseBody` 统一处理，但该行为依赖 dio 内部实现，可能随版本变化。
- 影响：若未来升级 dio 版本导致 `ResponseType.plain` 行为变化，可能需要调整 `_extractResponseBody`。
- 五平台：五平台
- 缓解：`_extractResponseBody` 统一处理 String/Map/List 三种类型，测试覆盖 JSON 响应场景。
- 状态：已缓解（E5 实现，差异记录在 D115）

### R44. ajaxAll/ajaxTestAll 无界并发（已关闭）
- 描述：原 E5 使用无界 `Future.wait`，大量 URL 可能触发站点限流或本地资源耗尽。
- 影响：书源调用 `ajaxAll` 传入大量 URL 时可能触发目标站点限流（429）或本地端口耗尽。
- 五平台：五平台
- 缓解：改为保持输入顺序的有界 worker（默认 32），并复用 `ConcurrentRateLimiter`；`skipRateLimit` 仅绕过书源频率限制；`ajaxAll` 首错传播并取消剩余请求，`ajaxTestAll` 才逐项包装错误。
- 状态：已关闭（E5 review fix，差异记录在 D117）

### R45. ScriptHostBridge pending Promise 与底层请求生命周期（已关闭）
- 描述：旧实现仅处理 JS Promise，runtime dispose/channel cleanup 时可能丢弃回调，且 timeout 不会停止底层 Dio 请求。
- 影响：请求可能永久 pending，或 JS 已失败但 socket、timer 和 response buffer 仍继续占用资源。
- 五平台：五平台
- 缓解：runtime 按 evaluation/channel 跟踪独立取消状态；入队和实际启动均检查生命周期。timeout、evaluation cleanup 与 dispose 会立即 reject 已运行及排队任务，通过 `ScriptHostBridge.cancelAsyncInvocations` 取消同批全部 Dio `CancelToken`，并幂等清理 channel、pending map 与 timer。
- 状态：已关闭（真实 QuickJS + 本地慢速 HTTP server 覆盖 timeout、channel cleanup、运行中/排队 evaluation dispose 和多个并发请求取消）。

### R46. C11 不可信归档与跨存储恢复（已关闭）
- 描述：初始实现允许 ZIP entry 覆盖、路径碰撞和大归档全量驻留内存，并且数据库提交后 settings 失败会留下半恢复。
- 影响：用户全量数据可能半恢复，恶意或大型归档可能耗尽移动端内存或利用路径语义。
- 五平台：五平台，Windows 文件替换行为单独处理。
- 缓解：v2 NDJSON 在单一快照内按完整唯一主键分页导出，STORE ZIP 逐 entry 写入/受控落地，写入和恢复统一 256 MiB 单 entry 上限，应用层最多 64 KiB 分块校验，4 MiB 行与恢复批次上限；严格路径/清单/local-central header/CRC/checksum/大小限制；数据库事务协调 settings 快照补偿；Windows rollback rename；分页边界、大数据和故障测试覆盖。
- 状态：已关闭（C11 final backup safety fix）。序列化数据有界且不随总备份规模线性增长；Dart/Drift/archive 对象开销不宣称严格小于 8 MiB；SHA-256 仅用于完整性，不宣称认证或防篡改。
