# Android -> Flutter 全平台迁移：阶段性 Checkpoint 与并行 Worktree 准备报告

> 生成日期：2026-07-09 | 分支：dev-0.1.0 | Commit: 8a95adab1

---

## 1. 文档状态确认

已逐一核对迁移文档与实际代码状态，所有已完成 batch 状态与交接信息完全一致，无差异。

| 批次 | 名称 | 状态 | 备注 |
|---|---|---|---|
| A1 | Flutter 工程骨架 + 五平台 enable | done | 2026-07-09 完成 |
| A2 | lint/analyze/test 基线 | done | 2026-07-09 完成 |
| A3 | 基础依赖 + DI 骨架 | done | 2026-07-09 完成 |
| A4 | 目录结构与模块边界 | done | 2026-07-09 完成 |
| A5 | 主题/颜色/字体/assets | done | 2026-07-09 完成 |
| A6 | 响应式布局基础 | done | 2026-07-09 完成 |
| A7 | 桌面窗口/键鼠/快捷键/右键/滚轮/focus | done | 2026-07-09 完成 |
| B1 | PlatformInfoService / PathService | done | 2026-07-09 完成 |
| B2 | FileService / PermissionService | done | 2026-07-09 完成 |
| B3 | ClipboardService / ShareService | done | 2026-07-09 完成 |
| B4 | WindowService / TrayService | done | 2026-07-09 完成 |
| B5 | DeepLink / FileAssociation / ProcessText | done | 2026-07-09 完成 |
| B6 | NotificationService（下载/Web） | done | 2026-07-09 完成 |
| B7 | BackgroundTaskService（下载/缓存/Web/导入导出） | done | 2026-07-09 完成 |
| C1 | drift 数据库骨架 | done | 2026-07-09 完成；schemaVersion=1 |
| C2 | 核心表 schema | done | 2026-07-09 完成；schemaVersion=2 |
| C3 | 剩余表 schema | pending | 下一阶段 |
| D1 | dio 网络骨架 | pending | 并行分支 batch/d1-network |
| D5 | crypto / encode | pending | 并行分支 batch/d5-crypto |
| E1 | ScriptEngine 抽象 | pending | 并行分支 batch/e1-script-engine |

---

## 2. Git 检查结果

| 检查项 | 结果 |
|---|---|
| 当前主分支 | dev-0.1.0 |
| git diff --check | 通过（无 whitespace/CRLF 问题） |
| 原 Android 项目越界修改 | 未发现（所有改动限于 legado_app/ 和 migration_docs/） |
| 工作区状态 | 已干净（checkpoint commit 后无残留） |

---

## 3. Checkpoint Commit

| 项目 | 值 |
|---|---|
| 是否创建 | 是 |
| Commit Hash | 8a95adab1 |
| Commit Message | migration: checkpoint through C2 core database schema |
| 变更文件数 | 91 files changed, 17106 insertions(+) |
| Commit 后 git status | 干净（无未提交改动） |

本次 checkpoint 覆盖了 A1-A7 全部工程基础、B1-B7 全部平台抽象、C1-C2 数据库骨架与核心表的完整代码、测试和文档。

---

## 4. Worktree 创建结果

| Worktree | 目录路径 | 分支名 | 状态 |
|---|---|---|---|
| D1 网络骨架 | D:/legado_d1_network | batch/d1-network | 创建成功，工作区干净 |
| D5 crypto/encode | D:/legado_d5_crypto | batch/d5-crypto | 创建成功，工作区干净 |
| E1 ScriptEngine | D:/legado_e1_script | batch/e1-script-engine | 创建成功，工作区干净 |

三个 worktree 均基于 checkpoint commit (8a95adab1) 创建，包含 A1-C2 全部已完成工作。

---

## 5. 后续执行目录规划

| 批次 | 任务 | 执行目录 | 分支 | 说明 |
|---|---|---|---|---|
| C3 | 剩余表 schema | D:/legado-flutter | dev-0.1.0（主线） | 建议继续在主目录执行，与 C1-C2 连续 |
| D1 | dio 网络骨架 | D:/legado_d1_network | batch/d1-network | 独立 worktree 并行执行 |
| D5 | crypto / encode | D:/legado_d5_crypto | batch/d5-crypto | 独立 worktree 并行执行 |
| E1 | ScriptEngine 抽象 | D:/legado_e1_script | batch/e1-script-engine | 独立 worktree 并行执行 |

---

## 6. 注意事项

- 不要在同一个目录同时跑多个 batch。每个 batch 独占目录。
- 不要自动合并并行分支。每个并行分支完成后，先回报总结，再单独做合并检查。
- 原 Android 项目仍然禁止修改。只能只读参考。
- C3 建议继续在主目录 D:/legado-flutter 执行，因为它依赖 C2 的连续性。
- D1/D5/E1 使用独立 worktree，可安全并行，互不干扰。
- C3 不依赖 D1/D5/E1，因此 C3 可与 D1/D5/E1 并行执行。
- D1 完成后阻塞 D2-D6 和 E5；D5 完成后阻塞 E6；E1 完成后阻塞 E2-E9 和 F1。
- 每个并行分支完成后，需先执行 flutter analyze、flutter test、module boundary check，再考虑合并。

---

## 7. 项目概况

- **迁移目标：** 将 Android 项目 legado 迁移为 Flutter 全平台项目，支持 Android / iOS / Windows / macOS / Linux / Ubuntu。
- **迁移范围（v2）：** 找书 -> 管理书 -> 文本阅读。
- **明确不迁移：** 漫画、音频、视频、TTS/听书/朗读、弹幕、歌词、完整 MediaSession、RSS 阅读、字典、规则订阅。
- **Flutter 工程目录：** legado_app/

---

## 8. 当前测试基线

截至 C2 完成，flutter test 共通过 181/181 个测试用例。

| 指标 | 值 |
|---|---|
| flutter analyze | No issues found |
| flutter test | 181/181 passed |
| module boundary check | OK (no violations) |
| git diff --check | 通过 |

---

## 9. 当前有效风险摘要

| 风险编号 | 风险 | 评级 | 当前状态 |
|---|---|---|---|
| R1 | JS 书源引擎（Rhino -> flutter_js） | 极高 | 待 E 阶段验证 |
| R2 | Cronet 网络栈 | 极高 | 待确认书源依赖度 |
| R3 | Room v89 数据库迁移 | 极高 | 待 C7-C9 验证 |
| R5 | WebView 桌面端 | 高（降级） | 仅书源登录/调试需要 |
| R11 | 阅读排版/翻页引擎自研 | 高 | 待 G 阶段 |

---

*报告结束*
