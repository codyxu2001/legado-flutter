# 已知差异记录 — Android → Flutter 全平台迁移

> 阶段：第二阶段（flutter-cross-platform-targets）首版；后续每发现差异即更新本文件（总控规则 11）。
> 目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu
> 原则：差异必须明示，不得用“近似实现”冒充一比一；每个差异记录差异点、影响平台、影响、降级/替代方案。

## 差异格式
```
### [D编号] 差异标题
- 差异点：
- 影响平台：
- 影响：
- 降级/替代方案：
- 状态：
```

---

### [D01] Cronet 网络栈桌面缺失
- 差异点：原 Android 用 Chromium Cronet（HTTP/2、QUIC、TLS 指纹）。官方仅 Android/iOS 可用，Windows/macOS/Linux 无。
- 影响平台：Windows / macOS / Linux（Android/iOS 可选保留）
- 影响：若书源依赖 Cronet 的 TLS 指纹/QUIC 行为，桌面端可能无法访问部分源。
- 降级/替代方案：默认全平台退化为 dio（HTTP/2 由平台原生提供）；Android/iOS 可选 cronet_http。若实测发现硬依赖，则桌面降级并保留差异。
- 状态：待确认（书源对 Cronet 实际依赖度，第五阶段实测）。

### [D02] Firebase Analytics/Performance 桌面不可用
- 差异点：Firebase 官方仅支持 Android/iOS/Web，不支持 Windows/macOS/Linux。
- 影响平台：Windows / macOS / Linux
- 影响：桌面端无 Firebase 埋点与性能监控。
- 降级/替代方案：抽象 AnalyticsService；移动用 firebase_analytics，桌面用 sentry_flutter（性能）+ 自研/无埋点。
- 状态：待确认（埋点事件清单）。

### [D03] QS 磁贴（WebTileService）仅 Android
- 差异点：Android 快捷设置磁贴切换 Web 服务。
- 影响平台：iOS / Windows / macOS / Linux
- 影响：其他平台无磁贴入口。
- 降级/替代方案：桌面用系统托盘菜单项替代；iOS 用应用内入口。非核心功能。
- 状态：规划定。

### [D04] S Pen 远程动作仅三星 Android
- 差异点：ReadBookActivity/ReadMangaActivity 的三星 S Pen 远程动作。
- 影响平台：iOS / Windows / macOS / Linux（及非三星 Android）
- 影响：无 S Pen 翻页/控制。
- 降级/替代方案：仅三星 Android 保留（原生 bridge）；其他平台用键盘/手势。非核心。
- 状态：规划定。

### [D05] 电池优化白名单仅 Android
- 差异点：REQUEST_IGNORE_BATTERY_OPTIMIZATIONS。
- 影响平台：iOS / Windows / macOS / Linux
- 影响：其他平台无电池白名单概念。
- 降级/替代方案：仅 Android bridge；iOS 后台受限用 BGTask + audio 后台模式；桌面常驻进程无此问题。差异保留。
- 状态：规划定。

### [D06] iOS 不可应用内自更新
- 差异点：AppUpdate（GitHub/Gitee）+ REQUEST_INSTALL_PACKAGES。
- 影响平台：iOS
- 影响：iOS 无法下载安装新版本。
- 降级/替代方案：iOS 仅检查并提示跳转 App Store；Android/桌面保留自更新。
- 状态：规划定。

### [D07] rar/7z 解压可能不支持
- 差异点：原用 libarchive（支持 rar/7z）；Dart archive 包对 rar/7z 支持有限。
- 影响平台：五平台（若纯 Dart archive 不支持）
- 影响：rar/7z 格式本地书无法解压。
- 降级/替代方案：评估 archive 包；不支持则调用平台原生（unrar/7z）或标记不支持，写入差异。
- 状态：待确认。

### [D08] AVIF 桌面解码待确认
- 差异点：原 Glide + AVIF；Dart 侧 AVIF 桌面解码支持待确认。
- 影响平台：Windows / macOS / Linux（待确认）
- 影响：AVIF 封面/图片可能无法显示。
- 降级/替代方案：flutter_avif 或平台原生解码；不支持则差异。
- 状态：待确认。

### [D09] BackstageWebView 无头抓取桌面降级
- 差异点：原 Android 用无头 WebView（BackstageWebView）做书源登录/抓取/验证码。桌面 WebView 自研 PV 无头模式支持不一。
- 影响平台：Windows / macOS / Linux（移动可用 webview_flutter）
- 影响：桌面端书源登录/动态抓取可能受限。
- 降级/替代方案：移动 webview_flutter；桌面优先 dio+JS 引擎抓取，需 WebView 的登录流程用可见 WebView 窗口；无头抓取桌面降级。
- 状态：待确认。

### [D10] ContentProvider 对外 API 桌面 IPC 差异
- 差异点：ReaderProvider（exported ContentProvider）供其他应用调用。桌面无 ContentProvider。
- 影响平台：iOS / Windows / macOS / Linux
- 影响：桌面/其他平台的外部应用无法用原 ContentProvider URI 调用。
- 降级/替代方案：Android 保留 ContentProvider；其他平台用 URL scheme / 本地 HTTP（Web 服务）/ DBus(Linux) 暴露等价 API；调用方需适配。差异保留。
- 状态：待确认（外部调用方有哪些）。

### [D11] 系统 TTS 行为差异
- 差异点：Android TextToSpeech vs iOS AVSpeech vs Windows SAPI vs macOS NSSpeech vs Linux speech-dispatcher。语速/音调/语言/分段回调行为不一。
- 影响平台：五平台
- 影响：朗读体验（语音库、断句、语速映射）不一致。
- 降级/替代方案：flutter_tts + 抽象 TtsService，语速/音调用归一化映射；不支持的语言降级 HTTP TTS。
- 状态：待确认（各平台 TTS 引擎可用性）。

### [D12] MediaSession 桌面实现差异
- 差异点：Android MediaSession vs iOS remoteControl vs Windows SMTC vs macOS MPNowPlaying vs Linux MPRIS。
- 影响平台：Windows / macOS / Linux（移动 audio_service）
- 影响：桌面锁屏/系统媒体控制行为不一。
- 降级/替代方案：自研 media_session bridge（每平台原生）经 EventChannel；audio_service 待确认桌面支持，不支持则全自研。
- 状态：待确认（audio_service 桌面）。

### [D13] 文件存储路径与权限模型差异
- 差异点：Android MANAGE_EXTERNAL_STORAGE/SAF/DocumentFile vs iOS 沙盒 vs Windows AppData vs macOS Application Support vs Linux XDG。
- 影响平台：五平台
- 影响：书籍缓存/下载/导出/备份目录与权限流程不同。
- 降级/替代方案：抽象 FileService，各平台路径策略（见 desktop_behavior_spec.md §6）。Android 保留 SAF/外部存储选项。
- 状态：规划定（细节第四阶段）。

### [D14] 前台服务 / 后台保活模型差异
- 差异点：Android 前台服务（mediaPlayback/dataSync）+ 保活 vs iOS 后台模式受限 vs 桌面常驻进程。
- 影响平台：五平台
- 影响：朗读/缓存/下载/Web 服务在后台被杀风险（尤其 iOS）。
- 降级/替代方案：抽象 BackgroundService；Android 前台服务+通知，iOS BGTask+audio 后台，桌面托盘常驻进程。差异保留。
- 状态：待确认（各 Service 行为）。
- B7 记录：当前 `BackgroundTaskService` 仅实现 app 内任务状态机、进度流和通知映射；不接 WorkManager/background_fetch/flutter_background_service，不提供系统级后台保活，app 关闭后任务不保证继续运行。音频/视频/TTS/MediaSession 后台能力已按范围 v2 排除。

### [D15] 悬浮播放器 iOS 受限
- 差异点：SYSTEM_ALERT_WINDOW 悬浮视频；iOS 不支持任意悬浮窗。
- 影响平台：iOS
- 影响：iOS 无法悬浮播放视频。
- 降级/替代方案：iOS 用 PiP（画中画）；桌面用置顶窗口；Android 保留悬浮窗。
- 状态：规划定。

### [D16] 多图标平台差异
- 差异点：Android activity-alias 动态多图标 vs iOS alternateIconName vs 桌面 .desktop 多入口。
- 影响平台：iOS / Windows / macOS / Linux
- 影响：动态切换图标能力不一（iOS 切换有系统弹窗）。
- 降级/替代方案：Android 全功能；iOS alternateIcon；桌面 .desktop 多入口（静态）。差异保留。
- 状态：待确认。

### [D17] cleartext / ATS 差异
- 差异点：Android 全局 cleartext 允许；iOS 需 ATS 例外；桌面无限制。
- 影响平台：iOS
- 影响：iOS 访问 http 书源需 ATS 配置。
- 降级/替代方案：iOS Info.plist NSAllowsArbitraryLoads（或精细例外）；其他平台保持。
- 状态：D4 实现定。Android `network_security_config.xml`（cleartextTrafficPermitted=true）+ iOS Info.plist `NSAllowsArbitraryLoads` 已配置。dio 通过 `badCertificateCallback` 信任所有证书（对齐 SSLHelper.unsafeTrustManager）。

### [D18] 桌面代理环境变量
- 差异点：dio 默认不读系统 HTTP_PROXY；桌面用户常依赖系统代理。
- 影响平台：Windows / macOS / Linux
- 影响：桌面端走代理的书源可能不通。
- 降级/替代方案：启动时读取 http_proxy/https_proxy 并注入 dio proxy；移动端忽略。
- 状态：D4 实现定。`PlatformNetworkConfigImpl` 桌面端读取 `HTTPS_PROXY` > `HTTP_PROXY` > `ALL_PROXY` 环境变量（大小写兼容），经 `ProxyConfig.tryParse` 解析后注入 dio `IOHttpClientAdapter` 的 `findProxy`。移动端返回 null。

### [D19] JS 引擎运行时行为差异（Rhino → flutter_js/原生）
- 差异点：Rhino（JVM）与 QuickJS/JavaScriptCore/V8 在 ES 版本、对象桥、定时器、协程桥语义上有差异。
- 影响平台：五平台
- 影响：部分书源 JS 可能行为不一致或报错。
- 降级/替代方案：统一 JS 引擎 API + JsExtensions 一比一注入；建立 JS 规则兼容性测试集；不兼容项优先 QuickJS 全平台统一。
- 状态：待确认（最大风险，第五阶段专项）。

### [D20] JsoupXpath / Java Pattern 方言差异
- 差异点：JsoupXpath 专有方言、Java 正则特性（命名组等）在 Dart 库可能不兼容。
- 影响平台：五平台
- 影响：依赖方言的书源规则解析失败。
- 降级/替代方案：html+csslib+json_path 对齐；不兼容项走 JS 引擎兜底（用 jsoup 等价 JS 库或正则）。
- 状态：D9 已确认部分差异（见下）；D11 正则待确认。

#### D9 实测方言差异（xpath_selector_html_parser 3.0.1 vs JsoupXpath）
- 已支持：`//tag`、`//tag[@attr="val"]`、`//tag/@attr`、`//tag[1]`、`//tag[last()]`、`contains(@attr,"val")`、`[@attr^="val"]`/`[@attr$="val"]`/`[@attr*="val"]`（CSS 风格扩展）
- 不支持（查询失败→返回空结果）：
  - `[@attr]` 属性存在性谓词（JsoupXpath 支持）
  - `[@attr!=""]` 属性非空断言（JsoupXpath 支持）
- XML 内容处理：Android 对 `<?xml` 使用 Jsoup xmlParser（保留原始标签不强制 HTML 语义）；Dart `html` 包无独立 XML parser，统一用 HTML parse，可能对自闭合标签/命名空间处理不同
- 规则分割（&&/||/%%）：已对齐 RuleAnalyzer.splitRule 语义（引号/括号保护、首分隔符锁定），行为一致
- 缓解：不支持的谓词可用 `contains(@attr,"")` 或 `@attr="val"` 等价改写；无法改写的走 JS 兜底（待 E2）

### [D21] 内置 Web 服务局域网访问/防火墙
- 差异点：NanoHTTPD → shelf；桌面绑定 0.0.0.0 可能触发防火墙提示。
- 影响平台：Windows / macOS / Linux
- 影响：桌面 Web 服务局域网访问需放行防火墙。
- 降级/替代方案：默认 127.0.0.1；局域网模式提示用户放行。
- 状态：规划定。

### [D22] Linux 桌面环境差异（Wayland/托盘/依赖）
- 差异点：Wayland 下托盘/X11 特性差异；发行版 libmpv/webkit2gtk 版本差异。
- 影响平台：Linux
- 影响：托盘/WebView/视频在某些桌面环境异常。
- 降级/替代方案：AppImage 携带依赖；托盘降级；Wayland 兼容测试。
- 状态：待确认。

### [D46] ReviewRule TypeConverter 行为差异（C6）
- 差异点：原 Android `BookSource.Converters` 中 `ReviewRule` 的 TypeConverter 固定写入 `"null"` 字符串、读取时固定返回 `null`（未实现段评序列化）。Flutter C6 实现了完整的 `ReviewRule` JSON round-trip。
- 影响平台：五平台
- 影响：Flutter 侧写入的 `ReviewRule` JSON 数据在旧 Android 版本读取时会被忽略（固定返回 null）；旧 Android 数据中的 `"null"` 字符串在 Flutter 侧被安全降级为 `null`。单向兼容，无数据丢失。
- 降级/替代方案：保持 Flutter 完整实现；旧 Android 读取 Flutter 数据时忽略段评规则（与原行为一致）。
- 状态：已处理（C6）。

---

## 汇总

| 差异类型 | 数量 | 处理 |
|---|---|---|
| 仅 Android 能力在其他平台缺失 | D03/D04/D05/D16 | 桌面/移动替代或保留差异 |
| iOS 受限 | D06/D15 | 平台方案或 App Store 约束 |
| 桌面生态缺失 | D01/D02/D07/D08/D09/D12 | 替代 plugin/自研 bridge/降级 |
| 跨平台行为不一致 | D11/D13/D14/D17/D18/D19/D20/D21/D22 | 抽象层归一化 + 平台实现 |
| 待第五阶段实测确认 | D01/D02/D07/D08/D09/D10/D11/D12/D16/D19/D20/D22 | platform_bridge 阶段验证 |

> 本文件为活文档；第三~八阶段每发现新差异追加 [Dxx]。

---

## 第三阶段补充：UI 一比一迁移差异

### [D23] 阅读排版引擎须自研（无 Flutter 等价）
- 差异点：原 ReadView/PageView + ZhLayout(中文避头尾/标点压缩) + 6 PageDelegate(仿真/覆盖/滑动/滚动/无动画/平移) + TextMeasure 度量，依赖 Android Canvas/Paint。
- 影响平台：五平台（均需自研）
- 影响：Flutter 无现成中文排版+多翻页模式阅读库；不实现则阅读体验不可一比一。
- 降级/替代方案：自建 `reader_engine` 包，dart:ui Canvas + Paragraph + 自定义断行/度量 + 6 PageDelegate 自绘；仿真翻页用贝塞尔曲线+阴影着色器。
- 状态：待确认（仿真翻页曲线参数、字号/行距默认值需截图确认）。

### [D24] sora-editor → Flutter 编辑器降级
- 差异点：原 sora-editor(textmate 高亮/补全/折叠/搜索替换) 无 Flutter 等价。
- 影响平台：五平台
- 影响：书源编辑/代码编辑(CodeEditActivity/CodeDialog) 功能弱化。
- 降级/替代方案：re_editor + 自研 textmate 主题加载(assets/textmate 复用) + 搜索替换；补全/折叠降级或后续自研。
- 状态：待确认（re_editor 能力边界）。

### [D25] VectorDrawable → SVG/IconFont 转换
- 差异点：原 188 drawable 多为 VectorDrawable；Flutter 不直接支持 VectorDrawable XML。
- 影响平台：五平台
- 影响：图标需逐个转换为 SVG/IconFont/PNG。
- 降级/替代方案：批量转 SVG → flutter_svg；或构建 IconFont。
- 状态：待确认（逐图标转换工作量）。

### [D26] Preference XML → Flutter 设置页
- 差异点：原 res/xml/pref_*.xml(androidx.preference) 在 Flutter 无对应。
- 影响平台：五平台
- 影响：设置页需用 Flutter 组件重建。
- 降级/替代方案：自建 Preference 组件(view_preference*) + shared_preferences；expanded 双栏。
- 状态：规划定。

### [D27] 漫画 WebtoonRecyclerView → Flutter 自定义滚动
- 差异点：原 WebtoonRecyclerView + MangaLayoutManager + ScrollTimer + GestureDetectorWithLongTap + Grayscale/Epaper Transformation。
- 影响平台：五平台
- 影响：条漫连续滚动/变换需自研。
- 降级/替代方案：CustomScrollView + Sliver + 自定义手势 + 图片变换(ColorFiltered)。
- 状态：待确认（滚动性能与变换细节）。

### [D28] GSYVideoPlayer 控制器 → media_kit
- 差异点：原 GSY 控制器(video_layout_controller*/floating/switch_*) 含倍速/选集/悬浮/弹幕集成。
- 影响平台：五平台
- 影响：视频控制器 UI 需重做适配 media_kit。
- 降级/替代方案：media_kit_video + 自建控制器 + 弹幕层(DanmakuWidget) + 悬浮窗口。
- 状态：待确认（GSY 特性对齐度）。

### [D29] 阅读菜单/搜索菜单浮层布局
- 差异点：ReadMenu/SearchMenu 浮层依赖 Android FrameLayout 叠加 + 自定义动画。
- 影响平台：五平台
- 影响：浮层交互需 Flutter 重建。
- 降级/替代方案：Stack + AnimatedPositioned/Overlay + 自定义动画。
- 状态：待确认（动画参数需截图）。

### [D30] TitleBar / SelectActionBar / FastScrollRecyclerView 等自定义控件
- 差异点：原大量自定义 widget(TitleBar/SelectActionBar/FastScrollRecyclerView/ShadowLayout/DetailSeekBar/ReaderInfoBarView 等)。
- 影响平台：五平台
- 影响：需逐一用 Flutter 组件重建。
- 降级/替代方案：组件化重写（见 page_mapping_table §4.4）。
- 状态：规划定。

### [D31] 朗读高亮与文本选中光标
- 差异点：原 cursor_left/right 选择光标 + 朗读句高亮(highlight)依赖自绘 PageView。
- 影响平台：五平台
- 影响：选中/朗读高亮需自绘引擎支持。
- 降级/替代方案：自研阅读引擎内支持选区与高亮绘制。
- 状态：待确认（与 D23 同期实现）。

---

## 第四阶段补充：架构层差异

### [D32] JsExtensions 宿主 API 规模（102 方法）
- 差异点：原 `JsExtensions` 向 JS 暴露 102 个宿主方法（ajax/ajaxAll/connect/webView*/get/post/head/base64*/hex*/cookie/cacheFile/downloadFile/t2s/s2t/htmlFormat/encodeURI/timeFormat/getVerificationCode/importScript/openVideoPlayer/startBrowser 等）。Rhino 经 RhinoWrapFactory 桥接 Java 对象 + 协程桥。
- 影响平台：五平台
- 影响：Dart 侧须一比一重写 102 方法签名与语义，否则书源 JS 失效；其中 webView*/getVerificationCode/openVideoPlayer 依赖 UI/WebView，桌面降级。
- 降级/替代方案：`JsExtensions` 接口（pure Dart 可测）+ impl 注入 ScriptEngine 与各 service；webView* 桌面降级（见 D09）；不兼容写差异。
- 状态：待确认（102 方法逐个对齐 + 桌面降级子集）。

### [D33] Room 版本 v89 迁移规模
- 差异点：原 Room version=89，~34 迁移函数；非此前估计的 34 版本。
- 影响平台：五平台（迁移逻辑）
- 影响：drift 须翻译全部 v1..v89 迁移；老用户数据导入复杂。
- 降级/替代方案：drift Migration 逐条翻译 + schema 校验（app/schemas JSON）+ LegacyDbImporter 导入原 .db。
- 状态：待确认（每条迁移 SQL 逐条核对）。
- C1 记录：Flutter 新库 drift `schemaVersion` 从 1 起步；Room v89 不作为 C1 的 drift schemaVersion。C1 只建立 `app_metadata` 内部表和 migration strategy 占位，Room v89 兼容、旧库读取和 LegacyDbImporter 留后续 C batch。

### [D34] 协程结构化并发取消语义
- 差异点：Kotlin 结构化并发（Coroutine 作用域自动取消子任务）在 Dart 无直接等价。
- 影响平台：五平台
- 影响：搜索/预下载/章节加载的取消传播需显式实现。
- 降级/替代方案：CancelableToken/Future + Controller dispose 显式取消；Isolate 隔离 CPU 任务。
- 状态：待确认（取消边界细节）。

### [D35] Int64 在 JS 引擎边界精度
- 差异点：Book.group(Long 位标记)、时间戳 Int64 在 JS（number）边界可能丢精度。
- 影响平台：五平台（JS 引擎）
- 影响：位标记分组/大时间戳经 JS 可能错误。
- 降级/替代方案：JS 边界用字符串/BigInt 传递；宿主侧再转 Int64。
- 状态：待确认。

### [D36] 状态管理迁移（LiveEventBus + 全局单例 → Riverpod）
- 差异点：原 LiveEventBus 跨页事件 + 全局单例（App/AppConfig）→ Riverpod provider/Stream。
- 影响平台：五平台
- 影响：事件时序、生命周期（autoDispose）需对齐；桌面多窗口 provider 隔离。
- 降级/替代方案：eventBusProvider（Stream 广播）+ get_it 引擎单例；多窗口独立 ProviderContainer。
- 状态：待确认（事件清单与多窗口隔离）。

### [D37] 阅读器引擎须纯 Dart 自绘（无第三方库）
- 差异点：原 ReadView/PageView/ZhLayout/TextMeasure/6 PageDelegate 依赖 Android Canvas/Paint；Flutter 无等价阅读库。
- 影响平台：五平台
- 影响：阅读引擎为最大自研工作量。
- 降级/替代方案：reader_engine 包，dart:ui Canvas + Paragraph + 自定义断行/度量/6 delegate 自绘（D23 同）。
- 状态：待确认（仿真翻页参数、排版默认值）。

---

## 第五阶段补充：平台桥接差异

### [D38] flutter_js 桌面成熟度待实测
- 差异点：flutter_js 基于 QuickJS FFI，知识支持五平台，但桌面（W/m/L）稳定性/FFI 库成熟度未实测。
- 影响平台：Windows / macOS / Linux
- 影响：若桌面不可用，须 fallback 自研 `legado/js_engine` 原生 JS 桥，增加工作量。
- 降级/替代方案：首选 flutter_js；桌面 fallback 自研桥（JavaScriptCore on macOS/iOS、QuickJS on Windows/Linux），Dart 侧 ScriptEngine 接口不变。
- 状态：E2 已接入 flutter_js 0.8.7，实现 FlutterJsScriptEngine + capability 探测。Linux runtime 真实验证通过（LIBQUICKJSC_TEST_PATH 指向 flutter_js 自带预编译 libquickjs_c_bridge_plugin.so，QuickJsRuntime2 + eval 1+1=2 + JSON/function/error 全通过，825 passed 2 skipped）。flutter build linux --debug 因 tray_manager 缺 ayatana-appindicator3-dev 失败（与 flutter_js 无关）。Android/iOS/macOS/Windows 未在本环境构建。

### [D39] 桌面 WebView 首选 flutter_inappwebview（含 headless）
- 差异点：第二阶段初判桌面 WebView 须自研 PV；第五阶段实测发现 flutter_inappwebview 支持 Windows/macOS/Linux + headless（利于 BackstageWebView），优于 webview_flutter。
- 影响平台：Windows / macOS / Linux
- 影响：若 flutter_inappwebview 桌面稳定，可减少自研 PV 工作量并恢复 BackstageWebView 桌面能力。
- 降级/替代方案：首选 flutter_inappwebview 五平台；桌面不稳定→自研 PV（WebView2/WKWebView/WebKitGTK）。
- 状态：待实测。

### [D40] BackstageWebView 桌面 headless 待实测
- 差异点：BackstageWebView 无头抓取桌面依赖 flutter_inappwebview headless 或自研无头 WebView。
- 影响平台：Windows / macOS / Linux
- 影响：书源登录/动态抓取桌面可能受限。
- 降级/替代方案：flutter_inappwebview headless；不可用→`headlessLoad` 返回 `WV_NOT_SUPPORTED`，Dart 降级 dio+JS 或可见 WebView 窗口（D09）。
- 状态：待实测。

### [D41] audio_service 桌面 MediaSession 待实测
- 差异点：audio_service 桌面 MediaSession 支持待确认；不支持则全自研 `legado/media_session`（SMTC/NowPlaying/MPRIS）。
- 影响平台：Windows / macOS / Linux
- 影响：桌面锁屏/系统媒体控制实现路径未定。
- 降级/替代方案：audio_service 桌面不可用→自研 MC+EC（setMetadata/setPlaybackState/onMediaKey）。
- 状态：待实测。

### [D42] 桌面 ExternalApi 经 WebService HTTP 替代 ContentProvider
- 差异点：Android ContentProvider 对外 API 在桌面无等价；第五阶段定案桌面复用 WebService（shelf）暴露等价 HTTP API。
- 影响平台：Windows / macOS / Linux（iOS 受限）
- 影响：外部应用调用方式变化（ContentProvider URI → HTTP/URL scheme）。
- 降级/替代方案：Android 保留 ContentProvider；桌面 shelf HTTP API（/api/book 等）+ URL scheme；iOS URL scheme 受限。
- 状态：待确认（外部调用方适配）。

### [D43] Linux MPRIS/DBus 与 Wayland 托盘
- 差异点：Linux MediaSession 经 MPRIS（DBus）；Wayland 下托盘 StatusNotifier 不稳。
- 影响平台：Linux
- 影响：Linux 媒体控制/托盘在某些桌面环境异常。
- 降级/替代方案：MPRIS 经 DBus；托盘 Wayland 降级（仅窗口/快捷键）。
- 状态：待实测。

### [D44] PROCESS_TEXT 桌面无等价
- 差异点：Android PROCESS_TEXT（选中文字分享到应用）桌面无等价。
- 影响平台：Windows / macOS / Linux（iOS 无）
- 影响：桌面无法接收系统级选中文本。
- 降级/替代方案：桌面经剪贴板/URL scheme/文件分享降级；移动 receive_sharing_intent。
- 状态：规划定（差异保留）。

### [D45] 旧 Android 数据库导入仅 Android
- 差异点：LegacyDbImporter 仅 Android 需要（原 io.legado.app .db）；桌面/新装跳过。
- 影响平台：Android（仅）
- 影响：Android 老用户首次启动需导入旧库。
- 降级/替代方案：FileService+PathService(legacyDbPath)+PermissionService 支持；读原 .db→字段映射→写 drift 最新 schema（不走迁移链）。
- 状态：待确认（跨版本字段映射）。

### [D47] Flutter C2 核心表不是 Room v89 全量表
- 差异点：C2 只建立文本阅读主链路核心 drift schema，表名和边界按 Flutter 新库稳定性调整；例如原 Android `chapters` 在 Flutter 中为 `book_chapters`，正文缓存新增 `book_chapter_contents`，并未复刻 Room v89 全量表。
- 影响平台：五平台
- 影响：新装 Flutter 库可使用 C2 schema；旧 Android 数据库不能通过 schemaVersion=2 直接升级或读取。
- 降级/替代方案：Room v89 兼容、字段过滤、旧库读取与导入留给 C7-C9 / LegacyDbImporter；C2 文档记录字段忽略和 out-of-scope 范围。
- 状态：规划定（C2 记录）。




---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 变更时间：2026/07。本轮 Flutter 全平台版本**只保留**：书架、书源管理/编辑、书源规则解析、JS 书源兼容、搜索、书籍详情、目录、正文获取、文本阅读、阅读设置、本地文本/epub/pdf 导入、备份恢复、WebView 登录/调试（书源必需）、Web 服务（书源编辑/调试/导入导出必需）。
> **不迁移**：漫画、音频、视频、TTS/听书/朗读、歌词、弹幕、独立音视频后台、完整 MediaSession、漫画/音视频缓存、与上述强绑定的页面/组件/Service/Receiver/通知/快捷入口。
> 历史差异不删除，仅标记关闭原因。

## 新增范围变更记录
### [D69] 范围缩减：仅找书/管理书/文本阅读
- 差异点：本轮 Flutter 版本范围缩减，移除漫画/音频/视频/TTS/弹幕/歌词。
- 影响平台：五平台
- 影响：大幅缩减工作量与依赖；产品主线 = 找书→加书架/管理→目录/正文→文本阅读。
- 降级/替代方案：见各文档「范围变更 v2」节。
- 状态：规划定。

### [D70] dio 拦截器模型与 OkHttp 差异（D2 记录）
- 差异点：OkHttp 区分 `addInterceptor`（应用拦截器）与 `addNetworkInterceptor`（网络拦截器，每个重试/重定向都执行）；dio 仅有 `interceptors`（等价应用拦截器），无网络拦截器概念。Android `HttpHelper.kt` 的 cookieJar 用 `addNetworkInterceptor` 实现，dio 中需用普通拦截器替代。
- 影响平台：五平台
- 影响：cookie 持久化（D3）在 dio 中需用普通拦截器 + 手动 load/save，不能依赖网络拦截器的重试感知行为。DecompressInterceptor 的实际解压依赖 `dart:io` HttpClient `autoUncompress`（默认 true），而非手动 GZIPInputStream/InflaterInputStream；行为基本等价，但 raw deflate（非 zlib 包装）边界情况可能不同。
- 降级/替代方案：D3 cookie 拦截器用普通 dio interceptor 实现 load/save；DecompressInterceptor 负责头管理，字节解压委托 autoUncompress。
- 状态：D2 实现定；D3 cookie 行为待 D3 验证。

## 第六阶段补充：C4 DAO batch 1 实现差异

### [D48] drift 数据类命名（复数转单数）与原 Android 不一致
- 差异点：drift 对表名 `Cookies` 自动生成的数据类为 `Cooky`（drift 复数转单数规则），与原 Android `Cookie` 不一致；同样 `Books` → `Book`、`BookSources` → `BookSource` 等。
- 影响平台：五平台（仅命名，无运行时差异）
- 影响：DAO/Repository/UI 层引用数据类名须按 drift 规则；迁移代码与原 Android 命名不能直接对应。
- 降级/替代方案：在 DAO 文件顶部注释标注表→数据类映射；Repository/UI 层按 drift 生成的类名引用；不强行重命名数据类（drift 不支持自定义数据类名）。
- 状态：已确认（C4 实现）。

### [D49] drift `insertOnConflictUpdate` 不支持非主键 UNIQUE 约束
- 差异点：原 Android Room `@Insert(onConflict = REPLACE)` 支持任意 UNIQUE 约束替换；drift 的 `insertOnConflictUpdate` 仅在主键冲突时触发 update，对非主键 UNIQUE（如 `books.UNIQUE(name,author)`、`book_chapter_contents.UNIQUE(book_url,chapter_url)`）不生效。
- 影响平台：五平台
- 影响：DAO upsert 需改用 `InsertMode.insertOrReplace`，否则非主键 UNIQUE 冲突时数据重复或抛异常。
- 降级/替代方案：非主键 UNIQUE 场景使用 `InsertMode.insertOrReplace`；主键冲突场景可保留 `insertOnConflictUpdate`。
- 状态：已确认（C4 实现）。

### [D50] drift `BoolIntConverter` 列在 where 条件中需用 int 字面量
- 差异点：drift 的 `BoolIntConverter` 将 `bool` 列映射为 SQLite `INTEGER`（0/1），但 `where` 条件中不能直接传 `bool`，必须传 `int`（0/1），否则 drift 类型检查失败。
- 影响平台：五平台
- 影响：DAO 查询 `enabled` 等布尔字段时，where 条件需写 `t.enabled.equals(1)` / `t.enabled.equals(0)`，而非 `equals(true)` / `equals(false)`。
- 降级/替代方案：DAO 内封装 `enabledTrue()`/`enabledFalse()` 辅助方法，或文档约定 where 中用 int 字面量。
- 状态：已确认（C4 实现）。

### [D51] drift `DatabaseAccessor.delete` 方法名冲突
- 差异点：drift 的 `DatabaseAccessor`（DAO 基类）已有 `delete(table)` 方法，DAO 内自定义 `delete(...)` 方法会冲突或遮蔽。
- 影响平台：五平台
- 影响：DAO 的删除方法不能直接命名为 `delete`，需重命名。
- 降级/替代方案：DAO 删除方法重命名为 `deleteByKey`/`deleteByUrl`/`deleteById`/`deleteByBookUrl` 等。
- 状态：已确认（C4 实现）。

## 第七阶段补充：C5 DAO batch 2 实现差异

### [D52] 中文分组排序简化（C5 记录）
- 差异点：Android `BookSourceDao.allGroups()` / `ReplaceRuleDao.allGroups()` 使用 `cnCompare`（pinyin 排序），Flutter 使用默认 `String.compareTo`。
- 影响平台：五平台（仅排序顺序，无运行时差异）
- 影响：分组列表的排序顺序可能与 Android 不一致（如中文字符按 Unicode 而非拼音排序）。
- 降级/替代方案：后续如需 pinyin 排序，可引入 `pinyin` package；当前简化处理。
- 状态：已确认（C5 实现）。

### [D53] BookSourcePart 视图未实现（C5 记录）
- 差异点：Android `BookSourceDao` 查询 `book_sources_part` 视图（BookSourcePart 的投影），Flutter 直接查 `book_sources` 表返回完整 `BookSource` 行。
- 影响平台：五平台
- 影响：Flutter 返回的数据行包含完整字段，Android 只返回部分字段。对 DAO/API 调用方无影响（完整数据是超集）。
- 降级/替代方案：Flutter 不创建视图，直接查完整行；如需投影可后续添加 drift view。
- 状态：已确认（C5 实现）。

### [D54] BookGroup 位标记分组分发未实现（C5 记录）
- 差异点：Android `BookDao.flowByGroup(groupId)` 用位标记分发查询（root/all/local/audio/video/netNone 等虚分组），Flutter 用 `book_group_members` 表替代位标记，不实现虚分组分发。
- 影响平台：五平台
- 影响：Flutter 不支持 `BookGroup.IdRoot`/`IdAll`/`IdLocal`/`IdAudio`/`IdVideo` 等虚分组查询。书架分组逻辑需在 Repository/UI 层自行组合查询。
- 降级/替代方案：Repository/UI 层用 `watchAll()` + Dart 端过滤实现虚分组语义。
- 状态：已确认（C5 实现）。

### [D55] drift `selectOnly` 不支持 `having` 子句（C5 记录）
- 差异点：drift 的 `selectOnly` / `JoinedSelectStatement` 不直接支持 SQL `HAVING` 子句。Android Room 可直接用 `@Query` 写 `HAVING`。
- 影响平台：五平台
- 影响：需要 HAVING 的查询需改用 Dart 端过滤或 `customSelect` 原始 SQL。C5 `hasDuplicateOrder` 改为查全部 customOrder 后在 Dart 端去重比较。
- 降级/替代方案：使用 `customSelect` 原始 SQL 或 Dart 端过滤。
- 状态：已确认（C5 实现）。

### [D56] ReadRecordShow 聚合结果为独立 Dart 类（C5 记录）
- 差异点：Android `ReadRecordShow` 是 Room `@DatabaseView` 查询结果（对应 SQL 视图），Flutter 的 `ReadRecordShow` 是独立 Dart 类（非 drift 生成），由 `selectOnly` + `groupBy` + 聚合表达式构造。
- 影响平台：五平台
- 影响：Flutter 的 `ReadRecordShow` 不可直接 update/insert/delete（Android 的也不可，因为它是视图投影）。
- 降级/替代方案：独立 Dart 类，无 drift 注解，仅用于查询结果传递。
- 状态：已确认（C5 实现）。

## 第七阶段补充：D3 cookie 持久化实现差异

### [D57] eTLD+1 域名提取使用启发式近似而非完整 PublicSuffixDatabase
- 差异点：Android `NetworkUtils.getSubDomain` 使用 OkHttp `PublicSuffixDatabase.getEffectiveTldPlusOne(host)` 计算二级域名（eTLD+1），内置完整公共后缀列表；Flutter 无等价离线库，D3 用一份常见两段 TLD 后缀表（`com.cn`/`co.uk` 等 ~30 条）做启发式近似，命中取最后三段，否则取最后两段。
- 影响平台：五平台（仅 cookie 域名归类，无运行时差异）
- 影响：极少数非常见多段 TLD（如某些 ccTLD 二级域）可能归类为最后两段而非三段，导致 cookie 域名 key 与 Android 略有差异；不影响 cookie 读写主链路功能（cookie 仍按一致的 key 存取）。
- 降级/替代方案：如需完整对齐，后续可引入 `public_suffix` Dart 包；当前近似覆盖主链路常见书源域名。
- 状态：已确认（D3 实现）。

### [D58] cookie 持久化未使用 dio_cookie_jar，改用自定义 CookieInterceptor
- 差异点：迁移计划 D3 原列「dio_cookie_jar + drift CookieDao」，实际未引入 `dio_cookie_jar`/`cookie_jar` 依赖；改为自定义 `CookieInterceptor` + `CookieStore`，对齐 Android `CookieManager`/`CookieStore` 的按域名存合并字符串模型（复用 C4 `cookies` 表 schema：`url` + `cookie` 文本）。
- 影响平台：五平台
- 影响：`dio_cookie_jar` 的 `PersistCookieJar` 按 Cookie 对象（name/value/domain/path/expires 等）存储，与现有 `cookies` 表（按域名存合并字符串）schema 不匹配；自定义实现保持 schema 一致，且与 Android 行为对齐（持久/会话分离、4096 trim、按 eTLD+1 归并）。
- 降级/替代方案：若后续需标准 CookieJar 语义（如 WebView 双向同步 H5），可在 H5 引入 `dio_cookie_jar` 适配层，与 D3 CookieStore 并存。
- 状态：已确认（D3 实现）。

### [D59] Set-Cookie 解析仅取 name/value 与持久标记，未解析完整属性
- 差异点：Android 使用 OkHttp `Cookie.parseAll` 解析 Set-Cookie 全部属性（domain/path/expires/maxAge/secure/httpOnly/sameSite）；D3 的 `_parseSetCookie` 仅提取首段 `name=value` 与是否持久（含 `Expires`/`Max-Age`），不解析 domain/path/sameSite 等属性。
- 影响平台：五平台
- 影响：cookie 按 eTLD+1 统一归并存储，不按 Set-Cookie 的 domain/path 属性细分；对绝大多数书源场景足够（书源请求按二级域名共享 cookie），但不支持 path 级别隔离与 SameSite 策略。
- 降级/替代方案：如需完整属性，后续可扩展 `_parseSetCookie` 解析 domain/path；当前对齐 Android `CookieStore` 的按域名合并存储行为。
- 状态：已确认（D3 实现）。

## 第七阶段补充：D6 AnalyzeUrl 实现差异

### [D60] getSubDomain 简化实现（不使用 PublicSuffixDatabase）
- 差异点：原 Android 使用 Google Guava `PublicSuffixDatabase.get().getEffectiveTldPlusOne(host)` 处理复杂域名后缀（如 `.com.cn`、`.co.uk`）；Flutter 侧 D6 简化为仅去除 `www.` 前缀。
- 影响平台：五平台（仅 cookie 域名匹配差异）
- 影响：对于非 `www` 前缀的子域名（如 `api.example.com`）或多级 TLD（如 `example.com.cn`），子域名提取结果与原 Android 不一致，可能导致 cookie 保存/读取域不匹配。
- 降级/替代方案：D3（cookie 持久化）实现时引入 `public_suffix` Dart 包补充完整 TLD 处理；或书源实测后按需补充。
- 状态：D6 实现定；D3 cookie 行为待 D3 验证。

### [D61] 非 UTF-8 charset 编码兼容（E5 已关闭）
- 差异点：原 Android `encodeParams`/响应解码使用 JVM `Charset`。Flutter 侧现通过统一 `LegacyCharset` 支持 UTF-8、ISO-8859-1、GBK、完整 GB18030 与 Big5，并用于 AnalyzeUrl query/form 编码和 E5 响应解码。
- 影响平台：五平台
- 影响：上述常用书源编码已按原始字节处理；未知 charset 明确返回 conversionError，不再静默按 UTF-8 解码产生乱码。
- 降级/替代方案：其他 JVM charset 仍需按真实书源证据显式扩展，不做无提示回退。
- 状态：已关闭（真实 QuickJS + 本地 HTTP 响应测试及请求参数字节测试）。

### [D62] AnalyzeUrl JS 需要显式异步 evaluator
- 差异点：原 Android AnalyzeUrl 通过 Rhino 执行 `<js></js>`/`@js:`/`{{js}}`/`UrlOption.js`/`UrlOption.bodyJs` 等 JS 块；Flutter 同步 `parse()` 遇到 JS 明确失败；E5 网络链路使用 `parseAsync()` 和真实 QuickJS evaluator 执行全部阶段。
- 影响平台：五平台
- 影响：脱离 E5/F1 直接调用同步 `parse()` 的代码必须选择 `parseAsync()` 并注入 evaluator；不会静默保留 JS 原文。
- 降级/替代方案：无静默降级。
- 状态：E5 已关闭 stub 风险；同步 API 保留明确失败语义。

### [D63] ConcurrentRateLimiter 全局记录表非持久化
- 差异点：原 Android `ConcurrentRateLimiter.concurrentRecordMap` 为 JVM 静态 ConcurrentHashMap（进程级）；Flutter 侧 D6 `ConcurrentRateLimiter.records` 为静态 Map（isolate 级），同一 isolate 内共享。
- 影响平台：五平台
- 影响：不同 isolate 间的书源并发计数不共享（如主 isolate 与后台任务 isolate）；与原 Android JVM 行为基本一致（JVM 内共享）。
- 降级/替代方案：如后续后台任务需跨 isolate 共享并发计数，改用 `isolate_name_server` 或平台 channel 同步。
- 状态：D6 实现定；待后台任务（D3/I 阶段）验证。

### [D64] D8 JSoupParser 规则拆分简化（引号/括号平衡未处理）
- 差异点：原 Android `RuleAnalyzer.kt` 的 `splitRule` 方法处理引号内的分隔符（`&&`/`||`/`%%`/`@`）和括号平衡（`[]`/`()`），避免误拆。D8 JSoupParser 使用简化版 `_splitRuleCombine`（直接 `String.split`），不处理引号/括号内的分隔符。
- 影响平台：五平台
- 影响：包含引号或括号内 `&&`/`||`/`%%`/`@` 的书源规则可能被错误拆分，导致解析失败。
- 降级/替代方案：F1 迁移 `RuleAnalyzer` 后替换 `_splitRuleCombine`；当前简化版覆盖绝大多数常见书源规则（不含引号内分隔符）。
- 状态：已确认（D8 实现）；F1 修复。

### [D65] html package CSS selector 与 JSoup 方言差异
- 差异点：`html` package（Dart）的 CSS selector 引擎基于 `csslib`，与 JSoup 的 selector 方言存在差异。例如 JSoup 支持 `:contains(text)`、`:matches(regex)` 等扩展伪类，`html` package 不支持；`:nth-child(n)` 等标准伪类支持度可能不同。
- 影响平台：五平台
- 影响：使用 JSoup 扩展 selector 的书源规则解析失败。
- 降级/替代方案：不兼容项走 JS 引擎兜底（用 jsoup 等价 JS 库）；标准 CSS selector 子集正常工作。
- 状态：待确认（D20 补充）；F1/G 阶段实测。

## D10 差异：JsonPath 解析器与原 Android 差异

### [D66] json_path 包与 Jayway JsonPath 库差异
- 差异点：原 Android 使用 Jayway JsonPath（JVM），Flutter 使用 `json_path` 纯 Dart 包（RFC 9535）。两者在标准路径语法上一致，但边界行为略有不同：json_path 的 `readValues()` 始终返回所有匹配值的扁平迭代器，而 Jayway 的 `ctx.read<Any>(rule)` 对单值路径返回标量、对多值路径返回 List。
- 影响平台：五平台（仅 API 行为，无运行时差异）
- 影响：getString/getStringList/getElements 实现统一使用 readValues，对单值和多值路径行为一致；原 Android 的 getObject/getList 使用 `ctx.read<ArrayList<Any>>` 对非 List 结果会抛异常，本实现不抛异常。
- 降级/替代方案：已在 JsonPathParser 中统一处理，单值返回单元素列表。
- 状态：已确认（D10 实现）。

### [D67] 规则分割器自包含实现（不依赖 D11 RuleAnalyzer）
- 差异点：原 Android AnalyzeByJSonPath 使用 RuleAnalyzer.splitRule 进行 `&&`/`||`/`%%` 分割，RuleAnalyzer 计划在 D11 实现。D10 自包含实现了平衡分割器（_splitRule/_findFirstOperator/_splitByOperator），逻辑与 RuleAnalyzer.chompCodeBalanced 对齐（尊重 `[]`/`()`/引号嵌套），但 API 独立。
- 影响平台：五平台
- 影响：D10 的分割器是 JsonPathParser 私有实现；D11 实现 RuleAnalyzer 后，可选择替换或保留。功能等价。
- 降级/替代方案：保留 D10 私有分割器；D11 RuleAnalyzer 作为通用工具供 F1 AnalyzeRule 使用。
- 状态：已确认（D10 实现）。

### [D68] 内嵌规则 `{$.rule}` 替换语义
- 差异点：原 Android RuleAnalyzer.innerRule 使用 code-balanced（chompCodeBalanced）匹配 `{$.rule}`，尊重 `[]` 嵌套和引号。D10 实现了等价的 _chompCodeBalanced + _substituteNestedRules。当内嵌规则求值为空时，原 Android 会跳过 `{$.rule}` 并回退到直接 JsonPath 读取（可能失败）；D10 行为一致。
- 影响平台：五平台
- 影响：内嵌规则替换语义与原 Android 对齐。
- 降级/替代方案：无。
- 状态：已确认（D10 实现）。

## 归档差异（Closed by scope reduction）
> 保留记录，标注关闭原因；不删除。

| 差异 | 关闭原因 |
|---|---|
| D11 系统 TTS 行为差异 | Closed by scope reduction（TTS/朗读不迁移） |
| D12 MediaSession 桌面实现差异 | Closed by scope reduction（MediaSession 仅服务音视频/TTS，不迁移） |
| D15 悬浮播放器 iOS 受限 | Closed by scope reduction（视频悬浮不迁移） |
| D27 漫画 WebtoonRecyclerView 自研 | Closed by scope reduction（漫画不迁移） |
| D28 GSYVideoPlayer→media_kit | Closed by scope reduction（视频不迁移） |
| D31 朗读高亮与文本选中光标 | 部分关闭：朗读高亮 Closed by scope reduction；选区/书签/搜索定位高亮保留（非 TTS） |
| D40 BackstageWebView 桌面 headless | 保留（书源登录/调试必需） |
| D43 Linux MPRIS/DBus/Wayland 托盘 | 部分关闭：MPRIS(MediaSession) Closed by scope reduction；托盘保留（Web 服务/后台） |

## 第七阶段补充：D11 RegexParser 实现差异

### [D71] RegexParser 三方法语义与 AnalyzeByRegex 映射
- 差异点：原 Android `AnalyzeByRegex` 仅提供 `getElement`/`getElements` 两个方法（返回组列表），不提供 `getString`/`getStringList`；`AnalyzeRule.getStringList` 中 Regex 模式实际走 `else -> rule`（返回规则字符串本身），未调用 AnalyzeByRegex。D11 的 RegexParser 为对齐 D7 Parser 抽象（getString/getStringList/getElements 三方法），为 Regex 模式补齐了 getString/getStringList 语义。
- 影响平台：五平台
- 影响：RegexParser.getString 返回末尾正则首个匹配（有捕获组返回组 1，否则返回组 0）；getStringList 返回所有匹配的组 1/组 0。与原 Android `AnalyzeRule.getStringList` 对 Regex 的 `else -> rule` 行为不同——原行为几乎不使用 Regex getStringList，D11 补齐为可用语义，后续 F1 AnalyzeRule 实现时需确认是否保留此增强。
- 降级/替代方案：保留 D11 增强语义；若 F1 发现书源依赖原 `else -> rule` 行为，在 AnalyzeRule 层单独处理，不影响 RegexParser。
- 状态：已确认（D11 实现）。

### [D72] RegexParser getElements 对齐 AnalyzeByRegex.getElements
- 差异点：D11 `getElements` 对齐 `AnalyzeByRegex.getElements`，末尾正则每条匹配返回全部捕获组 `[0..groupCount]`（组 0 = 整段匹配，未参与的可选组返回空字符串 `''`），与 Java `resM.group(g) ?: ""` 行为一致。
- 影响平台：五平台
- 影响：无行为差异，一比一对齐。
- 降级/替代方案：无需。
- 状态：已确认（D11 实现）。

## 仍然有效（新范围内保留）的差异
D01 Cronet、D02 Firebase 桌面、D03 QS 磁贴、D04 S Pen、D05 电池白名单、D06 iOS 不可自更新、D07 rar/7z、D08 AVIF（仅阅读封面，非漫画）、D09 BackstageWebView 桌面（书源登录/调试）、D10 ContentProvider 桌面 IPC、D13 文件路径/权限、D14 前台服务/保活（仅下载/缓存/Web 服务/导入导出）、D16 多图标、D17 cleartext/ATS、D18 桌面代理、D19 JS 引擎行为、D20 XPath/正则方言、D21 Web 服务防火墙、D22 Linux 桌面环境（托盘/依赖）、D23 阅读器自研、D24 sora→Flutter 编辑器、D25 VectorDrawable、D26 Preference XML、D29 阅读菜单浮层、D30 自定义控件、D32 JsExtensions 102 方法、D33 Room v89、D34 协程取消、D35 Int64 精度、D36 状态管理、D37 阅读器纯 Dart 自绘、D38 flutter_js 桌面、D39 桌面 WebView、D41 audio_service 桌面(Closed)、D42 桌面 ExternalApi HTTP、D44 PROCESS_TEXT 桌面、D45 旧库导入。

## C7 差异：legacy Room v89 schema mapping 与 Flutter drift 的结构差异

### [D73] Room v89 schema 与 Flutter drift schema 完全独立
- 差异点：legacy Room schema version=89（`legacyRoomSchemaVersion` 常量），Flutter drift schemaVersion=3（`DatabaseConstants.currentSchemaVersion`）。两者是完全独立的版本号空间：Room v89 是旧 Android 库的 schema 版本，包含 1-89 共 88 次迁移（含 9 次 fallbackToDestructiveMigrationFrom + 34 次 AutoMigration 43-89）；Flutter drift 从 v1 起步，C1→v1、C2→v2、C3→v3。C7 不通过 drift migration 直接升级到 89，也不把 drift schemaVersion 改成 89。
- 影响平台：五平台（仅 schema 元数据，无运行时差异）
- 影响：LegacyDbImporter（C9）需要独立处理 v89→Flutter v3 的表/字段映射，不依赖 drift 的 onUpgrade 链。
- 降级/替代方案：C7 建立的 `legacyRoomSchema` 元数据 + `columnMappings()` 为 C9 提供映射基础；C8 schema diff 对比 legacy 与 drift 的差异。
- 状态：已确认（C7 实现）。

### [D74] legacy 表名与 Flutter drift 表名不完全一致
- 差异点：部分 legacy Room 表名与 Flutter drift 表名不同，需要名称映射：
  - `chapters`（Room）→ `book_chapters`（drift）：避免与通用 chapters 混淆
  - `search_keywords`（Room）→ `search_history`（drift）：语义更清晰
  - `caches`（Room）→ `cache_entries`（drift）：避免与 dart cache 概念混淆
  - 其余表名一致：books / book_groups / book_sources / replace_rules / searchBooks / cookies / bookmarks / txtTocRules / readRecord
- 影响平台：五平台（仅导入时名称映射）
- 影响：C9 LegacyDbImporter 必须使用 `flutterTableFor(legacyName)` 查询目标表名，不能假设名称一致。
- 降级/替代方案：`legacy_room_mapping.dart` 提供 `flutterTableFor()` / `flutterColumnFor()` 查询函数。
- 状态：已确认（C7 实现）。

### [D75] legacy 主键策略与 Flutter drift 不完全一致
- 差异点：
  - `book_groups.groupId`（Long PK）→ `book_groups.id`（Int64 PK）：字段重命名
  - `bookmarks.time`（Long PK）→ `bookmarks.id`（autoIncrement PK）：Flutter 重构为自增 id，time 改为 created_at 列
  - `replace_rules.id`（Long autoGenerate PK）→ `replace_rules.id`（Int autoIncrement PK）：Long→Int，可能截断超大 id（实际不会发生，id 用 currentTimeMillis）
  - `chapters` 复合 PK (url, bookUrl) → `book_chapters` 自增 id + UNIQUE(book_url, chapter_url)：Flutter 用自增 id 作为 PK，原复合键改为唯一约束
  - `searchBooks.bookUrl`（String PK）→ `searchBooks.bookUrl`（String PK）：一致
  - `readRecord` 复合 PK (deviceId, bookName) → 一致
- 影响平台：五平台（仅导入时主键处理）
- 影响：C9 导入 bookmarks 时需丢弃 time 作为 PK 的语义，改用 autoIncrement；导入 chapters 时原 (url, bookUrl) 复合键转为 UNIQUE 约束。
- 降级/替代方案：`legacy_room_mapping.dart` 标记了这些差异，C9 按映射处理。
- 状态：已确认（C7 实现）。

### [D76] legacy 部分字段标记为 deferredToLaterBatch
- 差异点：部分 in-scope legacy 表的字段在 Flutter drift schema 中没有对应列，C7 标记为 `deferredToLaterBatch`，由 C8 决定是否扩展 Flutter schema 或在导入时丢弃：
  - `books`：customCoverUrl / customIntro / charset / lastCheckCount / durVolumeIndex / chapterInVolumeIndex / originOrder / variable / readConfig / syncTime / wordCount（11 字段）
  - `book_sources`：bookUrlPattern / jsLib / enabledCookieJar / concurrentRate / loginUi / loginCheckJs / coverDecodeJs / bookSourceComment / respondTime / weight / exploreScreen / ruleExplore / eventListener / customButton（14 字段）
  - `chapters`：tag / start / end / startFragmentId / endFragmentId / variable（6 字段）
  - `bookmarks`：time / bookName / bookAuthor（3 字段，因 Flutter 重构为 bookUrl FK）
- 影响平台：五平台（仅导入时字段处理）
- 影响：这些字段在 legacy 库中有数据，但 Flutter schema 暂未存储。C9 导入时需决定：丢弃（数据丢失）、扩展 schema（C8）、或存入 JSON 扩展列。
- 降级/替代方案：C8 schema diff 将生成完整差异报告；C9 按报告决定每个字段的处理策略。
- 状态：待确认（C8/C9 决策）。

### [D77] BookChapterReview / ReplaceBook / BookProgress / ReadRecordShow 不是 Room 持久化对象
- 差异点：原 Android `data/entities/` 下有 4 个 data class 没有 @Entity 注解，不是 Room 持久化对象：`BookChapterReview`（段评关联）、`ReplaceBook`（替换书籍临时对象）、`BookProgress`（WebDav 同步进度）、`ReadRecordShow`（阅读记录展示）。它们在 model_mapping_table.md 中被列出但实际不进入数据库。
- 影响平台：五平台
- 影响：C7 legacy schema 不包含这 4 个对象；C9 LegacyDbImporter 无需处理它们。
- 降级/替代方案：无。
- 状态：已确认（C7 勘误）。

## E3 差异：JsExtensions 范围重判与分批规划

### [D78] JsExtensions 方法总数口径
- 差异点：Android `JsExtensions.kt` 有 67 唯一方法（102 含重载），`JsEncodeUtils.kt` 有 27 唯一方法（30 含重载），总计 94 唯一方法 / 132 含重载。文档中 "102 方法" 指 JsExtensions.kt 自身含重载的方法签名数，不含 JsEncodeUtils。
- 影响平台：五平台
- 影响：E3 catalog 覆盖 94 唯一方法，E4-E7 实现时按 catalog 分批。
- 状态：已确认（E3 实现）。

### [D79] openVideoPlayer 明确 outOfScope
- 差异点：Android `JsExtensions.openVideoPlayer` 打开内置视频播放器，属于视频功能。MVP 不迁移音视频，catalog 标记 `outOfScope` + `excluded`，不实现。
- 影响平台：五平台
- 影响：书源 JS 中调用 `java.openVideoPlayer()` 的规则在 Flutter 端不可用，需在 E8 异常处理中返回错误或空值。
- 降级/替代方案：无（MVP 排除视频）。
- 状态：已确认（E3 实现）。

### [D80] t2s/s2t 是中文繁简转换，非听书 TTS
- 差异点：Android `JsExtensions.t2s` / `s2t` 是繁体↔简体中文转换（`ChineseUtils.t2s` / `s2t`），不是听书 TTS（语音朗读）。catalog 标记 `inScope` + `E6`，reason 明确 "非听书 TTS"。
- 影响平台：五平台
- 影响：t2s/s2t 在 E6 实现为纯 Dart 中文转换，不引入 TTS 依赖。
- 降级/替代方案：纯 Dart 中文转换表或第三方包。
- 状态：已确认（E3 实现）。

### [D81] JsEncodeUtils 全部委托 D5 CryptoService
- 差异点：Android `JsEncodeUtils` 的 27 个 crypto 方法（md5/aes/des/tripleDES/digest/HMac/createSymmetricCrypto/createAsymmetricCrypto/createSign）在 Flutter 侧全部委托 D5 CryptoService，catalog 标记 `replacedByExistingService`。`createSign` 例外，D5 需补 Sign 抽象。
- 影响平台：五平台
- 影响：E6 实现时 crypto 方法直接委托 D5，不重复实现。createSign 需 D5 扩展。
- 降级/替代方案：D5 CryptoService 已实现 AES/DES/RSA/Base64/MD5/SHA/HMAC。
- 状态：已确认（E3 实现）。

### [D82] WebView 相关方法延后到 E7 + H3/H5
- 差异点：Android `JsExtensions` 的 webView/webViewGetSource/webViewGetOverrideUrl/startBrowser/startBrowserAwait/getVerificationCode 6 个方法依赖 BackstageWebView，Flutter 侧需 H5 WebView 桥。catalog 标记 `requiresWebView` + `E7`，不在 E4/E5 实现。
- 影响平台：五平台（桌面 WebView 成熟度待 H 阶段实测）
- 影响：E7 实现时依赖 H3 SourceLogin WebView + H5 flutter_inappwebview 桥。
- 降级/替代方案：H5 阶段补齐 WebView 桥。
- 状态：已确认（E3 实现）。

### [D83] 字体处理 + rar/7z 解压延后到 later
- 差异点：Android `JsExtensions` 的 queryTTF/replaceFont/queryBase64TTF（字体解析）+ un7zFile/unrarFile/getRarStringContent/getRarByteArrayContent/get7zStringContent/get7zByteArrayContent（rar/7z 解压）8 个方法需 TTF 解析库 / LibArchiveUtils，catalog 标记 `deferred` + `later`，不阻塞 E4-E7。
- 影响平台：五平台
- 影响：MVP 后期或 MVP+1 补齐。zip 解压（unzipFile/getZipStringContent/getZipByteArrayContent）在 E6 实现。
- 降级/替代方案：later 批次补 TTF 解析库 + LibArchiveUtils。
- 状态：已确认（E3 实现）。

### [D84] F1 AnalyzeRule 规则预处理简化（F1-fix 部分修复）
- 差异点：F1 AnalyzeRule 规则预处理与原 Android 存在以下差异（F1-fix 已修复 #2、#3、#4，其余保留）：
  1. **JS_PATTERN / WebJS_PATTERN 切分**：Android 使用两个 Matcher 顺序扫描；F1 先全切 JS_PATTERN，再在 plain 段中切 WebJS_PATTERN。同时出现两种 JS 块的混合规则切分顺序可能不同（实际书源极少同时使用）。
  2. ~~**@put:{...} value 求值**~~ **[F1-fix 已修复]**：Android 对 @put:{...} 的 value 调用 `getString(value)` 求值后保存；F1-fix 已对齐：_applyPutMap 改为 async，对 value 执行 getString 求值后写入 local variables。支持 value 引用 @get:{key} 和 {{...}} JS 块。剩余差异：Android 可写入 source.variableMap（全局），F1-fix 仅写入实例 local variables（实例隔离）。
  3. ~~**{{...}} 内嵌 JS**~~ **[F1-fix 已修复]**：Android Rhino eval 是同步的，makeUpRule 中直接执行；Dart flutter_js eval 是 async。F1-fix 已将 makeUpRule 改为 Future<void>，回调 evalJs/evalInnerRule 均为异步。支持多个 {{...}} 块按顺序执行，注入安全上下文（source/tag/baseUrl/page/result/src/variables）。剩余差异：Android {{...}} 可嵌套，F1 regex 非贪婪匹配不支持嵌套。
  4. ~~**{{@css:...}} 内嵌规则**~~ **[F1-fix 已修复]**：Android makeUpRule 中对 {{...}} 内为规则的场景递归求值；F1-fix 已实现 _evalInnerRuleAsync 递归求值，通过 kMaxEvalDepth(16) 防止无限递归。
  5. **$N 占位符**：Android 使用 `chompCodeBalanced` 处理引号/括号嵌套；F1 使用 RegExp `\$\d{1,2}` 简单匹配。
  6. **## 切分顺序**：Android splitRegex 先匹配 $N 再按 ## 切分；F1 先按 ## 切分，前半部分再按 $N 切分。对包含 $N 和 ## 的复杂规则，切分结果可能不同。
  7. **HTML4 反转义**：Android 使用 `StringEscapeUtils.unescapeHtml4`（完整 HTML4 实体表）；F1 简化为仅处理 6 个常见实体（&amp; &lt; &gt; &quot; &#39; &nbsp;）。
  8. **NativeObject / LinkedTreeMap**：Android 对 Rhino NativeObject 和 GSON LinkedTreeMap 有特殊路径（键值直接访问）；F1 不涉及（无 Rhino/GSON）。
  9. **规则缓存**：Android 缓存 stringRuleCache / scriptCache / regexCache；F1 不缓存（每次重新解析）。
  10. **redirectUrl**：Android 支持 redirectUrl 跨域重定向；F1 不实现。
  11. **SourceRule 命名**：Android `AnalyzeRule.SourceRule` 内部类；F1 命名为 `AnalyzeSourceRule` 以避免与 `parser/jsoup_parser.dart` 的 `SourceRule` 冲突。
  12. **@put JSON 转义**：Android 支持嵌套 @put（value 中包含 @put 的 JSON 转义）；F1-fix 的 _putPattern `.*?"\}` 不支持 JSON 转义中的 `"}`，嵌套 @put 的 value 会解析失败。
  13. **getStringList Regex 模式** **[F1-fix 已修复]**：Android getStringList 中 Regex 模式走 `else -> rule`（返回规则字符串本身），然后 split('\n')；F1-fix 已对齐：_dispatchRuleForList 中 regex 模式返回 rule 字符串本身，然后 split('\n') 不过滤空字符串。
- 影响平台：五平台
- 影响：F1-fix 可解析大多数常见书源规则（含 {{...}} 内嵌 JS、@put 求值），但嵌套 {{...}}、嵌套 @put JSON 转义、复杂 $N + ## 组合的规则可能行为不一致。
- 降级/替代方案：F8 调试链路验证差异；嵌套 {{...}} 需重构 regex 为 balanced matcher。
- 状态：部分修复（F1-fix 修复 #2/#3/#4/#13；#1/#5/#6/#7/#8/#9/#10/#11/#12 保留，需 F2-F8 + E4-E7 持续验证）。

## C9 差异：LegacyDbImporter 实现差异

### [D93] bookmarks legacy bookName/bookAuthor → Flutter bookUrl FK lookup
- 差异点：legacy Room v89 `bookmarks` 表通过 `bookName` + `bookAuthor` 标识所属书籍（无 `bookUrl` 列，参见 `app/src/main/java/io/legado/app/data/entities/Bookmark.kt`）；Flutter drift `bookmarks` 表使用 `book_url` 外键关联 `books(book_url)`（ON DELETE CASCADE）。C9 LegacyDbImporter 实现特殊转换：导入 bookmarks 时，按 `(bookName, bookAuthor)` 在已导入的 `books` 表中查找 `bookUrl`；若未找到匹配书籍则跳过该行并记录 field loss。
- 影响平台：五平台（仅导入时数据转换）
- 影响：bookmarks 导入依赖 books 表先导入（schema 顺序保证 books 在 bookmarks 之前）；未匹配书籍的 bookmarks 不会被导入。
- 降级/替代方案：无（FK 约束必须满足）；未匹配的 bookmarks 记录在 fieldLossWarnings 中。
- 状态：已确认（C9 实现）。

### [D94] bookmarks legacy time PK → Flutter autoIncrement id + created_at
- 差异点：legacy Room v89 `bookmarks` 表使用 `time`（Long）作为主键；Flutter drift `bookmarks` 表使用 `id`（Int autoIncrement）作为主键，并有 `created_at` / `updated_at`（DateTime milliseconds）列。C9 LegacyDbImporter 实现特殊转换：`time` 不硬塞进新 `id`（由 autoIncrement 自动分配），而是映射到 `created_at` 和 `updated_at`。
- 影响平台：五平台（仅导入时数据转换）
- 影响：导入后 bookmarks 的 `id` 与原 `time` 不同；`created_at` 保留原始时间戳。
- 降级/替代方案：无（autoIncrement 主键策略）；`time` 值保留在 `created_at` 中，不丢失。
- 状态：已确认（C9 实现）。

## C9-fix 差异：非破坏性导入策略

### [D95] LegacyDbImporter 不使用 INSERT OR REPLACE（C9-fix）
- 差异点：C9 初版使用 `INSERT OR REPLACE` 导入 cookies/books/book_sources 等表。SQLite `REPLACE` 会先 DELETE 旧行再 INSERT 新行，可能破坏外键关系、触发 DELETE 行为、重置 autoIncrement、覆盖目标库已有字段。C9-fix 移除所有 `INSERT OR REPLACE` 和 `INSERT OR IGNORE`，改为：
  - 有 PK/UNIQUE 的表：`ON CONFLICT(pk_or_unique) DO UPDATE SET col = COALESCE(excluded.col, table.col)`，仅更新 legacy-mapped 列，保留目标库已有值
  - 无自然唯一键的表（replace_rules）：`ON CONFLICT DO NOTHING`（跳过冲突）
  - bookmarks：pre-check `(book_url, chapter_index, position)` 后 skip
- 影响平台：五平台（仅导入逻辑）
- 影响：导入不会删除或重建目标库已有行；目标库的 target-only 字段（如 created_at/updated_at）不被覆盖；legacy null 不覆盖目标库已有有效值。
- 降级/替代方案：无（安全要求）。
- 状态：已确认（C9-fix 实现）。

### [D96] LegacyDbImporter 使用显式导入计划（C9-fix）
- 差异点：C9 初版依赖 `legacyRoomSchema` 的声明顺序导入表。C9-fix 新增 `legacyImportPlan` 显式导入计划，不依赖 schema 声明顺序。导入顺序：book_sources → book_groups → books → chapters → bookmarks → searchBooks → search_keywords → cookies → replace_rules → txtTocRules → readRecord → caches。`validateImportPlan()` 检查所有 in-scope 表都在计划中。
- 影响平台：五平台（仅导入逻辑）
- 影响：保证 FK 依赖顺序（books 在 chapters/bookmarks 之前）；未知 in-scope 表会被检测并报告错误。
- 降级/替代方案：无（安全要求）。
- 状态：已确认（C9-fix 实现）。

### [D96a] caches/readRecord 无可靠冲突新旧时间
- 差异点：Android `Cache.deadline` 表示缓存过期时间，`ReadRecord.readTime` 表示累计阅读时长；两者都不是记录修改时间，DAO 也未提供可靠 updatedAt。
- 影响平台：五平台（仅旧库导入）。
- 影响：目标库已存在相同主键时无法安全判断 legacy 与目标哪个更新。
- 降级/替代方案：默认保留目标已有记录，仅在目标为空时导入 legacy；每个冲突写入导入报告 warning，重复导入保持幂等。
- 状态：已确认（P2 修复）。

## C9-fix2 差异：全表幂等性与导入计划一致性

### [D97] replace_rules 内容指纹幂等性（C9-fix2）
- 差异点：C9-fix 中 `replace_rules` 使用 `ON CONFLICT DO NOTHING`，但由于 autoIncrement `id` 从不冲突，重复导入会插入新行。C9-fix2 改为使用内容指纹预检查：导入前查询目标库是否已存在相同业务内容的行（name, group, pattern, replacement, scope, exclude_scope, scope_title, scope_content, enabled, is_regex, timeout_millisecond, sort_order 全部匹配），存在则跳过。
- 影响平台：五平台（仅导入逻辑）
- 影响：重复导入 replace_rules 不再产生重复行；不同内容的规则仍能分别导入；不新增数据库列或 UNIQUE 约束。
- 降级/替代方案：无（不修改 schema 的前提下唯一方案）。
- 状态：已确认（C9-fix2 实现）。

### [D98] book_group_members / book_chapter_contents / reading_progress 派生迁移（C9-fix3 修正）
- 差异点：
  - `book_group_members`：Flutter-native 表，legacy 无独立 @Entity。但 legacy `Book.group` 位掩码存储了书籍与分组的关联关系。C9-fix3 从 `Book.group` 位掩码派生 `book_group_members` 行（`bitmask & groupId > 0`）。
  - `reading_progress`：Flutter-native 表，legacy 无独立 @Entity。但 legacy `Book` 实体的 `durChapterIndex`、`durChapterPos`、`durChapterTime` 字段存储了阅读进度。C9-fix3 从这些字段派生 `reading_progress` 行。
  - `book_chapter_contents`：Flutter-native 表，legacy 无独立 @Entity 且 legacy 正文存储在文件系统（非数据库）。不属于 C9 SQLite 导入范围，留给后续文件迁移或 C11/J 阶段。
- 影响平台：五平台（仅导入逻辑）
- 影响：book_group_members 和 reading_progress 通过派生步骤导入，不丢失分组关联和阅读进度。book_chapter_contents 不导入（正文在文件系统）。
- 降级/替代方案：无（派生迁移是唯一方案）。
- 状态：已确认（C9-fix3 实现，修正 C9-fix2 的 D89 描述）。

### [D99] Book.group 位掩码语义（C9-fix3）
- 差异点：legacy Android `Book.group` 是 Long 位掩码，每个位对应一个 `book_groups.groupId`（正整数，通常是 2 的幂如 1, 2, 4, 8）。A book belongs to group X if `book.group & X.groupId > 0`。特殊分组（负 ID 如 IdAll=-1, IdLocal=-2）不是位掩码的一部分，由 book type 运行时计算。
- 影响平台：五平台（仅导入逻辑）
- 影响：C9-fix3 从位掩码派生 book_group_members 关联；未知位（无对应 book_groups 记录）记录为 warning。
- 降级/替代方案：无。
- 状态：已确认（C9-fix3 实现，依据原 Android `BookGroupDao.kt` 和 `BookAdapter.kt` 代码）。

### [D100] reading_progress 非破坏性更新策略（C9-fix3）
- 差异点：C9-fix3 派生 reading_progress 时，若目标库已存在该书的进度行且 `target.updated_at >= legacy.last_read_time`，则跳过（目标更新）。仅当目标为空或目标更旧时才插入/更新。
- 影响平台：五平台（仅导入逻辑）
- 影响：导入不会用较旧的 legacy 阅读进度覆盖目标库中更新的进度。
- 降级/替代方案：无（安全要求）。
- 状态：已确认（C9-fix3 实现）。

### [D101] reading_progress 字段映射（C9-fix3）
- 差异点：legacy Book 阅读字段到 Flutter reading_progress 的映射：
  - `durChapterIndex` → `reading_progress.chapter_index`
  - `durChapterPos` → `reading_progress.position`
  - `durChapterTime` → `reading_progress.updated_at`
  - `chapterUrl` → null（legacy 无对应字段，不伪造）
  - `pageIndex`/`pageCount`/`progress` → 默认值 0（legacy 无对应字段）
- 影响平台：五平台（仅导入逻辑）
- 影响：恢复章节索引和页内位置；不恢复 page 级别进度（legacy 无此数据）。
- 降级/替代方案：无。
- 状态：已确认（C9-fix3 实现）。

### [D102] PreferKey 范围分类与 Android 单一 SharedPreferences 差异（C10）
- 差异点：原 Android `PreferKey.kt` 所有 key 统一写入 `SharedPreferences`（含 WebDAV 密码明文）。Flutter C10 将每个 key 标记为 5 种 scope（normal/sensitive/outOfScope/deferred/deprecated），`SettingsStore` 仅允许 `normal`，`SecureSettingsStore` 仅允许 `sensitive`，outOfScope/deferred/deprecated 不得进入正式配置 API（抛 `SettingsException`）。
- 影响平台：五平台
- 影响：WebDAV 密码从 `SharedPreferences` 明文迁移至 `flutter_secure_storage`（Android EncryptedSharedPreferences / iOS Keychain / Windows DPAPI / macOS Keychain / Linux libsecret）；旧 Android 用户升级后需重新输入 WebDAV 密码（不自动迁移明文）。
- 降级/替代方案：secure storage runtime 不可用时抛 `SettingsException.secureUnavailable`，不降级为明文 fallback；UI 层应捕获并提示用户。
- 状态：已确认（C10 实现，112 测试覆盖）。

### [D103] ReadBookConfig 字段精简（C10）
- 差异点：原 Android `ReadBookConfig.Config` 含 TTS 朗读专用字段（ttsEngine/openCredits/closeCredits/splitLongChapter 等）与漫画专用字段。Flutter C10 `ReadBookConfig` 仅保留 MVP 文本阅读字段（textSize/letterSpacing/lineSpacingExtra/paragraphSpacing/titleMode/padding/bg/textColor/pageAnim/textBold/shareLayout/readBodyToLh/textFullJustify/textBottomJustify/useZhLayout 等 42 字段），删除所有 TTS/朗读/漫画专用字段。
- 影响平台：五平台
- 影响：旧 Android `ReadBookConfig` JSON 中 TTS/漫画字段在 Flutter `fromJson` 时被忽略（不报错、不崩溃），回退到默认值；`toJson` 不输出这些字段。
- 降级/替代方案：数值字段（textSize/lineSpacingExtra/paragraphSpacing 等）在 `copyWith`/`fromJson` 时进行范围 clamp，非法持久化值回退到默认值，不导致启动失败。
- 状态：已确认（C10 实现）。

### [D104] ThemeStore EInk 模式映射（C10）
- 差异点：原 Android `AppConfig.themeMode` 支持 4 值（"0" 跟随系统 / "1" 日间 / "2" 夜间 / "3" EInk）。Flutter `ThemeMode` 枚举仅有 system/light/dark 三值，无 EInk 概念。C10 `ThemeStore` 将 "3" EInk 映射为 `ThemeMode.light`（与 Android `AppConfig.isEInkMode` 语义一致：EInk 与夜间互斥，使用日间配色）；`isEInkMode` getter 单独保留 "3" 判定；`setRawThemeMode("3")` 可直接设置 EInk。
- 影响平台：五平台
- 影响：EInk 设备用户主题切换为 `ThemeMode.light`，但 `isEInkMode` 仍可被 UI/阅读器层用于触发 EInk 专用渲染（如灰阶/抖动）。
- 降级/替代方案：无效 themeMode 字符串回退到 `ThemeMode.system`，不导致启动失败。
- 状态：已确认（C10 实现）。

### [D105] SecureSettingsStore 平台后端差异（C10）
- 差异点：`flutter_secure_storage` 五平台后端不同：Android=EncryptedSharedPreferences(AES-256-GCM)、iOS=Keychain、Windows=DPAPI、macOS=Keychain(需 keychain sharing 或 default group)、Linux=libsecret(需 libsecret-1-dev 编译期 + gnome-keyring/kwalletd5 运行期)。原 Android 仅用 `SharedPreferences` 明文存储。
- 影响平台：Linux 风险最高（需系统服务）；macOS 需 keychain 配置；其余平台稳定。
- 影响：Linux 无 gnome-keyring/kwalletd5 时 secure storage 不可用，WebDAV 密码无法持久化；C10 `FlutterSecureSettingsStore` 通过 `_probeAvailability` 探测后抛 `SettingsException.secureUnavailable`，不降级为明文。
- 降级/替代方案：UI 层捕获 `SettingsException` 并提示用户安装 keyring 或改用本地模式；不擅自 sudo 安装系统依赖（仅文档记录）。
- 状态：代码支持五平台；当前 Linux 环境未做 secure storage runtime smoke（待 J5 五平台 smoke）。

### [D106] AppConfig 夜间模式系统跟随判定限制（C10）
- 差异点：原 Android `AppConfig.isNightTheme` 可通过 `PowerManager.isScreenOn`/系统夜间模式直接判定。Flutter C10 `AppConfig.isNightTheme` 在 `themeMode=="0"`（跟随系统）时返回 `false`，因为纯 Dart 层无法访问 `MediaQuery.platformBrightness`（需 BuildContext）。
- 影响平台：五平台
- 影响：UI 层不能仅依赖 `AppConfig.isNightTheme` 判定夜间状态；当 `themeMode=="0"` 时需结合 `MediaQuery.platformBrightness` 解析。
- 降级/替代方案：`ThemeStore.themeMode` 返回 `ThemeMode.system`，由 Flutter `MaterialApp` 自动跟随系统；UI 层如需显式判定，使用 `MediaQuery.platformBrightness == Brightness.dark`。
- 状态：已确认（C10 实现，data 层不依赖 BuildContext）。

## E4 差异：JsExtensions core methods

### [D107] @JavascriptInterface 注解覆盖范围（E4 复核）
- 差异点：全仓库 grep `@JavascriptInterface` 共 114 处。E3 catalog 覆盖 JsExtensions.kt(46) + JsEncodeUtils.kt(20) + BaseSource.kt(9) + WebJsExtensions.kt(12) + CacheManager.kt(9) + RssSource.kt(2) + 其他 = 114。E3 catalog 中 94 unique 方法（JsExtensions 67 + JsEncodeUtils 27），无重复。getSource / getTag 在 Android 中无 @JavascriptInterface 注解（JsExtensions interface 中声明的 abstract 方法）；toURL 在 Android 中无 @JavascriptInterface 注解（JsExtensions.kt 中的普通 fun）；toNumChapter 有 @JavascriptInterface 注解。Rhino 不要求 @JavascriptInterface，所有 public 方法都暴露给 JS，E3 catalog 分类正确，无需修正。
- 影响平台：五平台
- 影响：E3 catalog 准确性确认，无遗漏
- 降级/替代方案：无
- 状态：已确认（E4 复核）

### [D108] getSource 返回 map 快照而非可调用对象（E4）
- 差异点：Android `JsExtensions.getSource()` 返回可变 `BaseSource` 对象。Flutter 保留 JSON-safe 冻结快照（bookSourceUrl / bookSourceName / tag / key），并在 QuickJS 中套安全 Proxy；本轮仅兼容 E4 已确认的 `source.getTag()`，其结果与 `java.getTag()` 一致。
- 影响平台：五平台
- 影响：`source.getTag()` 和安全字段读取已兼容；`source.getHeaderMap()` / `source.evalJS()` / `source.put()` / `source.get()` 等 E5-E7 方法仍明确抛出 not implemented，不返回假值。
- 降级/替代方案：后续 E5-E7 只能在各自 batch 中显式扩展 Proxy 白名单；不得暴露 header、cookie、密码、登录脚本或真实 Dart 对象。
- 状态：部分关闭（P2 已兼容 getTag；E6-E7 方法仍按范围 pending）

### [D109] getTag fallback 对齐 Android ruleName（E4-fix 已修复）
- 差异点：Android `AnalyzeRule.getTag()` 返回 `source?.getTag() ?: ruleName`。其中 `source.getTag()` 返回 `bookSourceName`（BookSource.getTag()）或 `sourceName`（RssSource.getTag()）。
- E4 原实现（已废弃）：fallback 顺序为 `显式 tag > source.tag > source.bookSourceUrl > null`，错误地用 bookSourceUrl 替代 ruleName。
- E4-fix 修复后：fallback 顺序对齐 Android：`显式 tag > source.tag（= bookSourceName）> ruleName > null`。新增 `AnalyzeRuleContext.ruleName` 和 `JsExtensionContext.ruleName` 字段，`AnalyzeRuleSource` 新增 `bookSourceName` 字段，`SimpleAnalyzeRuleSource.tag` 默认返回 `bookSourceName`（对齐 Android `BookSource.getTag() = bookSourceName`）。
- 影响平台：五平台
- 影响：当 source 为 null 且 ruleName 非空时，E4-fix 返回 ruleName（对齐 Android）。不再回退到 bookSourceUrl。
- 降级/替代方案：无（已对齐 Android）。
- 状态：已修复（E4-fix 实现）

### [D110] toURL 使用 D6 URL 工具 + Dart Uri 解析（E4-fix 更新）
- 差异点：Android `JsURL` 使用 `java.net.URL` 解析，port > 0 时附加端口。E4 原实现直接使用 `Uri.parse(baseUrl).resolve(url)`，与项目已有 D6 `getAbsoluteURL`（rule_engine/url_utils.dart）形成两套 URL 解析规则。
- E4-fix 修复后：`JsUrl` 优先调用 D6 `getAbsoluteURL(baseUrl, url)` 进行 URL 绝对化，与 AnalyzeUrl / BookList 等使用同一套 URL 解析规则。绝对化后再用 `Uri.parse` 提取 host/origin/pathname/searchParams。
- 剩余差异：Dart `Uri` 对 https:// 默认端口 443 会返回 `port=443`，http:// 默认端口 80 返回 `port=80`。E4 `JsUrl` 排除 scheme 默认端口（http=80, https=443），使 origin 不附加默认端口，对齐 Android 行为。对非法 URL 的处理可能不同（java.net.URL 抛 MalformedURLException；Dart Uri.parse 不抛，但后续访问 host 可能为空）。
- 影响平台：五平台
- 影响：URL 解析行为与 D6 AnalyzeUrl 一致，避免分叉。
- 降级/替代方案：E4 对无法解析的 baseUrl 抛 JsExtensionError(conversionError)。
- 状态：已修复（E4-fix 实现，缩小差异）

### [D111] AnalyzeRuleSource 新增 bookSourceName 字段（E4-fix）
- 差异点：Android `BaseSource` 接口通过 `getTag()` 返回书源名称（BookSource.bookSourceName / RssSource.sourceName），但未单独暴露 name 字段。F1 `AnalyzeRuleSource` 原仅有 `bookSourceUrl / tag / key / variableMap`，E4-fix 新增 `bookSourceName` 字段以正确表达 Android `BookSource.bookSourceName` 语义。
- 影响平台：五平台
- 影响：`SimpleAnalyzeRuleSource.tag` 默认返回 `bookSourceName`（对齐 Android `BookSource.getTag() = bookSourceName`）。`getSource()` 快照包含 `bookSourceName` 字段。
- 降级/替代方案：无（新增字段，向后兼容）。
- 状态：已确认（E4-fix 实现）

### [D112] E5 host I/O 异步、Android 同步脚本语义兼容
- 差异点：Android `JsExtensions` 的 E5 方法为同步签名并在内部 `runBlocking`；Dart/Dio host I/O 必须异步。Flutter 执行层使用固定版本 Acorn 解析 ESTree、Astring 生成代码，并按作用域传播 async/await；只对已注册 E5 调用做结构化转换，不再依赖词法或正则近似扫描。无法证明语义安全的方法引用在执行前返回 `unsupportedSyntax`。
- 影响平台：五平台
- 影响：`java.connect(...).body()`、`java.ajaxAll(...).map(...)`、嵌套调用、普通/箭头函数、模板表达式、静态别名/计算属性及短路、三元、try/catch 可按 Android/Rhino 写法执行；显式 Promise 链和已有 `await` 保持原语义。
- 降级/替代方案：未注册的 E6/E7 方法仍明确失败，不提供占位值或假同步结果。
- 状态：同步兼容问题已关闭（复杂脚本矩阵和默认书源原始调用形态已在真实 QuickJS + 本地 HTTP server 执行）。

### [D113] ajax/connect 使用 AnalyzeUrl + dio，非 OkHttp AnalyzeUrl.getStrResponse（E5）
- 差异点：Android `ajax`/`connect` 通过 `AnalyzeUrl.getStrResponseAwait`（OkHttp）执行。E5 使用 D6 `AnalyzeUrl.parseAsync()` + 真实 QuickJS evaluator 解析 URL 规则，再由共享 D1 `dio.fetch()` 执行。行为对齐但不完全相同：OkHttp 与 dio 在连接池、重试、拦截器链上存在差异。
- 影响平台：五平台
- 影响：JS URL、option.js 和 bodyJs 已真实执行；UTF-8、ISO-8859-1、GBK、GB18030、Big5 已覆盖，其他 JVM charset 仍受 D61 约束。
- 降级/替代方案：无 JS stub 降级。
- 状态：JS 执行差异已关闭；保留 dio/OkHttp 底层差异。

### [D114] get/head/post 使用 dio，非 Jsoup.connect（E5）
- 差异点：Android `get`/`head`/`post` 使用 `Jsoup.connect(url).execute()`。E5 使用 dio 直接请求。Jsoup 与 dio 在 header 处理、cookie 管理、重定向行为上存在差异。两者均设 `followRedirects=false`。
- 影响平台：五平台
- 影响：`Connection.Response` 字段映射为 Map（body/headers/statusCode/statusMessage/url），非 Jsoup 对象。
- 降级/替代方案：无。
- 状态：已确认（E5 实现）

### [D115] dio ResponseType.plain 自动解析 JSON 的问题（E5）
- 差异点：dio 设置 `ResponseType.plain` 旨在返回 String，但在某些 dio 版本/配置下，当响应 `Content-Type: application/json` 时仍可能自动解析为 Map/List。E5 通过 `_extractResponseBody` 统一处理：String 直接返回，Map/List 通过 `jsonEncode` 转回 String。
- 影响平台：五平台
- 影响：无功能影响，body 始终为 String。但存在双重序列化开销。
- 降级/替代方案：无（统一处理保证正确性）。
- 状态：已确认（E5 实现）

### [D116] getCookie 无 CookieStore 时抛 cookieError（E5）
- 差异点：Android `getCookie` 通过 `App.INSTANCE.cookieStore` 全局单例，始终可用。E5 通过构造注入 `CookieStore?`，为 null 时抛 `JsExtensionError(cookieError)`。
- 影响平台：五平台
- 影响：未注入 CookieStore 的上下文调用 `getCookie` 会抛异常，需在构造 JsNetworkExtensions 时注入。
- 降级/替代方案：调用方确保注入 CookieStore。
- 状态：已确认（E5 实现）

### [D117] ajaxAll/ajaxTestAll 使用有界 worker（E5）
- 差异点：Android `mapAsync(AppConfig.threadCount)` 使用有界 worker；E5 使用保持输入顺序的有界 worker（默认 32）并复用 `ConcurrentRateLimiter`，`skipRateLimit` 仅跳过频率限制。`ajaxAll` 首个网络异常向上传播并取消剩余请求；只有 `ajaxTestAll` 将逐项错误包装为 `StrResponse`。
- 影响平台：五平台
- 影响：无已知无界并发风险。
- 降级/替代方案：无。
- 状态：已关闭（E5 review fix，风险 R44 已关闭）

### [D118] C11 使用跨存储补偿事务
- 差异点：SQLite/Drift 与各平台 SharedPreferences 不支持同一个物理事务。C11 在数据库事务内写 settings，并在提交失败时用恢复前快照补偿；补偿失败会返回显式 `RestoreRollbackException`。
- 影响平台：五平台。
- 影响：进程被操作系统强制终止在极短的跨存储窗口内无法由两个独立后端提供真正的分布式 ACID 保证；正常异常、插件失败和数据库提交失败均可回滚。
- 降级/替代方案：恢复由 DI singleton 串行调用；UI/I13 应在恢复期间暂停后台业务并禁止强制退出。
- 状态：已缓解并有故障注入测试；无静默半恢复。

### [D119] C11 使用版本化 NDJSON/STORE 流式归档
- 差异点：C11 分支原始 v1 草案使用整表 JSON 数组和内存 ZIP；最终 v2 使用逐行 NDJSON 和仅 STORE 的 ZIP entry，v1 草案不作为受支持的公开格式。
- 影响平台：五平台。
- 影响：备份在单一快照内按完整唯一主键稳定分页写临时文件，恢复逐 entry 校验并按固定批次插入，序列化缓冲不随书库行数增长；压缩或 v1 归档会被明确拒绝。
- 降级/替代方案：无已发布 v1 用户归档需要迁移；未来格式变化必须提升 `formatVersion`。
- 状态：已确认并由分页边界、独立 STORE reader、local/central 一致性、CRC/截断、实际尺寸和失败清理测试覆盖。
