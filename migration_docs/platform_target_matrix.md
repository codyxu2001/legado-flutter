# 全平台目标矩阵 — Android → Flutter 迁移

> 阶段：第二阶段（flutter-cross-platform-targets）
> 目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu（Ubuntu 归入 Linux desktop；不含 Web）
> 依据：`android_inventory.md`、`platform_capability_inventory.md`、`risk_register.md`
> 本文档为规划判断，plugin 实测在第五阶段（flutter-platform-bridge）进行；不确定项标“待确认”。

## 1. 平台目标基线

| 平台 | 目标 | 最低版本建议 | 构建命令 |
|---|---|---|---|
| Android | ✅ 必须支持 | minSdk 21 / targetSdk 当前最新 | `flutter build apk` / `flutter build appbundle` |
| iOS | ✅ 必须支持 | iOS 13+（待确认，依 plugin 下限） | `flutter build ipa` |
| Windows | ✅ 必须支持 | Windows 10+ | `flutter build windows` |
| macOS | ✅ 必须支持 | macOS 11+（待确认） | `flutter build macos` |
| Linux/Ubuntu | ✅ 必须支持 | Ubuntu 20.04+ / 主流发行版 | `flutter build linux` |

Flutter 框架五平台 stable 通道均支持 desktop。Web 明确不做。

## 2. 能力 × 平台 × 实现路径矩阵

列含义：纯Dart=可纯 Dart 实现；plugin=需 Flutter plugin；MC=MethodChannel；EC=EventChannel；PV=PlatformView；降级=需平台降级方案；差异=存在不可一比一迁移的已知差异。

### 2.1 网络层

| 能力 | 纯Dart | plugin | MC | EC | PV | 降级 | 差异 | Android | iOS | Windows | macOS | Linux | 说明 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| OkHttp 客户端+拦截器 | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | dio+Interceptor，cookie_jar |
| Cronet | ❌ | 是 | 可能 | 否 | 否 | 是 | 是 | ✅ | ⚠️ | ❌ | ❌ | ❌ | 桌面无官方；评估书源依赖度后整体退化为 dio，写入差异 |
| Cookie 持久化 | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | dio_cookie_jar + drift 持久化 |
| TLS/SSL/用户证书 | 部分 | 是 | 是 | 否 | 否 | 是 | 是 | ✅ | ✅ | ✅ | ✅ | ✅ | 用户证书库访问需平台 bridge；GMS Conscrypt 仅 Android，桌面忽略 |
| cleartext 全局允许 | 部分 | 否 | 否 | 否 | 否 | 是 | 是 | ✅ | ✅(ATS例外) | ✅ | ✅ | ✅ | iOS 需 ATS 例外；桌面无限制 |
| 加解密/签名(hutool) | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | pointycastle+crypto，对齐 hutool API |
| 限流 | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | Dart 信号量/令牌桶 |

### 2.2 规则引擎与解析

| 能力 | 纯Dart | plugin | MC | EC | PV | 降级 | 差异 | Android | iOS | Windows | macOS | Linux | 说明 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **Rhino JS 引擎** | ❌ | 是 | 是 | 否 | 否 | 是 | 是 | ✅ | ⚠️ | ⚠️ | ⚠️ | ⚠️ | flutter_js(QuickJS) 桌面支持待确认；备选各平台原生 JS 引擎 bridge。**最大阻塞点** |
| JsExtensions 宿主桥 | 部分 | 是 | 是 | 否 | 否 | 否 | 是 | ✅ | ⚠️ | ⚠️ | ⚠️ | ⚠️ | Dart 侧重写宿主 API 一比一注入 JS，依赖 JS 引擎 bridge |
| HTML(jsoup)/XPath | ✅ | 否 | 否 | 否 | 否 | 是 | 是 | ✅ | ✅ | ✅ | ✅ | ✅ | html+csslib；JsoupXpath 方言不兼容项走 JS 引擎兜底 |
| JSON(json-path) | ✅ | 否 | 否 | 否 | 否 | 否 | 是 | ✅ | ✅ | ✅ | ✅ | ✅ | json_path 包；过滤器语法对齐 |
| Regex | ✅ | 否 | 否 | 否 | 否 | 是 | 是 | ✅ | ✅ | ✅ | ✅ | ✅ | Dart RegExp；不兼容(命名组等)走 JS 引擎 |
| QueryTTF 字体反查 | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | Dart 移植 TTF 字形解析 |

### 2.3 数据与存储

| 能力 | 纯Dart | plugin | MC | EC | PV | 降级 | 差异 | Android | iOS | Windows | macOS | Linux | 说明 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Room(27实体/34迁移) | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | drift + sqflite_common_ffi；迁移逐条移植 |
| SharedPreferences | ✅ | 是(shared_preferences) | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | 键名/默认值一一对应 |
| 外部存储/SAF/MANAGE_EXTERNAL_STORAGE | ❌ | 是 | 是 | 否 | 否 | 是 | 是 | ✅ | ✅(沙盒) | ✅ | ✅ | ✅ | 抽象 FileService；SAF 仅 Android，桌面用 XDG/AppData |
| WebDav | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | dio+xml 自研 webdav_client |
| AES 备份 | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | Dart AES 对齐 |

### 2.4 媒体与朗读

| 能力 | 纯Dart | plugin | MC | EC | PV | 降级 | 差异 | Android | iOS | Windows | macOS | Linux | 说明 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 系统 TTS | ❌ | 是 | 是 | 是 | 否 | 是 | 是 | ✅ | ✅ | ✅ | ✅ | ✅ | flutter_tts 五平台(SAPI/AVSpeech/NSSpeech/speech-dispatcher)；回调对齐 |
| HTTP TTS | ✅ | 是 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | just_audio 流式播放 |
| 音频/ExoPlayer/MediaSession | ❌ | 是 | 是 | 是 | 否 | 是 | 是 | ✅ | ✅ | ⚠️ | ⚠️ | ⚠️ | just_audio+audio_service；桌面 MediaSession(MPRIS/SMTC/NowPlaying) 需 bridge |
| 视频/GSY | ❌ | 是 | 否 | 否 | 否 | 是 | 是 | ✅ | ✅ | ✅ | ✅ | ✅ | media_kit(libmpv) 五平台；倍速/悬浮/缓存对齐 |
| 弹幕 | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | 自绘 + B站XML解析 |
| 歌词(LyricViewX) | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | LRC 解析+自绘 |
| 静音占位 | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | asset |

### 2.5 UI 与 WebView

| 能力 | 纯Dart | plugin | MC | EC | PV | 降级 | 差异 | Android | iOS | Windows | macOS | Linux | 说明 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **WebView** | ❌ | 是 | 是 | 是 | 是 | 是 | 是 | ✅ | ✅ | ⚠️ | ⚠️ | ⚠️ | 移动 webview_flutter；桌面自研 PV(WebView2/WKWebView/WebKitGTK)。BackstageWebView 无头抓取桌面需 bridge |
| 阅读排版/翻页引擎 | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | Canvas 自绘；工作量大 |
| 二维码扫描 | ❌ | 是 | 是 | 是 | 否 | 是 | 是 | ✅ | ✅ | ⚠️ | ⚠️ | ⚠️ | mobile_scanner 桌面待确认；降级文件导入+生成 |
| 代码编辑器(sora) | 部分 | 否 | 否 | 否 | 否 | 是 | 是 | ✅ | ✅ | ✅ | ✅ | ✅ | re_editor+textmate 主题自研；或降级只读高亮 |
| 图像加载(Glide) | ✅ | 是 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | cached_network_image |
| SVG | ✅ | 是 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | flutter_svg |
| AVIF | 部分 | 是 | 否 | 否 | 否 | 是 | 是 | ✅ | ✅ | ⚠️ | ⚠️ | ⚠️ | 桌面 AVIF 解码待确认；不支持则差异 |
| Markdown(markwon) | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | flutter_markdown+扩展 |
| 模糊(renderscript) | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | ImageFilter.blur |
| 简繁转换 | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | 移植词典 |
| 字符集识别(icu4j) | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | Java→Dart 移植 |

### 2.6 平台系统能力

| 能力 | 纯Dart | plugin | MC | EC | PV | 降级 | 差异 | Android | iOS | Windows | macOS | Linux | 说明 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 前台服务+通知(10Service/3渠道) | ❌ | 是 | 是 | 是 | 否 | 是 | 是 | ✅ | ✅(受限) | ✅ | ✅ | ✅ | flutter_local_notifications；后台执行模型差异极大 |
| 电池优化白名单 | ❌ | 是 | 是 | 否 | 否 | 是 | 是 | ✅ | ❌ | N/A | N/A | N/A | 仅 Android；其他平台差异 |
| MediaButton | ❌ | 是 | 是 | 是 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | audio_service+平台媒体键 |
| 安装APK/自更新 | ❌ | 是 | 是 | 否 | 否 | 是 | 是 | ✅ | ❌(AppStore) | ✅ | ✅ | ✅ | 平台化更新；iOS 不可自更新 |
| 应用内更新(AppUpdate) | ✅ | 是 | 是 | 否 | 否 | 是 | 是 | ✅ | ⚠️ | ✅ | ✅ | ✅ | HTTP 检查+平台安装 bridge |
| 悬浮窗(SYSTEM_ALERT_WINDOW) | ❌ | 是 | 是 | 否 | 是 | 是 | 是 | ✅ | ⚠️(PiP) | ✅ | ✅ | ✅ | FloatingPlayer：移动 PiP，桌面置顶窗口 |
| 多图标(LauncherIcon) | ❌ | 是 | 是 | 否 | 否 | 是 | 是 | ✅ | ⚠️ | ⚠️ | ⚠️ | ⚠️ | Android 动态多图标；iOS alternateIcon；桌面 .desktop |
| QS 磁贴(WebTileService) | ❌ | 是 | 是 | 否 | 否 | 是 | 是 | ✅ | ❌ | ❌ | ❌ | ⚠️ | 仅 Android；桌面用托盘替代 |
| ContentProvider 对外 API | ❌ | 是 | 是 | 否 | 否 | 是 | 是 | ✅ | ⚠️ | ⚠️ | ⚠️ | ⚠️ | Android 保留 ContentProvider；其他平台 URL scheme/DBus |
| 文件关联 | ❌ | 是 | 是 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | 各平台文件类型注册 |
| deep link(legado://,yuedu://) | ❌ | 是 | 是 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | uni_links/平台 URL scheme |
| PROCESS_TEXT/分享 | ❌ | 是 | 是 | 否 | 否 | 是 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | share_plus + 接收分享 |
| 崩溃收集(CrashHandler) | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | Flutter onError+写文件 |
| Firebase 埋点/性能 | ❌ | 是 | 否 | 否 | 否 | 是 | 是 | ✅ | ✅ | ❌ | ❌ | ❌ | 官方不支持桌面；抽象+替代(Sentry/Matomo) |
| 内置 Web 服务(NanoHTTPD) | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | shelf+web_socket_channel |
| S Pen | ❌ | 是 | 是 | 否 | 否 | 是 | 是 | ✅(三星) | ❌ | ❌ | ❌ | ❌ | Samsung 专有；非核心 |
| 阿里云盘 | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | OAuth+HTTP 自研 |
| 压缩解压(libarchive) | ✅ | 是 | 否 | 否 | 否 | 是 | 是 | ✅ | ✅ | ✅ | ✅ | ✅ | archive 包；rar/7z 待确认，不支持则差异 |
| 本地书解析(txt/epub/mobi/azw3/umd) | ✅ | 是(pdf) | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | mobi 移植；pdf 用 pdfrx(pdfium 桌面) |
| 事件总线(LiveEventBus) | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | Stream/状态管理 |
| DI(无框架) | ✅ | 否 | 否 | 否 | 否 | 否 | 否 | ✅ | ✅ | ✅ | ✅ | ✅ | get_it/riverpod |

## 3. 平台差异维度分析

### 3.1 UI 差异
- 手机竖屏/横屏、平板、桌面窗口、窗口缩放、最小窗口尺寸、高DPI/Retina、鼠标hover、右键、滚轮、拖拽、键盘快捷键、focus traversal、返回键/Escape/Cmd+Q/Alt+F4 → 详见 `responsive_layout_rules.md` 与 `desktop_behavior_spec.md`。
- legado 原 UI 为手机尺寸 View 体系，216 layout。桌面端必须设计响应式（书架/书源管理网格化、编辑页多列、阅读页固定宽度居中），不得直接拉伸。

### 3.2 导航差异
- Android back（系统返回）/ iOS back gesture（边缘滑动）/ desktop Escape（关闭弹层）/ desktop window close（窗口关闭按钮）/ deep link·app link·universal link / 多窗口或单窗口限制。
- legado 大量 singleTask/singleTop Activity，迁移到 Flutter 路由（go_router）需重建返回栈；桌面窗口关闭需确认是否在朗读/缓存中。

### 3.3 输入差异
- 触摸/鼠标/键盘/输入法/文本选择/复制粘贴/快捷键/桌面菜单栏需求 → 详见 `desktop_behavior_spec.md`。
- 桌面端必须支持：阅读翻页键盘快捷键（←/→/Space/PageUp/Down）、书源编辑 Ctrl+S、搜索 Enter、列表 Delete、右键上下文菜单、滚轮翻页。

### 3.4 文件系统差异
- Android app storage / iOS sandbox / Windows AppData / macOS Application Support / Linux XDG / 临时目录 / 下载目录 / 文件选择器 / 文件权限。
- legado 依赖 MANAGE_EXTERNAL_STORAGE + SAF + DocumentFile。桌面路径模型完全不同 → 抽象 FileService，详见 `desktop_behavior_spec.md` 与 `platform_abstraction_plan.md`（第四阶段）。

### 3.5 权限差异
- Android runtime permission / iOS Info.plist / macOS entitlements / Windows capability / Linux desktop portal。
- legado 涉及：存储、通知、电话状态、安装包、电池白名单、悬浮窗、音频。详见 `build_and_release_plan.md` 各平台权限配置。

### 3.6 网络差异
- HTTP/HTTPS、证书、代理、本地回环、cleartext、ATS、桌面代理环境变量。
- legado 全局 cleartext。iOS 需 ATS 例外（NSAllowsArbitraryLoads）；桌面无限制；桌面代理走系统环境变量（dio 默认不读 HTTP_PROXY，需自处理）。

### 3.7 平台能力差异
- 通知、后台任务、WebView、deeplink、剪贴板、分享、相机相册、文件打开、系统托盘、桌面菜单、自启动、多实例、App lifecycle → 见 2.6 矩阵与 `desktop_behavior_spec.md`。

### 3.8 构建命令
- Android: `flutter build apk` / `flutter build appbundle`
- iOS: `flutter build ipa`
- Windows: `flutter build windows`
- macOS: `flutter build macos`
- Linux/Ubuntu: `flutter build linux`
- 详见 `build_and_release_plan.md`。

## 4. 五平台风险评级

| 平台 | 风险 | 主因 |
|---|---|---|
| Android | 中 | 原平台，能力最全；主要工作是 View→Flutter UI + Room→drift + Rhino 桥 |
| iOS | 中高 | 后台受限、ATS、不可自更新、TTS/MediaSession 差异；WebView 可用 |
| Windows | 高 | WebView 自研(WebView2)、MediaSession(SMTC)、AVIF、文件路径、签名 |
| macOS | 高 | 沙盒+entitlements、WebView(WKWebView)、MediaSession(NowPlaying)、签名公证 |
| Linux/Ubuntu | 高 | WebView(WebKitGTK) 分发复杂、MediaSession(MPRIS)、发行版依赖(libmpv/webkit)、自更新 |

> 最高风险平台：**Windows / macOS / Linux 三桌面端并列最高**（WebView 桌面自研 + MediaSession + 签名分发）；移动端 iOS 次之。

## 5. 待确认项（留待第五阶段实测）
- flutter_js 桌面（Windows/macOS/Linux）实际支持与稳定性。
- webview_flutter 桌面 backend 现状 → 决定是否必须自研 PlatformView。
- mobile_scanner 桌面摄像头支持。
- AVIF 桌面解码（flutter_avif / 平台原生）。
- audio_service 桌面 MediaSession 实际覆盖。
- 各 plugin 最低 OS 版本（影响 iOS/macOS 下限）。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。矩阵中漫画/音频/视频/TTS/弹幕/歌词/MediaSession 行标记 **out-of-scope**，不再作为五平台目标能力。其余（网络/规则/JS/数据库/文件/WebView书源登录/Web服务/阅读器/书源编辑/导入导出/备份）保留为五平台目标。平台目标基线（Android/iOS/Windows/macOS/Linux）不变。风险最高平台仍为三桌面端（WebView 书源登录/调试 + 文件路径 + Web 服务防火墙），但音视频/MediaSession 桌面风险已 Closed。
