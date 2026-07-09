---
name: flutter-platform-bridge
description: Use this skill when Android-specific APIs or SDKs cannot be migrated with pure Flutter across Android, iOS, Windows, macOS, and Linux/Ubuntu. It designs MethodChannel, EventChannel, platform views, native plugin wrappers, permission handling, lifecycle handling, services, notifications, WebView, files, background work, and third-party SDK bridges for all target platforms.
---

# Flutter 平台桥接 Skill

本 skill 服务于“Android 项目一比一迁移为支持 Android、iOS、Windows、macOS、Linux/Ubuntu 的 Flutter 项目”。它处理 Flutter 纯 Dart 无法替代的原生能力，**必须覆盖全部五个目标平台**。

## 使用时机

- 当某个 Android 原能力无法用纯 Dart 在五平台上等价实现时使用。
- 在 `kotlin-to-dart-mapping` 完成 platform_abstraction_plan 之后使用。
- 作为 `android-to-flutter-orchestrator` 第五阶段被调用。
- 当用户要求“设计 MethodChannel”“原生能力怎么桥接”“某 SDK 五平台怎么办”时。

## 目标

为每一个需要原生支持的能力，产出一份覆盖 Android / iOS / Windows / macOS / Linux 的桥接设计：plugin 选型、Channel 方案、权限、生命周期、错误封装、已知差异。

## 工作流程

必须为每个原生能力分析以下五平台实现：

```text
Android Kotlin
iOS Swift
Windows C++/Win32 或 Flutter Windows plugin
macOS Swift/AppKit
Linux C++/GTK 或 Flutter Linux plugin
```

每个能力按以下模板输出（写入 `platform_bridge_plan.md`）：

```text
能力名称：
Android 原始实现：
iOS 实现：
Windows 实现：
macOS 实现：
Linux/Ubuntu 实现：
Dart API：
平台 API：
是否已有 plugin：
plugin 支持平台：
缺失平台：
MethodChannel/EventChannel/PlatformView 方案：
权限要求：
生命周期要求：
测试方式：
已知差异：
```

针对每个能力，必须逐条判断：

1. 是否已有成熟 Flutter plugin 可替代。
2. plugin 是否支持 Android、iOS、Windows、macOS、Linux。
3. 是否需要 MethodChannel。
4. 是否需要 EventChannel。
5. 是否需要 PlatformView。
6. 是否需要保留原生 Android module。
7. 是否需要自定义 Flutter plugin。
8. 权限处理（运行时权限请求、拒绝流程）。
9. Activity lifecycle（onCreate/onResume/onPause/onDestroy 钩子）。
10. Application lifecycle。
11. iOS AppDelegate / SceneDelegate 钩子。
12. macOS entitlements（沙盒、网络、文件、摄像头、通知）。
13. Windows installer / capability（打包签名、能力声明）。
14. Linux desktop portal / XDG（文件选择、通知、自启动）。
15. 后台执行限制（Android Doze/后台限制、iOS 后台模式、桌面端进程模型）。
16. Android 版本兼容（minSdk / targetSdk 差异、权限变化）。
17. iOS/macOS 版本兼容。
18. 错误码和异常封装（平台异常 → Dart 异常 → 用户提示）。
19. 线程切换（平台线程 ↔ Flutter UI 线程）。
20. SDK 初始化顺序（在哪个生命周期点初始化、依赖关系）。
21. Flutter 与各平台的数据结构协议（参数编解码、大对象、二进制）。

## 必须输出的文档

```text
migration_docs/platform_bridge_plan.md
migration_docs/platform_api_contract.md
migration_docs/plugin_compatibility_matrix.md
migration_docs/known_differences.md
```

- `platform_bridge_plan.md`：每个能力的全平台桥接方案（上述模板）。
- `platform_api_contract.md`：每个 MethodChannel/EventChannel 的方法名、参数、返回、错误码契约。
- `plugin_compatibility_matrix.md`：所有候选 plugin × 五平台支持矩阵 + 替代方案。
- `known_differences.md`：无法一比一实现的差异，记录差异点、影响、降级方案。

## 禁止事项

- 不要只写 Android MethodChannel。
- 不要忽略 iOS、Windows、macOS、Linux。
- 不要默认所有平台都能实现同一能力。
- 不要用“近似实现”冒充一比一迁移（必须明示差异）。
- 不要忽略生命周期。
- 不要忽略权限拒绝流程。
- 不要直接把 native exception 暴露给 UI（必须封装为 Dart 异常 + 错误码 + 用户文案）。
- 不要把桌面端能力简单标记为“不支持”——必须先找替代方案或抽象降级方案，再写入 `known_differences.md`。

## 验收标准

- 每个原生能力都有 Android / iOS / Windows / macOS / Linux 五平台实现判断（无证据处标“待确认”）。
- 每个 plugin 都有五平台兼容性检查，缺失平台有替代/自研 bridge/已知差异。
- 缺失平台能力有 bridge、替代方案或明确已知差异，三者必居其一。
- 每个 Channel 有完整 API 契约（方法、参数、返回、错误码）。
- 所有差异均同步写入 `known_differences.md`。
