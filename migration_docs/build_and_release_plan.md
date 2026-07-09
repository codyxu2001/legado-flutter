# 构建与发布方案 — Android → Flutter 迁移

> 阶段：第二阶段（flutter-cross-platform-targets）
> 目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu
> 依据：`android_inventory.md`、`plugin_compatibility_matrix.md`。

## 1. Flutter 工程目标平台

```text
flutter create --platforms=android,ios,windows,macos,linux <app>
```
- 不含 web。
- 五平台 desktop enable：`flutter config --enable-windows-desktop --enable-macos-desktop --enable-linux-desktop`（stable 已默认启用，列出备查）。

## 2. 各平台构建命令

| 平台 | 构建命令 | 产物 |
|---|---|---|
| Android | `flutter build apk` / `flutter build appbundle` | .apk / .aab |
| iOS | `flutter build ipa` | .ipa（需 Apple 开发者账号 + 签名） |
| Windows | `flutter build windows` | build/windows/x64/runner/Release/*.exe + dll |
| macOS | `flutter build macos` | build/macos/Build/Products/Release/*.app |
| Linux/Ubuntu | `flutter build linux` | build/linux/x64/release/bundle/ |

## 3. 测试命令

- `flutter analyze`（静态检查，全平台）
- `flutter test`（Dart 单测 + widget test + golden）
- 平台 smoke test（见下）

### 3.1 各平台 smoke test
- Android: `flutter build apk --debug` + 模拟器启动 → 进入书架 → 打开书 → 翻页 → 朗读。
- iOS: `flutter build ios --debug --no-codesign` + 模拟器 → 同上。
- Windows: `flutter build windows --debug` → 运行 → 窗口缩放/键鼠/文件拖入。
- macOS: `flutter build macos --debug` → 运行 → 同 Windows + 通知/托盘。
- Linux: `flutter build linux --debug` → 运行 → 同 Windows + 验证 libmpv/webkit 依赖。

### 3.2 桌面专项测试
- 窗口缩放（拖拽边角）→ 断点重排。
- 最小窗口尺寸生效。
- 鼠标 hover/右键/滚轮/拖拽。
- 键盘快捷键（翻页/保存/搜索/删除/关闭）。
- 文件路径（缓存/下载/导出/备份落在正确目录）。
- 系统托盘/菜单/通知。
- 单实例 + 文件关联/深链唤醒。

## 4. Android 发布

- 签名：keystore 注入（保留原 `RELEASE_STORE_FILE` 模式或迁移到 `key.properties` + `signingConfig`）。
- 产物：AAB（Play Store）/ APK（直发）。
- minSdk 21 / targetSdk 最新；保留 applicationId `io.legado.app`（与原 ContentProvider authorities 兼容）。
- ProGuard/R8：Flutter 自带混淆 + Dart tree-shaking；原生代码（JS bridge 等）需 keep 规则。
- 多图标：activity-alias（原生 AndroidManifest 配置，Flutter Android 平台层）。
- Cronet：若保留则打包 cronet so；若弃用则移除 cronetlib。
- 渠道：保留 flavor 占位（可选）。

## 5. iOS 发布

- 签名：Apple Developer 账号 + provisioning profile + Xcode 签名。
- Info.plist 权限说明：相机（扫码）、麦克风、通知、文件访问、ATS 例外（cleartext）、URL scheme（legado/yuedu）、文件类型关联（UTType）。
- 后台模式：audio（朗读/音频后台）、fetch/processing（同步）。
- App Store 审核：内置 Web 服务、自更新（禁止）、ContentProvider 对外 API（需说明）。
- 不可应用内自更新 → 走 App Store；AppUpdate 仅提示。
- 最低 iOS 版本：依 plugin 下限（待确认，建议 iOS 13+）。

## 6. Windows 发布

- 产物：exe + dll + assets，打包为 MSIX 或 Inno Setup / NSIS 安装器。
- 签名：代码签名证书（可选，避免 SmartScreen 警告）。
- 文件关联：注册表注册 txt/epub/pdf 等 → 唤醒主实例。
- URL scheme：注册 legado:// yuedu://。
- WebView2：依赖系统 WebView2 Runtime（打包 bootstrapper 或要求预装）。
- 自更新：auto_updater / 自研检查 + 下载 + 安装。
- 依赖：media_kit libmpv、pdfium 随包分发。

## 7. macOS 发布

- 产物：.app，打包为 .dmg / .pkg。
- 签名 + 公证（notarization）：Developer ID 证书 + `xcrun notarytool`。
- Entitlements：网络（com.apple.security.network.client/server）、文件（用户选择访问 或 App Sandbox 外）、摄像头、通知、音频后台。
- App Sandbox：建议非沙盒（简化文件访问）或沙盒+目录书签；决策待确认。
- 文件关联 + URL scheme：Info.plist CFBundleDocumentTypes / CFBundleURLTypes。
- WebView：WKWebView（系统自带）。
- 自更新：Sparkle。
- 分发：DMG + Developer ID；或 Mac App Store（需沙盒，部分能力受限）。

## 8. Linux/Ubuntu 发布

- 产物：bundle 目录；打包为 AppImage / Flatpak / Snap / deb / rpm。
- 推荐 AppImage（单文件、便携、自带依赖）+ deb（Ubuntu）。
- 依赖声明：libmpv、webkit2gtk-4.x、sqlite3、libnotify、libsecret（可选）。
- 文件关联：.desktop MimeTypes。
- URL scheme：.desktop x-scheme-handler/legado。
- 自更新：AppImage update / Flatpak update；或自研检查提示。
- 桌面环境：GNOME/KDE/X11/Wayland 兼容（托盘在 Wayland 受限，待确认）。

## 9. CI / 多平台构建

- GitHub Actions matrix：android/ios/windows/macos/linux。
- 每平台 job：`flutter pub get` → `flutter analyze` → `flutter test` → `flutter build <platform>` → 上传产物。
- 桌面 job 需对应 runner（windows-latest / macos-latest / ubuntu-latest）+ apt 安装 linux 依赖。
- Golden test：固定字体与窗口尺寸环境（避免渲染差异）。

## 10. 版本号

- 保留原 versionName=`3.<yy.MMddHH>`、versionCode=`10000+git` 语义，迁移到 pubspec.yaml version + 各平台原生 versionCode/buildNumber。
- package_info_plus 读取。

## 11. 资源与字体打包

- assets/defaultData（内置书源等）、assets/web（Vue 控制台）、assets/textmate、assets/bg、assets/font、assets/epub → pubspec assets 声明，五平台共用。
- 应用图标：五平台各自生成（flutter_launcher_icons）。
- 启动屏：五平台各自配置（flutter_native_splash）。

## 12. 待确认
- 各 plugin 最低 OS 版本（影响 iOS/macOS 下限与发布范围）。
- macOS 沙盒策略（影响 Mac App Store 可行性与文件访问）。
- Linux 分发格式取舍（AppImage/Flatpak/deb）。
- WebView2 / libmpv / pdfium 的随包分发体积与许可。
- iOS 对内置 Web 服务、ContentProvider 对外 API 的审核风险。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。构建发布方案调整。

## 依赖减少 → 构建复杂度下降
- 移除音视频 native 依赖：libmpv(media_kit)、ExoPlayer/GSY、弹幕、歌词 → 桌面包体/依赖大幅减小。
- 移除 TTS native 依赖：flutter_tts → Linux 无需 speech-dispatcher。
- 移除桌面 MediaSession 强依赖：Windows SMTC/macOS NowPlaying/Linux MPRIS 自研 → 不再需要。
- 保留：WebView(flutter_inappwebview)、JS(flutter_js)、drift/sqlite、文件/路径、网络、书源规则、阅读器、书源编辑、Web 服务、窗口/托盘。

## 五平台 smoke test 范围（聚焦核心链路）
启动→书架→书源导入→搜索→详情→目录→正文加载→文本阅读→阅读设置→WebView 登录/调试→备份恢复→文件导入→数据库迁移。
- 移除：音视频播放/TTS 朗读/漫画阅读 smoke。
- 桌面专项：窗口缩放(阅读重排)/键鼠(翻页/滚轮/右键)/文件路径/托盘/Web 服务防火墙/快捷键。

## 分发影响
- Windows：无需 WebView2 额外音视频组件；保留 WebView2 Runtime 依赖。
- macOS：entitlements 移除 audio background（仅保留 network/文件）；保留 WebView(WKWebView 系统自带)。
- Linux：依赖收敛为 webkit2gtk(WebView)/sqlite3/libnotify（移除 libmpv）；AppImage/deb 体积减小。
- iOS：移除 audio background mode；Info.plist 移除 TTS_SERVICE queries（保留文件关联/URL scheme/ATS）。
- Android：foregroundServiceType 移除 mediaPlayback（保留 dataSync：下载/缓存/Web/导入导出）；移除 READ_PHONE_STATE(若仅朗读用)待确认。
