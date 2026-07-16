# TRAE CLI 迁移执行交接文件

> 生成时间：2026-07-16
> 主线 HEAD：67fb78e3525158f15b3828af0aa5ceed0f279dc4
> 主线分支：dev-0.1.0
> 用途：TRAE CLI 后续波次化执行的唯一入口文件。

---

## 1. 项目目标和范围

### 核心链路

```
书源管理
→ 搜索书籍
→ 加入书架
→ 获取目录
→ 获取正文
→ 文本阅读
→ 阅读进度
→ 书签
→ 设置
→ Legacy 数据导入
→ 备份恢复
```

### 目标平台

- Android
- iOS
- Windows
- macOS
- Linux

### 明确排除（out-of-scope，不迁移）

- 漫画
- 音频
- 视频
- TTS、朗读、听书
- RSS
- 字典
- 规则订阅中心
- 歌词
- 弹幕
- 完整 MediaSession

### 硬约束

- 原 Android `app/`、`modules/` 只允许只读参考，禁止修改。
- 不生成 `.docx`、`.pdf`、`.xlsx`、`.pptx`。
- 报告只用 Markdown / 纯文本。
- 不擅自 `reset` / `rebase` / `cherry-pick` / `push --force`。
- 不为通过测试扩大迁移范围。
- 不恢复 TTS / RSS / 字典 / 规则订阅 / 漫画 / 音视频 / 弹幕 / 歌词字段。

---

## 2. 当前 Git 状态

### 主仓库

- 路径：`/home/mi/disk/legado-flutter`
- 分支：`dev-0.1.0`
- HEAD：`67fb78e3525158f15b3828af0aa5ceed0f279dc4`
- 工作区：干净（`git status --short` 无输出）
- `git diff --check`：EXIT=0

### worktree 列表

```
/home/mi/disk/legado-flutter  67fb78e35 [dev-0.1.0]
```

- 无残留 worktree。
- 无未合并本地分支（`git branch --no-merged dev-0.1.0` 为空）。
- 本地分支：`dev-0.1.0`（当前）、`main`。

### E4 清理结果

- E4 worktree（`/home/mi/disk/legado_e4_js_extensions_core`）：已 `git worktree remove` 成功。
- E4 branch（`batch/e4-js-extensions-core` @ `28aa5d275`）：已 `git branch -d` 成功。
- 删除前验证：E4 worktree 工作区干净、无未跟踪文件、HEAD 已包含在 dev-0.1.0、无未合并提交。
- 无未合并内容。

### 最近 30 个 commit

```
67fb78e35 (HEAD -> dev-0.1.0, origin/dev-0.1.0) merge: C11 backup and restore
325f8dfc3 merge: E5 JsExtensions network methods
be7860b39 fix: finalize C11 backup safety
2d9442a43 fix: complete E5 Android compatibility
761604775 fix: align E5 Android network semantics
64236c6e6 fix: stream C11 backup and restore
b7ea92689 fix: harden C11 backup and restore
389d0f37d fix: harden E5 JS network bridge
1fc5996e4 migration: C11 backup and restore
6c82d8734 migration: E5 JsExtensions network methods
79c29569b Merge branch 'fix/review-remaining-p2' into dev-0.1.0
6aa4c71bf fix: resolve remaining review P2 issues
5cda9e841 Merge commit 'd2893606c36b934c3f466ec41503c5a812e17b0b' into dev-0.1.0
d2893606c fix: harden F1 rule preprocessing
97c444c8c Merge branch 'fix/review-c9-import-safety' into dev-0.1.0
9e325c592 fix: finalize C9 import compatibility
be1043a41 fix: harden legacy database import safety
9ac49c7b3 Merge commit '604b8a0215bba5c51c2df252d98a631318ca6109' into dev-0.1.0
604b8a021 fix: stabilize production JS runtime bridge
698fc3037 merge: E4 JsExtensions core methods
28aa5d275 fix: finalize E4 review cleanup
0c8cf5c12 fix: align E4 source tag semantics
c569f6fbd merge: C10 settings persistence
d27e378de migration: C10 settings persistence
ea8004515 migration: E4 JsExtensions core methods
457730309 merge: C9 legacy database importer
4bf04ecb1 fix: migrate legacy groups and reading progress
fa74dab51 fix: complete C9 importer idempotency
a5391d02c merge: F1 AnalyzeRule core pipeline
c6a839f7d fix: complete F1 async rule preprocessing
```

---

## 3. 已完成 batch

### 工程基础（A1-A7）

全部 done。

### 平台抽象（B1-B7）

全部 done。

### 数据层（C1-C11）

| Batch | 状态 | merge commit / 备注 |
|---|---|---|
| C1 | done | drift 数据库骨架 |
| C2 | done | 核心表 schema，schemaVersion=2 |
| C3 | done | 剩余表 schema，schemaVersion=3 |
| C4 | done | DAO batch 1 |
| C5 | done | DAO batch 2 |
| C6 | done | TypeConverter |
| C7 | done | legacy Room v89 schema mapping（merge 7aa616774） |
| C8 | done | schema diff / migration test（merge abcc4cc5b） |
| C9 | done | LegacyDbImporter（merge 457730309） |
| C10 | done | settings persistence（merge c569f6fbd） |
| C11 | done | 备份恢复（merge 67fb78e35） |

### 网络与解析（D1-D11）

全部 done。

### JS 引擎（E1-E5）

| Batch | 状态 | merge commit / 备注 |
|---|---|---|
| E1 | done | ScriptEngine 抽象 |
| E2 | done-partial | flutter_js 五平台实测；仅 Linux runtime 真实验证通过；Android/iOS/macOS/Windows pending |
| E3 | done | JsExtensions 102 方法范围重判 |
| E4 | done | JsExtensions core methods（merge 698fc3037） |
| E5 | done | JsExtensions network methods（merge 325f8dfc3） |

### 规则引擎（F1）

| Batch | 状态 | merge commit / 备注 |
|---|---|---|
| F1 | done | AnalyzeRule 核心主链路（merge a5391d02c） |

### 已合入主线的 fix 分支

- `fix/review-remaining-p2`（79c29569b）
- `fix/review-c9-import-safety`（97c444c8c）
- F1-fix（c6a839f7d）
- E4-fix / E4-fix2（0c8cf5c12、28aa5d275）
- C9-fix / C9-fix2 / C9-fix3（b9d557541、109ad8297、4bf04ecb1）
- E5 review fixes（389d0f37d、761604775、2d9442a43）
- C11 review fixes（b7ea92689、64236c6e6、be7860b39）

---

## 4. 剩余 batch

### 未开始的 in-scope batch（按阶段分组）

#### E 阶段剩余

| Batch | 依赖 | 阻塞 | 备注 |
|---|---|---|---|
| E6 | E4, B2, D5 | E8 | JsExtensions batch 2（文件/路径/编码/加解密，40+ 方法） |
| E7 | E4 | E8, F8, H3 | JsExtensions batch 3（解析/日志/调试/WebView 登录/系统信息，13+ 方法）；WebView 相关方法依赖 H3 |
| E8 | E5, E6, E7 | E9, F | JS 异步/异常/日志/超时/取消/Int64 精度 |
| E9 | E8 | F, J6 | JS 书源回归测试集（D19 极高风险） |

#### F 阶段剩余

| Batch | 依赖 | 阻塞 | 备注 |
|---|---|---|---|
| F2 | F1 | F6, I3 | WebBook 搜索；**E5 已完成，F2 启动条件已满足** |
| F3 | F1 | I4 | WebBook 详情 |
| F4 | F1 | I5 | WebBook 目录 |
| F5 | F1, C4 | G3, I10 | WebBook 正文 |
| F6 | F2 | F7, I3 | SearchModel 多源并发 |
| F7 | F6 | I3 | 搜索结果合并/去重/错误聚合 |
| F8 | F2-F5, E8 | I7, H4 | 规则调试链路 |

#### G 阶段（全部 pending）

G1-G10，依赖 A4/A5/A7/F5/C10。

#### H 阶段（全部 pending）

H1-H11，依赖 A4/E7/D3/B7/A5。H2（flutter_inappwebview 五平台实测）为极高风险。

#### I 阶段（全部 pending）

I1-I15，依赖前置核心链路就绪。

#### J 阶段（全部 pending）

J1-J11，依赖对应前置模块。

### done-partial batch

- **E2**：仅 Linux runtime 真实验证通过。Android/iOS/macOS/Windows runtime 实测仍 pending，需对应平台环境执行 `integration_test/platform_plugin_smoke_test.dart`。

### 仅待平台实测的 pending 项

- Android/iOS/macOS/Windows 的 flutter_js runtime smoke（E2 补验证）
- Android/iOS/macOS/Windows 的 `flutter_secure_storage` / `shared_preferences` / `flutter_js` 三类插件 smoke（`integration_test/platform_plugin_smoke_test.dart`）

### batch 依赖关系（关键路径）

```
E6 → E7 → E8 → E9 → F（F2-F5 可在 E8 后并行）
E5 已完成 → F2 启动条件已满足
F1 已完成 → F2-F5 可启动
F2 → F6 → F7
F5 → G3 → G6 → G7/G8/G9
H1 → H2 → H3/H4/H5/H6
I1 阻塞于 A5-A7、C10（已完成）→ I2-I15 可启动
```

### 推荐波次合并顺序

1. 波次 1：F2-F5（WebBook 主链路）+ E6/E7（JsExtensions 剩余）
2. 波次 2：E8 + F6-F8 + G1-G3
3. 波次 3：G4-G10 + H1-H2
4. 波次 4：H3-H11 + I1-I8
5. 波次 5：I9-I15 + J1-J4
6. 波次 6：J5-J11 + E2 四平台补验证

---

## 5. 当前质量基线

| 指标 | 结果 |
|---|---|
| flutter pub get | 通过 |
| dart format | 通过（324 files, 0 changed） |
| flutter analyze | No issues found! (ran in 1.9s) |
| flutter test | **1446 passed, 1 skipped** |
| skipped 原因 | `flutter_js` runtime 在无 `LIBQUICKJSC_TEST_PATH` 环境下跳过（Linux 已设环境变量则全通过） |
| QuickJS 是否真实执行 | **是**（Linux：LIBQUICKJSC_TEST_PATH 指向预编译 .so，E5 真实 QuickJS 本地 HTTP server 测试 94 passed） |
| module boundary | OK (no violations) |
| git diff --check | EXIT=0 |
| schemaVersion | **3**（Drift，未改为 Room v89） |
| backup formatVersion | **2** |
| 已知 P0/P1/P2 | **0** |
| 已知代码问题 | **0** |

---

## 6. 平台状态

### Linux（已实测）

- flutter_js runtime：**已真实加载并执行 JS**（QuickJsRuntime2 + eval 1+1=2 + JSON/function/error + E5 真实网络 bridge）
- flutter test：1446 passed, 1 skipped（设置 LIBQUICKJSC_TEST_PATH 后全通过）
- `flutter build linux --debug`：仍受 `tray_manager` 缺 `libayatana-appindicator3-dev` / `pkgconf` 系统依赖影响（与 flutter_js runtime 无关）
- `flutter_secure_storage` Linux 后端：libsecret，runtime 可用性探测已实现，未做 runtime smoke

### Android（pending）

- flutter_js runtime：pending（待对应环境验证）
- 插件 smoke（flutter_js / flutter_secure_storage / shared_preferences）：pending
- 验证命令：`flutter test integration_test/platform_plugin_smoke_test.dart -d <android-device-id>`

### iOS（pending）

- flutter_js runtime：pending
- 插件 smoke：pending
- 验证命令：`flutter test integration_test/platform_plugin_smoke_test.dart -d <ios-device-id>`

### macOS（pending）

- flutter_js runtime：pending
- 插件 smoke：pending
- 验证命令：`flutter test integration_test/platform_plugin_smoke_test.dart -d macos`

### Windows（pending）

- flutter_js runtime：pending
- 插件 smoke：pending
- 验证命令：`flutter test integration_test/platform_plugin_smoke_test.dart -d windows`

> **重要**：当前 Linux 的 QuickJS 测试结果不得替代以上四个平台。只有在对应目标平台执行入口并保存日志后，才能把该平台从 `pending` 改为 verified。

---

## 7. 波次级自动开发规则

后续 TRAE CLI 不对每个 batch 单独 Review。

### 固定流程

```
规划一个执行波次
→ 同时实现该波次内多个 batch
→ 每个 batch 完成本地自测
→ 合并到波次集成分支
→ 对整个波次统一做一次独立 Review
→ 统一修复全部确认问题
→ 对整个波次做一次最终验收
→ 合并 dev-0.1.0
→ 清理全部分支和 worktree
→ 下一波次
```

### 波次规则

- 每波默认 4 个 batch，可根据依赖调整为 2～5 个。
- 有直接依赖或高冲突的 batch 不强行并行。
- 同一波次不得同时进行互相冲突的数据库 schema 修改。
- 同一波次不得并行修改同一个核心公共协议。
- 文档冲突允许在集成分支统一解决。
- 每个 batch 实现后只做格式、分析、专项测试和工作区检查。
- 不对单个 batch 单独启动 Code Review。
- Review 仅在波次集成完成后执行一次。

### 统一 Review 标准

统一 Review 只报告满足至少一项的问题：

- 明确代码位置
- 明确触发条件
- 可复现失败测试
- 与 Android 行为存在可证明差异

**纯理论风险不能阻止波次合并。**

### 每个波次最多

1. 一轮多 batch 实现
2. 一次统一 Review 和集中修复
3. 一次最终验收

**禁止无限复核。**

---

## 8. 波次合并门槛

波次合并到 `dev-0.1.0` 前必须全部满足：

- P0 = 0
- P1 = 0
- P2 = 0
- 已知代码问题 = 0
- flutter analyze 通过
- flutter test 通过
- 所有 batch 专项测试通过
- 波次集成测试通过
- module boundary 通过
- git diff --check 通过
- 原 Android 项目无修改
- 无 out-of-scope 功能
- 工作区干净

---

## 9. 环境

### flutter_js 测试环境变量（Linux）

```bash
export LIBQUICKJSC_TEST_PATH="$HOME/.pub-cache/hosted/pub.dev/flutter_js-0.8.7/linux/shared/libquickjs_c_bridge_plugin.so"
```

### 完整验证命令

```bash
cd /home/mi/disk/legado-flutter/legado_app

flutter pub get

dart format --output=none --set-exit-if-changed \
  lib test integration_test tool

flutter analyze

# 设置 flutter_js 环境变量（Linux）
export LIBQUICKJSC_TEST_PATH="$HOME/.pub-cache/hosted/pub.dev/flutter_js-0.8.7/linux/shared/libquickjs_c_bridge_plugin.so"

flutter test

dart run tool/check_module_boundaries.dart

# 回到主仓库
cd ..

git diff --check
git status --short
```

### 其他说明

- 不擅自 `sudo` 安装系统依赖（如 `libayatana-appindicator3-dev`、`pkgconf`、`libsecret-1-dev`）。
- 如需 `build_runner`（涉及 drift/freezed codegen 输入变化）：

```bash
cd legado_app
dart run build_runner build
```

- 不强行执行 `flutter build linux --debug`（当前系统缺 tray_manager 依赖）。

---

## 10. 第一执行波次

### 波次编号

**Wave 1**

### 包含的 batch（4 个）

| Batch | 范围 | 前置依赖（均已满足） |
|---|---|---|
| F2 | WebBook 搜索 | F1 done |
| F3 | WebBook 详情 | F1 done |
| F4 | WebBook 目录 | F1 done |
| F5 | WebBook 正文 | F1 done, C4 done |

### 判断依据

- E5 已完成并合入（merge 325f8dfc3），F2 启动条件已满足。
- F1 AnalyzeRule 核心已合入（merge a5391d02c）。
- F2-F5 均只依赖 F1（+ F5 额外依赖 C4，已 done）。
- F2-F5 是 WebBook 主链路的四个独立环节，文件域不交叉（搜索/详情/目录/正文分别对应不同 repository 方法），可在同一波次并行实现。
- F2-F5 不修改数据库 schema，不修改核心公共协议（AnalyzeRule 接口已稳定）。

### batch branch 名

- `batch/f2-webbook-search`
- `batch/f3-webbook-detail`
- `batch/f4-webbook-toc`
- `batch/f5-webbook-content`

### batch worktree 路径

- `/home/mi/disk/legado_f2_webbook_search`
- `/home/mi/disk/legado_f3_webbook_detail`
- `/home/mi/disk/legado_f4_webbook_toc`
- `/home/mi/disk/legado_f5_webbook_content`

### 集成分支名

- `wave1/f-webbook-mainline`

### 前置依赖

- F1 done（merge a5391d02c）
- C4 done
- D6 AnalyzeUrl done
- E5 done（网络方法已就绪，F2-F5 可调用）

### 实现顺序

F2-F5 可并行实现（文件域不交叉）。如需顺序参考：

1. F2（搜索）→ 验证 AnalyzeRule + AnalyzeUrl + dio 集成
2. F3（详情）→ 复用 F2 的 WebBook 基础设施
3. F4（目录）→ 复用 F2/F3 的基础设施
4. F5（正文）→ 依赖 C4 DAO（已就绪）

### 集成顺序

1. 从 `dev-0.1.0`（67fb78e35）创建集成分支 `wave1/f-webbook-mainline`
2. 依次 merge 4 个 batch 分支（`--no-ff`）
3. 文档冲突在集成分支统一解决（migration_progress / known_differences / risk_register 编号唯一递增）
4. 集成分支统一 Review + 修复 + 最终验收
5. 验收通过后 merge 到 `dev-0.1.0`
6. 清理 4 个 batch worktree + branch + 集成分支

### 波次统一 Review 范围

- F2-F5 与 Android `WebBook.kt` / `BookInfo.kt` / `BookChapter.kt` / `BookContent.kt` 的行为对齐
- AnalyzeRule 调用链路在真实书源规则下的端到端正确性
- 网络请求/重试/Cookie/charset 行为与 E5 一致
- 搜索/详情/目录/正文解析结果与 Android 一致（允许 parser 方言差异，需文档化）
- 错误分类与异常传播
- 无 out-of-scope 功能引入

### 最终合并顺序

1. `wave1/f-webbook-mainline` → `dev-0.1.0`（`--no-ff`）
2. 提交信息：`merge: Wave 1 WebBook mainline (F2-F5)`

### 验收门槛

见 §8 波次合并门槛。

---

## 11. 允许停止的条件

仅允许在以下情况停止：

- migration_plan 存在无法从代码判断的核心产品矛盾
- 必须修改原 Android 项目
- 必须取得密码、证书、签名或凭据
- 缺少绝对必要且无法替代的平台或硬件
- 会破坏既有用户数据且不存在安全迁移路径
- Git 仓库损坏或提交丢失

**单个平台 pending 或单个 batch 阻塞时，应继续其他不依赖任务。**

---

## 12. 后续波次预告（参考，非最终决定）

### Wave 2（候选）

- E6（JsExtensions batch 2：文件/编码/加解密）
- E7（JsExtensions batch 3：解析/日志/调试/WebView 登录）
- E8（JS 异步/异常/超时/取消/Int64）
- F6-F8（SearchModel 多源并发 + 搜索结果合并 + 规则调试）

### Wave 3（候选）

- G1-G3（reader_engine 基础实体 + TextMeasure + TextPageFactory）
- G4-G6（翻页 delegate + ReadView Widget）

### Wave 4（候选）

- H1-H2（WebViewService 抽象 + flutter_inappwebview 五平台实测）
- H3-H5（SourceLogin + 书源调试 + cookie/JS bridge）

### Wave 5（候选）

- I1-I8（App shell + 书架 + 搜索 + 详情 + 目录 + 书源管理 + 编辑 + 代码编辑）

### Wave 6（候选）

- I9-I15（缓存/下载 + 阅读页 + WebView 登录 + 文件关联 + 备份恢复 + 设置 + 其余）
- J1-J4（unit/widget/golden/integration test）

### Wave 7（候选）

- J5-J11（五平台 smoke + JS 书源兼容性 + LegacyDbImporter 测试 + 阅读器性能 + 启动/内存/包体 + 五平台 build + 签名/发布/CI）
- E2 四平台补验证

---

## 13. 关键文档索引

TRAE CLI 执行前必须读取：

```
migration_docs/migration_plan.md
migration_docs/migration_progress.md
migration_docs/model_mapping_table.md
migration_docs/known_differences.md
migration_docs/risk_register.md
migration_docs/plugin_compatibility_matrix.md
legado_app/docs/module_boundaries.md
legado_app/docs/database.md
legado_app/docs/database_schema.md
legado_app/docs/js_engine_platform_availability.md
legado_app/docs/backup_format.md
```

涉及数据库时额外读取：

```
legado_app/lib/data/database/**
legado_app/lib/data/database/legacy/**
```

涉及平台服务时额外读取：

```
legado_app/docs/platform_services.md
```

涉及网络/规则/JS/WebView/阅读器时额外读取对应模块文档和 migration_docs 中相关设计文件。

---

## 14. 硬规则速查

```
1. 不要修改原 Android 项目（app/、modules/ 只读）。
2. Flutter 实现主要限定在 legado_app/。
3. 迁移文档限定在 migration_docs/。
4. 每个波次最多：一轮实现 + 一次统一 Review + 一次最终验收。
5. 不对单个 batch 单独启动 Code Review。
6. 不为通过测试扩大迁移范围。
7. 不自动合并并行分支（需波次集成 + 验收后合并）。
8. 不 reset/rebase/cherry-pick，除非用户明确要求。
9. 不生成 .docx、.pdf、.xlsx、.pptx。
10. 所有报告、总结、交接记录必须使用 Markdown / 纯文本。
11. 不恢复 TTS/RSS/字典/规则订阅/漫画/音视频/弹幕/歌词字段。
12. 不把 drift schemaVersion 改成 89。
13. 不擅自 sudo 安装系统依赖。
14. 不 force push。
```

---

**本文件为 TRAE CLI 后续执行的唯一入口。读取本文件后直接开始 Wave 1 执行。**
