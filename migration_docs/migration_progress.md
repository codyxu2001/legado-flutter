# 迁移进度表 — Android → Flutter 全平台迁移（范围 v2）

> 阶段：第六阶段（migration-slicer）初始进度表。
> 范围：v2，仅「找书 → 管理书 → 文本阅读」。
> 状态：pending / in_progress / blocked / done / skipped。
> 所有 batch 初始 pending；out-of-scope 批次 skipped。
> 最后更新：2026/07（初始）。

## 字段说明
- 依赖：前置 batch 编号。
- 阻塞项：被本 batch 阻塞的 batch 编号。
- 产出文档：完成后更新的 migration_docs。

## A. 工程基础阶段
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| A1 | Flutter 工程骨架+五平台 enable | P0 | done | — | A2-A7,全部 | migration_progress | 完成 2026-07-09 |
| A2 | lint/analyze/test 基线 | P0 | done | A1 | A3 | migration_progress | 完成 2026-07-09 |
| A3 | 基础依赖+DI | P0 | done | A2 | A4,B起,C10,D1,D5 | migration_progress | 完成 2026-07-09；不加音视频/TTS plugin |
| A4 | 目录结构+模块边界 | P0 | done | A3 | A5-A7,B1,D7,E1,G1,H1 | migration_progress | 完成 2026-07-09 |
| A5 | 主题/资源/assets | P0 | done | A4 | I阶段UI | migration_progress,known_diff | 完成 2026-07-09；VectorDrawable D25 待后续 |
| A6 | 响应式布局基础 | P0 | done | A4 | I阶段 | migration_progress | 完成 2026-07-09 |
| A7 | 桌面窗口/键鼠基础 | P0 | done | A4 | B4,G9,I桌面 | migration_progress,known_diff | 完成 2026-07-09；Wayland 托盘留 B4 |

## B. 平台抽象基础阶段
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| B1 | PlatformInfo/PathService | P0 | done | A3 | B2,C1,C9,C10 | migration_progress | 完成 2026-07-09 |
| B2 | FileService/PermissionService | P0 | done | B1 | C9,I9,I12,I13 | migration_progress,known_diff | 完成 2026-07-09；SAF 原生 channel 留 C9 |
| B3 | Clipboard/ShareService | P1 | done | B1 | I12 | migration_progress | 完成 2026-07-09 |
| B4 | Window/TrayService | P1 | pending | A7 | H8,I桌面 | migration_progress,known_diff | Wayland 托盘 D22 |
| B5 | DeepLink/FileAssoc/ProcessText | P1 | pending | B1 | I12 | migration_progress,known_diff | PROCESS_TEXT D44 |
| B6 | NotificationService(下载/Web) | P1 | pending | A3 | B7,I9 | migration_progress | 无朗读渠道 |
| B7 | BackgroundTaskService(下载/缓存/Web/导入导出) | P0 | pending | B6 | I9,H8 | migration_progress,known_diff | 保活 D14 |

## C. 数据层阶段
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| C1 | drift 数据库骨架 | P0 | pending | B1 | C2-C11 | migration_progress | v89 |
| C2 | 核心表 schema | P0 | pending | C1 | C3,C4,C6 | migration_progress,model_map | 保留兼容字段 |
| C3 | 剩余表 schema | P1 | pending | C2 | C5 | migration_progress,model_map | HttpTTS 兼容 |
| C4 | DAO batch 1 | P0 | pending | C2 | F/I阶段 | migration_progress | |
| C5 | DAO batch 2 | P1 | pending | C3 | I阶段 | migration_progress | |
| C6 | TypeConverter | P0 | pending | C2 | C7 | migration_progress | |
| C7 | Room v1-v89 migration 映射 | P0 | pending | C6 | C8 | migration_progress,known_diff | D33 |
| C8 | schema diff/migration test | P0 | pending | C7 | C9,J7 | migration_progress | |
| C9 | LegacyDbImporter | P0 | pending | B2,C8 | J7 | migration_progress,known_diff,model_map | 跳过漫画/音视频/TTS D45 |
| C10 | SharedPreferences/settings | P0 | pending | B1 | G8,I14 | migration_progress | 移除 TTS 项 |
| C11 | 备份恢复数据兼容 | P1 | pending | C4,B2 | I13 | migration_progress | |

## D. 网络与解析基础阶段
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| D1 | dio 网络骨架 | P0 | pending | A3 | D2-D6,E5 | migration_progress | |
| D2 | interceptor | P0 | pending | D1 | D3 | migration_progress | |
| D3 | cookie 持久化 | P0 | pending | C4,D1 | E5,H5 | migration_progress | |
| D4 | proxy/TLS/cleartext/ATS | P0 | pending | D1 | F | migration_progress,known_diff | D17,D18 |
| D5 | crypto/encode | P0 | pending | A3 | E6 | migration_progress | hutool 对齐 |
| D6 | AnalyzeUrl | P0 | pending | D1,D5 | F1 | migration_progress | |
| D7 | parser 抽象 | P0 | pending | A4 | D8-D11 | migration_progress | |
| D8 | JSoup parser | P0 | pending | D7 | F1 | migration_progress,known_diff | D20 |
| D9 | XPath parser | P1 | pending | D7 | F1 | migration_progress,known_diff | D20 |
| D10 | JsonPath parser | P0 | pending | D7 | F1 | migration_progress | |
| D11 | Regex parser | P0 | pending | D7 | F1 | migration_progress,known_diff | D20 |

## E. JS 引擎阶段（最高风险）
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| E1 | ScriptEngine 抽象 | P0 | pending | A4 | E2-E9,F1 | migration_progress | |
| E2 | flutter_js 五平台实测 | P0 | pending | E1 | E3-E9 | migration_progress,known_diff,risk,plugin | D38 极高 |
| E3 | JsExtensions 102 方法范围重判 | P0 | pending | E1 | E4-E7 | migration_progress,known_diff,api_contract | 移除 openVideoPlayer |
| E4 | JsExtensions 接口分类 | P0 | pending | E3 | E5-E7 | migration_progress | t2s/s2t 保留 |
| E5 | JsExtensions 实现1(网络/cookie) | P0 | pending | E4,D1,D3 | E8,F2 | migration_progress,known_diff | |
| E6 | JsExtensions 实现2(文件/编码/加解密) | P0 | pending | E4,B2,D5 | E8 | migration_progress | |
| E7 | JsExtensions 实现3(解析/日志/调试/WebView登录) | P0 | pending | E4 | E8,F8,H3 | migration_progress,known_diff | D09 |
| E8 | JS 异步/异常/日志/超时/取消/Int64 | P0 | pending | E5-E7 | E9,F | migration_progress,known_diff | D34,D35 |
| E9 | JS 书源回归测试集 | P0 | pending | E8 | F,J6 | migration_progress,known_diff,risk | D19 极高 |

## F. 规则引擎阶段
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| F1 | AnalyzeRule 核心 | P0 | pending | D6,D8-D11,E8 | F2-F8 | migration_progress | |
| F2 | WebBook 搜索 | P0 | pending | F1 | F6,I3 | migration_progress | |
| F3 | WebBook 详情 | P0 | pending | F1 | I4 | migration_progress | |
| F4 | WebBook 目录 | P0 | pending | F1 | I5 | migration_progress | |
| F5 | WebBook 正文 | P0 | pending | F1,C4 | G3,I10 | migration_progress | |
| F6 | SearchModel 多源并发 | P0 | pending | F2 | F7,I3 | migration_progress | D34 |
| F7 | 搜索结果合并/去重/错误 | P1 | pending | F6 | I3 | migration_progress | |
| F8 | 规则调试链路 | P1 | pending | F2-F5,E8 | I7,H4 | migration_progress | |

## G. 文本阅读器阶段（不含 TTS）
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| G1 | reader_engine 基础实体 | P0 | pending | A4,F5 | G2-G10 | migration_progress | |
| G2 | TextMeasure/ZhLayout | P0 | pending | G1,A5 | G3 | migration_progress,known_diff | D23,D37 |
| G3 | TextPageFactory/ChapterProvider | P0 | pending | G2,F5 | G4-G6 | migration_progress | |
| G4 | 翻页 delegate1(NoAnim/Horizontal/Scroll) | P0 | pending | G3 | G6 | migration_progress | |
| G5 | 翻页 delegate2(Simulation/Cover/Slide) | P1 | pending | G3 | G6 | migration_progress,known_diff | 仿真 D23 |
| G6 | ReadView Widget+CustomPainter | P0 | pending | G4,G5 | G7-G10,I10 | migration_progress | D29,D37 |
| G7 | 选区/复制/书签/搜索高亮 | P0 | pending | G6 | I10 | migration_progress,known_diff | 非TTS高亮 D31 |
| G8 | 阅读设置/主题/夜间 | P0 | pending | G6,C10 | I10,I14 | migration_progress | 移除 TTS 项 |
| G9 | 桌面键鼠/滚轮/窗口重排 | P0 | pending | G6,A7 | I10,J8 | migration_progress | |
| G10 | 阅读器性能优化 | P1 | pending | G6 | J8 | migration_progress | |

## H. WebView / Web 服务阶段
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| H1 | WebViewService 抽象 | P0 | pending | A4 | H2-H7 | migration_progress | |
| H2 | flutter_inappwebview 五平台实测 | P0 | pending | H1 | H3-H7 | migration_progress,known_diff,risk,plugin | D39,D40 极高 |
| H3 | SourceLogin WebView | P0 | pending | H2,E7 | I11 | migration_progress,known_diff | D09 |
| H4 | 书源调试 WebView | P1 | pending | H2,F8 | I7 | migration_progress | |
| H5 | cookie/header/JS bridge | P0 | pending | H2,D3 | H6,E7联调 | migration_progress | |
| H6 | BackstageWebView headless 实测 | P1 | pending | H5 | E7联调,I11 | migration_progress,known_diff | D09,D40 |
| H7 | desktop WebView fallback PV | P1 | pending | H2失败 | H3-H6桌面 | migration_progress,known_diff,risk | 条件触发；H2成功则 skipped |
| H8 | shelf Web 服务 | P1 | pending | B7,A5 | H9,H11 | migration_progress,known_diff | D21 |
| H9 | WebSocket | P1 | pending | H8 | H10 | migration_progress | |
| H10 | Web 控制台 | P2 | pending | H8,H9 | I11 | migration_progress | |
| H11 | ExternalApiService | P1 | pending | H8 | I阶段 | migration_progress,known_diff | D10,D42 |

## I. 页面迁移阶段
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| I1 | App shell/route | P0 | pending | A5-A7,C10 | I2-I15 | migration_progress,page_map | 移除 RSS/音视频入口 |
| I2 | 书架 | P0 | pending | I1,C4,B2 | I10 | migration_progress,page_map | |
| I3 | 搜索页 | P0 | pending | I1,F6,F7 | I4 | migration_progress | |
| I4 | 书籍详情页 | P0 | pending | I1,F3 | I5,I10 | migration_progress | |
| I5 | 目录页 | P0 | pending | I1,F4 | I10 | migration_progress | |
| I6 | 书源管理页 | P0 | pending | I1,C4,B7 | I7 | migration_progress | |
| I7 | 书源编辑页 | P0 | pending | I6,I8,F8,H4 | — | migration_progress,known_diff | sora D24 |
| I8 | 代码编辑页 | P0 | pending | I1,A5 | I7 | migration_progress,known_diff | D24 |
| I9 | 缓存/下载管理页(文本书) | P1 | pending | I1,B7,B6 | — | migration_progress | |
| I10 | ReadBookActivity 文本阅读页 | P0 | pending | G6-G9,I5,F5,C10 | J4,J8 | migration_progress,page_map,known_diff | D23,D37；无TTS |
| I11 | WebView 登录/调试页 | P1 | pending | H3,H6,H4 | — | migration_progress | D09 |
| I12 | 文件关联/深链/分享/导入 | P1 | pending | B5,B2,I2 | — | migration_progress | D44 |
| I13 | 备份恢复 | P1 | pending | C11,I1 | — | migration_progress | |
| I14 | 设置页(剔音视频/TTS) | P1 | pending | I1,C10,G8 | — | migration_progress,known_diff | D26 |
| I15 | 其余 P1/P2/P3 链路页面 | P2 | pending | I1+各依赖 | — | migration_progress,page_map | 不含 RSS/字典/规则订阅/漫画/音视频/TTS |

## J. 测试与发布阶段
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| J1 | Dart unit test | P0 | pending | 各模块 | J5 | migration_progress | |
| J2 | Widget test | P0 | pending | I阶段 | J3 | migration_progress | |
| J3 | Golden test | P1 | pending | J2,A5 | J4 | migration_progress | |
| J4 | Integration test(核心链路) | P0 | pending | I10,J2 | J5 | migration_progress | |
| J5 | 五平台 smoke test | P0 | pending | J1,J4 | J10 | migration_progress,known_diff | 聚焦核心链路 |
| J6 | JS 书源兼容性测试 | P0 | pending | E9 | — | migration_progress,known_diff,risk | D19 |
| J7 | Room v89/LegacyDbImporter 测试 | P0 | pending | C8,C9 | — | migration_progress | D33,D45 |
| J8 | 阅读器性能测试 | P1 | pending | G10,I10 | — | migration_progress | |
| J9 | 启动/内存/包体测试 | P1 | pending | J5 | J10 | migration_progress | |
| J10 | 五平台 build | P0 | pending | J5 | J11 | migration_progress | |
| J11 | 签名/打包/发布/CI | P0 | pending | J10 | — | migration_progress,build_plan | |

## Out-of-scope 批次（skipped）
| 批次 | 状态 | 原因 |
|---|---|---|
| manga_engine 全部 | skipped | 漫画不迁移（范围 v2） |
| audio service | skipped | 音频不迁移 |
| video service | skipped | 视频不迁移 |
| TtsService | skipped | TTS/朗读不迁移 |
| MediaSessionService | skipped | 仅服务音视频/TTS（范围 v2 无非音视频用途） |
| 弹幕/歌词 | skipped | 不迁移 |
| ReadMangaActivity | skipped | 漫画不迁移 |
| AudioPlayActivity | skipped | 音频不迁移 |
| VideoPlayerActivity | skipped | 视频不迁移 |
| TTS/听书/朗读页面 | skipped | 不迁移 |
| TTS progress/highlight EventChannel | skipped | 不迁移 |
| 独立音视频/朗读后台 | skipped | 不迁移 |
| 漫画/音视频缓存 | skipped | 不迁移 |
| RSS 阅读 | skipped | 非主链路（范围 v2） |
| 字典 | skipped | 非主链路 |
| 规则订阅 | skipped | 非主链路 |
| H7（条件） | pending→可能 skipped | 仅 H2 桌面失败才执行 |

## 统计
- 总 batch（pending）：A(7)+B(7)+C(11)+D(11)+E(9)+F(8)+G(10)+H(11)+I(15)+J(11) = **100 个**。
- skipped（out-of-scope）：~16 类（见上）。
- P0：A1-A7、B1-B2、B7、C1-C2、C4、C6-C10、D1-D2、D4-D8、D10-D11、E1-E9、F1-F6、G1-G9、H1-H3、H5、I1-I8、I10、J1-J2、J4-J7、J10-J11。
- 首个执行 batch：**A1**（已完成 2026-07-09）。

---

## A1 执行记录（done）
- 完成时间：2026-07-09
- 创建的工程目录：`legado_app/`（位于仓库根 `/home/mi/disk/legado-flutter/legado_app`）
- 启用平台：android、ios、windows、macos、linux（不启用 web）
- Flutter package name：`legado_app`（pubspec.yaml `name: legado_app`）
- Android applicationId：`io.legado.app`（改自默认 `io.legado.legado_app`，兼容原 ContentProvider authorities）；namespace 保留 `io.legado.legado_app`
- 架构空目录骨架（含 .gitkeep ×25）：lib/app、lib/core/{di,theme,router,platform/services,platform/impl}、lib/data/{network,database,repositories}、lib/domain/{models,usecases}、lib/features/{bookshelf,search,book_detail,book_source,book_source_editor,toc,reader,settings}、lib/reader_engine、lib/rule_engine、lib/js_engine、lib/webview、lib/web_service、lib/shared、integration_test
- 文件：README.md（工程说明，含范围 v2 说明）、pubspec.yaml、lib/main.dart（默认计数器示例，未迁移业务）
- 执行过的命令：
  - `flutter create --platforms=android,ios,windows,macos,linux --org io.legado --project-name legado_app legado_app`（成功，124 files）
  - `flutter pub get`（成功，Got dependencies）
  - `flutter analyze`（成功，No issues found! ran in 0.6s）
- analyze 结果：No issues found!（0 errors/warnings）
- 未执行/无法执行的检查：
  - 未执行五平台 `flutter build`（build 属后续 batch，A1 仅要求 pub get + analyze）
  - 未执行 `flutter test`（A1 无业务测试）
  - 未在真机/模拟器运行（A1 不要求）
  - iOS build 需 macOS+Xcode，当前 Linux 环境无法执行（未伪造）
- 原项目影响：未修改/删除原 Android 项目任何文件（所有操作限定在 `legado_app/` 内）
- 回滚方式：删除 `legado_app/` 目录即可完全回滚（不影响原 Android 项目与 migration_docs）
- 风险：无新增（A1 风险低）

---

## A2 执行记录（done）
- 完成时间：2026-07-09
- 修改的文件（仅限 legado_app/ 内 + migration_progress.md）：
  - `legado_app/analysis_options.yaml`（重写：analyzer exclude + strict-casts/inference/raw-types + 严格 linter 规则）
  - `legado_app/lib/main.dart`（替换默认计数器为极简 `LegadoApp` 占位入口，不接路由/状态/依赖）
  - `legado_app/test/widget_test.dart`（替换计数器测试为 LegadoApp 渲染 smoke）
  - `legado_app/test/app_smoke_test.dart`（新增 Dart smoke）
  - `legado_app/integration_test/app_smoke_test.dart`（新增 integration smoke）
  - `legado_app/pubspec.yaml`（dev_dependencies 加 `integration_test: sdk: flutter`）
- analysis_options.yaml 规则：include package:flutter_lints/flutter.yaml；analyzer exclude `**/*.g.dart`/`**/*.freezed.dart`/`**/*.mocks.dart`/`build/**`/`.dart_tool/**`；strict-casts/strict-inference/strict-raw-types= true；linter 启用 prefer_single_quotes/always_declare_return_types/prefer_final_locals/prefer_final_fields/prefer_const_*/avoid_print/avoid_dynamic_calls/require_trailing_commas/unawaited_futures/use_build_context_synchronously/directives_ordering 等（均与 Dart 3.12.2/Flutter 3.44.5 兼容，无规则被舍弃）。
- 测试文件：test/app_smoke_test.dart、test/widget_test.dart、integration_test/app_smoke_test.dart（均不引入业务依赖，不测试业务功能）。
- lib/main.dart：已替换为极简 LegadoApp 占位（MaterialApp+Scaffold+Text('Legado')），未接路由/状态/依赖。
- 执行过的命令：
  - `flutter pub get`（成功，+integration_test，Changed 8 dependencies）
  - `flutter analyze`（成功，No issues found! 0.8s）
  - `flutter test`（成功，3/3 passed：app_smoke 2 + widget_smoke 1）
  - `flutter test integration_test`（成功，All tests passed!；自动选择已连接 Android 真机 23113RKC6C，过程中由 flutter 自动触发 Android debug assemble + 安装运行——integration test 固有行为，非手动 build 命令）
- analyze 结果：No issues found!（0 errors/warnings）
- test 结果：3/3 passed
- integration_test 结果：All tests passed!（Android 真机）；tearDown 阶段 `adb uninstall io.legado.legado_app` 报 `DELETE_FAILED_INTERNAL_ERROR`（卸载警告，非阻塞，测试已通过；系 flutter 工具按 namespace 推断卸载包名与应用 applicationId `io.legado.app` 不一致所致，不影响测试）
- 未执行检查及原因：
  - 未手动执行五平台 `flutter build`（A2 不要求 build；build 属 J 阶段）
  - integration_test 仅在 Android 真机执行（flutter 自动选择首个连接设备）；未单独在 Windows/macOS/Linux desktop 执行（当前为 Linux 宿主，iOS 需 macOS+Xcode，Windows/macOS build 需对应宿主）——desktop integration 留待 J5 五平台 smoke
  - 未跑 `flutter test` 之外的覆盖率工具（A2 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（所有改动限定在 legado_app/ 内 + migration_progress.md）
- 回滚方式：还原 legado_app/analysis_options.yaml、lib/main.dart、test/widget_test.dart、pubspec.yaml 至 A1 状态；删除 test/app_smoke_test.dart、integration_test/app_smoke_test.dart
- 风险：无新增（A2 风险低）；记录一条观察：flutter integration_test 工具按 namespace 推断卸载包名，与自定义 applicationId 不一致导致 tearDown 卸载警告（非阻塞，后续 batch 注意）

---

## A3 执行记录（done）
- 完成时间：2026-07-09
- 修改/新增的文件（仅限 legado_app/ 内 + migration_progress.md）：
  - `legado_app/pubspec.yaml`（加 dependencies + dev_dependencies，版本由 `flutter pub add` 自动解析）
  - `legado_app/pubspec.lock`（自动更新）
  - `legado_app/lib/core/di/service_locator.dart`（GetIt 单例 + configureDependencies 占位）
  - `legado_app/lib/core/di/app_providers.dart`（getItProvider 骨架）
  - `legado_app/lib/core/di/app_dependencies.dart`（initializeAppDependencies 入口）
  - `legado_app/lib/core/app_exception.dart`（基础异常类，message/cause/stackTrace）
  - `legado_app/lib/core/app_result.dart`（freezed sealed AppResult<T> success/failure）
  - `legado_app/lib/core/app_async_state.freezed.dart`/`app_result.freezed.dart`（build_runner 生成）
  - `legado_app/lib/core/app_async_state.dart`（freezed sealed AppAsyncState<T> loading/success/empty/error/noNetwork/permissionDenied）
  - `legado_app/lib/core/logging/app_logger.dart`（dart:developer 封装，不接 Sentry/Firebase，不 print）
  - `legado_app/lib/main.dart`（接入 WidgetsFlutterBinding.ensureInitialized + initializeAppDependencies + ProviderScope）
- 新增的 dependencies：flutter_riverpod ^3.3.2、get_it ^9.2.1、freezed_annotation ^3.1.0、json_annotation ^4.12.0、dio ^5.10.0、drift ^2.34.1、sqlite3_flutter_libs ^0.6.0+eol、path ^1.9.1、path_provider ^2.1.6、shared_preferences ^2.5.5、file_picker ^11.0.2、crypto ^3.0.7、collection ^1.19.1、async ^2.13.1、rxdart ^0.28.0、equatable ^2.1.0
- 新增的 dev_dependencies：build_runner、freezed、json_serializable、drift_dev
- 未添加的依赖及原因：
  - out-of-scope（范围 v2 移除）：media_kit/media_kit_video/media_kit_libs_*、just_audio/just_audio_media_kit、audio_service、flutter_tts、video_player、弹幕/歌词库、漫画专用库、photo_view —— 均不添加
  - 后续 batch 专用（A3 不加）：flutter_js（E 阶段）、flutter_inappwebview（H 阶段）、window_manager/tray_manager（A7/B4）、auto_updater（J11）、sentry_flutter（后续崩溃/埋点 batch）—— 留对应 batch
- 执行过的命令：
  - `flutter pub add flutter_riverpod get_it ... equatable`（成功，Changed 82 dependencies）
  - `flutter pub add --dev build_runner freezed json_serializable drift_dev`（成功，Changed 20 dependencies）
  - `dart run build_runner build --delete-conflicting-outputs`（成功，wrote 24 outputs；`--delete-conflicting-outputs` 选项已被新版移除并忽略，无影响）
  - `dart format lib test integration_test`（成功，Formatted 13 files，3 changed）
  - `flutter analyze`（成功，No issues found! 1.2s）
  - `flutter test`（成功，3/3 passed）
- build_runner 结果：成功，生成 lib/core/app_result.freezed.dart、lib/core/app_async_state.freezed.dart（freezed sealed）；无 .g.dart（未用 json_serializable 注解）
- analyze 结果：No issues found!（0 errors/warnings，含 freezed 生成文件，已被 analysis_options exclude）
- test 结果：3/3 passed
- 未执行检查及原因：
  - 未执行 `flutter test integration_test`（A3 不要求；A2 已验证 integration 基线）
  - 未执行五平台 build（A3 不要求；build 属 J 阶段）
- 原项目影响：未修改/删除原 Android 项目任何文件
- 回滚方式：还原 pubspec.yaml/pubspec.lock 至 A2 状态 + `flutter pub get`；删除 lib/core/di/*、lib/core/app_exception.dart、lib/core/app_result.*、lib/core/app_async_state.*、lib/core/logging/app_logger.dart；还原 lib/main.dart 至 A2 状态
- 风险：无新增；记录：flutter_riverpod 已升至 3.x（API 与 2.x 略有差异，后续 batch 注意 Provider/Notifier 用法）；freezed 3.x + Dart 3.12 sealed 正常工作

---

## A4 执行记录（done）
- 完成时间：2026-07-09
- 修改/新增的文件（仅限 legado_app/ 内 + migration_progress.md）：
  - 新建完整模块目录树（lib/app/{bootstrap,config,lifecycle}、lib/core/{di,router,theme,logging,error,result,state,utils,platform/{services,impl,channels}}、lib/data/{network/interceptors,database/{tables,daos,migrations,converters},repositories,datasources,cache}、lib/domain/{models,entities,repositories,usecases}、lib/rule_engine/{analyzer,parser,web_book,search,debug}、lib/js_engine/{runtime,extensions,bridge,testing}、lib/reader_engine/{layout,pagination,page_turning,selection,theme,widgets}、lib/webview/{services,widgets,source_login,debug}、lib/web_service/{server,websocket,external_api,console}、lib/features/{bookshelf,search,book_detail,book_source,book_source_editor,toc,reader,settings,import_export}/{pages,widgets,controllers,states}、lib/shared/{widgets,extensions,constants}、docs、tool）+ .gitkeep
  - 11 个 MODULE.md（core、core/platform、data、domain、rule_engine、js_engine、reader_engine、webview、web_service、features、shared）
  - 9 个 barrel export（core.dart 含 export；domain/data/rule_engine/js_engine/reader_engine/webview/web_service/shared 为空注释骨架）
  - docs/module_boundaries.md（模块依赖方向 + 各模块规则）
  - tool/check_module_boundaries.dart（轻量 import 边界检查脚本，实现 reader_engine 核心 3 目录/rule_engine/js_engine/domain 禁 package:flutter、features 禁 data/database 与 platform/impl）
  - 移动 A3 基础类型：lib/core/app_exception.dart→lib/core/error/、app_result.dart→lib/core/result/、app_async_state.dart→lib/core/state/（app_logger 已在 core/logging/）；更新 import 路径；删除旧 .freezed.dart，build_runner 在新位置重新生成（lib/core/result/app_result.freezed.dart、lib/core/state/app_async_state.freezed.dart）
- 模块边界说明：见 docs/module_boundaries.md；核心规则：core 可被所有模块依赖、不得依赖 feature/data impl/platform impl；domain/rule_engine/js_engine/reader_engine(layout,pagination,page_turning) 禁 package:flutter；features 禁 data/database 与 core/platform/impl；platform/services 禁依赖 impl；reader_engine 不含 TTS/朗读（范围 v2）。
- 是否移动 A3 基础类型：是（app_exception→core/error、app_result→core/result、app_async_state→core/state；app_logger 保持 core/logging）。
- 执行过的命令：
  - mkdir -p 目录树 + mv 基础类型 + .gitkeep
  - `dart format lib test integration_test tool`（Formatted 20 files）
  - `dart run build_runner build`（成功，wrote 27 outputs，在新位置生成 freezed）
  - `flutter analyze`（成功，No issues found! 0.6s）—— 修复 2 处：check_module_boundaries.dart 正则字面量（r"..." 含 " 改 r'''...'''）；barrel 的 dangling_library_doc_comments（`///`→`//`）；core.dart export 字母序
  - `flutter test`（成功，3/3 passed）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK (no violations)）
- build_runner 结果：成功，wrote 27 outputs（含移动后重生成的 2 个 .freezed.dart）
- analyze 结果：No issues found!（0 errors/warnings）
- test 结果：3/3 passed
- 未执行检查及原因：未把 check_module_boundaries.dart 接入 CI（A4 不强制）；未执行 build/test 之外的检查
- 原项目影响：未修改/删除原 Android 项目任何文件
- 回滚方式：删除 lib/ 新增目录树/MODULE.md/barrel、docs/module_boundaries.md、tool/check_module_boundaries.dart；将基础类型移回 lib/core/ 根并还原 import；重跑 build_runner
- 风险：无新增；注意：barrel 暂为空骨架，后续 batch 填充时遵守 module_boundaries.md 与 check 脚本

---

## A5 执行记录（done）
- 完成时间：2026-07-09
- 修改/新增的文件（仅限 legado_app/ 内 + migration_progress.md）：
  - `lib/core/theme/app_colors.dart`（light/dark 语义色 + 通用色 highlight/error/success/night_mask/透明度阶梯；md_* 精确值标待确认）
  - `lib/core/theme/app_dimens.dart`（间距/字号/线/阴影/elevation/fastscroll）
  - `lib/core/theme/app_text_styles.dart`（基于 14/16/18sp 的 normal/middle/large）
  - `lib/core/theme/app_theme.dart`（ThemeData light/dark，ColorScheme + AppBar + textTheme）
  - `lib/core/theme/app_theme_mode.dart`（ThemeMode 封装 + 序列化）
  - `lib/core/theme/theme_extensions.dart`（ReadThemeExtension：highlight/nightMask/backgroundImagePath）
  - `lib/main.dart`（接入 AppTheme.light/dark + AppThemeMode）
  - `assets/`（backgrounds 14、default_data 10、epub 6、fonts 1[number.ttf]、textmate 12、web 7、images/icons 占位）
  - `pubspec.yaml`（flutter.assets 声明 8 目录）
  - `docs/resource_mapping.md`（资源映射 + out-of-scope + 待确认）
- 迁移的颜色/尺寸/主题：colors.xml+values-night 提取 light/dark 语义色（primary/accent/background/primaryText/secondaryText/divider/statusBar/navBar/highlight/error/success/night_mask/透明度）；dimens 提取间距 16/8/176、字号 14/16/18、lineHeight 0.8、shadowHeight 10、toolbarElevation 4、fastscroll 系列；styles.xml→ThemeData light/dark 入口（逐 Widget 样式留后续页面 batch）。
- 复制的 assets：assets/fonts/number.ttf、assets/backgrounds/（14 阅读背景）、assets/textmate/（12 代码高亮）、assets/web/（Vue 控制台）、assets/default_data/（10 JSON）、assets/epub/（6 导出模板）；总 3.4M。
- 未迁移的 out-of-scope 资源：漫画（item_book_manga_*/漫画 drawable）、视频（video_layout_*/GSY/danmaku）、音频播放资源、TTS/朗读（dialog_read_aloud 等）、歌词（LyricViewX）、RSS/字典/规则订阅资源；default_data 中 dictRules/httpTTS/rssSources.json 复制但不启用（out-of-scope）。
- 待确认资源：md_* 精确色值（核对 colors_material_design.xml）、number.ttf 版权、drawable VectorDrawable→SVG/IconFont 转换清单（D25，留后续 batch）、mipmap launcher icon（flutter_launcher_icons 留 J11）、阅读主题精确映射（ReadBookConfig 留 G8）。
- 执行过的命令：
  - `cp -r` 复制 6 类 assets
  - `dart format lib test integration_test tool`（Formatted 29 files，6 changed）
  - `flutter pub get`（成功，Got dependencies）
  - `flutter analyze`（成功，No issues found! 0.7s）—— 修复 2 处：app_theme.dart `Typography.material2021()` 误用改 `TextTheme(...)`；app_text_styles.dart fallback `TextStyle` 加 const
  - `flutter test`（成功，3/3 passed）
- pub get 结果：成功
- analyze 结果：No issues found!
- test 结果：3/3 passed
- 未执行检查及原因：未执行五平台 build（A5 不要求）；未转换 drawable 图标（D25 留后续）；未配 flutter_launcher_icons（留 J11）；未跑 integration_test（A5 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（assets 只读复制）
- 回滚方式：删除 lib/core/theme/* 新文件、assets/、docs/resource_mapping.md；还原 lib/main.dart、pubspec.yaml 至 A4 状态；flutter pub get
- 风险：无新增；记录 D25（VectorDrawable 转换）仍待后续 batch；md_* 色值待核对

---

## A6 执行记录（done）
- 完成时间：2026-07-09
- 修改/新增的文件（仅限 legado_app/ 内 + migration_progress.md）：
  - `lib/core/layout/app_breakpoints.dart`（断点常量 + 桌面推荐尺寸 + contentMaxWidth/readerMaxWidth）
  - `lib/core/layout/app_layout_size.dart`（LayoutSize enum + layoutSizeFromWidth + LayoutSizeX 属性 isCompact/isMobileLike/isDesktopLike/useBottomNav/useNavigationRail/usePermanentDrawer/maxContentWidth）
  - `lib/core/layout/responsive_value.dart`（ResponsiveValue<T> 向上回退 + fallback）
  - `lib/core/layout/responsive_builder.dart`（ResponsiveBuilder 基于 LayoutBuilder）
  - `lib/core/layout/max_width_container.dart`（MaxWidthContainer compact 铺满/expanded·large 居中限宽）
  - `lib/core/layout/adaptive_scaffold.dart`（AdaptiveScaffold + AdaptiveNavItem：compact BottomNav / medium·expanded·large NavigationRail / large extended）
  - `lib/core/core.dart`（加 layout 7 个 export，字母序）
  - `test/core/layout/`（app_breakpoints_test/responsive_value_test/responsive_builder_test/max_width_container_test/adaptive_scaffold_test 共 5 文件）
  - `docs/responsive_layout.md`（断点/移动·平板·桌面策略/最大宽度/使用示例/A7 待补充）
- 断点规则：compact <600 / medium 600–839 / expanded 840–1199 / large ≥1200（依据 responsive_layout_rules.md §1）；maxContentWidth=1100（expanded/large），compact/medium 铺满；桌面推荐最小 480、默认 1024×720（A7 接 window_manager）。
- 新增的响应式组件：ResponsiveBuilder、ResponsiveValue<T>、MaxWidthContainer、AdaptiveScaffold（+AdaptiveNavItem 占位）。
- 新增的测试：5 文件 23 个测试（断点判断/ResponsiveValue fallback+向上回退/ResponsiveBuilder 三尺寸回调/MaxWidthContainer compact·expanded·large·自定义/AdaptiveScaffold compact BottomNav·expanded·large Rail）。
- 执行过的命令：
  - `dart format lib test integration_test tool`（Formatted 40 files）
  - `flutter analyze`（成功，No issues found! 0.7s）—— 修复 3 处：core.dart export 字母序；responsive_value.dart 改 initializing formals（字段公开）；adaptive_scaffold_test _app 加 const
  - `flutter test`（成功，23/23 passed）—— 修复测试：responsive_builder/max_width_container 原用固定 SizedBox 被 800×600 默认视口 clamp，改用 tester.view.physicalSize 设置真实宽度
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK (no violations)）
- analyze 结果：No issues found!
- test 结果：23/23 passed
- module boundary check 结果：OK (no violations)
- 未执行检查及原因：未执行五平台 build（A6 不要求）；未跑 integration_test（A6 不要求）；未加 window_manager/tray_manager/快捷键/右键/focus（属 A7）
- 原项目影响：未修改/删除原 Android 项目任何文件
- 回滚方式：删除 lib/core/layout/*、test/core/layout/*、docs/responsive_layout.md；还原 lib/core/core.dart 至 A5 状态
- 风险：无新增

---

## A7 执行记录（done）
- 完成时间：2026-07-09
- 新增依赖：window_manager ^0.5.2（仅此一个；未加 tray_manager/flutter_js/flutter_inappwebview/音视频/TTS/漫画）
- 修改/新增的文件（仅限 legado_app/ 内 + migration_progress.md）：
  - `lib/core/platform/services/window_service.dart`（WindowService 抽象 + createWindowService 工厂 conditional import）
  - `lib/core/platform/impl/window/desktop_window_service.dart`（window_manager 实现 + Platform 判断桌面 + SharedPreferences 窗口状态持久化）
  - `lib/core/platform/impl/window/noop_window_service.dart`（移动端 no-op）
  - `lib/core/input/shortcut_intents.dart`（11 个 AppIntent：Save/Search/Refresh/Settings/Escape/PreviousPage/NextPage/PageUp/PageDown/GoTop/GoBottom）
  - `lib/core/input/app_actions.dart`（NoopAction 占位）
  - `lib/core/input/app_shortcuts.dart`（defaultShortcuts 映射 + AppShortcuts 包装组件）
  - `lib/core/input/context_menu.dart`（ContextMenuItem + showAppContextMenu）
  - `lib/core/input/pointer_scroll.dart`（VerticalScrollDirection + verticalDirectionFromScrollEvent）
  - `lib/core/input/focus_traversal.dart`（AppFocusTraversalPolicy + AppFocusTraversalGroup）
  - `lib/core/di/service_locator.dart`（注册 WindowService）
  - `lib/core/di/app_dependencies.dart`（initializeAppDependencies 调 windowService.initialize）
  - `lib/main.dart`（AppShortcuts + AppFocusTraversalGroup 包裹占位 UI）
  - `test/core/platform/window_service_test.dart`、`test/core/input/{app_shortcuts,context_menu,pointer_scroll,focus_traversal}_test.dart`（5 文件 17 测试）
  - `docs/desktop_input.md`
- 窗口规则：最小 480×360、默认 1024×720、启动居中；Windows/macOS/Linux 用 window_manager，移动端 NoopWindowService；窗口状态经 SharedPreferences 持久化；全屏/置顶支持；关闭钩子 setCloseHandler（存储 handler，接入 window_manager 关闭事件拦截留 B4，与"关闭到托盘"一并）。
- 移动端 no-op 策略：NoopWindowService 所有方法空实现；工厂 conditional import（dart:io → DesktopWindowService，内部 Platform 判断桌面，移动 no-op）；测试不调 main 初始化，smoke test 不受影响。
- 快捷键语义：Ctrl+S/F/R/,、Escape、←/→、PageUp/Down、Home/End（control 对应 Ctrl；macOS Cmd 细化留后续页面）。
- 新增测试：5 文件 17 测试（NoopWindowService 可调用/intents 构造/defaultShortcuts/NoopAction/AppShortcuts 渲染/ContextMenuItem/showAppContextMenu/PointerScroll 方向/AppFocusTraversalPolicy/AppFocusTraversalGroup 渲染）。
- 执行过的命令：
  - `flutter pub add window_manager`（成功，+window_manager 0.5.2）
  - `dart format lib test integration_test tool`
  - `flutter analyze`（成功，No issues found! 0.7s）—— 修复多处：LogicalKeyboardKey 需 services import；WindowListener 抽象方法过多改存储 handler（B4 接入）；focus policy 非 const；测试 Intent 抽象改 SaveIntent；const 修正；FocusTraversalGroup findsWidgets
  - `flutter test`（成功，40/40 passed）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK (no violations)）
- pub get 结果：成功
- analyze 结果：No issues found!
- test 结果：40/40 passed
- module boundary check 结果：OK (no violations)
- 未执行检查及原因：未执行五平台 build（A7 不要求）；未跑真实桌面窗口 smoke（window_manager 需真实桌面窗口，留 J5）；未接入托盘/关闭到托盘（属 B4）；未接 window_manager 关闭事件拦截（留 B4）
- 原项目影响：未修改/删除原 Android 项目任何文件
- 回滚方式：`flutter pub remove window_manager`；删除 lib/core/input/*、lib/core/platform/services/window_service.dart、lib/core/platform/impl/window/*、test/core/{platform,input}/*、docs/desktop_input.md；还原 lib/core/di/{service_locator,app_dependencies}.dart、lib/main.dart、pubspec.yaml 至 A6 状态
- 风险：无新增；记录：window_manager 关闭事件拦截（setPreventClose + WindowListener）留 B4，当前窗口按默认关闭

---

## B1 执行记录（done）
- 完成时间：2026-07-09
- 新增依赖：device_info_plus ^12.4.0、package_info_plus ^9.0.1（仅此两个；未加 tray_manager/flutter_js/flutter_inappwebview/音视频/TTS/漫画）
- 修改/新增的文件（仅限 legado_app/ 内 + migration_progress.md）：
  - `lib/core/platform/services/platform_info_service.dart`（抽象）
  - `lib/core/platform/impl/platform_info/platform_info_service_impl.dart`（device_info_plus + package_info_plus + dart:io Platform + kDebugMode）
  - `lib/core/platform/impl/platform_info/fake_platform_info_service.dart`（测试 fake）
  - `lib/core/platform/services/path_service.dart`（抽象 + 13 目录 + ensureCoreDirectories）
  - `lib/core/platform/impl/path/path_service_impl.dart`（path_provider + dart:io Directory）
  - `lib/core/platform/impl/path/fake_path_service.dart`（测试 fake）
  - `lib/core/di/service_locator.dart`（注册 PlatformInfoService/PathService）
  - `lib/core/di/app_dependencies.dart`（initializeAppDependencies 调 ensureCoreDirectories）
  - `lib/core/core.dart`（导出 services/path_service + platform_info_service，不导出 impl）
  - `test/core/platform/platform_info_service_test.dart`、`test/core/platform/path_service_test.dart`、`test/core/di/platform_services_di_test.dart`（3 文件 12 测试）
  - `docs/platform_services.md`
- PlatformInfoService 能力：appName/packageName/version/buildNumber（package_info_plus）；isAndroid/isIOS/isWindows/isMacOS/isLinux/isDesktop/isMobile/isDebugMode + platformName（dart:io + kDebugMode）；osVersion/deviceModel（device_info_plus，五平台分支）。
- PathService 路径规则：appSupport/appDocuments/cache/temp/config（path_provider；config 桌面用 support，Linux XDG_CONFIG_HOME 待确认）；books/downloads/exports/backups/webService/database/legacyDbImport（子目录，ensureCoreDirectories 创建）；legacyDbPath 返回 null（仅 Android 预留，B2/C9 处理）。
- 五平台路径策略：Android/iOS 沙盒 documents/support/cache；Windows %APPDATA%；macOS ~/Library/Application Support；Linux XDG_DATA_HOME（config 用 support 标注待确认）；详见 docs/platform_services.md 路径表。
- legacyDbPath 处理：返回 null 预留；实际路径定位+权限由 FileService（B2）+ LegacyDbImporter（C9）处理。
- 新增测试：3 文件 12 测试（fake 平台判断/字段、PathService 路径语义/legacyDbPath null/ensureCoreDirectories、DI 解析两 service）。
- 执行过的命令：
  - `flutter pub add device_info_plus package_info_plus`（成功）
  - `dart format lib test integration_test tool`
  - `flutter analyze`（成功，No issues found! 1.3s）—— 修复：fake @override 注解；impl osVersion Windows/macos 字段名（majorVersion/minorVersion/buildNumber/patchVersion）、Linux version 可空、deviceModel Linux name 非空；path_service unnecessary_await_in_return
  - `flutter test`（成功，52/52 passed）
  - `dart run tool/check_module_boundaries.dart`（成功，OK no violations）
- pub get 结果：成功
- analyze 结果：No issues found!
- test 结果：52/52 passed
- module boundary check 结果：OK (no violations)
- 未执行检查及原因：未执行五平台 build（B1 不要求）；未实现 FileService/SAF/文件选择器（B2）；未导入旧库（C9）；未实现 drift（C1）；未实现备份恢复（C11）
- 原项目影响：未修改/删除原 Android 项目任何文件
- 回滚方式：`flutter pub remove device_info_plus package_info_plus`；删除 lib/core/platform/services/{platform_info_service,path_service}.dart、lib/core/platform/impl/{platform_info,path}/*、test/core/platform/platform_info_service_test.dart、test/core/platform/path_service_test.dart、test/core/di/platform_services_di_test.dart、docs/platform_services.md；还原 lib/core/di/{service_locator,app_dependencies}.dart、lib/core/core.dart 至 A7 状态
- 风险：无新增；记录：Linux configDir 用 support（XDG_CONFIG_HOME 待确认）；legacyDbPath 待 B2/C9

---

## B2 执行记录（done）
- 完成时间：2026-07-09
- 新增依赖：permission_handler ^12.0.3（仅此一个；file_picker 已 A3 加；未加 tray_manager/flutter_js/flutter_inappwebview/音视频/TTS/漫画）
- 修改/新增的文件（仅限 legado_app/ 内 + migration_progress.md）：
  - `lib/core/platform/channels/platform_channels.dart`（PlatformChannels 常量 legado/file_service、legado/file_service/drop + FileDropEvent）
  - `lib/core/platform/services/file_service.dart`（抽象 + kBookFileExtensions）
  - `lib/core/platform/impl/file/file_service_impl.dart`（dart:io + file_picker 11 静态 API + PathService）
  - `lib/core/platform/impl/file/fake_file_service.dart`（测试 fake）
  - `lib/core/platform/services/file_drop_service.dart`（FileDropService 抽象，预留 EventChannel）
  - `lib/core/platform/services/permission_service.dart`（抽象 + AppPermissionStatus enum）
  - `lib/core/platform/impl/permission/permission_service_impl.dart`（permission_handler，桌面 notRequired）
  - `lib/core/platform/impl/permission/fake_permission_service.dart`（测试 fake）
  - `lib/core/di/service_locator.dart`（注册 FileService/PermissionService）
  - `lib/core/core.dart`（导出 file_service/permission_service/file_drop_service）
  - `test/core/platform/file_service_test.dart`、`test/core/platform/permission_service_test.dart`、`test/core/di/file_permission_services_di_test.dart`（3 文件 17 测试）
  - `docs/platform_services.md`（追加 B2 段）、`docs/file_permission_services.md`（新建）
- FileService 能力：readText/writeText、readBytes/writeBytes、exists/delete/copy/move/listDir/createDir、pickFile/pickFiles/pickDirectory/saveFile（file_picker 11 静态 API）、importBookFile/importBookFiles（仅 kBookFileExtensions，复制到 booksDir）、importBackupFile/exportBackupFile（仅文件层）、getLegacyDbCandidatePath（Android 预留候选）。
- PermissionService 能力：storage/notification/camera 的 check/request + openAppSettings；AppPermissionStatus（granted/denied/permanentlyDenied/restricted/notRequired/unknown）；桌面 notRequired，移动 permission_handler。
- 文件类型范围：允许 txt/epub/pdf/mobi/azw3/azw/umd/zip/json/backup/数据库候选（kBookFileExtensions）；out-of-scope 漫画/音频/视频/歌词/TTS/弹幕/RSS/字典/规则订阅专用（importBookFile 拒绝）。
- Android SAF 预留：基础用 file_picker + dart:io；SAF 特有能力预留 MethodChannel `legado/file_service`，原生 Kotlin 实现留 B2 子任务/C9；不修改原 Android 项目。
- desktop drop 预留：FileDropService 抽象 + FileDropEvent，EventChannel `legado/file_service/drop`；真实拖拽留 I12，不接拖拽 plugin。
- legacyDbPath 边界：getLegacyDbCandidatePath 仅 Android 返回候选 `/data/data/io.legado.app/databases/legado.db`（无权直接读）；实际导入由 LegacyDbImporter（C9）+ 权限。
- 新增测试：3 文件 17 测试（fake 文本/bytes 读写/exists/delete/listDir/pick/importBookFile 接受+拒绝/importBookFiles；fake permission notRequired/granted/denied/openAppSettings；DI 解析两 service）。
- 执行过的命令：
  - `flutter pub add permission_handler`（成功，+permission_handler ^12.0.3）
  - `dart format lib test integration_test tool`
  - `flutter analyze`（成功，No issues found! 1.4s）—— 修复：permission_handler openAppSettings 自递归（改 prefix import）；file_picker 11 静态 API（FilePicker.platform→FilePicker）
  - `flutter test`（成功，69/69 passed）
  - `dart run tool/check_module_boundaries.dart`（成功，OK no violations）
- pub get 结果：成功
- analyze 结果：No issues found!
- test 结果：69/69 passed
- module boundary check 结果：OK (no violations)
- 未执行检查及原因：未执行五平台 build（B2 不要求）；未写 SAF 原生 Kotlin channel（留 C9）；未实现 LegacyDbImporter（C9）；未实现备份恢复（C11）；未接真实拖拽（I12）；未启动时请求权限（按设计仅功能触发）
- 原项目影响：未修改/删除原 Android 项目任何文件
- 回滚方式：`flutter pub remove permission_handler`；删除 lib/core/platform/channels/platform_channels.dart、services/{file_service,file_drop_service,permission_service}.dart、impl/{file,permission}/*、test/core/platform/{file_service,permission_service}_test.dart、test/core/di/file_permission_services_di_test.dart、docs/file_permission_services.md；还原 docs/platform_services.md、lib/core/di/service_locator.dart、lib/core/core.dart 至 B1 状态
- 风险：无新增；记录：file_picker 11 API 为静态方法（非 .platform）；SAF 原生 channel 待 C9；legacyDb 候选路径待 C9

---

## B3 执行记录（done）
- 完成时间：2026-07-09
- 新增依赖：share_plus ^12.0.2（仅此一个；未加 tray_manager/flutter_js/flutter_inappwebview/音视频/TTS/漫画）
- 修改/新增的文件（仅限 legado_app/ 内 + migration_progress.md）：
  - `lib/core/platform/services/clipboard_service.dart`（抽象）
  - `lib/core/platform/impl/clipboard/clipboard_service_impl.dart`（Flutter Clipboard）
  - `lib/core/platform/impl/clipboard/fake_clipboard_service.dart`（测试 fake）
  - `lib/core/platform/services/share_service.dart`（抽象）
  - `lib/core/platform/impl/share/share_service_impl.dart`（share_plus 12 SharePlus + FileService.saveFile）
  - `lib/core/platform/impl/share/fake_share_service.dart`（测试 fake）
  - `lib/core/di/service_locator.dart`（注册 ClipboardService/ShareService）
  - `lib/core/core.dart`（导出 clipboard_service/share_service）
  - `test/core/platform/clipboard_service_test.dart`、`test/core/platform/share_service_test.dart`、`test/core/di/clipboard_share_services_di_test.dart`（3 文件 13 测试）
  - `docs/platform_services.md`（追加 B3 段）、`docs/clipboard_share_services.md`（新建）
- ClipboardService 能力：copyText/pasteText/hasText/clear（Flutter Clipboard，五平台；clear 写空字符串）。
- ShareService 能力：shareText/shareFile/shareFiles/shareUri（share_plus 12 SharePlus.instance.share(ShareParams)）；saveFileToUserSelectedLocation 复用 FileService.saveFile。
- 分享范围（后续业务）：复制书源规则/搜索结果/阅读选区、分享书源链接/备份/导出文件/Web 服务链接。
- out-of-scope 分享类型：音频/视频/漫画图片/TTS/歌词/弹幕/RSS/字典/规则订阅专用分享。
- 新增测试：3 文件 13 测试（fake clipboard copy/paste/hasText/clear；fake share text/file/files/uri/saveFile；DI 解析两 service）。
- 执行过的命令：
  - `flutter pub add share_plus`（成功，+share_plus ^12.0.2）
  - `dart format lib test integration_test tool`
  - `flutter analyze`（成功，No issues found! 0.8s）—— 修复：share_plus 12 弃用 Share.share/shareXFiles，改 SharePlus.instance.share(ShareParams(...))
  - `flutter test`（成功，82/82 passed）
  - `dart run tool/check_module_boundaries.dart`（成功，OK no violations）
- pub get 结果：成功
- analyze 结果：No issues found!
- test 结果：82/82 passed
- module boundary check 结果：OK (no violations)
- 未执行检查及原因：未执行五平台 build（B3 不要求）；未触发真实分享/剪贴板（fake 测试）；真实分享流程留 integration/smoke
- 原项目影响：未修改/删除原 Android 项目任何文件
- 回滚方式：`flutter pub remove share_plus`；删除 lib/core/platform/services/{clipboard_service,share_service}.dart、impl/{clipboard,share}/*、test/core/platform/{clipboard_service,share_service}_test.dart、test/core/di/clipboard_share_services_di_test.dart、docs/clipboard_share_services.md；还原 docs/platform_services.md、lib/core/di/service_locator.dart、lib/core/core.dart 至 B2 状态
- 风险：无新增；记录：share_plus 12 API 为 SharePlus.instance.share(ShareParams)；桌面分享能力有限（文件分享优先 saveFileToUserSelectedLocation）






