---
name: flutter-cross-platform-targets
description: Use this skill when planning a Flutter app that must support Android, iOS, Windows, macOS, and Linux/Ubuntu. It creates platform target matrices, plugin compatibility checks, responsive layout rules, input behavior rules, packaging requirements, permission differences, storage differences, build commands, and platform-specific risk notes.
---

# Flutter 全平台目标 Skill

本 skill 服务于“Android 项目一比一迁移为支持 Android、iOS、Windows、macOS、Linux/Ubuntu 的 Flutter 项目”。它确保迁移后的 Flutter 项目**从一开始就支持全平台**，而非“先移动端再补桌面端”。

## 使用时机

- 在 `android-source-inventory` 之后、架构设计之前使用。
- 当需要建立全平台目标矩阵、plugin 兼容性、响应式规则、桌面行为、构建发布方案时调用。
- 作为 `android-to-flutter-orchestrator` 第二阶段被调用。
- 当用户要求“全平台方案”“桌面端怎么办”“plugin 兼容性”“build 命令”时。

## 目标

产出五平台（Android、iOS、Windows、macOS、Linux/Ubuntu）的目标矩阵、能力差异、构建测试方案，作为后续架构与拆批的基础。Ubuntu 归入 Linux desktop 目标。不需要 Web，除非用户后续明确要求。

## 工作流程

### 1. 确定平台目标

```text
Android
iOS
Windows
macOS
Linux / Ubuntu
```

### 2. 分析平台差异（逐类）

**UI 差异**：手机竖屏 / 手机横屏 / 平板 / 桌面窗口 / 窗口缩放 / 最小窗口尺寸 / 高 DPI·Retina / 鼠标 hover / 鼠标右键 / 滚轮 / 拖拽 / 键盘快捷键 / focus traversal / 返回键·Escape·Command+Q·Alt+F4。

**导航差异**：Android back / iOS back gesture / desktop Escape / desktop window close / deep link·app link·universal link / 多窗口或单窗口限制。

**输入差异**：触摸 / 鼠标 / 键盘 / 输入法 / 文本选择 / 复制粘贴 / 快捷键 / 桌面端菜单栏需求。

**文件系统差异**：Android app storage / iOS sandbox / Windows AppData / macOS Application Support / Linux XDG directories / 临时目录 / 下载目录 / 文件选择器 / 文件权限。

**权限差异**：Android runtime permission / iOS Info.plist permission / macOS entitlements / Windows capability·installer behavior / Linux desktop portal·system permission。

**网络差异**：HTTP·HTTPS / 证书 / 代理 / 本地回环地址 / cleartext policy / ATS / 桌面端代理环境变量。

**平台能力**：通知 / 后台任务 / WebView / deeplink / 剪贴板 / 分享 / 相机相册 / 文件打开 / 系统托盘 / 桌面菜单 / 自启动 / 多实例 / App lifecycle。

### 3. 第三方依赖检查

- 每个 Flutter plugin 必须检查是否支持 Android、iOS、Windows、macOS、Linux。
- 如果 plugin 不支持某个平台，必须给出替代方案。
- 如果没有替代方案，必须设计 platform bridge 或标记已知差异。

### 4. 构建命令

- Android: `flutter build apk` / `flutter build appbundle`
- iOS: `flutter build ipa`
- Windows: `flutter build windows`
- macOS: `flutter build macos`
- Linux/Ubuntu: `flutter build linux`

### 5. 测试命令

- `flutter analyze`
- `flutter test`
- 对每个平台至少给出 smoke test 方案。
- 桌面端要包含窗口缩放、键鼠输入、菜单、文件路径相关测试。

## 必须输出的文档

```text
migration_docs/platform_target_matrix.md
migration_docs/plugin_compatibility_matrix.md
migration_docs/responsive_layout_rules.md
migration_docs/desktop_behavior_spec.md
migration_docs/build_and_release_plan.md
migration_docs/known_differences.md
```

- `platform_target_matrix.md`：五平台 × 各差异维度 的目标矩阵（含最低版本、特性支持、风险）。
- `plugin_compatibility_matrix.md`：所有候选 plugin × 五平台支持 + 替代方案。
- `responsive_layout_rules.md`：断点、移动/平板/桌面布局、最小窗口尺寸、缩放行为。
- `desktop_behavior_spec.md`：键鼠、右键、滚轮、快捷键、焦点、菜单、窗口关闭、托盘、自启动。
- `build_and_release_plan.md`：五平台 build 命令、签名、打包、分发、CI。
- `known_differences.md`：五平台能力差异汇总。

## 禁止事项

- 不要假设 Android 可用的 Flutter plugin 在所有平台都可用。
- 不要只做移动端布局。
- 不要忽略桌面端窗口缩放。
- 不要忽略鼠标、键盘、右键、滚轮、快捷键。
- 不要忽略 macOS / Windows / Linux 的文件路径差异。
- 不要忽略 iOS / macOS 的权限和 entitlements。
- 不要忽略 Linux / Ubuntu 的桌面环境差异（GNOME/KDE/X11/Wayland）。
- 不要用“后续再适配桌面端”作为方案。
- 不要把不支持的平台能力隐藏起来，必须写入 `known_differences.md`。

## 验收标准

- 已建立五平台目标矩阵，覆盖 UI/导航/输入/文件/权限/网络/平台能力全部维度。
- 已建立 plugin 兼容性矩阵，缺失平台有替代/bridge/已知差异。
- 已建立响应式布局和桌面行为规则。
- 已建立全平台 build 和 release 方案（含签名、打包、CI）。
- 所有跨平台差异写入 `known_differences.md`。
