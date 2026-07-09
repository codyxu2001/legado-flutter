# 平台能力盘点 — Android 原能力 × 五平台可行性

> 阶段：第一阶段（android-source-inventory）
> 目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu
> 模板字段：Android 原能力 / 源文件 / 是否纯 Dart 可实现 / 是否需要 Flutter plugin / 是否需要 MethodChannel / 是否支持[五平台] / 风险 / 替代方案
> 规则：无证据处标“待确认”；不写 Flutter 代码。

## A. 网络层

### A1. OkHttp 客户端 + 拦截器链
- 源文件：help/http/OkHttpUtils.kt、HttpHelper.kt、DecompressInterceptor.kt、OkHttpExceptionInterceptor.kt
- 是否纯 Dart 可实现：是（Dart dio/http + Interceptor）
- 是否需要 plugin：否
- 是否需要 MethodChannel：否
- Android：✅ / iOS：✅ / Windows：✅ / macOS：✅ / Linux：✅
- 风险：拦截器语义（重试、解压、异常包装）需逐条对齐；cookie 持久化需重写。
- 替代方案：dio + 自定义 Interceptor + cookie_jar。

### A2. Cronet（Chromium 网络栈）
- 源文件：lib/cronet/*、help/http/Cronet.kt、app/cronetlib/*
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是（自定义 plugin 或放弃）
- 是否需要 MethodChannel：可能（仅当保留 Cronet 时）
- Android：✅（预编译 so）/ iOS：⚠️ 待确认（Cronet iOS 支持有限）/ Windows：❌ 无官方 / macOS：❌ 无官方 / Linux：❌ 无官方
- 风险：极高。Cronet 是 Android 专有打包，桌面无等价；部分书源可能依赖其 HTTP/2、QUIC、TLS 指纹行为。
- 替代方案：桌面/iOS 用 dio（HTTP/2 via native）；或迁移到 `cupertino_http`/`cronet_http`（cronet_http 仅 Android/iOS）。需评估书源是否真的依赖 Cronet 特性，否则可整体退化为 dio。建议标记为已知差异。

### A3. Cookie 持久化（按域名）
- 源文件：help/http/CookieManager.kt、CookieStore.kt、data/dao/CookieDao.kt、data/entities/Cookie.kt
- 是否纯 Dart 可实现：是
- 是否需要 plugin：否
- 是否需要 MethodChannel：否
- Android：✅ / iOS：✅ / Windows：✅ / macOS：✅ / Linux：✅
- 风险：低。需用 drift 持久化 + dio cookie_jar。
- 替代方案：dio_cookie_jar + 持久化存储。

### A4. SSL/TLS + GMS Conscrypt + 用户证书信任 + cleartext
- 源文件：help/http/SSLHelper.kt、App.kt(installGmsTlsProvider)、res/xml/network_security_config.xml
- 是否纯 Dart 可实现：部分
- 是否需要 plugin：是（信任用户证书、系统证书库访问）
- 是否需要 MethodChannel：是（证书库访问）
- Android：✅ / iOS：✅ / Windows：✅ / macOS：✅ / Linux：✅
- 风险：中。cleartext 全局允许需在各平台配置（iOS ATS 例外、桌面无限制）；用户证书信任在桌面需自实现。GMS Conscrypt 仅 Android<Q，桌面无意义。
- 替代方案：各平台网络安全配置；证书钉扎/自签证书需平台实现。

### A5. 加解密 / 签名（hutool-crypto、JsEncodeUtils、help/crypto）
- 源文件：help/crypto/*、help/JsEncodeUtils.kt、JsExtensions.kt
- 是否纯 Dart 可实现：是（pointycastle/encrypt/crypto）
- 是否需要 plugin：否
- 是否需要 MethodChannel：否
- Android：✅ / iOS：✅ / Windows：✅ / macOS：✅ / Linux：✅
- 风险：中。需逐算法对齐（AES/RSA/DES/3DES/MD5/SHA/HMAC/Base64/RC4 等 hutool 提供）；JS 书源调用的加密方法签名必须一比一。
- 替代方案：pointycastle + crypto + 自封装与 hutool 同名 API。

### A6. 限流（ConcurrentRateLimiter）
- 源文件：help/ConcurrentRateLimiter.kt
- 是否纯 Dart 可实现：是
- 是否需要 plugin：否
- 是否需要 MethodChannel：否
- 五平台：全 ✅
- 风险：低。
- 替代方案：Dart 自实现信号量/令牌桶。

## B. 规则引擎与解析

### B1. JS 书源引擎（Mozilla Rhino）
- 源文件：modules/rhino/*、help/rhino/NativeBaseSource.kt、help/JsExtensions.kt
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是（自定义 plugin，且需 JS 运行时）
- 是否需要 MethodChannel：是（宿主↔JS 桥）
- 是否需要 PlatformView：否
- Android：✅（Rhino 纯 Java）/ iOS：⚠️ 待确认 / Windows：⚠️ 待确认 / macOS：⚠️ 待确认 / Linux：⚠️ 待确认
- 风险：极高。这是迁移最大风险点。Rhino 是 JVM JS 引擎；Dart 侧可选 flutter_js（基于 QuickJS/JS引擎，多平台）或 webview JS。但 JsExtensions 暴露给 JS 的宿主 API（请求/加解密/cookie/html 解析/源操作/文件/缓存）必须在 Dart 侧重写并一比一注入，否则现有书源 JS 全部失效。RhinoWrapFactory 的 Java 对象桥语义、协程桥、`NativeBaseSource` 行为需逐一对齐。
- 替代方案：(a) flutter_js + Dart 侧重写 JsExtensions；(b) 各平台原生 JS 引擎（JavaScriptCore on iOS/macOS，V8/QuickJS on 桌面）经 MethodChannel 统一；(c) WebView 内执行 JS（性能差、桥复杂）。需在 platform_bridge 阶段定方案。

### B2. HTML 解析（jsoup + JsoupXpath）
- 源文件：model/analyzeRule/AnalyzeByJSoup.kt、AnalyzeByXPath.kt
- 是否纯 Dart 可实现：是（html package）
- 是否需要 plugin：否
- 是否需要 MethodChannel：否
- 五平台：全 ✅
- 风险：中。jsoup 的 CSS 选择器、`select`/`attr`/`text` 语义、XPath（JsoupXpath 专有方言）需逐项对齐；部分书源 XPath 表达式依赖 JsoupXpath 方言，Dart 侧可能无等价 XPath 库。
- 替代方案：html + csslib + 自研 XPath 子集；或保留通过 JS 引擎间接调用解析。

### B3. JSON 解析（json-path + Gson）
- 源文件：model/analyzeRule/AnalyzeByJSonPath.kt、utils/GSON
- 是否纯 Dart 可实现：是
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：中。JsonPath 语法（`$..`、过滤器 `[?(@.x)]`）需 Dart 侧 json_path 包对齐；Gson 宽松解析行为需用 json_serializable/freezed + 容错。
- 替代方案：json_path 包 + 自定义容错解析。

### B4. 正则解析
- 源文件：model/analyzeRule/AnalyzeByRegex.kt、RuleAnalyzer.kt
- 是否纯 Dart 可实现：是
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：中。Dart RegExp 与 Java Pattern 语法差异（如命名分组、前后向断言、POSIX 类），部分书源正则可能不兼容。
- 替代方案：Dart RegExp + 不兼容项走 JS 引擎。

### B5. 自定义字体反查（QueryTTF）
- 源文件：model/analyzeRule/QueryTTF.java
- 是否纯 Dart 可实现：是
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：中。TTF 字形解析（glyf/cmap）需 Dart 侧移植或找库。
- 替代方案：自研 TTF 字形映射解析。

## C. 数据与存储

### C1. Room 数据库（27 实体 / 21 DAO / 34 迁移）
- 源文件：data/AppDatabase.kt、DatabaseMigrations.kt、data/entities/*、data/dao/*
- 是否纯 Dart 可实现：是（drift/sqflite/isar）
- 是否需要 plugin：否（drift 纯 Dart + sqflite_common_ffi 桌面）
- 是否需要 MethodChannel：否
- Android：✅ / iOS：✅ / Windows：✅（sqflite_common_ffi）/ macOS：✅ / Linux：✅
- 风险：高。34 条迁移逻辑需逐条移植；TypeConverters（JSON/枚举/嵌套）需重建；实体关系与查询语义需对齐。schema 文件在 app/schemas 可作校验基线。
- 替代方案：drift（编译期 SQL + 迁移）+ ffi 桌面支持。

### C2. SharedPreferences / androidx.preference
- 源文件：help/config/AppConfig.kt、ReadBookConfig.kt、res/xml/pref_*.xml、PreferKey
- 是否纯 Dart 可实现：是
- 是否需要 plugin：否（shared_preferences）
- 是否需要 MethodChannel：否
- 五平台：全 ✅
- 风险：中。Preference XML 的 UI（设置页）需在 Flutter 重建；键名与默认值需一一对应；部分值存 JSON 字符串。
- 替代方案：shared_preferences + 自建设置页 UI。

### C3. 文件存储 / SAF / MANAGE_EXTERNAL_STORAGE
- 源文件：utils/FileDoc.kt、FileUtils.kt、help/book/BookHelp.kt、res/xml/file_paths.xml、AndroidManifest(MANAGE_EXTERNAL_STORAGE)
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是（file_picker/path_provider + 平台权限）
- 是否需要 MethodChannel：是（SAF、权限、外部存储路径）
- Android：✅ / iOS：✅（沙盒）/ Windows：✅ / macOS：✅（沙盒+entitlements）/ Linux：✅（XDG）
- 风险：高。Android 的 MANAGE_EXTERNAL_STORAGE / SAF / DocumentFile 在桌面无对应概念；路径模型完全不同。书籍缓存目录、导出目录、备份目录需按平台重新设计路径策略。
- 替代方案：抽象 FileService 接口；各平台实现：Android 用 SAF/外部存储、iOS 用 App Documents、桌面用 XDG/AppData/Application Support。

### C4. WebDav（自研 lib/webdav）
- 源文件：lib/webdav/*、help/AppWebDav.kt、model/remote/RemoteBookWebDav.kt
- 是否纯 Dart 可实现：是（HTTP + XML）
- 是否需要 plugin：否
- 是否需要 MethodChannel：否
- 五平台：全 ✅
- 风险：中。WebDAV 协议（PROPFIND/GET/PUT/MKCOL 等 + XML 解析）需 Dart 侧重写；鉴权（Basic/Digest）需对齐。
- 替代方案：dio + xml 包自研 webdav_client。

### C5. 备份加解密（BackupAES）
- 源文件：help/storage/BackupAES.kt、Backup.kt、Restore.kt
- 是否纯 Dart 可实现：是
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：低（AES 对齐即可）。

## D. 媒体与朗读

### D1. 系统 TTS（TextToSpeech）
- 源文件：help/TTS.kt、service/TTSReadAloudService.kt、BaseReadAloudService.kt
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是（flutter_tts 等）
- 是否需要 MethodChannel：是
- Android：✅ / iOS：✅（AVSpeechSynthesizer）/ Windows：✅（SAPI）/ macOS：✅（NSSpeechSynthesizer）/ Linux：✅（speech-dispatcher/espeak）
- 风险：中。各平台 TTS 引擎、语速/音调/语言/分段回调行为差异大；UtteranceProgressListener 回调需对齐；朗读前台服务+通知需平台实现。
- 替代方案：flutter_tts（需验证五平台支持）或自研 platform bridge。

### D2. HTTP TTS（在线语音）
- 源文件：service/HttpReadAloudService.kt、data/entities/HttpTTS.kt
- 是否纯 Dart 可实现：是（音频流 URL 播放）
- 是否需要 plugin：是（音频播放 just_audio 等）
- 是否需要 MethodChannel：否
- 五平台：全 ✅（音频播放 plugin 需查桌面支持）
- 风险：中。流式拼接播放、断句、MediaSession 集成需对齐。
- 替代方案：just_audio（媒体级）+ 自研分段调度。

### D3. 音频播放（media3 ExoPlayer + MediaSession）
- 源文件：service/AudioPlayService.kt、help/exoplayer/ExoPlayerHelper.kt
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是（just_audio + audio_service）
- 是否需要 MethodChannel：是
- Android：✅ / iOS：✅ / Windows：⚠️ 待确认（just_audio 桌面）/ macOS：⚠️ 待确认 / Linux：⚠️ 待确认
- 风险：高。MediaSession（锁屏控制）、音频焦点、前台服务通知、WIFI 锁在桌面模型不同；just_audio/audioplayers 桌面支持需验证。
- 替代方案：just_audio + audio_service + media_control；桌面 MediaSession 需 platform bridge（MPRIS on Linux、SMTC on Windows、NowPlaying on macOS）。

### D4. 视频播放（GSYVideoPlayer + media3 exo2）
- 源文件：ui/video/VideoPlayerActivity.kt、help/gsyVideo/*
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是（video_player/media_kit）
- 是否需要 MethodChannel：可能
- Android：✅ / iOS：✅ / Windows：⚠️ 待确认 / macOS：⚠️ 待确认 / Linux：⚠️ 待确认
- 风险：高。GSY 特性（倍速、悬浮窗 FloatingPlayer、多清晰度、缓存）需对齐；桌面视频解码 backend 需 media_kit（libmpv）。
- 替代方案：media_kit（基于 libmpv，五平台支持较好）。

### D5. 弹幕（DanmakuFlameMaster）
- 源文件：help/gsyVideo/BiliDanmukuParser.kt、DanmakuAdapter.kt
- 是否纯 Dart 可实现：是（自绘）
- 是否需要 plugin：否
- 五平台：全 ✅（自绘）
- 风险：中。B 站 XML 弹幕解析 + 渲染（滚动/顶部/底部弹幕、碰撞）需 Dart 侧自研。
- 替代方案：自研 DanmakuWidget 或找社区包。

### D6. 歌词（LyricViewX）
- 源文件：依赖 LyricViewX
- 是否纯 Dart 可实现：是
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：低。LRC 解析 + 滚动渲染自研。

### D7. 静音占位（silent_sound.mp3）
- 源文件：res/raw/silent_sound.mp3
- 是否纯 Dart 可实现：是
- 五平台：全 ✅
- 风险：低。

## E. UI 与 WebView

### E1. WebView（androidx.webkit + BackstageWebView）
- 源文件：ui/browser/WebViewActivity.kt、ui/rss/read/ReadRssActivity.kt、ui/login/SourceLoginActivity.kt、help/http/BackstageWebView.kt、help/webView/*
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是（webview_flutter / platform view）
- 是否需要 MethodChannel：是（JS 桥、cookie、拦截请求）
- 是否需要 PlatformView：是
- Android：✅ / iOS：✅（WKWebView）/ Windows：⚠️ 待确认（webview_flutter 桌面 backend）/ macOS：⚠️ 待确认 / Linux：⚠️ 待确认
- 风险：高。BackstageWebView（无头 WebView 抓取/登录/验证码）、WebView JS 桥、cookie 同步、UserAgent、自定义拦截在桌面 backend 支持不一。webview_flutter 桌面支持不成熟。
- 替代方案：移动端 webview_flutter；桌面端评估 platform view（Windows WebView2、macOS WKWebView、Linux WebKitGTK）自研 bridge。

### E2. 自定义阅读排版/翻页引擎
- 源文件：ui/widget/*（阅读控件）、ReadBookActivity
- 是否纯 Dart 可实现：是（Canvas/自绘）
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：高（工作量大）。分页算法、文本排版（中文断行、避头尾、标点压缩）、翻页动画（仿真/覆盖/滑动）、字体度量需 Dart 自研；PaintPool 等需重写。
- 替代方案：Flutter Canvas 自绘排版引擎。

### E3. 二维码扫描（zxing-lite）
- 源文件：ui/qrcode/QrCodeActivity.kt
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是（mobile_scanner / qr_code_scanner）
- 是否需要 MethodChannel：是
- Android：✅ / iOS：✅ / Windows：⚠️ 待确认 / macOS：⚠️ 待确认 / Linux：⚠️ 待确认
- 风险：中。桌面端摄像头二维码扫描 plugin 支持不全；可降级为生成二维码 + 文件导入。
- 替代方案：mobile_scanner（需查桌面）；生成用 qr_flutter。

### E4. 颜色选择器（colorpicker）
- 源文件：依赖 com.jaredrummler:colorpicker
- 是否纯 Dart 可实现：是
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：低。Flutter 自建或用 colorpicker 包。

### E5. 代码编辑器（sora-editor）
- 源文件：ui/code/CodeEditActivity.kt、assets/textmate/*
- 是否纯 Dart 可实现：部分
- 是否需要 plugin：否（但需自研编辑器）
- 是否需要 MethodChannel：否
- 五平台：全 ✅（自研）
- 风险：高。sora-editor 的语法高亮（textmate）、补全、行号、折叠无 Flutter 等价；需自研或用 re_editor/code_field（功能远弱）。
- 替代方案：re_editor + 自研 textmate 主题加载；或简化为只读高亮。

### E6. 图像加载（Glide + SVG/AVIF）
- 源文件：help/glide/*、GlideImageGetter.kt、BookCover
- 是否纯 Dart 可实现：是（Image + cached_network_image）
- 是否需要 plugin：是（SVG/AVIF 解码）
- 是否需要 MethodChannel：否
- 五平台：SVG ✅（flutter_svg）/ AVIF ⚠️ 待确认（桌面解码）
- 风险：中。AVIF 解码桌面支持待确认；封面缓存策略需重写。
- 替代方案：cached_network_image + flutter_svg + avif 平台支持评估。

### E7. Markdown 渲染（markwon）
- 源文件：依赖 markwon（core/tables/html/image-glide）
- 是否纯 Dart 可实现：是（flutter_markdown）
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：中。markwon 的 HTML 内嵌、表格、图片加载需 flutter_markdown + 扩展对齐。
- 替代方案：flutter_markdown + html 渲染补充。

### E8. 模糊/图像处理（renderscript toolkit）
- 源文件：依赖 renderscript-intrinsics-replacement-toolkit
- 是否纯 Dart 可实现：是（自绘/着色器）
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：低。Blur 用 BackdropFilter/ImageFilter。
- 替代方案：dart:ui ImageFilter.blur。

### E9. 简繁转换（quick-chinese-transfer）
- 源文件：utils/ChineseUtils.kt、依赖 quick-chinese-transfer
- 是否纯 Dart 可实现：是（移植词典）
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：中。词典数据 + fixT2sDict 修正需移植。
- 替代方案：移植词典到 Dart 资源。

### E10. 字符集识别（icu4j 移植）
- 源文件：lib/icu4j/*
- 是否纯 Dart 可实现：是（移植）
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：中。Java→Dart 移植工作量。
- 替代方案：移植或用 charset_detector 包（待确认 Dart 生态）。

## F. 平台系统能力

### F1. 前台服务 + 通知（10 个前台 Service + 3 通知渠道）
- 源文件：service/*、App.kt(createNotificationChannels)
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是（flutter_local_notifications + 后台执行）
- 是否需要 MethodChannel：是（前台服务、媒体通知）
- Android：✅ / iOS：✅（受限）/ Windows：✅（托盘通知）/ macOS：✅（通知中心）/ Linux：✅（libnotify）
- 风险：高。Android 前台服务（mediaPlayback/dataSync）类型、保活、电池优化白名单在桌面无对应；iOS 后台受限严重。各平台后台执行模型差异极大。
- 替代方案：平台抽象 BackgroundService；桌面用托盘+常驻进程；移动端用本地通知+后台任务 plugin。

### F2. 电池优化白名单（REQUEST_IGNORE_BATTERY_OPTIMIZATIONS）
- 源文件：AndroidManifest
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是（Android 专有）
- 是否需要 MethodChannel：是
- Android：✅ / iOS：❌ 无对应 / Windows：N/A / macOS：N/A / Linux：N/A
- 风险：中（仅 Android）。桌面/移动其他平台降级为不处理。
- 替代方案：Android 专有 bridge；其他平台标记已知差异。

### F3. 媒体按键（MediaButtonReceiver）
- 源文件：receiver/MediaButtonReceiver.kt
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是
- 是否需要 MethodChannel：是
- Android：✅ / iOS：✅（远程控制事件）/ Windows：✅（媒体键）/ macOS：✅ / Linux：✅（MPRIS/media key）
- 风险：中。耳机线控/蓝牙媒体键需各平台实现。
- 替代方案：audio_service + 平台媒体键 bridge。

### F4. 安装 APK（REQUEST_INSTALL_PACKAGES）
- 源文件：AndroidManifest、help/update/AppUpdate.kt
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是
- 是否需要 MethodChannel：是
- Android：✅ / iOS：❌（不可自更新）/ Windows：✅（MSIX/exe 安装）/ macOS：✅（DMG/Sparkle）/ Linux：✅（包管理/Flatpak/AppImage）
- 风险：高。应用内更新机制五平台完全不同；iOS 不可自更新。
- 替代方案：各平台自更新方案；iOS 走 App Store；桌面用 auto_updater/Sparkle/AppImage update。

### F5. 应用内更新（AppUpdate GitHub/Gitee）
- 源文件：help/update/*
- 是否纯 Dart 可实现：是（HTTP 检查 + 下载）
- 是否需要 plugin：是（触发安装）
- 是否需要 MethodChannel：是（安装）
- Android：✅ / iOS：⚠️（仅提示）/ Windows：✅ / macOS：✅ / Linux：✅
- 风险：中。下载+安装流程平台差异。
- 替代方案：自研检查 + 平台安装 bridge。

### F6. 悬浮窗（SYSTEM_ALERT_WINDOW）
- 源文件：AndroidManifest（FloatingPlayer 用）
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是
- 是否需要 MethodChannel：是
- Android：✅ / iOS：❌（受限，仅 pictureInPicture）/ Windows：✅ / macOS：✅ / Linux：✅
- 风险：高。悬浮视频播放器在 iOS 受限；桌面需自实现置顶窗口。
- 替代方案：移动端 PiP；桌面端多窗口/置顶窗口（desktop_multi_window）。

### F7. 多图标 / activity-alias（LauncherIconHelp）
- 源文件：help/LauncherIconHelp.kt、AndroidManifest(Launcher1..7)
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是
- 是否需要 MethodChannel：是
- Android：✅ / iOS：⚠️（alternate icons API）/ Windows：⚠️ 待确认 / macOS：⚠️ 待确认 / Linux：⚠️ 待确认
- 风险：中。仅 Android 完整支持动态多图标；iOS 需 setAlternateIconName；桌面 .desktop 多入口。
- 替代方案：平台 bridge；不支持平台标记已知差异。

### F8. 快捷设置磁贴（WebTileService / QS Tile）
- 源文件：service/WebTileService.kt
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是（Android 专有）
- 是否需要 MethodChannel：是
- Android：✅ / iOS：❌ / Windows：❌（有 Live Tile 但不同）/ macOS：❌ / Linux：⚠️（桌面环境相关）
- 风险：中（仅 Android）。其他平台无等价。
- 替代方案：Android 专有；其他平台用托盘菜单/快捷方式替代，标记已知差异。

### F9. ContentProvider 对外 API（ReaderProvider）
- 源文件：api/ReaderProvider.kt、api/controller/*
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是
- 是否需要 MethodChannel：是
- Android：✅ / iOS：⚠️（URL Scheme / App Group）/ Windows：⚠️（协议/COM）/ macOS：⚠️（URL Scheme）/ Linux：⚠️（DBus/桌面入口）
- 风险：高。ContentProvider 跨应用 API（供其他应用调书籍/书源）在桌面无等价；需重新设计跨应用通信（URL scheme/IPC）。
- 替代方案：平台 IPC 抽象；Android 保留 ContentProvider，其他平台用 URL scheme/DBus。

### F10. 文件关联 / 深链
- 源文件：FileAssociationActivity、OnLineImportActivity（legado://、yuedu://）、SharedReceiverActivity
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是（uni_links / 文件关联）
- 是否需要 MethodChannel：是
- Android：✅ / iOS：✅（UTType/URL Scheme）/ Windows：✅（文件关联注册表）/ macOS：✅（CFBundleDocumentTypes/URL Scheme）/ Linux：✅（.desktop MimeTypes）
- 风险：中。五平台均可实现但配置方式不同。
- 替代方案：go_router + 平台 deep link/file association 配置。

### F11. 崩溃收集（自研 CrashHandler）
- 源文件：help/CrashHandler.kt
- 是否纯 Dart 可实现：是（Flutter 错误捕获 + 写文件）
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：低。
- 替代方案：Flutter onError + PlatformDispatcher + sentry/crashlytics 可选。

### F12. 埋点/性能（Firebase Analytics + Performance）
- 源文件：google-services 插件、firebase-bom
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是
- 是否需要 MethodChannel：否（firebase_core）
- Android：✅ / iOS：✅ / Windows：❌ / macOS：❌（官方不支持）/ Linux：❌
- 风险：高。Firebase 官方不支持桌面。需替换或抽象。
- 替代方案：抽象 AnalyticsService；移动端用 firebase_analytics，桌面用自研上报或 Sentry/Matomo，标记已知差异。

### F13. 内置 Web 服务（NanoHTTPD + WebSocket）
- 源文件：web/HttpServer.kt、WebSocketServer.kt、service/WebService.kt、assets/web（Vue 控制台）
- 是否纯 Dart 可实现：是（shelf + web_socket_channel）
- 是否需要 plugin：否
- 是否需要 MethodChannel：否
- 五平台：全 ✅
- 风险：中。HTTP/WebSocket 服务端需 Dart 侧重写；本地端口绑定、防火墙、局域网访问在桌面/移动差异；Vue 前端资源可复用。
- 替代方案：shelf + shelf_web_socket；前端 assets 直接复用。

### F14. 三星 S Pen 远程动作（spen_remote_actions）
- 源文件：res/xml/spen_remote_actions.xml、ReadBookActivity/ReadMangaActivity
- 是否纯 Dart 可实现：否
- 是否需要 plugin：是（Samsung 专有）
- 是否需要 MethodChannel：是
- Android：✅（仅三星）/ iOS：❌ / Windows：❌ / macOS：❌ / Linux：❌
- 风险：低（仅三星 Android 增强功能）。
- 替代方案：Android 三星专有 bridge；其他平台标记已知差异（非核心）。

### F15. 阿里云盘（lib/aliyun）
- 源文件：lib/aliyun/ALiYun.kt
- 是否纯 Dart 可实现：是（OAuth + HTTP API）
- 是否需要 plugin：否
- 是否需要 MethodChannel：否
- 五平台：全 ✅
- 风险：中。OAuth 流程、refresh token、直链上传/下载需 Dart 重写；桌面 OAuth 回调需平台处理。
- 替代方案：自研 aliyun drive client。

### F16. 本地压缩解压（libarchive）
- 源文件：依赖 libarchive、model/localBook/EpubFile.kt
- 是否纯 Dart 可实现：是（archive 包，epub/zip）
- 是否需要 plugin：否（archive 纯 Dart）/ 部分（rar/7z 可能需原生）
- Android：✅ / iOS：✅ / Windows：✅ / macOS：✅ / Linux：✅（archive 纯 Dart 支持 zip/tar；rar/7z 待确认）
- 风险：中。rar/7z 纯 Dart 支持有限，可能需平台原生或放弃部分格式。
- 替代方案：archive 包；rar/7z 评估平台 plugin 或标记已知差异。

### F17. 本地书籍解析（txt/epub/pdf/mobi/azw3/umd）
- 源文件：model/localBook/*、lib/mobi/*
- 是否纯 Dart 可实现：是（部分需移植）
- 是否需要 plugin：否（pdf 渲染可能需 plugin）
- 是否需要 MethodChannel：否（除 pdf）
- 五平台：txt/epub/mobi/umd ✅；pdf ⚠️ 待确认（pdf 渲染桌面）
- 风险：高。mobi/azw3（KF8/KF6）自研解析需 Java→Dart 移植；pdf 渲染（PdfFile）依赖 Android PdfRenderer，桌面需 syncfusion_flutter_pdf 或 pdfium plugin。
- 替代方案：mobi 移植；pdf 用 pdf_render/pdfrx（pdfium，桌面支持）。

### F18. 协程/调度监控（DispatchersMonitor、AppFreezeMonitor、Coroutine）
- 源文件：help/coroutine/*、DispatchersMonitor.kt、AppFreezeMonitor.kt
- 是否纯 Dart 可实现：是（Dart async/Isolate）
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：中。协程→Future/Stream 映射；AppFreezeMonitor（主线程卡顿检测）需 Dart 侧重写。
- 替代方案：Dart async + Isolate + 自研卡顿监控。

### F19. LiveEventBus 事件总线
- 源文件：依赖 LiveEventBus、help/EventMessage.kt
- 是否纯 Dart 可实现：是
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：低。映射到 Stream/Bloc/Riverpod。
- 替代方案：Stream 广播 或 状态管理框架事件层。

### F20. DI（无框架，全局单例 + splitties appCtx）
- 源文件：全局 App/AppConfig、splitties
- 是否纯 Dart 可实现：是
- 是否需要 plugin：否
- 五平台：全 ✅
- 风险：中。splitties（Android-only）需替换；全局单例在 Flutter 需引入 get_it/riverpod 重构。
- 替代方案：get_it / riverpod。

## G. 能力支持总览矩阵（✅支持 / ⚠️待确认 / ❌无等价）

| 能力 | Android | iOS | Windows | macOS | Linux | 关键桥类型 |
|---|---|---|---|---|---|---|
| OkHttp 网络 | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart |
| Cronet | ✅ | ⚠️ | ❌ | ❌ | ❌ | plugin/降级 |
| Rhino JS 引擎 | ✅ | ⚠️ | ⚠️ | ⚠️ | ⚠️ | plugin(JS 运行时) |
| HTML/JSON/Regex 解析 | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart |
| Room | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart(drift) |
| 外部存储/SAF | ✅ | ✅ | ✅ | ✅ | ✅ | plugin(权限/路径) |
| WebDav | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart |
| 系统 TTS | ✅ | ✅ | ✅ | ✅ | ✅ | plugin |
| HTTP TTS | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart+plugin |
| 音频/ExoPlayer/MediaSession | ✅ | ✅ | ⚠️ | ⚠️ | ⚠️ | plugin |
| 视频/GSY | ✅ | ✅ | ⚠️ | ⚠️ | ⚠️ | plugin(media_kit) |
| 弹幕/歌词 | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart |
| WebView | ✅ | ✅ | ⚠️ | ⚠️ | ⚠️ | PlatformView |
| 阅读排版引擎 | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart(自绘) |
| 二维码 | ✅ | ✅ | ⚠️ | ⚠️ | ⚠️ | plugin |
| 代码编辑器 | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart(自研) |
| 图像(Glide/AVIF) | ✅ | ✅ | ✅ | ✅ | ✅ | plugin(AVIF) |
| Markdown | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart |
| 简繁/字符集 | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart(移植) |
| 前台服务+通知 | ✅ | ✅ | ✅ | ✅ | ✅ | plugin |
| 电池白名单 | ✅ | ❌ | N/A | N/A | N/A | Android bridge |
| 媒体键 | ✅ | ✅ | ✅ | ✅ | ✅ | plugin |
| 安装 APK/自更新 | ✅ | ❌ | ✅ | ✅ | ✅ | plugin |
| 悬浮窗 | ✅ | ⚠️ | ✅ | ✅ | ✅ | plugin |
| 多图标 | ✅ | ⚠️ | ⚠️ | ⚠️ | ⚠️ | plugin |
| QS 磁贴 | ✅ | ❌ | ❌ | ❌ | ⚠️ | Android bridge |
| ContentProvider 对外 API | ✅ | ⚠️ | ⚠️ | ⚠️ | ⚠️ | plugin(IPC) |
| 文件关联/深链 | ✅ | ✅ | ✅ | ✅ | ✅ | plugin |
| 崩溃收集 | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart |
| Firebase 埋点 | ✅ | ✅ | ❌ | ❌ | ❌ | 抽象+替代 |
| 内置 Web 服务 | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart(shelf) |
| S Pen | ✅ | ❌ | ❌ | ❌ | ❌ | Samsung bridge |
| 阿里云盘 | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart |
| 压缩解压 | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart(rar/7z待确认) |
| 本地书解析 | ✅ | ✅ | ✅ | ✅ | ✅ | 纯 Dart+pdf plugin |

> 注：⚠️ 多数因 Flutter 桌面生态成熟度，需在 platform_bridge 阶段选定具体 plugin 并验证。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。下列能力标记 out-of-scope / closed by scope reduction；历史保留不删除。

## Out of scope 能力
- D1 系统 TTS（TextToSpeech）：不迁移（D11 Closed）。
- D2 HTTP TTS：不迁移（HttpTTS 实体表保留兼容，UI 不暴露）。
- D3 音频播放（ExoPlayer/MediaSession）：不迁移（D12 Closed）。
- D4 视频/GSY：不迁移（D28 Closed）。
- D5 弹幕：不迁移。
- D6 歌词（LyricViewX）：不迁移。
- 漫画阅读（WebtoonRecyclerView）：不迁移（D27 Closed）。
- 悬浮播放器：不迁移（D15 Closed）。
- 完整 MediaSession（SMTC/NowPlaying/MPRIS）：不迁移（仅服务音视频/TTS）。
- 朗读高亮/边界回调：不迁移（D31 朗读部分 Closed）。

## 保留能力（核心链路）
网络(OkHttp/Cronet降级/cookie/TLS/cleartext)、规则引擎(AnalyzeRule/JSoup/XPath/JsonPath/Regex)、JS 引擎(Rhino→flutter_js)、Room→drift、SharedPreferences、外部存储/SAF、WebDav、AES 备份、本地文本书解析(txt/epub/pdf/mobi/azw3)、WebView(书源登录/调试)、NanoHTTPD→shelf Web 服务、ContentProvider对外API、文件关联/深链/分享、崩溃收集、简繁转换、字符集识别、压缩解压、Markdown、图像加载(封面)、二维码(Web服务)。
