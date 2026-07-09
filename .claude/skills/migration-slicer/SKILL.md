---
name: migration-slicer
description: Use this skill when planning a large Android-to-Flutter cross-platform migration. It breaks the migration into small, safe, reviewable batches with goals, files, implementation steps, acceptance criteria, test commands, rollback boundaries, platform impact, Android/iOS/Windows/macOS/Linux acceptance notes, risk notes, and documentation updates.
---

# 迁移拆批 Skill

本 skill 服务于“Android 项目一比一迁移为支持 Android、iOS、Windows、macOS、Linux/Ubuntu 的 Flutter 项目”。它把大迁移拆成多个小而安全、可独立验收的批次，禁止一次性全量重写。

## 使用时机

- 在前置文档（盘点 / 平台矩阵 / UI 规格 / 架构 / 风险）就绪后使用。
- 当需要把迁移切成可执行批次、安排实现顺序时调用。
- 作为 `android-to-flutter-orchestrator` 第六阶段被调用。
- 当用户要求“拆分迁移计划”“安排批次”“排实现顺序”时。

## 目标

产出一份可逐批执行、可独立验收、可回滚的迁移计划，并保证每个批次都带全平台影响分析。

## 工作流程

### 1. 检查前置文档

必须先读取：

```text
migration_docs/android_inventory.md
migration_docs/ui_parity_spec.md
migration_docs/flutter_architecture.md
migration_docs/risk_register.md
migration_docs/platform_target_matrix.md
migration_docs/plugin_compatibility_matrix.md
```

如果这些文件不存在，**必须先提示需要完成前置阶段，不要直接拆迁移计划**。

### 2. 拆分批次

每个迁移批次必须包含：

1. batch 名称。
2. 目标。
3. 涉及 Android 源文件。
4. 涉及 Flutter 目标文件。
5. 实现步骤。
6. 验收标准。
7. 测试命令。
8. 回滚边界。
9. 风险点。
10. 文档更新项。
11. 影响平台。
12. Android 验收。
13. iOS 验收。
14. Windows 验收。
15. macOS 验收。
16. Linux/Ubuntu 验收。
17. 跨平台风险。

### 3. 推荐拆分顺序

1. Flutter 工程骨架，启用 Android、iOS、Windows、macOS、Linux。
2. 建立平台目标矩阵。
3. 建立 plugin 兼容性矩阵。
4. 主题、颜色、字体、图片资源。
5. 响应式布局基础设施。
6. 桌面窗口、键鼠、快捷键基础设施。
7. 路由 shell。
8. 通用 loading / empty / error 组件。
9. 网络层。
10. 本地存储抽象。
11. 平台 service 抽象。
12. 核心数据模型。
13. 低依赖页面。
14. 高依赖页面。
15. Android 平台 bridge。
16. iOS 平台 bridge。
17. Windows 平台 bridge。
18. macOS 平台 bridge。
19. Linux/Ubuntu 平台 bridge。
20. 埋点、日志、异常处理。
21. Golden / Widget / Integration tests。
22. 全平台 build 检查。
23. 性能、启动耗时、包体检查。
24. 发布/打包方案。

### 4. 进度跟踪

每个批次在计划中标注状态（未开始 / 进行中 / 已完成 / 已阻塞），完成后同步更新 `migration_progress.md`。

## 必须输出的文档

```text
migration_docs/migration_plan.md
migration_docs/migration_progress.md
```

- `migration_plan.md`：全部批次清单，每批含上述 17 项。
- `migration_progress.md`：批次状态、完成日期、差异、阻塞项。

## 禁止事项

- 不要允许一次性全量重写。
- 不要让一个批次跨太多无关模块（单批应聚焦单一关注点）。
- 不要在前置文档缺失时直接开始实现。
- 不要跳过测试命令和验收标准。
- 不要把 Windows/macOS/Linux/Ubuntu 留到最后“以后再适配”（桌面平台能力必须在相关批次同步纳入）。
- 不要让某批次只验收 Android。

## 验收标准

- 迁移计划被拆成小批次，每个批次聚焦单一关注点。
- 每个批次都有全平台影响分析（11–17 项齐全）。
- 每个批次都可以独立检查、回滚和记录进度。
- `migration_progress.md` 反映批次真实状态，无虚报。
