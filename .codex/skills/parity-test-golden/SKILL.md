---
name: parity-test-golden
description: Use this skill when verifying Android-to-Flutter cross-platform parity. It creates acceptance checklists, widget tests, golden tests, integration tests, desktop smoke tests, screenshot comparison plans, route checks, state checks, API checks, storage checks, plugin checks, platform bridge checks, and regression validation for Android, iOS, Windows, macOS, and Linux/Ubuntu.
---

# 一比一验收与 Golden 测试 Skill

本 skill 服务于“Android 项目一比一迁移为支持 Android、iOS、Windows、macOS、Linux/Ubuntu 的 Flutter 项目”。它验收迁移结果与全平台可用性，不为一比一标准打折扣。

## 使用时机

- 在迁移实现阶段与收尾阶段使用。
- 当需要建立验收清单、测试计划、Golden/Widget/Integration 测试、桌面 smoke test、截图对比时调用。
- 作为 `android-to-flutter-orchestrator` 第八阶段被调用。
- 当用户要求“验收”“Golden 测试”“全平台 smoke test”“回归验证”时。

## 目标

为每个页面、状态、路由、数据流、平台能力建立验收项，并覆盖五平台构建与 smoke test，确保 Flutter 端与 Android 原项目行为一比一。

## 工作流程

### 1. 验收覆盖项

逐项建立验收清单：

1. 页面一比一验收。
2. 路由一比一验收。
3. loading / success / empty / error / no network / permission denied 状态验收。
4. API 请求验收。
5. JSON 解析验收。
6. Repository 行为验收。
7. 本地存储验收。
8. 权限行为验收。
9. 返回键行为验收。
10. Dialog / BottomSheet / Toast / Snackbar 验收。
11. 埋点和日志验收。
12. platform bridge 验收。
13. Golden test。
14. Widget test。
15. Integration test。
16. 截图对比。
17. 已知差异记录。

### 2. 全平台验收

必须覆盖：

```text
Android build
iOS build
Windows build
macOS build
Linux/Ubuntu build
移动端 UI
桌面端 UI
窗口缩放
键盘输入
鼠标输入
滚轮
右键
文件路径
权限流程
平台 plugin 可用性
平台 bridge 可用性
```

### 3. 测试分层

测试计划必须区分：

```text
通用 Dart 单测
Flutter widget test
移动端 integration test
桌面端 smoke test
平台 bridge test
Golden test
手工验收项
```

### 4. Golden 与截图对比

- 为每个页面、每个关键状态建立 Golden 基线。
- Golden 更新必须显式（`--update-goldens`），不得随便更新。
- 桌面端 Golden 需固定窗口尺寸与字体渲染环境。

## 必须输出的文档

```text
migration_docs/acceptance_checklist.md
migration_docs/test_plan.md
migration_docs/cross_platform_test_plan.md
migration_docs/known_differences.md
migration_docs/build_and_release_plan.md
```

- `acceptance_checklist.md`：页面/状态/路由/数据流/平台能力逐项验收清单 + 通过/未通过状态。
- `test_plan.md`：分层测试计划（Dart 单测 / widget / integration / golden / 手工）。
- `cross_platform_test_plan.md`：五平台 build + smoke test（窗口缩放、键鼠、菜单、文件路径、权限流程、plugin、bridge）。
- `known_differences.md`：测试中发现的差异（同步更新）。
- `build_and_release_plan.md`：五平台构建与发布验证。

## 禁止事项

- 不要为了通过测试而降低一比一标准。
- 不要随便更新 golden 文件。
- 不要把未验证页面标记为完成。
- 不要只测成功态（必须覆盖 empty/error/no network/permission denied）。
- 不要只验收 Android（必须覆盖 iOS/Windows/macOS/Linux）。
- 不要跳过 Windows/macOS/Linux/Ubuntu 的 smoke test。
- 不要用 mock 通过的方式替代真实平台 bridge 验收。

## 验收标准

- 每个页面、状态、路由、数据流、平台能力都有验收项。
- 全平台 build 和 smoke test 都被纳入计划（五平台齐全）。
- 已知差异明确记录在 `known_differences.md`。
- Golden 基线覆盖关键页面与全部状态。
- 未通过项不得标记完成，必须留 issue。
