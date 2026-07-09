---
name: android-to-flutter-orchestrator
description: Use this skill as the main coordinator for a one-to-one Android-to-Flutter cross-platform migration. It orchestrates source inventory, platform target matrices, UI parity, Kotlin-to-Dart mapping, platform bridge design, migration slicing, implementation order, tests, documentation, and acceptance checks for Android, iOS, Windows, macOS, and Linux/Ubuntu.
---

# Android 到 Flutter 全平台一比一迁移总控 Skill

本 skill 是“Android 项目一比一迁移为支持 Android、iOS、Windows、macOS、Linux/Ubuntu 的 Flutter 项目”的**总协调器**。它规定迁移总流程并调度其余 7 个 skill。Ubuntu 归入 Linux desktop 目标；不需要 Web，除非用户后续明确要求。

## 使用时机

- 当用户要求“开始 Android 到 Flutter 迁移”“迁移原项目到 Flutter 全平台”“按流程推进迁移”时调用本 skill。
- 当需要协调盘点、平台矩阵、UI 规格、架构、桥接、拆批、实现、验收的先后顺序时调用。
- 作为迁移任务的入口与流程仲裁者。

## 目标

按八阶段流程，把 Android 项目一比一迁移为支持 Android、iOS、Windows、macOS、Linux/Ubuntu 的 Flutter 项目，全程文档先行、逐批实现、全平台验收，不擅自改变产品逻辑，不删除原项目代码。

## 工作流程

### 第一阶段：Android 项目盘点

调用或遵循 `android-source-inventory`。

输出：

```text
migration_docs/android_inventory.md
migration_docs/risk_register.md
migration_docs/platform_capability_inventory.md
```

### 第二阶段：全平台目标矩阵

调用或遵循 `flutter-cross-platform-targets`。

输出：

```text
migration_docs/platform_target_matrix.md
migration_docs/plugin_compatibility_matrix.md
migration_docs/responsive_layout_rules.md
migration_docs/desktop_behavior_spec.md
migration_docs/build_and_release_plan.md
```

### 第三阶段：UI 一比一规格

调用或遵循 `android-ui-parity`。

输出：

```text
migration_docs/ui_parity_spec.md
migration_docs/page_mapping_table.md
migration_docs/responsive_layout_rules.md
migration_docs/desktop_behavior_spec.md
```

### 第四阶段：Flutter 架构设计

结合 `kotlin-to-dart-mapping` 和 Flutter 最佳实践。

输出：

```text
migration_docs/flutter_architecture.md
migration_docs/kotlin_dart_mapping.md
migration_docs/model_mapping_table.md
migration_docs/repository_mapping_table.md
migration_docs/platform_abstraction_plan.md
```

### 第五阶段：全平台平台能力设计

调用或遵循 `flutter-platform-bridge`。

输出：

```text
migration_docs/platform_bridge_plan.md
migration_docs/platform_api_contract.md
migration_docs/plugin_compatibility_matrix.md
migration_docs/known_differences.md
```

### 第六阶段：迁移拆分

调用或遵循 `migration-slicer`。

输出：

```text
migration_docs/migration_plan.md
migration_docs/migration_progress.md
```

### 第七阶段：逐批实现

每次只允许执行 `migration_plan.md` 中的一个 batch。每个 batch 必须：

1. 先列计划。
2. 再改代码。
3. 再运行检查。
4. 再更新文档。
5. 再总结差异。
6. 明确影响平台。
7. 明确 Android / iOS / Windows / macOS / Linux/Ubuntu 的验收方式。

### 第八阶段：全平台验收

调用或遵循 `parity-test-golden`。

输出：

```text
migration_docs/acceptance_checklist.md
migration_docs/test_plan.md
migration_docs/cross_platform_test_plan.md
migration_docs/known_differences.md
migration_docs/build_and_release_plan.md
```

## 总控规则

1. 不允许直接开始写 Flutter 代码，除非前置文档已经存在。
2. 不允许一次性全量迁移。
3. 不允许删除 Android 原项目代码。
4. 不允许擅自改变产品逻辑。
5. 不允许只迁移 UI 而忽略数据流。
6. 不允许跳过错误态、空态、加载态、权限拒绝态。
7. 不允许跳过网络层签名、加密、header、interceptor、错误码。
8. 不允许跳过埋点、日志、异常处理。
9. 不确定行为必须在文档里标记“待确认”。
10. 每完成一个 batch，都必须更新 `migration_progress.md`。
11. 每发现一个差异，都必须更新 `known_differences.md`。
12. 每完成一个页面，都必须更新 `page_mapping_table.md`。
13. 不允许只保证 Android Flutter 可运行。
14. 不允许把 Windows/macOS/Linux/Ubuntu 留到最后“以后再适配”。
15. 不允许选择不支持目标平台的核心依赖，除非有替代方案或自研 bridge。
16. 不允许业务层依赖 Android-only API。
17. 不允许移动端 UI 直接拉伸成桌面 UI。
18. 不允许跳过桌面端输入、窗口、文件路径、权限差异。
19. 不允许不写全平台 build 方案。

## 必须输出的文档（最终交付物）

```text
migration_docs/android_inventory.md
migration_docs/risk_register.md
migration_docs/platform_capability_inventory.md
migration_docs/platform_target_matrix.md
migration_docs/plugin_compatibility_matrix.md
migration_docs/responsive_layout_rules.md
migration_docs/desktop_behavior_spec.md
migration_docs/flutter_architecture.md
migration_docs/kotlin_dart_mapping.md
migration_docs/model_mapping_table.md
migration_docs/repository_mapping_table.md
migration_docs/platform_abstraction_plan.md
migration_docs/platform_bridge_plan.md
migration_docs/platform_api_contract.md
migration_docs/migration_plan.md
migration_docs/migration_progress.md
migration_docs/acceptance_checklist.md
migration_docs/test_plan.md
migration_docs/cross_platform_test_plan.md
migration_docs/known_differences.md
migration_docs/build_and_release_plan.md
```

## 禁止事项

- 不要跳过任何阶段（盘点→平台矩阵→UI 规格→架构→桥接→拆批→实现→验收）。
- 不要在文档未就绪时进入实现阶段。
- 不要让单个阶段只产出 Android 结论（每个阶段都必须覆盖五平台）。
- 不要修改 Android 原项目业务代码。
- 不要创建 Flutter 工程或执行实际迁移——这些在后续批次中按计划进行，本 skill 只做协调与流程仲裁。

## 验收标准

- 八阶段全部执行，每阶段输出对应文档。
- 21 份最终交付物齐全且内容自洽（文档间引用一致）。
- 每个阶段结论覆盖 Android、iOS、Windows、macOS、Linux/Ubuntu。
- `migration_progress.md` 真实反映当前批次状态。
- `known_differences.md` 汇总所有跨平台差异与降级方案。
