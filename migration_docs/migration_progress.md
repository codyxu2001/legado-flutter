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
| B4 | Window/TrayService | P1 | done | A7 | H8,I桌面 | migration_progress,known_diff | 完成 2026-07-09；Wayland 托盘 D22 |
| B5 | DeepLink/FileAssoc/ProcessText | P1 | done | B1 | I12 | migration_progress,known_diff | 完成 2026-07-09；PROCESS_TEXT D44 |
| B6 | NotificationService(下载/Web) | P1 | done | A3 | B7,I9 | migration_progress | 完成 2026-07-09；无朗读渠道 |
| B7 | BackgroundTaskService(下载/缓存/Web/导入导出) | P0 | done | B6 | I9,H8 | migration_progress,known_diff | 完成 2026-07-09；保活 D14 |

## C. 数据层阶段
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| C1 | drift 数据库骨架 | P0 | done | B1 | C2-C11 | migration_progress | 完成 2026-07-09；Flutter schemaVersion=1，不等于 Room v89 |
| C2 | 核心表 schema | P0 | done | C1 | C3,C4,C6 | migration_progress,model_map | 完成 2026-07-09；schemaVersion=2；核心表 schema |
| C3 | 剩余表 schema | P1 | done | C2 | C5 | migration_progress,model_map | 完成 2026-07-09；schemaVersion=3；15 张表；HttpTTS/Rss/Dict 兼容 |
| C4 | DAO batch 1 | P0 | done | C2 | F/I阶段 | migration_progress | 完成 2026-07-10；15 个 DAO；不实现 Repository |
| C5 | DAO batch 2 | P1 | done | C3 | I阶段 | migration_progress | 完成 2026-07-10；高级查询/分页/聚合/批量操作；不新增表 |
| C6 | TypeConverter | P0 | done | C2 | C7 | migration_progress | 完成 2026-07-10；typed rule models + BookSourceType + ReadConfig；排除 TTS/audio 字段 |
| C7 | Room v1-v89 migration 映射 | P0 | done | C6 | C8 | migration_progress,known_diff | 完成 2026-07-10；legacy Room v89 schema mapping；22 relations (21 tables + 1 view)；不读取旧库、不实现导入 |
| C8 | schema diff/migration test | P0 | done | C7 | C9,J7 | migration_progress | 完成 2026-07-10；schema diff/validator；22 legacy relations 完整 diff；0 errors；不读取旧库、不修改 schema |
| C9 | LegacyDbImporter | P0 | done | B2,C8 | J7 | migration_progress,known_diff,model_map | 完成 2026-07-13；LegacyDbImporter + dryRun/execute + bookmarks 特殊转换 + 16 测试 |
| C10 | SharedPreferences/settings | P0 | done | B1 | G8,I14 | migration_progress,known_diff,model_map | 完成 2026-07-13；PreferKey 常量映射 + SettingsStore/SecureSettingsStore + AppConfig + ReadBookConfig + ThemeStore + DI + 112 测试；TTS/音视频/漫画/RSS key 标 outOfScope；WebDAV 密码走 secure storage；不修改 drift schema |
| C11 | 备份恢复数据兼容 | P1 | done | C4,B2 | I13 | migration_progress,known_diff,risk | 完成 2026-07-14；16 表单快照、完整替换、settings 补偿事务、严格 ZIP/manifest、跨平台安全替换 |

## D. 网络与解析基础阶段
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| D1 | dio 网络骨架 | P0 | done | A3 | D2-D6,E5 | migration_progress | 完成 2026-07-10；createDio + RetryInterceptor |
| D2 | interceptor | P0 | done | D1 | D3 | migration_progress | 完成 2026-07-10；5 拦截器链 |
| D3 | cookie 持久化 | P0 | done | C4,D1 | E5,H5 | migration_progress,known_diff | 完成 2026-07-10；CookieStore + CookieInterceptor + domain_utils |
| D4 | proxy/TLS/cleartext/ATS | P0 | done | D1 | F | migration_progress,known_diff | D17,D18 |
| D5 | crypto/encode | P0 | done | A3 | E6 | migration_progress | 完成 2026-07-10；CryptoService（AES/DES/RSA/Base64/MD5/SHA/HMAC）+ JsEncodeUtils 委托 CryptoService；hutool 对齐 |
| D6 | AnalyzeUrl | P0 | done | D1,D5 | F1 | migration_progress | 完成 2026-07-10；AnalyzeUrl + UrlOption + ConcurrentRateLimiter + url_utils；E5 review 已接入 parseAsync + 真实 QuickJS evaluator |
| D7 | parser 抽象 | P0 | done | A4 | D8-D11 | migration_progress | 完成 2026-07-10；Parser 抽象 + 前缀分发；parserFor stub 待 D8-D11 |
| D8 | JSoup parser | P0 | done | D7 | F1 | migration_progress,known_diff | D20 |
| D9 | XPath parser | P1 | done | D7 | F1 | migration_progress,known_diff | 完成 2026-07-10；xpath_selector_html_parser + 规则分割(&&/||/%%)；D20 方言差异 |
| D10 | JsonPath parser | P0 | done | D7 | F1 | migration_progress | |
| D11 | Regex parser | P0 | done | D7 | F1 | migration_progress,known_diff | 完成 2026-07-10；RegexParser + 链式 && + D20 错误处理 |

## E. JS 引擎阶段（最高风险）
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| E1 | ScriptEngine 抽象 | P0 | done | A4 | E2-E9,F1 | migration_progress | 完成 2026-07-10；ScriptEngine 接口 + MockScriptEngine + ScriptResult/Exception |
| E2 | flutter_js 五平台实测 | P0 | done-partial | E1 | E3-E9 | migration_progress,known_diff,risk,plugin | 完成 2026-07-10；flutter_js 0.8.7 接入 + FlutterJsScriptEngine + capability 探测 + factory；仅 Linux runtime 真实验证通过（LIBQUICKJSC_TEST_PATH 指向预编译 .so，QuickJsRuntime2 + eval 1+1=2 + JSON/function/error 全通过，825 passed 2 skipped）；Android/iOS/macOS/Windows 待对应环境验证 |
| E3 | JsExtensions 102 方法范围重判 | P0 | done | E1 | E4-E7 | migration_progress,known_diff,api_contract | 完成 2026-07-10；94 唯一方法 catalog（67 JsExtensions + 27 JsEncodeUtils）；openVideoPlayer outOfScope；t2s/s2t inScope（非听书 TTS）；E4(4)/E5(8)/E6(40+)/E7(13+)/later(8)/excluded(1) |
| E4 | JsExtensions 接口分类 | P0 | done | E3 | E5-E7 | migration_progress | 4 core methods 实现；@JavascriptInterface 复核完成；getSource 返回 map 快照 |
| E5 | JsExtensions 实现1(网络/cookie) | P0 | done | E4,D1,D3 | E8,F2 | migration_progress,known_diff | 完成 2026-07-16；Acorn/Astring AST 同步语义兼容、五种 charset 检测、排队/运行 evaluation CancelToken 全生命周期、结构化 POST 已真实验证 |
| E6 | JsExtensions 实现2(文件/编码/加解密) | P0 | pending | E4,B2,D5 | E8 | migration_progress | |
| E7 | JsExtensions 实现3(解析/日志/调试/WebView登录) | P0 | pending | E4 | E8,F8,H3 | migration_progress,known_diff | D09 |
| E8 | JS 异步/异常/日志/超时/取消/Int64 | P0 | pending | E5-E7 | E9,F | migration_progress,known_diff | D34,D35 |
| E9 | JS 书源回归测试集 | P0 | pending | E8 | F,J6 | migration_progress,known_diff,risk | D19 极高 |

## F. 规则引擎阶段
| Batch | 名称 | 优先级 | 状态 | 依赖 | 阻塞项 | 产出文档 | 备注 |
|---|---|---|---|---|---|---|---|
| F1 | AnalyzeRule 核心 | P0 | done | D6,D8-D11,E8 | F2-F8 | migration_progress,known_diff,risk | 完成 2026-07-13；F1-fix 2026-07-13；AnalyzeRule 主链路 + AnalyzeRuleContext + 规则预处理 + parser dispatch + JS eval + 变量存取 + 错误归一化 + 诊断 + 内嵌 {{...}} JS 异步执行 + @put value 求值 + getStringList 语义修正 + 错误分类细化；76 个 F1 单测；1039 passed 2 skipped；WebJs 不支持（unsupportedRule）；不实现 E4-E7 JsExtensions |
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

---

## B4 执行记录（done）
- 完成时间：2026-07-09 21:46 +08:00
- 新增依赖：tray_manager ^0.5.3（直接依赖）；随锁文件新增 menu_base 0.1.1、shortid 0.1.2（传递依赖）。未新增 flutter_js/flutter_inappwebview/media_kit/just_audio/audio_service/flutter_tts/video_player/photo_view/漫画音视频 TTS 相关依赖。
- 修改/新增的文件（仅限 legado_app/、migration_docs/ 允许范围）：
  - `legado_app/pubspec.yaml`
  - `legado_app/pubspec.lock`
  - `legado_app/lib/core/platform/services/tray_service.dart`
  - `legado_app/lib/core/platform/impl/tray/tray_service_impl.dart`
  - `legado_app/lib/core/platform/impl/tray/noop_tray_service.dart`
  - `legado_app/lib/core/platform/impl/tray/fake_tray_service.dart`
  - `legado_app/lib/core/platform/services/window_service.dart`
  - `legado_app/lib/core/platform/impl/window/desktop_window_service.dart`
  - `legado_app/lib/core/platform/impl/window/noop_window_service.dart`
  - `legado_app/lib/core/di/service_locator.dart`
  - `legado_app/lib/core/di/app_dependencies.dart`
  - `legado_app/lib/core/di/app_providers.dart`
  - `legado_app/lib/core/core.dart`
  - `legado_app/docs/desktop_input.md`
  - `legado_app/docs/platform_services.md`
  - `legado_app/docs/tray_window_services.md`
  - `legado_app/test/core/platform/tray_service_test.dart`
  - `legado_app/test/core/platform/window_service_test.dart`
  - `legado_app/test/core/di/tray_window_services_di_test.dart`
  - `migration_docs/migration_progress.md`
- TrayService 能力：
  - `initializeTray`
  - `disposeTray`
  - `setIcon`
  - `setToolTip`
  - `setMenu`
  - `showMenu`
  - `destroyTray`
  - `isSupported`
  - `onTrayIconClicked`
  - `onTrayIconRightClicked`
  - `onTrayMenuItemClicked`
  - `TrayMenuItem` 基础菜单模型（normal / checkbox / separator / submenu）
- WindowService 新增能力：
  - `setTrayService`
  - `minimizeToTray`
  - `restoreFromTray`
  - `isCloseToTrayEnabled`
  - `setCloseToTrayEnabled`
  - desktop 实现接入 window_manager `setPreventClose(true)` + `WindowListener.onWindowClose`
- 关闭到托盘策略：
  - 桌面端初始化时启用关闭事件拦截。
  - 关闭时先执行可选 close handler；handler 返回 false 时取消关闭。
  - 启用关闭到托盘时保存窗口状态并 hide 窗口。
  - 未启用关闭到托盘时保存窗口状态、关闭 prevent close 并允许退出。
  - 托盘左键点击恢复窗口并 focus。
  - 该策略只表示桌面窗口隐藏，不代表音频/视频/TTS 后台播放，也不代表 BackgroundTaskService。
- Wayland / Linux 降级说明：
  - Linux 托盘依赖桌面环境 StatusNotifier/AppIndicator 支持。
  - Wayland 下托盘图标/右键菜单可能不可用或行为不一致。
  - 降级为普通窗口 + 快捷键 + 应用内入口；真实桌面 smoke test 留到 J5。
- 移动端 no-op：
  - Android/iOS `TrayService` 与新增 `WindowService` 方法均可安全调用但不产生平台行为。
  - app 启动时调用 `initializeTray()` 不创建托盘图标或业务菜单。
- DI 接入：
  - `service_locator.dart` 注册 `TrayService` 并将其挂接到 `WindowService`。
  - `app_dependencies.dart` 启动时初始化 WindowService、TrayService、PathService。
  - `app_providers.dart` 暴露 `windowServiceProvider` / `trayServiceProvider`。
- Barrel export：
  - `lib/core/core.dart` 导出 `core/platform/services/tray_service.dart` 与 `window_service.dart`。
  - 未导出任何 `core/platform/impl/**`。
- 新增测试：
  - `test/core/platform/tray_service_test.dart`：TrayMenuItem 模型、FakeTrayService、NoopTrayService、托盘事件 stream。
  - `test/core/platform/window_service_test.dart`：NoopWindowService 关闭到托盘相关方法可调用。
  - `test/core/di/tray_window_services_di_test.dart`：DI 解析 TrayService / WindowService，core.dart 抽象可见。
- 执行过的命令：
  - `flutter pub add tray_manager`：依赖写入成功；首次命令末尾因 Windows Developer Mode symlink 提示返回非零，但后续 `flutter pub get` 成功。
  - `flutter pub get`：成功（Got dependencies）。
  - `dart format lib test integration_test tool`：成功（Formatted 89 files）。
  - `flutter analyze`：成功（No issues found）。
  - `flutter test`：成功（96/96 passed）。
  - `dart run tool/check_module_boundaries.dart`：成功（module boundaries: OK）。
  - `git diff --check`：成功。
  - `git status --short`：确认原 Android 项目文件未修改。
  - `git ls-files --eol | Select-String -Pattern 'crlf|w/crlf|i/crlf'`：发现大量既有旧项目工作区 CRLF；未进行全仓库 renormalize，本批修改/新增文本文件保持 LF。
- flutter pub get 结果：通过。
- flutter analyze 结果：通过。
- flutter test 结果：通过，96/96 passed。
- module boundary check 结果：通过，OK no violations。
- git diff --check 结果：通过。
- CRLF 处理：
  - `.gitattributes` 已存在并覆盖 Dart/YAML/lock/Markdown 等文本文件 LF。
  - 既有旧 Android/仓库文件存在 w/crlf，不属于本批修改范围，未进行换行重写。
  - 本批修改/新增的文本文件未发现 CRLF 问题。
- 未执行检查及原因：
  - 未执行五平台 build（交接明确不要执行）。
  - 未执行真实系统托盘 smoke test（需要真实 Windows/macOS/Linux 桌面环境；留 J5 五平台 smoke）。
  - 未实现业务托盘菜单、页面路由、后台任务、Web 服务、音频/视频/TTS/MediaSession。
  - Flutter 工具在 pub get 期间自动生成的桌面 plugin registrant diff 未保留，因为本批允许文件清单未包含 `linux/`、`macos/`、`windows/` generated plugin 文件；后续若执行真实桌面 build，需要按项目规范允许或重新生成这些文件。
- 原项目影响：未修改/删除原 Android 项目任何文件。
- 回滚方式：
  - `flutter pub remove tray_manager`
  - 删除 `lib/core/platform/services/tray_service.dart`
  - 删除 `lib/core/platform/impl/tray/`
  - 删除 `test/core/platform/tray_service_test.dart`
  - 删除 `test/core/di/tray_window_services_di_test.dart`
  - 删除 `docs/tray_window_services.md`
  - 还原 `WindowService`、window impl、DI、core.dart、desktop_input.md、platform_services.md、window_service_test.dart、pubspec.yaml、pubspec.lock、migration_progress.md 至 B3 状态
- 风险：无新增业务风险；记录：Linux/Wayland 托盘仍需真实桌面 smoke；generated plugin registrant 文件是否纳入允许修改范围需在后续桌面 build/smoke 前确认。

---

## B5 执行记录（done）
- 完成时间：2026-07-09 22:03 +08:00
- 新增依赖：app_links ^7.2.1（直接依赖）；随锁文件新增 app_links_linux 1.0.3、app_links_platform_interface 2.0.4、app_links_web 1.0.4、gtk 2.2.0（传递依赖）。未新增 flutter_js/flutter_inappwebview/media_kit/just_audio/audio_service/flutter_tts/video_player/photo_view/漫画音视频 TTS 相关依赖。
- 修改/新增的文件：
  - `legado_app/pubspec.yaml`
  - `legado_app/pubspec.lock`
  - `legado_app/lib/core/platform/services/deep_link_service.dart`
  - `legado_app/lib/core/platform/impl/deep_link/deep_link_service_impl.dart`
  - `legado_app/lib/core/platform/impl/deep_link/noop_deep_link_service.dart`
  - `legado_app/lib/core/platform/impl/deep_link/fake_deep_link_service.dart`
  - `legado_app/lib/core/platform/services/file_association_service.dart`
  - `legado_app/lib/core/platform/impl/file_association/file_association_service_impl.dart`
  - `legado_app/lib/core/platform/impl/file_association/noop_file_association_service.dart`
  - `legado_app/lib/core/platform/impl/file_association/fake_file_association_service.dart`
  - `legado_app/lib/core/platform/services/process_text_service.dart`
  - `legado_app/lib/core/platform/impl/process_text/process_text_service_impl.dart`
  - `legado_app/lib/core/platform/impl/process_text/noop_process_text_service.dart`
  - `legado_app/lib/core/platform/impl/process_text/fake_process_text_service.dart`
  - `legado_app/lib/core/platform/channels/platform_channels.dart`
  - `legado_app/lib/core/di/service_locator.dart`
  - `legado_app/lib/core/di/app_dependencies.dart`
  - `legado_app/lib/core/di/app_providers.dart`
  - `legado_app/lib/core/core.dart`
  - `legado_app/android/app/src/main/AndroidManifest.xml`
  - `legado_app/android/app/src/main/kotlin/io/legado/legado_app/MainActivity.kt`
  - `legado_app/ios/Runner/Info.plist`
  - `legado_app/macos/Runner/Info.plist`
  - `legado_app/linux/flutter/generated_plugin_registrant.cc`
  - `legado_app/linux/flutter/generated_plugins.cmake`
  - `legado_app/macos/Flutter/GeneratedPluginRegistrant.swift`
  - `legado_app/windows/flutter/generated_plugin_registrant.cc`
  - `legado_app/windows/flutter/generated_plugins.cmake`
  - `legado_app/docs/platform_services.md`
  - `legado_app/docs/deep_link_file_association_process_text.md`
  - `legado_app/test/core/platform/deep_link_service_test.dart`
  - `legado_app/test/core/platform/file_association_service_test.dart`
  - `legado_app/test/core/platform/process_text_service_test.dart`
  - `legado_app/test/core/di/link_file_process_services_di_test.dart`
  - `migration_docs/migration_progress.md`
- DeepLinkService 能力：
  - `getInitialUri()`
  - `uriStream`
  - `isSupported`
  - `parse(Uri)`
  - `AppDeepLink` 模型：rawUri、scheme、host、path、queryParameters、type
  - 基于 app_links 接收 URI；只解析和分发事件，不做业务跳转或导入
- FileAssociationService 能力：
  - `getInitialFileOpenRequest()`
  - `fileOpenRequests`
  - `isSupported`
  - `parseUriOrPath(String)`
  - `FileOpenRequest` 模型：rawValue、path、uri、extension、mimeType、type
  - 基于 app_links + `legado/app_link` 预留事件接收文件打开请求；只分类，不复制、不导入、不解析
- ProcessTextService 能力：
  - `getInitialProcessTextRequest()`
  - `processTextRequests`
  - `isSupported`
  - `ProcessTextRequest` 模型：text、readOnly、sourcePackage、timestamp
  - Android 经 `legado/app_link` 事件接收 ACTION_PROCESS_TEXT / ACTION_SEND 文本；其他平台 no-op
- 平台配置修改：
  - Android Manifest 增加 legado/yuedu ACTION_VIEW scheme、主链路文件 ACTION_VIEW mime、ACTION_PROCESS_TEXT text/plain。
  - Android MainActivity 增加 MethodChannel `legado/app_link` 与 EventChannel `legado/app_link/events`，输出 link/file/text 事件。
  - iOS Info.plist 增加 legado/yuedu URL scheme 与基础 document types。
  - macOS Info.plist 增加 legado/yuedu URL scheme 与基础 document types。
  - Windows/Linux 运行期由 app_links/generated plugin 接入；文件关联安装期配置留 J11。
- generated plugin registrant 是否变化：有。Flutter 工具自动更新：
  - Linux registrant/cmake：新增 gtk（app_links_linux 传递）与 tray_manager 注册。
  - macOS GeneratedPluginRegistrant.swift：新增 app_links 与 tray_manager 注册。
  - Windows registrant/cmake：新增 app_links 与 tray_manager 注册。
  - 这些变更为 Flutter 自动生成，未手写无关 generated 内容。
- 支持的 link 类型：unknown、bookSource、book、search、backup、webService。
- 支持的文件类型：
  - txt/mobi/azw3/azw/umd → bookText
  - epub → bookEpub
  - pdf → bookPdf
  - zip → bookArchive
  - json → bookSourceJson
  - backup/bak → backup
  - db/sqlite/sqlite3 → legacyDatabase
- out-of-scope 类型：漫画图片包、音频、视频、歌词、弹幕、TTS 文件、RSS/字典/规则订阅专用文件；分类为 unknown 或不建立专用入口。
- DI 接入：
  - `service_locator.dart` 注册 DeepLinkService、FileAssociationService、ProcessTextService。
  - `app_providers.dart` 暴露 deepLinkServiceProvider、fileAssociationServiceProvider、processTextServiceProvider。
  - `app_dependencies.dart` 仅注册 service，不消费事件或执行业务。
- Barrel export：
  - `core.dart` 导出三个 service 抽象。
  - 未导出任何 `core/platform/impl/**`。
- 新增测试：
  - `test/core/platform/deep_link_service_test.dart`
  - `test/core/platform/file_association_service_test.dart`
  - `test/core/platform/process_text_service_test.dart`
  - `test/core/di/link_file_process_services_di_test.dart`
- 执行过的命令：
  - `git status --short`
  - `git diff --check`
  - `flutter pub add app_links`：依赖写入成功；首次命令末尾因 Windows Developer Mode symlink 提示返回非零，但后续 `flutter pub get` 成功。
  - `flutter pub get`
  - `dart format lib test integration_test tool`
  - `flutter analyze`
  - `flutter test`
  - `dart run tool/check_module_boundaries.dart`
  - `git diff --check`
  - `git ls-files --eol ...`（本批代表文件）
- flutter pub get 结果：通过（Got dependencies）。
- flutter analyze 结果：通过（No issues found）。
- flutter test 结果：通过，129/129 passed。
- module boundary check 结果：通过，OK no violations。
- git diff --check 结果：通过。
- CRLF 检查结果：
  - `.gitattributes` 已存在并覆盖 Dart/YAML/lock/Markdown/XML/Kotlin/Swift 等文本文件 LF。
  - 本批代表文件未发现 CRLF。
  - 未对既有旧 Android 项目做全仓库 renormalize。
- 未执行检查及原因：
  - 未执行五平台 build（交接明确不要执行）。
  - 未执行真实 deep link / 文件关联 / ACTION_PROCESS_TEXT 平台 smoke（留 I12/J5，当前以 fake/no-op 单测覆盖）。
  - 未实现真实路由跳转、书源导入、书籍导入、备份恢复、LegacyDbImporter、epub/pdf 解析、数据库、网络请求、JS/规则引擎。
  - Windows/Linux 文件关联安装期注册留 J11。
- 原项目影响：未修改/删除原 Android 项目任何文件；仅修改 `legado_app/` Flutter 工程平台目录。
- 回滚方式：
  - `flutter pub remove app_links`
  - 删除 `lib/core/platform/services/{deep_link_service,file_association_service,process_text_service}.dart`
  - 删除 `lib/core/platform/impl/{deep_link,file_association,process_text}/`
  - 删除 `test/core/platform/{deep_link_service,file_association_service,process_text_service}_test.dart`
  - 删除 `test/core/di/link_file_process_services_di_test.dart`
  - 删除 `docs/deep_link_file_association_process_text.md`
  - 还原 Android Manifest/MainActivity、iOS/macOS Info.plist、generated registrant、DI、core.dart、platform_channels.dart、platform_services.md、pubspec.yaml、pubspec.lock、migration_progress.md 至 B4 状态
- 风险：Android intent-filter 文件 mime 覆盖范围需真机 smoke；iOS/macOS document type 与 Windows/Linux 安装期关联需在 I12/J11 继续验证。

---

## B6 执行记录（done）
- 完成时间：2026-07-09 22:33 +08:00
- 新增依赖：`flutter_local_notifications ^22.0.1`；锁文件新增/更新其 Linux/Web/Windows 联邦实现与 `timezone` 等传递依赖。未新增 `audio_service`、`just_audio`、`media_kit`、`flutter_tts`、`video_player`、`flutter_js`、`flutter_inappwebview`、`photo_view`、漫画/弹幕/歌词相关依赖。
- 修改/新增文件：
  - `legado_app/pubspec.yaml`
  - `legado_app/pubspec.lock`
  - `legado_app/lib/core/platform/services/notification_service.dart`
  - `legado_app/lib/core/platform/impl/notification/notification_service_impl.dart`
  - `legado_app/lib/core/platform/impl/notification/noop_notification_service.dart`
  - `legado_app/lib/core/platform/impl/notification/fake_notification_service.dart`
  - `legado_app/lib/core/di/service_locator.dart`
  - `legado_app/lib/core/di/app_dependencies.dart`
  - `legado_app/lib/core/di/app_providers.dart`
  - `legado_app/lib/core/core.dart`
  - `legado_app/android/app/src/main/AndroidManifest.xml`
  - `legado_app/linux/flutter/generated_plugin_registrant.cc`
  - `legado_app/linux/flutter/generated_plugins.cmake`
  - `legado_app/macos/Flutter/GeneratedPluginRegistrant.swift`
  - `legado_app/windows/flutter/generated_plugin_registrant.cc`
  - `legado_app/windows/flutter/generated_plugins.cmake`
  - `legado_app/docs/platform_services.md`
  - `legado_app/docs/notification_service.md`
  - `legado_app/test/core/platform/notification_service_test.dart`
  - `legado_app/test/core/di/notification_service_di_test.dart`
  - `migration_docs/migration_progress.md`
- NotificationService 能力：
  - `initialize`
  - `requestPermission`
  - `areNotificationsEnabled`
  - `showDownloadProgress`
  - `showDownloadComplete`
  - `showDownloadFailed`
  - `showWebServiceRunning`
  - `showWebServiceStopped`
  - `showWebServiceError`
  - `showTaskStatus`
  - `cancel`
  - `cancelAll`
  - `events`
- 模型：`DownloadNotification`、`WebServiceNotification`、`TaskNotification`、`NotificationEvent`、`NotificationChannelId`。
- 渠道范围：仅 `download` / `webService` / `taskStatus`；Android channel id 为 `legado_download`、`legado_web_service`、`legado_task_status`。
- 明确未创建渠道：朗读、TTS、音频、视频、MediaSession、漫画、歌词、弹幕。
- 权限边界：`initialize()` 可在启动时调用，只初始化插件和 Android channels；不调用 `requestPermission()`、不展示通知。权限请求委托 `PermissionService.requestNotificationPermission()`，后续功能由用户动作触发。
- Android 平台配置：Flutter app Manifest 仅新增 `POST_NOTIFICATIONS`；未新增 foreground service/media/TTS/audio/video 权限。
- DI 接入：`service_locator.dart` 注册 `NotificationService`；`app_dependencies.dart` 启动调用 `initialize()`；`app_providers.dart` 暴露 `notificationServiceProvider`；`core.dart` 只导出抽象/模型，不导出 impl。
- generated plugin registrant：`flutter pub get` 自动更新 Linux/macOS/Windows generated plugin registrant/cmake，加入 `flutter_local_notifications` 相关注册；未手写无关 generated 内容。
- 新增测试：
  - `notification_service_test.dart` 覆盖 channel/model、fake/no-op、event stream、cancel、initialize 不请求 permission。
  - `notification_service_di_test.dart` 覆盖 GetIt DI、Riverpod provider、core barrel export。
- 执行过的命令：
  - `git status --short`
  - `git diff --check`
  - `flutter pub add flutter_local_notifications`（依赖写入成功；首次命令因 Windows Developer Mode symlink 提示返回非零）
  - `flutter pub get`
  - `dart format lib test integration_test tool`
  - `flutter analyze`
  - `flutter test`
  - `dart run tool/check_module_boundaries.dart`
  - `git diff --check`
- flutter pub get 结果：通过（Got dependencies）。
- flutter analyze 结果：通过（No issues found）。
- flutter test 结果：通过（142/142 passed）。
- module boundary check 结果：通过（module boundaries: OK no violations）。
- git diff --check 结果：通过。
- 未执行检查及原因：
  - 未执行五平台 build（B6 要求以抽象和单测为主，真实平台 smoke 留后续 J5/J10）。
  - 未执行真实系统通知 smoke test（需要真机/桌面通知中心授权与交互，留后续平台 smoke）。
  - 未实现 B7 后台任务生命周期、下载任务、Web 服务进程、通知点击后的业务路由跳转。
- 原项目影响：未修改/删除原 Android 项目根目录文件；本批修改限定在 `legado_app/` Flutter 工程平台目录、文档、测试与 `migration_docs/`。
- 回滚方式：
  - `flutter pub remove flutter_local_notifications`
  - 删除 `lib/core/platform/services/notification_service.dart`
  - 删除 `lib/core/platform/impl/notification/`
  - 删除 `test/core/platform/notification_service_test.dart`
  - 删除 `test/core/di/notification_service_di_test.dart`
  - 删除 `docs/notification_service.md`
  - 还原 Android Manifest、generated plugin registrant、DI、core.dart、platform_services.md、pubspec.yaml、pubspec.lock、migration_progress.md 至 B5 状态
- 风险：真实平台通知展示、权限授权状态、通知点击回调、Windows/Linux/macOS 通知中心差异仍需后续 smoke；Android 13+ 权限授权流程需在未来用户触发功能中验证。

---

## B7 执行记录（done）
- 完成时间：2026-07-09 23:07 +08:00
- 新增依赖：无。执行 `flutter pub get` 后未新增 WorkManager/background_fetch/flutter_background_service，也未新增 audio_service/just_audio/media_kit/flutter_tts/video_player/flutter_js/flutter_inappwebview/photo_view/漫画/弹幕/歌词相关依赖。
- 修改/新增文件：
  - `legado_app/lib/core/platform/services/background_task_service.dart`
  - `legado_app/lib/core/platform/impl/background_task/background_task_service_impl.dart`
  - `legado_app/lib/core/platform/impl/background_task/noop_background_task_service.dart`
  - `legado_app/lib/core/platform/impl/background_task/fake_background_task_service.dart`
  - `legado_app/lib/core/di/service_locator.dart`
  - `legado_app/lib/core/di/app_dependencies.dart`
  - `legado_app/lib/core/di/app_providers.dart`
  - `legado_app/lib/core/core.dart`
  - `legado_app/docs/platform_services.md`
  - `legado_app/docs/background_task_service.md`
  - `legado_app/test/core/platform/background_task_service_test.dart`
  - `legado_app/test/core/di/background_task_service_di_test.dart`
  - `migration_docs/migration_progress.md`
  - `migration_docs/known_differences.md`
- BackgroundTaskService 能力：
  - `initialize`
  - `registerTask`
  - `startTask`
  - `updateProgress`
  - `completeTask`
  - `failTask`
  - `cancelTask`
  - `cancelAll`
  - `getTask`
  - `getAllTasks`
  - `watchTask`
  - `watchTasks`
  - `events`
  - `runTask`
- 任务类型：`download`、`webService`、`cache`、`check`、`importFile`、`exportFile`、`importExport`、`backup`、`restore`、`legacyDbImport`、`generic`。这些仅为分类标签，不实现真实业务。
- 任务状态机：`pending`、`running`、`paused`、`completed`、`failed`、`cancelled`。典型流转为 pending -> running -> completed / failed / cancelled；paused 预留。
- 进度模型：`BackgroundTaskProgress(current,total,message,indeterminate)`；`percent` 在 total 缺失、total <= 0 或 indeterminate 时为 null，否则按 current/total 计算并 clamp 到 0..100。
- NotificationService 映射关系：
  - `download` -> `showDownloadProgress` / `showDownloadComplete` / `showDownloadFailed` / `cancel`
  - `webService` -> `showWebServiceRunning` / `showWebServiceStopped` / `showWebServiceError`
  - 其他任务 -> `showTaskStatus` (`taskStatus`)
  - `initialize()` 与 `registerTask()` 不展示通知；start/update/complete/fail/cancel 状态变化才可能触发通知。
- DI 接入：`service_locator.dart` 注册 `BackgroundTaskService` 并可注入 `NotificationService`；`app_dependencies.dart` 启动时调用 `initialize()`；`app_providers.dart` 暴露 `backgroundTaskServiceProvider`；`core.dart` 只导出抽象/模型，不导出 impl。
- 当前平台语义：五平台均为 app 内内存状态管理；不是系统级后台执行框架，app 关闭后任务不保证继续运行。
- 明确 out-of-scope 能力：真实下载器、真实 Web 服务、真实备份恢复、真实书籍/书源导入、真实数据库迁移、真实 LegacyDbImporter、系统级后台保活、WorkManager/background_fetch/flutter_background_service、音频/视频/TTS 后台播放、MediaSession、漫画下载、网络请求、JS/规则引擎、阅读器和页面 UI。
- 新增测试：
  - `test/core/platform/background_task_service_test.dart`：进度 percent、register/start/update/complete/fail/cancel/cancelAll、watchTask/watchTasks/events、runTask 成功/失败/取消、NotificationService fake 映射、initialize/register 不展示通知、不请求权限、fake 实现。
  - `test/core/di/background_task_service_di_test.dart`：GetIt DI、Riverpod provider、core barrel export。
- 执行过的命令：
  - `git status --short`
  - `git diff --check`
  - `flutter pub get`
  - `dart format lib test integration_test tool`
  - `flutter analyze`
  - `flutter test`
  - `dart run tool/check_module_boundaries.dart`
  - `git diff --check`
  - 禁用依赖扫描 `rg ... pubspec.yaml pubspec.lock`
- flutter pub get 结果：通过（Got dependencies）。
- flutter analyze 结果：通过（No issues found）。
- flutter test 结果：通过（158/158 passed）。
- module boundary check 结果：通过（module boundaries: OK no violations）。
- git diff --check 结果：通过。
- CRLF 检查结果：本批新增/修改文本由 `dart format`/`apply_patch` 写入；`git diff --check` 通过，未执行全仓库换行重写。
- 未执行检查及原因：
  - 未执行五平台 build（本批要求不执行）。
  - 未执行真实后台保活/系统任务 smoke（本批不接系统级后台框架）。
  - 未执行真实通知中心 smoke（B6/B7 当前以 fake/unit test 覆盖，真实平台 smoke 留 J5/J10）。
- 原项目影响：未修改/删除原 Android 项目根目录文件；本批修改限定在 `legado_app/`、`migration_docs/` 范围内。
- 回滚方式：
  - 删除 `lib/core/platform/services/background_task_service.dart`
  - 删除 `lib/core/platform/impl/background_task/`
  - 删除 `test/core/platform/background_task_service_test.dart`
  - 删除 `test/core/di/background_task_service_di_test.dart`
  - 删除 `docs/background_task_service.md`
  - 还原 DI、core.dart、platform_services.md、migration_progress.md、known_differences.md 至 B6 状态
- 风险：当前仅为内存状态机；真实任务取消传播、进程退出恢复、移动端后台限制、桌面常驻/托盘协同、通知点击路由均需后续 batch 设计和 smoke。

---

## C1 执行记录（done）
- 完成时间：2026-07-09 23:08 +08:00
- 新增依赖：无。`pubspec.yaml` / `pubspec.lock` 未因 C1 新增数据库依赖；复用 A3 已有 `drift`、`sqlite3_flutter_libs`、`path`、`path_provider`、`drift_dev`、`build_runner`。
- 修改/新增文件：
  - `legado_app/lib/data/database/app_database.dart`
  - `legado_app/lib/data/database/app_database.g.dart`（build_runner/drift 生成）
  - `legado_app/lib/data/database/database_connection.dart`
  - `legado_app/lib/data/database/database_constants.dart`
  - `legado_app/lib/data/database/database_migrations.dart`
  - `legado_app/lib/data/database/database_type_converters.dart`
  - `legado_app/lib/data/database/tables/app_metadata.dart`
  - `legado_app/lib/data/database/daos/app_metadata_dao.dart`
  - `legado_app/lib/data/database/migrations/.gitkeep`
  - `legado_app/lib/data/database/converters/.gitkeep`
  - `legado_app/lib/data/data.dart`
  - `legado_app/lib/core/di/service_locator.dart`
  - `legado_app/lib/core/di/app_dependencies.dart`
  - `legado_app/lib/core/di/app_providers.dart`
  - `legado_app/test/data/database/app_database_test.dart`
  - `legado_app/test/data/database/database_connection_test.dart`
  - `legado_app/test/data/database/database_type_converters_test.dart`
  - `legado_app/test/core/di/database_di_test.dart`
  - `legado_app/docs/database.md`
  - `legado_app/docs/platform_services.md`
  - `migration_docs/migration_progress.md`
  - `migration_docs/known_differences.md`
  - `migration_docs/risk_register.md`
- 数据库文件名：`legado_flutter.sqlite`。
- 数据库路径策略：正式库经 `PathService.databaseDir()` 解析到五平台 app support 语义下的 `databases` 目录；测试使用 in-memory database，不依赖真实用户文件或旧 Android 数据库。
- schemaVersion：`DatabaseConstants.currentSchemaVersion = 1`。Flutter 新库从 1 起步；Room v89 是旧 Android 库兼容/LegacyDbImporter 风险，不作为 C1 drift schemaVersion。
- drift tables：仅 `AppMetadata` / `app_metadata` 内部基础表，字段为 `key`、`value`、`updatedAt`。
- drift daos：仅 `AppMetadataDao`，提供 `getByKey`、`watchByKey`、`upsertValue`、`deleteByKey`，用于骨架验证，不是业务 DAO。
- migration strategy：`onCreate` 创建当前 schema；`onUpgrade` 预留占位；`beforeOpen` 启用 `PRAGMA foreign_keys = ON`，新库创建时记录 `schema_version` metadata。
- type converters：`DateTimeMillisecondsConverter`、`StringListConverter`、`JsonMapConverter`、`BoolIntConverter`；均为通用基础 converter，不引入业务模型。
- DI 接入方式：`service_locator.dart` 注册 `DatabaseConnectionFactory` 与 lazy `AppDatabase`；`app_providers.dart` 暴露 `databaseConnectionFactoryProvider` 与 `appDatabaseProvider`；启动阶段不写业务数据、不导入旧库、不创建长任务。
- Barrel export：`data.dart` 导出 `app_database.dart`、`database_connection.dart`、`database_constants.dart`，不导出 generated 文件。
- 新增测试：
  - `test/data/database/app_database_test.dart`
  - `test/data/database/database_connection_test.dart`
  - `test/data/database/database_type_converters_test.dart`
  - `test/core/di/database_di_test.dart`
- build_runner 结果：通过；`dart run build_runner build --delete-conflicting-outputs` 成功生成 `app_database.g.dart`。当前 build_runner 提示 `--delete-conflicting-outputs` 已被移除并忽略，但命令执行成功。
- flutter pub get 结果：通过（Got dependencies）。
- flutter analyze 结果：通过（No issues found）。
- flutter test 结果：通过（169/169 passed；新增数据库测试 11/11 passed）。
- module boundary check 结果：通过（module boundaries: OK no violations）。
- git diff --check 结果：通过。
- CRLF 检查结果：新增/修改 Dart 文件经 `dart format` 处理；`git diff --check` 通过，未执行全仓库换行重写。
- 未执行检查及原因：
  - 未执行五平台 build（交接明确不要执行）。
  - 未执行真实设备/桌面数据库 smoke（C1 以 drift in-memory/路径 fake 单测覆盖；五平台 smoke 留 J5/J10）。
  - 未执行 drift schema export/verifySelfDart（本批按交接执行 build_runner 生成；完整 schema export/Room v89 校验留后续 C 批次）。
- 原项目影响：未修改/删除原 Android 项目任何文件；C1 增量限定在 `legado_app/` 与 `migration_docs/` 允许范围。
- 回滚方式：
  - 删除 `lib/data/database/`
  - 还原 `lib/data/data.dart`
  - 还原 `lib/core/di/service_locator.dart`、`app_dependencies.dart`、`app_providers.dart` 中数据库注册/provider
  - 删除 `test/data/database/`
  - 删除 `test/core/di/database_di_test.dart`
  - 删除 `docs/database.md`
  - 还原 `docs/platform_services.md`、`migration_progress.md`、`known_differences.md`、`risk_register.md` 的 C1 记录
- 风险：Room v89 真实表结构、旧库导入、LegacyDbImporter、业务 DAO/Repository 仍是后续 C batch 的高风险项；C1 仅降低数据库骨架与 DI 接入风险。

---

## C2 执行记录（done）
- 完成时间：2026-07-09 23:29 +08:00
- 修改/新增文件：
  - `legado_app/lib/data/database/app_database.dart`
  - `legado_app/lib/data/database/app_database.g.dart`（build_runner/drift 生成）
  - `legado_app/lib/data/database/database_constants.dart`
  - `legado_app/lib/data/database/database_migrations.dart`
  - `legado_app/lib/data/database/tables/book_sources.dart`
  - `legado_app/lib/data/database/tables/books.dart`
  - `legado_app/lib/data/database/tables/book_groups.dart`
  - `legado_app/lib/data/database/tables/book_group_members.dart`
  - `legado_app/lib/data/database/tables/book_chapters.dart`
  - `legado_app/lib/data/database/tables/book_chapter_contents.dart`
  - `legado_app/lib/data/database/tables/bookmarks.dart`
  - `legado_app/lib/data/database/tables/reading_progress.dart`
  - `legado_app/lib/data/database/tables/search_history.dart`
  - `legado_app/test/data/database/app_database_test.dart`
  - `legado_app/test/data/database/core_tables_schema_test.dart`
  - `legado_app/test/data/database/core_tables_constraints_test.dart`
  - `legado_app/docs/database.md`
  - `legado_app/docs/database_schema.md`
  - `migration_docs/migration_progress.md`
  - `migration_docs/known_differences.md`
  - `migration_docs/risk_register.md`
- schemaVersion：`DatabaseConstants.currentSchemaVersion = 2`。这是 Flutter drift 新库版本，不是 Room v89。
- 新增表清单与用途：
  - `book_sources`：书源配置、搜索/详情/目录/正文规则 JSON。
  - `books`：书架书籍和文本阅读入口。
  - `book_groups`：书架分组。
  - `book_group_members`：书籍与分组多对多关系，承接后续 `Book.group` 位标记映射。
  - `book_chapters`：目录章节元数据。
  - `book_chapter_contents`：Flutter 文本正文缓存 schema，对应原文件缓存能力。
  - `bookmarks`：文本阅读书签。
  - `reading_progress`：未来阅读器写入的进度 schema。
  - `search_history`：找书搜索关键词历史。
- 主键/唯一键/索引：
  - `book_sources`：PK `id`；unique `source_url`；索引 `source_url`/`enabled`/`source_group`。
  - `books`：PK `book_url`；unique `(name, author)`；索引 `origin`/`group_id`/`last_read_time`。
  - `book_groups`：PK `id`；unique `name`；索引 `group_order`。
  - `book_group_members`：PK `(book_url, group_id)`；索引 `book_url`/`group_id`；外键级联到 books/book_groups。
  - `book_chapters`：PK `id`；unique `(book_url, chapter_url)` 和 `(book_url, chapter_index)`；索引 `book_url`/`chapter_url`；外键级联到 books。
  - `book_chapter_contents`：PK `id`；unique `(book_url, chapter_url)`；索引 `(book_url, chapter_index)`；外键级联到 books。
  - `bookmarks`：PK `id`；索引 `book_url`、`(book_url, chapter_index)`；外键级联到 books。
  - `reading_progress`：PK `book_url`；索引 `updated_at`；外键级联到 books。
  - `search_history`：PK `keyword`；索引 `last_search_time`。
- 忽略的 Android 字段：`Book.ReadConfig` 中 TTS/音频相关字段、`BookChapter.imgUrl`、变量中的 `lyric`/`danmaku`、RSS/DictRule/RuleSub/HttpTTS 等非本批核心表；原因是范围 v2 不迁移漫画、音频、视频、TTS/朗读、歌词、弹幕、RSS 阅读、字典和规则订阅。
- out-of-scope 字段：漫画图片、音频/视频资源处理、TTS 引擎与朗读片头片尾、播放模式/速度、歌词、弹幕、完整 MediaSession、RSS/字典专用数据。
- MigrationStrategy 变化：`onCreate` 仍 `createAll()`；`onUpgrade` 增加 C1→C2 创建新增核心表；`beforeOpen` 仍启用 foreign keys 并在新库写入 schema metadata。
- converter：无新增；复用 `DateTimeMillisecondsConverter`、`JsonMapConverter`、`BoolIntConverter`。`StringListConverter` 保留给后续表。
- 新增/更新测试：
  - `core_tables_schema_test.dart`：核心表创建、索引、基础 insert/read、converter round-trip、out-of-scope 字段排除、AppMetadata 可用、MigrationStrategy 可构造。
  - `core_tables_constraints_test.dart`：唯一约束、阅读进度主键、章节索引唯一、外键级联。
  - `app_database_test.dart`：schemaVersion 更新到 2。
- build_runner 结果：通过；`dart run build_runner build` 成功，`app_database.g.dart` 由 drift/build_runner 生成，未手写 generated 文件。
- flutter pub get 结果：通过（Got dependencies），没有新增依赖。
- dart format 结果：通过（0 changed）。
- flutter analyze 结果：通过（No issues found）。
- flutter test 结果：通过（181/181 passed）。过程中先发现 `database_di_test.dart` 仍断言 schemaVersion=1，已随 C2 提升修正为 2 后全量通过。
- module boundary check 结果：通过（module boundaries: OK no violations）。
- git diff --check 结果：通过。
- CRLF 检查结果：本批触碰的 C2 文本文件未发现 CRLF；未执行全仓库换行重写。
- 未执行检查及原因：未执行五平台 build（交接明确不要执行）；未读取旧 Android 数据库；未执行 LegacyDbImporter；未做业务 DAO/Repository/页面/网络/JS/规则引擎/阅读器。
- 原项目影响：未修改/删除原 Android 项目任何文件；Android Room entity 仅只读用于字段确认。
- 回滚方式：还原上述 C2 修改文件，删除新增 C2 table/test/docs 文件，重新运行 `dart run build_runner build` 恢复 generated 文件，并将 `migration_progress.md` 的 C2 状态退回 pending。

---

## C3 执行记录（done，已修正）
- 完成时间：2026-07-09（修正：2026-07-09 移除 out-of-scope 表）
- 修正原因：原始 C3 混入了 9 张超出范围 v2 的表（httpTTS/dictRules/ruleSubs/rss*/servers/keyboardAssists），已移除
- 修改/新增的文件（仅限 legado_app/ 内 + migration_docs/）：
  - 新增 table 定义文件：`txt_toc_rules.dart`、`search_books.dart`、`read_records.dart`（replace_rules/cookies/cache_entries 为预置文件，C3 注册）
  - `lib/data/database/database_constants.dart`：currentSchemaVersion 2→3；新增 6 个表名常量
  - `lib/data/database/app_database.dart`：注册全部 16 张表（+6 C3 tables）
  - `lib/data/database/database_migrations.dart`：新增 `from < 3` 迁移分支，创建 6 张 C3 表
  - `test/data/database/c3_remaining_tables_schema_test.dart`：新增测试（表创建、insert/read、PK 约束、FK 级联、converter round-trip、总表数）
  - `test/core/di/database_di_test.dart`：schemaVersion 断言 2→3
  - `docs/database.md`：重写为 C1-C3 全量文档
  - `docs/database_schema.md`：重写为 C2+C3 全量表映射文档
  - `migration_docs/migration_progress.md`：C3 状态 pending→done
- schemaVersion：3
- 新增表数：6（replace_rules、cookies、cache_entries、txtTocRules、searchBooks、readRecord）
- 总表数：16（C1:1 + C2:9 + C3:6）
- 移除的 out-of-scope 表（9 张）：httpTTS（TTS）、dictRules（字典）、ruleSubs（规则订阅）、rssArticles/rssReadRecords/rssSources/rssStars（RSS）、servers（移至 C11/I13）、keyboardAssists（移至 I10/G9）
- 执行过的命令：
  - `dart run build_runner build`（成功）
  - `flutter analyze`（成功，No issues found!）
  - `flutter test`（通过）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK no violations）
  - `git diff --check`（成功，无输出）
- 未执行检查及原因：未执行五平台 build（C3 不要求）；未读取旧 Android 数据库；未实现 DAO/Repository
- 原项目影响：未修改/删除原 Android 项目任何文件
- 回滚方式：删除 C3 table 文件；还原 database_constants/app_database/database_migrations/database_di_test/docs 至 C2 状态；重新运行 `dart run build_runner build`

---

## D7 执行记录（done）
- 完成时间：2026-07-10
- worktree：`/home/mi/disk/legado_d7_parser`（branch `batch/d7-parser-abstraction`）
- 修改/新增的文件（仅限 legado_app/ 内 + migration_docs/）：
  - 新增 `lib/rule_engine/parser/parser_mode.dart`：ParserMode 枚举（6 值，对应 Kotlin Mode）
  - 新增 `lib/rule_engine/parser/parser.dart`：Parser 抽象类 + ParserException
  - 新增 `lib/rule_engine/parser/rule_prefix.dart`：前缀常量 + startsWithIgnoreCase + isJsonContent
  - 新增 `lib/rule_engine/parser/parser_factory.dart`：ParserFactory.dispatch（前缀分发）+ RuleDispatch + parserFor stub
  - 修改 `lib/rule_engine/rule_engine.dart`：barrel 导出 parser 模块
  - 新增 `test/rule_engine/parser/parser_mode_test.dart`
  - 新增 `test/rule_engine/parser/rule_prefix_test.dart`
  - 新增 `test/rule_engine/parser/parser_factory_test.dart`
  - 修改 `migration_docs/migration_progress.md`：D7 状态 pending→done + 本执行记录
- 实现内容：
  - Parser 抽象接口（getString/getStringList/getElements），对应 Kotlin AnalyzeByJSoup/XPath/JSonPath/Regex 的公共方法
  - ParserMode 枚举（defaultMode/xpath/json/regex/js/webJs），对应 Kotlin `enum class Mode`
  - 前缀分发逻辑（dispatch），对应 AnalyzeRule.kt 第 600-630 行：
    - `@css:`/`@CSS:` → defaultMode（不剥离）
    - `@@` → defaultMode（剥离 2 字符）
    - `@xpath:`/`@XPath:` → xpath（剥离 7 字符）
    - `@json:`/`@Json:` → json（剥离 6 字符）
    - `$.` / `$[` / isJsonContent → json（不剥离）
    - `/` → xpath（不剥离）
    - 其他 → defaultMode（不剥离）
  - parserFor stub：D8-D11 未实现时抛 ParserException，消息指向对应 batch
  - isJsonContent 基础检测（首尾 `{}`/`[]`）
- 明确未实现：
  - JSoupParser（D8）、XPathParser（D9）、JsonPathParser（D10）、RegexParser（D11）的具体解析逻辑
  - AnalyzeRule（F1）的 `{{...}}` eval 块检测和 @get 变量获取
  - JS/WebJs 模式执行（由 ScriptEngine 处理，非 Parser）
  - 真实规则解析主链路
  - 数据库 schema 未修改
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart format lib test integration_test tool`（成功，1 changed）
  - `flutter analyze`（成功，No issues found!）
  - `flutter test`（成功，291/291 passed；新增 38 个 D7 测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK no violations）
  - `git diff --check`（成功，无输出）
- 未执行检查及原因：未执行 build_runner（D7 无 drift/freezed codegen）；未执行五平台 build（D7 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 AnalyzeRule.kt）
- 新增依赖：无
- 回滚方式：删除 lib/rule_engine/parser/ 下 4 个新文件；还原 rule_engine.dart barrel；删除 test/rule_engine/parser/ 下 3 个测试文件；还原 migration_progress.md D7 行
- 风险：低（纯抽象 + 分发逻辑，无副作用）；合并冲突风险低（仅新增文件 + 修改 barrel export + progress.md 一行）

## D2 执行记录（done）
- 完成时间：2026-07-10
- 分支：batch/d2-interceptors
- 基于 D1 dio 骨架，实现 dio 拦截器链（Decompress/Exception/Log/Retry/Header）。
- 对齐 Android 源：`help/http/DecompressInterceptor.kt`、`OkHttpExceptionInterceptor.kt`、`OkhttpUncaughtExceptionHandler.kt`、`HttpHelper.kt`（UA/Header 拦截器部分）。
- 新增文件：
  - `legado_app/lib/network/network_constants.dart`（共享常量，消除循环导入）
  - `legado_app/lib/network/interceptors/decompress_interceptor.dart`（透明 gzip/deflate）
  - `legado_app/lib/network/interceptors/exception_interceptor.dart`（异常规范化）
  - `legado_app/lib/network/interceptors/header_interceptor.dart`（默认 UA/Keep-Alive/Cache-Control）
  - `legado_app/lib/network/interceptors/log_interceptor.dart`（全链路日志，可注入 logger）
  - `legado_app/lib/network/interceptors/retry_interceptor.dart`（从 dio_client.dart 迁移）
  - `legado_app/lib/network/interceptors/interceptors.dart`（barrel export）
  - `legado_app/test/network/interceptors/decompress_interceptor_test.dart`
  - `legado_app/test/network/interceptors/exception_interceptor_test.dart`
  - `legado_app/test/network/interceptors/header_interceptor_test.dart`
  - `legado_app/test/network/interceptors/log_interceptor_test.dart`
  - `legado_app/test/network/interceptors/retry_interceptor_test.dart`（含 mock adapter 重试验证）
- 修改文件：
  - `legado_app/lib/network/dio_client.dart`（组装完整拦截器链，移除内联 RetryInterceptor）
  - `legado_app/lib/network/network.dart`（barrel 导出 interceptors + constants）
  - `legado_app/test/network/dio_client_test.dart`（新增拦截器链顺序验证）
- 拦截器链顺序：NetworkLogInterceptor → ExceptionInterceptor → RetryInterceptor → HeaderInterceptor → DecompressInterceptor
- 明确未实现：cookie 持久化（D3）、proxy/TLS/cleartext/ATS（D4）、AnalyzeUrl（D6）、真实书源搜索/正文抓取/规则解析/JS/WebView
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart format lib test integration_test tool`（成功）
  - `flutter analyze`（成功，No issues found!）
  - `flutter test`（277/277 通过）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
  - `git diff --check`（成功）
- 未执行检查及原因：未执行 build_runner（D2 不涉及 drift/codegen）；未执行五平台 build（D2 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考）
- 回滚方式：删除 interceptors/ 目录与 network_constants.dart；还原 dio_client.dart/network.dart/dio_client_test.dart 至 D1 状态

## C4 执行记录（done）
- 完成时间：2026-07-10
- 修改/新增的文件（仅限 legado_app/ 内 + migration_docs/）：
  - 新增 DAO 文件（15）：`lib/data/database/daos/book_dao.dart`、`book_source_dao.dart`、`book_group_dao.dart`、`book_group_member_dao.dart`、`book_chapter_dao.dart`、`book_chapter_content_dao.dart`、`bookmark_dao.dart`、`cache_dao.dart`、`cookie_dao.dart`、`replace_rule_dao.dart`、`txt_toc_rule_dao.dart`、`search_book_dao.dart`、`search_keyword_dao.dart`、`read_record_dao.dart`、`reading_progress_dao.dart`
  - `lib/data/database/app_database.dart`：注册 15 个 DAO（part + @DriftDatabase.daos）
  - `lib/data/database/app_database.g.dart`：build_runner 重新生成
  - `test/data/database/c4_dao_batch1_test.dart`：新增测试（14 个 group，覆盖全部 15 个 DAO 的 CRUD/watch/scope/约束）
  - `docs/database.md`：更新为 C1-C4 文档（16 张表 + 16 个 DAO）
  - `docs/database_schema.md`：补充 DAO 信息
  - `migration_docs/migration_progress.md`：C4 状态 pending→done
  - `migration_docs/known_differences.md`：补充 C4 DAO 与原 Android 差异
  - `migration_docs/risk_register.md`：更新 C4 相关风险
- 实现的 DAO（15）：
  - C2 核心表 DAO（9）：BookDao、BookSourceDao、BookGroupDao、BookGroupMemberDao、BookChapterDao、BookChapterContentDao、BookmarkDao、ReadingProgressDao、SearchKeywordDao（对应 searchHistory 表）
  - C3 剩余表 DAO（6）：ReplaceRuleDao、CookieDao、CacheDao、TxtTocRuleDao、SearchBookDao、ReadRecordDao
- DAO 方法覆盖：insert/upsert、getById/getByUrl/getByName、update、delete、listAll/listByScope、count、watch*、clearAll、分组关系查询、级联删除等核心方法
- 关键实现决策：
  - UNIQUE 约束非主键场景使用 `InsertMode.insertOrReplace`（如 books.UNIQUE(name,author)、book_chapter_contents.UNIQUE(book_url,chapter_url)）
  - drift 生成的数据类名 `Cookies` 表对应 `Cooky`（drift 复数转单数规则），代码与测试均按此命名
  - `BoolIntConverter` 列在 where 条件中使用 int 字面量（0/1），非 bool
  - DAO `delete` 方法重命名为 `deleteByKey`/`deleteByUrl`/`deleteById` 等，避免与 `DatabaseAccessor.delete` 冲突
  - 查询条件使用 `&`/`|` 操作符，不使用 `.and()`/`.or()`
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart run build_runner build`（成功，53 outputs）
  - `dart format lib test integration_test tool`（0 changed）
  - `flutter analyze`（成功，No issues found!）
  - `flutter test`（成功，282/282 passed；C4 新增 29 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK no violations）
  - `git diff --check`（成功，无输出）
- 未实现内容：Repository、UI、LegacyDbImporter、Room v89 迁移、旧 Android 数据库读取、out-of-scope 表 DAO（httpTTS/dictRules/ruleSubs/rss*/servers/keyboardAssists）
- 原项目影响：未修改/删除原 Android 项目任何文件
- 回滚方式：删除 15 个 DAO 文件；还原 app_database.dart 至 C3 状态；删除 c4_dao_batch1_test.dart；还原 docs/migration_docs 至 C3 状态；重新运行 `dart run build_runner build`
- 风险：C4 与 C6（TypeConverter）若并行，C6 修改 `database_type_converters.dart` 可能与 C4 的 generated 文件产生冲突，合并时需重新运行 build_runner

## C5 执行记录（done）
- 完成时间：2026-07-10
- worktree：`/home/mi/disk/legado_c5_dao2`（branch `batch/c5-dao2`）
- 范围调整说明：原 migration_plan.md C5 指定的表（BookChapterReview/BookSourcePart/DictRule/HttpTTS/Rss*/RuleSub/Server/KeyboardAssists）中大部分属于 out-of-scope（TTS/RSS/字典/规则订阅中心），C3 已移除 9 张 out-of-scope 表。根据 MVP 范围（找书→管理书→文本阅读）和用户提示词"只做 DAO 高级查询、分页、聚合、批量操作等计划内能力"，C5 实际工作为 C4 已有 15 个 DAO 添加高级查询能力。
- 修改文件：
  - `lib/data/database/daos/book_dao.dart`：新增 page/findByName/getBookByFileName/webBooks/hasUpdateBooks/lastReadBook/getByTypeOnLine/getAllUseBookSource(join)/replaceBook(事务)/hasFile；@DriftAccessor 添加 BookSources 表
  - `lib/data/database/daos/book_source_dao.dart`：新增 page/hasDuplicateOrder/allGroups/allEnabledGroups/allLogin/getEnabledByType/getBookSourceAddBook/enableList/enableExploreList/upOrderList/upGroupList/allEnabledExplore/allNoGroup
  - `lib/data/database/daos/search_book_dao.dart`：新增 changeSourceByGroup(join)/changeSourceSearch(join)/getEnableHasCover(join)
  - `lib/data/database/daos/read_record_dao.dart`：新增 ReadRecordShow 类、allShow(GROUP BY + SUM + MAX)/search(聚合+过滤)
  - `lib/data/database/daos/cookie_dao.dart`：新增 getOkHttpCookies/deleteOkHttp
  - `lib/data/database/daos/cache_dao.dart`：新增 deleteSourceVariables(多前缀模式批量删除)
  - `lib/data/database/daos/book_group_dao.dart`：新增 canAddGroup/getUnusedId
  - `lib/data/database/daos/replace_rule_dao.dart`：新增 findByIds/summary(COUNT-SUM)/noGroup
  - `lib/data/database/app_database.g.dart`：build_runner 重新生成
  - `test/data/database/c5_dao_batch2_test.dart`：新增测试（31 个测试，覆盖全部新增方法）
  - `docs/database.md`：更新为 C1-C5 文档
  - `docs/database_schema.md`：更新 C5 描述
  - `migration_docs/migration_progress.md`：C5 状态 pending→done
  - `migration_docs/known_differences.md`：补充 C5 差异
  - `migration_docs/risk_register.md`：更新 C5 风险
- 实现内容：
  - 分页查询：BookDao.page / BookSourceDao.page（limit + offset）
  - 聚合查询：ReadRecordDao.allShow（GROUP BY bookName + SUM(readTime) + MAX(lastRead)）/ ReadRecordDao.search / ReplaceRuleDao.summary（COUNT - SUM(enabled)）
  - Join 查询：BookDao.getAllUseBookSource（books → book_sources）/ SearchBookDao.changeSourceByGroup/changeSourceSearch/getEnableHasCover（searchBooks → book_sources，originOrder 被 customOrder 覆盖）
  - 批量操作：BookSourceDao.enableList/enableExploreList（whereIn + update）/ upOrderList/upGroupList（batch.update）
  - 事务操作：BookDao.replaceBook（transaction: delete + insert）
  - 类型过滤：BookDao.getByTypeOnLine/lastReadBook / BookSourceDao.getEnabledByType（使用 BookSourceType.intValue）
  - 分组去重拆分：BookSourceDao.allGroups/allEnabledGroups（_dedupAndSortGroups 辅助函数，简化中文排序）
  - 批量清理：CacheDao.deleteSourceVariables（5 种 key 前缀模式）/ CookieDao.deleteOkHttp
  - 辅助查询：BookGroupDao.canAddGroup/getUnusedId / ReplaceRuleDao.findByIds/noGroup
- 明确未实现：
  - Repository 层
  - BookSourcePart 视图/拆表（Android 用视图，Flutter 直接查 BookSources 表返回完整行）
  - BookGroup 的位标记分组分发（flowByGroup root/all/local/audio/video 等虚分组，Flutter 用 book_group_members 表）
  - Android `collate localized` 中文排序（Flutter 用默认 String.compareTo）
  - Room v89 迁移（C7）、schema diff（C8）、LegacyDbImporter（C9）
  - out-of-scope 表 DAO（HttpTTS/DictRule/Rss*/RuleSub/Server/KeyboardAssists）
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart run build_runner build`（成功，42 outputs）
  - `dart format lib test integration_test tool`（8 changed）
  - `flutter analyze`（成功，No issues found!）
  - `flutter test`（成功，421/421 passed；C5 新增 31 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK no violations）
  - `git diff --check`（成功，无输出）
- 未执行检查及原因：未执行五平台 build（C5 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 BookDao.kt/BookSourceDao.kt 等）
- 新增依赖：无
- 回滚方式：还原 8 个 DAO 文件至 C4 状态；删除 c5_dao_batch2_test.dart；还原 docs/migration_docs 至 C4 状态；重新运行 `dart run build_runner build`
- 风险：低（仅新增 DAO 方法，不修改 schema；与 C6 无冲突，C6 已合并入 dev-0.1.0）

## D4 执行记录（done）
- 完成时间：2026-07-10
- worktree：`/home/mi/disk/legado_d4_platform_network`（branch `batch/d4-platform-network`）
- 修改/新增的文件（仅限 legado_app/ 内 + migration_docs/）：
  - 新增 `lib/network/proxy_config.dart`：ProxyConfig 模型 + ProxyType 枚举 + tryParse（对齐 Android `HttpHelper.getProxyClient` 正则）
  - 新增 `lib/network/tls_config.dart`：TlsConfig 模型 + TlsVerifyMode 枚举（对齐 Android `SSLHelper`）
  - 新增 `lib/core/platform/services/platform_network_config.dart`：PlatformNetworkConfig 抽象（systemProxy / resolvedSystemProxy / allowCleartext / requiresAtsException / tlsConfig）
  - 新增 `lib/core/platform/impl/platform_network/platform_network_config_impl.dart`：真实实现（桌面读 HTTP_PROXY/HTTPS_PROXY/ALL_PROXY 环境变量，移动端 null）
  - 新增 `lib/core/platform/impl/platform_network/fake_platform_network_config.dart`：测试 fake
  - 修改 `lib/network/dio_client.dart`：createDio 新增 proxyConfig / tlsConfig 参数；通过 IOHttpClientAdapter 注入 badCertificateCallback（信任所有证书）+ findProxy（代理）
  - 修改 `lib/network/network.dart`：barrel 导出 proxy_config + tls_config
  - 修改 `lib/core/di/service_locator.dart`：注册 PlatformNetworkConfig；Dio 注册时注入 resolvedSystemProxy + tlsConfig
  - 修改 `lib/core/di/app_providers.dart`：新增 platformNetworkConfigProvider
  - 修改 `android/app/src/main/AndroidManifest.xml`：新增 INTERNET 权限 + networkSecurityConfig + usesCleartextTraffic
  - 新增 `android/app/src/main/res/xml/network_security_config.xml`：对齐原 Android（cleartextTrafficPermitted=true + 信任 user/system 证书）
  - 修改 `ios/Runner/Info.plist`：新增 NSAppTransportSecurity（NSAllowsArbitraryLoads + NSAllowsArbitraryLoadsInWebContent）
  - 新增 `test/network/proxy_config_test.dart`：ProxyConfig 解析/属性/相等性测试
  - 新增 `test/network/tls_config_test.dart`：TlsConfig 默认/严格/自定义/相等性测试
  - 新增 `test/core/platform/platform_network_config_test.dart`：FakePlatformNetworkConfig + 抽象契约测试
  - 修改 `test/network/dio_client_test.dart`：新增 D4 proxy/TLS 配置测试组
  - 修改 `migration_docs/migration_progress.md`：D4 状态 pending→done + 本执行记录
  - 修改 `migration_docs/known_differences.md`：D17/D18 状态更新
  - 修改 `migration_docs/risk_register.md`：R2 Cronet 更新
  - 修改 `legado_app/docs/platform_services.md`：D4 补充节
- 实现内容：
  - ProxyConfig 模型：解析 `(http|socks4|socks5)://(host):(port)(@user@pass)?`（对齐 Android 正则 `\d{2,5}` 端口约束）
  - TlsConfig 模型：trustAll / systemDefault 两种校验策略 + allowCleartext + allowArbitraryLoads
  - PlatformNetworkConfig 抽象：统一 proxy/TLS/cleartext/ATS 配置入口
  - dio_client 扩展：IOHttpClientAdapter 注入 badCertificateCallback（信任所有证书，对齐 SSLHelper.unsafeTrustManager）+ findProxy（PAC 格式）
  - 桌面代理环境变量读取：HTTPS_PROXY > HTTP_PROXY > ALL_PROXY 优先级（D18）
  - Android 原生配置：network_security_config.xml + INTERNET 权限 + usesCleartextTraffic
  - iOS 原生配置：NSAppTransportSecurity NSAllowsArbitraryLoads
  - DI 集成：PlatformNetworkConfig 注册为 singleton，Dio lazy 注册时自动注入系统代理 + TLS 配置
- 明确未实现：
  - 真实书源搜索、规则解析、JS 执行、WebView
  - cookie 持久化（D3）
  - AnalyzeUrl（D6）
  - Cronet（桌面不支持，D01 已记录；Android 可选保留，待 F 阶段实测）
  - 数据库 schema 未修改
  - 五平台真实网络请求 smoke test（留 J5）
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart format lib test integration_test tool`（成功，9 changed）
  - `flutter analyze`（成功，No issues found!）
  - `flutter test`（成功，446/446 passed；D4 新增 56 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK no violations）
  - `git diff --check`（成功，无输出）
- 未执行检查及原因：未执行 build_runner（D4 无 drift/codegen）；未执行五平台 build（D4 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 HttpHelper.kt / SSLHelper.kt / network_security_config.xml）
- 新增依赖：无
- 回滚方式：删除 proxy_config.dart / tls_config.dart / platform_network_config 抽象与 impl；还原 dio_client.dart / network.dart / service_locator.dart / app_providers.dart；删除 Android network_security_config.xml + 还原 AndroidManifest；还原 Info.plist；删除 3 个测试文件；还原 migration_docs
- 风险：低（纯配置抽象 + 原生配置文件，无运行时副作用）；合并冲突风险低（新增文件为主 + dio_client.dart / service_locator.dart 局部修改）

## D3 执行记录（done）
- 完成时间：2026-07-10
- worktree：`/home/mi/disk/legado_d3_cookie`（branch `batch/d3-cookie`）
- 基于 D1/D2 网络骨架和 C4 CookieDao，实现 cookie 持久化基础能力，对齐 Android `CookieManager` + `CookieStore`。
- 对齐 Android 源：`help/http/CookieManager.kt`、`CookieStore.kt`、`data/dao/CookieDao.kt`、`utils/NetworkUtils.kt`（getSubDomain/getBaseUrl）。
- 新增文件：
  - `legado_app/lib/network/cookie/domain_utils.dart`：getSubDomain / getBaseUrl / isIPAddress（eTLD+1 启发式近似，见 known_differences D57）
  - `legado_app/lib/network/cookie/cookie_store.dart`：CookieStore（持久 via CookieDao + 会话内存 + cookieToMap/mapToCookie/mergeCookies + getCookie/setCookie/replaceCookie/removeCookie/removeCookieKey/getKey/clear + 4096 trim）
  - `legado_app/lib/network/cookie/cookie_interceptor.dart`：CookieInterceptor（dio Interceptor，请求注入 Cookie 头、响应解析 Set-Cookie 区分持久/会话）
  - `legado_app/lib/network/cookie/cookie.dart`：barrel export
  - `legado_app/test/network/cookie/domain_utils_test.dart`：9 个测试
  - `legado_app/test/network/cookie/cookie_store_test.dart`：22 个测试
  - `legado_app/test/network/cookie/cookie_interceptor_test.dart`：12 个测试
- 修改文件：
  - `legado_app/lib/network/dio_client.dart`：createDio 新增可选 `cookieStore` 参数，非空时追加 CookieInterceptor 到拦截器链末尾
  - `legado_app/lib/network/network.dart`：barrel 导出 cookie 模块
  - `legado_app/lib/core/di/service_locator.dart`：注册 CookieStore（lazy singleton，依赖 AppDatabase.cookieDao），Dio 创建时注入 CookieStore
  - `legado_app/lib/core/di/app_providers.dart`：新增 cookieStoreProvider
- 存储模型对齐 Android：按二级域名（eTLD+1）存合并 cookie 字符串（`name=value; name2=value2`），非按单 Cookie 拆行；持久 cookie 写入 drift `cookies` 表，会话 cookie 仅存内存（重启失效）。
- 拦截器链顺序：Log → Exception → Retry → Header → Decompress → Cookie（仅当 cookieStore 非空）。Cookie 在末尾：请求阶段最后注入 Cookie 头，响应阶段最先捕获 Set-Cookie。
- 持久/会话判定：Set-Cookie 含 `Expires`/`Max-Age` 视为持久，否则为会话（对齐 Android `Cookie.persistent`）。
- 明确未实现：WebView 登录、真实书源搜索、规则解析、JS 执行、proxy/TLS/cleartext（D4）、AnalyzeUrl（D6）、cookie 跨域共享给 WebView（H5）、OkHttp `Cookie.parseAll` 完整属性解析（仅取 name/value + 持久标记）。

## D6 执行记录（done）
- 完成时间：2026-07-10
- worktree：`/home/mi/disk/legado_d6_analyze_url`（branch `batch/d6-analyze-url`）
- 修改/新增的文件（仅限 legado_app/ 内 + migration_docs/）：
  - 新增 `lib/rule_engine/request_method.dart`：RequestMethod 枚举（GET/POST/HEAD）+ fromString
  - 新增 `lib/rule_engine/url_utils.dart`：URL 工具函数（getAbsoluteURL/getBaseUrl/getSubDomain/encodedQuery/encodedForm/encodeQuery/encodeForm/isJson/isXml 等）
  - 新增 `lib/rule_engine/concurrent_rate_limiter.dart`：ConcurrentRateLimiter + ConcurrentRecord + ConcurrentException + parseRate/updateConcurrentRate/withLimit
  - 新增 `lib/rule_engine/analyze_url.dart`：AnalyzeUrl 主类 + UrlOption 数据类 + AnalyzeUrlResult 解析结果
  - 修改 `lib/rule_engine/rule_engine.dart`：barrel 导出 analyze_url/concurrent_rate_limiter/request_method/url_utils
  - 新增 `test/rule_engine/url_utils_test.dart`：URL 工具函数单测
  - 新增 `test/rule_engine/concurrent_rate_limiter_test.dart`：并发限流器单测
  - 新增 `test/rule_engine/analyze_url_test.dart`：AnalyzeUrl 解析单测
  - 修改 `migration_docs/migration_progress.md`：D6 状态 pending→done + 本执行记录
  - 修改 `migration_docs/known_differences.md`：补充 D60-D63 差异条目
  - 修改 `migration_docs/risk_register.md`：更新 D6 相关风险
- 实现内容：
  - AnalyzeUrl 解析书源 URL 规则字符串，提取：URL、method（GET/POST/HEAD）、headerMap、body（form/json/raw）、charset、retry、useWebView/webJs/webViewDelayTime、dnsIp、type、serverID、bodyJs 等字段
  - URL 规则格式：`url,{"option":"value",...}`（JSON 选项）
  - page 占位符 `<1,2,3>` 替换（page 为 null 时不替换，对齐 Kotlin `page?.let`）
  - form/query 参数编码（对齐 NetworkUtils.encodedQuery/encodedForm + notNeedEncodingQuery/notNeedEncodingForm 字符集）
  - 绝对/相对 URL 拼接（Uri.resolve）
  - baseUrl 更新为解析后 URL 的 base
  - domain 提取（简化：去 www. 前缀，不使用 PublicSuffixDatabase）
  - proxy 字段从 headerMap 移除（仅解析不应用）
  - ConcurrentRateLimiter：书源并发率限制（格式 "N" 或 "N/M"），全局记录表，withLimit 异步等待
- 明确未实现（JS stub）：
  - `<js></js>` / `@js:` 块执行（仅识别不执行，保留原字符串）
  - `{{js}}` 内嵌块执行（仅识别不执行）
  - `UrlOption.js` 字段执行（仅解析不执行）
  - `UrlOption.bodyJs` 字段执行（仅解析不执行）
  - 真实网络请求（仅构造请求参数，不发送）
  - cookie 持久化（D3）、proxy/TLS/cleartext/ATS（D4）
  - WebView（仅解析 useWebView 标记）
  - 真实书源搜索/正文抓取/规则解析主链路（F1）
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart format lib test integration_test tool`（成功）
  - `flutter analyze`（成功，No issues found!）
  - `flutter test`（成功，491/491 passed；D6 新增 101 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK no violations）
  - `git diff --check`（成功，无输出）
- 未执行检查及原因：未执行 build_runner（D6 无 drift/freezed codegen）；未执行五平台 build（D6 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 AnalyzeUrl.kt / CustomUrl.kt / NetworkUtils.kt / ConcurrentRateLimiter.kt / RequestMethod.kt）
- 新增依赖：无
- 回滚方式：删除 4 个新源文件（request_method/url_utils/concurrent_rate_limiter/analyze_url）+ 3 个测试文件；还原 rule_engine.dart barrel；还原 migration_docs 3 个文档
- 风险：原 D6 批次仅完成同步纯解析；E5 review 已通过 `parseAsync` + 真实 QuickJS evaluator 补齐网络链路的 JS 执行

## D8 执行记录（done）
- 完成时间：2026-07-10
- worktree：`/home/mi/disk/legado_d8_jsoup_parser`（branch `batch/d8-jsoup-parser`）
- 修改/新增的文件（仅限 legado_app/ 内 + migration_docs/）：
  - 新增 `lib/rule_engine/parser/jsoup_parser.dart`：JSoupParser 实现（CSS 选择器 + 旧式规则 + 索引过滤 + 结果提取 + 规则组合）
  - 修改 `lib/rule_engine/parser/parser_factory.dart`：defaultMode stub → 返回 JSoupParser 实例
  - 修改 `lib/rule_engine/rule_engine.dart`：barrel 导出 jsoup_parser
  - 新增 `test/rule_engine/parser/jsoup_parser_test.dart`：48 个测试
  - 修改 `test/rule_engine/parser/parser_factory_test.dart`：defaultMode 测试从期望抛异常改为期望返回 JSoupParser
  - 修改 `pubspec.yaml`：新增 `html: ^0.15.5` 依赖
  - 修改 `migration_docs/migration_progress.md`：D8 状态 pending→done + 本执行记录
  - 修改 `migration_docs/known_differences.md`：补充 [D64] D8 规则拆分简化
- 实现内容：
  - CSS 选择器模式（`@css:` 前缀）：`querySelectorAll` + 结果提取（text/ownText/html/all/textNodes/@attr）
  - 旧式规则模式（`@` 分隔多层）：`tag.` / `class.` / `id.` / `text.` / `children.` 前缀 + CSS selector fallback
  - 索引过滤：旧式 `.N` / `.-N` / `.0:2`（独立索引）/ `!N` / `[N]` / `[N:M]`（闭区间）/ `[N:M:S]`（步长）/ `[!N,M]`（排除）/ `[-1:0]`（反转）
  - 规则组合：`&&`（合并）/ `||`（首个非空）/ `%%`（并行交错）
  - ParserFactory.parserFor(defaultMode) 返回 JSoupParser 实例
- 对齐 Android 源：`AnalyzeByJSoup.kt`（SourceRule / getStringList / getElements / getResultLast / ElementsSingle）
- 明确未实现：
  - XPathParser（D9）、JsonPathParser（D10）、RegexParser（D11）
  - AnalyzeRule（F1）的 `{{...}}` eval 块、`@get` 变量、`put/get` 规则变量
  - JS/WebJs 模式执行（由 ScriptEngine 处理）
  - 真实规则解析主链路
  - 规则拆分中的引号/括号平衡处理（F1 迁移 RuleAnalyzer 后替换，见 [D64]）
  - 数据库 schema 未修改
- 执行过的命令：
  - `flutter pub get`（成功，Changed 2 dependencies: html + csslib）
  - `dart format lib test integration_test tool`（0 changed）
  - `flutter analyze`（成功，No issues found!）
  - `flutter test`（成功，438/438 passed；D8 新增 48 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK no violations）
  - `git diff --check`（成功，无输出）
- 未执行检查及原因：未执行 build_runner（D8 无 drift/freezed codegen）；未执行五平台 build（D8 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 AnalyzeByJSoup.kt / RuleAnalyzer.kt）
- 新增依赖：`html: ^0.15.5`（纯 Dart，五平台一致；CSS selector + HTML 解析）
- 回滚方式：删除 jsoup_parser.dart；还原 parser_factory.dart stub；还原 rule_engine.dart barrel；删除 jsoup_parser_test.dart；还原 parser_factory_test.dart；移除 pubspec.yaml html 依赖；还原 migration_docs
- 风险：中（[D20] html package CSS selector 方言与 JSoup 差异；[D64] 规则拆分简化）；合并冲突风险低（仅新增文件 + 修改 barrel export + parser_factory stub → 实现 + progress.md）

## D9 执行记录（done）
- 完成时间：2026-07-10
- worktree：`/home/mi/disk/legado_d9_xpath_parser`（branch `batch/d9-xpath-parser`）
- 对齐 Android 源：`model/analyzeRule/AnalyzeByXPath.kt`、`RuleAnalyzer.kt`（splitRule 语义）
- 新增文件：
  - `lib/rule_engine/parser/xpath_parser.dart`：XPathParser 实现 + RuleSplit + _splitRule
  - `test/rule_engine/parser/xpath_parser_test.dart`：43 个测试
- 修改文件：
  - `lib/rule_engine/parser/parser_factory.dart`：parserFor xpath 分支返回 XPathParser（替换 stub）
  - `lib/rule_engine/rule_engine.dart`：barrel 导出 xpath_parser
  - `test/rule_engine/parser/parser_factory_test.dart`：xpath stub 测试改为返回 XPathParser
  - `pubspec.yaml` / `pubspec.lock`：新增 html ^0.15.5、xpath_selector ^3.0.2、xpath_selector_html_parser ^3.0.1
  - `migration_docs/migration_progress.md`：D9 状态 pending→done + 本执行记录
  - `migration_docs/known_differences.md`：补充 D9 方言差异
  - `migration_docs/risk_register.md`：更新 R12 状态
- 实现内容：
  - XPathParser 实现 Parser 接口（getString/getStringList/getElements）
  - 内容归一化：String(HTML) / html.Document / html.Element / html.Node / HtmlXPath / XPathNode 均可构造
  - HTML 预处理：`</td>` 补 `<tr>`、`</tr>`/`</tbody>` 补 `<table>`（对齐 strToJXDocument）
  - 规则分割：&&（拼接）/ ||（取首个非空）/ %%（交错合并），尊重引号与平衡括号（对齐 RuleAnalyzer.splitRule）
  - 属性查询（/@attr）与元素/文本查询自动区分
  - 查询失败返回空结果（对齐 Android 无匹配行为，不兼容方言见 D20）
  - parserFor 工厂集成：dispatch + parserFor 联动
- 新增依赖：html ^0.15.5、xpath_selector ^3.0.2、xpath_selector_html_parser ^3.0.1（均纯 Dart、六平台、BSD-3-Clause、50/50 静态分析）
- 明确未实现：
  - JSoupParser（D8）、JsonPathParser（D10）、RegexParser（D11）
  - AnalyzeRule（F1）主链路、`{{...}}` eval 块、@get 变量获取
  - JS/WebJs 模式执行（ScriptEngine）
  - XML parser 独立模式（Dart html 包无 xmlParser，差异见 D20）
  - xpath_selector 不支持的方言（如 `[@attr]` 存在性谓词、`[@attr!=""]`）→ 当前返回空结果，待 JS 兜底
- 执行过的命令：
  - `flutter pub get`（成功，+6 dependencies）
  - `dart format lib test integration_test tool`（成功，2 changed）
  - `flutter analyze`（成功，No issues found!）
  - `flutter test`（成功，433/433 passed；新增 43 个 D9 测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
  - `git diff --check`（成功）
- 未执行检查及原因：未执行 build_runner（D9 无 drift/codegen）；未执行五平台 build（D9 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 AnalyzeByXPath.kt / RuleAnalyzer.kt）
- 回滚方式：删除 xpath_parser.dart + xpath_parser_test.dart；还原 parser_factory.dart/rule_engine.dart/parser_factory_test.dart；从 pubspec.yaml 移除 3 个依赖并 pub get；还原 migration_docs
- 风险：中（D20 方言差异，部分 XPath 谓词语法不兼容，待 JS 兜底验证）

## D10 执行记录（done）
- 完成时间：2026-07-10
- worktree：`/home/mi/disk/legado_d10_jsonpath_parser`（branch `batch/d10-jsonpath-parser`）
- 修改/新增的文件（仅限 legado_app/ 内 + migration_docs/）：
  - 新增 `lib/rule_engine/parser/jsonpath_parser.dart`：JsonPathParser 实现（基于 D7 Parser 抽象）
  - 修改 `lib/rule_engine/parser/parser_factory.dart`：parserFor json 模式从 stub 改为返回 JsonPathParser
  - 修改 `lib/rule_engine/rule_engine.dart`：barrel 导出 jsonpath_parser
  - 新增 `test/rule_engine/parser/jsonpath_parser_test.dart`：53 个测试
  - 修改 `test/rule_engine/parser/parser_factory_test.dart`：D10 stub 测试改为返回 JsonPathParser 验证
  - 修改 `legado_app/pubspec.yaml`：新增 `json_path: ^0.7.4` 依赖
  - 修改 `migration_docs/migration_progress.md`：D10 状态 pending→done + 本执行记录
- 实现内容：
  - JsonPath 标准路径（$.xxx、$..xxx、$[n]、$[*]）
  - 过滤器表达式（[?(@.price < 10)]、[?(@.x && @.y)]）
  - 规则组合操作符：`&&`（拼接）、`||`（取首）、`%%`（交错/zip）
  - `{$.rule}` 内嵌规则替换（code-balanced 匹配，尊重 `[]` 嵌套和引号）
  - 平衡分割器（不分割 `[]`/`()`/引号内的操作符）
  - 接受 JSON 字符串或已解析对象
  - 对应原 Android AnalyzeByJSonPath.kt 的 getString/getStringList/getList
- 明确未实现：
  - JSoupParser（D8）、XPathParser（D9）、RegexParser（D11）
  - AnalyzeRule（F1）的 `{{...}}` eval 块和 @get 变量
  - JS/WebJs 模式执行（由 ScriptEngine 处理）
  - 真实规则解析主链路
  - 数据库 schema 未修改
- 新增依赖：`json_path: ^0.7.4`（纯 Dart，五平台支持，RFC 9535 JSONPath）
- 执行过的命令：
  - `flutter pub get`（成功，Changed 7 dependencies）
  - `dart format lib test integration_test tool`（成功）
  - `flutter analyze`（成功，No issues found!）
  - `flutter test`（成功，443/443 passed；新增 53 个 D10 测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
  - `git diff --check`（成功，无输出）
- 未执行检查及原因：未执行 build_runner（D10 无 drift/freezed codegen）；未执行五平台 build（D10 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 AnalyzeByJSonPath.kt、RuleAnalyzer.kt）
- 回滚方式：删除 jsonpath_parser.dart；还原 parser_factory.dart/rule_engine.dart/parser_factory_test.dart；移除 pubspec.yaml 中 json_path 依赖；删除 jsonpath_parser_test.dart；还原 migration_progress.md D10 行
- 风险：低（纯解析，无副作用）；合并冲突风险低（仅新增文件 + 修改 parserFactory 一行 + barrel export + progress.md）

## D11 执行记录（done）
- 完成时间：2026-07-10
- worktree：`/home/mi/disk/legado_d11_regex_parser`（branch `batch/d11-regex-parser`）
- 对齐 Android 源：`model/analyzeRule/AnalyzeByRegex.kt`、`AnalyzeRule.kt`（`rule.splitNotBlank("&&")` 调用点）。
- 新增文件：
  - `legado_app/lib/rule_engine/parser/regex_parser.dart`：RegexParser 实现 Parser 抽象
  - `legado_app/test/rule_engine/parser/regex_parser_test.dart`：29 个测试（getString/getStringList/getElements + 链式 && + 错误处理 + Parser 接口）
- 修改文件：
  - `legado_app/lib/rule_engine/parser/parser_factory.dart`：parserFor 的 regex 分支由 stub 改为返回 RegexParser
  - `legado_app/lib/rule_engine/rule_engine.dart`：barrel 导出 regex_parser
  - `legado_app/test/rule_engine/parser/parser_factory_test.dart`：regex stub 测试改为期望返回 RegexParser
  - `migration_docs/migration_progress.md`：D11 状态 pending→done + 本执行记录
- 实现内容：
  - 基于 Dart `RegExp` 对齐 Java `java.util.regex.Pattern`
  - 三方法语义：
    - getString：末尾正则首个匹配；有捕获组返回组 1，否则返回组 0（整段匹配）
    - getStringList：末尾正则所有匹配；有捕获组返回每条组 1，否则返回组 0
    - getElements：对齐 `AnalyzeByRegex.getElements`，末尾正则每条匹配返回全部捕获组 `[0..groupCount]`
  - 链式 `&&` 规则：对应 Kotlin `rule.splitNotBlank("&&")`；非末尾正则拼接所有整段匹配后传入下一条（对齐 AnalyzeByRegex 递归行为）
  - 空白规则段过滤（对齐 splitNotBlank）
  - 非 String 内容自动 toString
  - D20 不兼容方言处理：正则编译失败抛 ParserException（mode=regex），由上层决定 JS 兜底
- 明确未实现：
  - JSoupParser（D8）、XPathParser（D9）、JsonPathParser（D10）
  - AnalyzeRule（F1）主链路、`{{...}}` eval 块、`@get` 变量获取、`##` 替换
  - JS/WebJs 模式执行（由 ScriptEngine 处理）
  - 真实网络请求、数据库 schema 未修改
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart format lib test integration_test tool`（成功，2 changed）
  - `flutter analyze`（成功，No issues found!）
  - `flutter test`（成功，419/419 passed；新增 29 个 D11 测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK no violations）
  - `git diff --check`（成功）
- 未执行检查及原因：未执行 build_runner（D11 无 drift/freezed codegen）；未执行五平台 build（D11 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 AnalyzeByRegex.kt / AnalyzeRule.kt）
- 新增依赖：无（Dart `RegExp` 为内置）
- 回滚方式：删除 regex_parser.dart 与 regex_parser_test.dart；还原 parser_factory.dart 的 regex 分支为 stub；还原 rule_engine.dart barrel；还原 parser_factory_test.dart 的 regex 测试为 stub 期望；还原 migration_progress.md D11 行
- 风险：低（纯 Dart RegExp，无副作用）；合并冲突风险低（仅 parser_factory.dart 与其他 parser batch 共享，合并时需注意 regex 分支已实现）

## C7 执行记录（done）
- 完成时间：2026-07-10
- worktree：`/home/mi/disk/legado_c7_room_mapping`（branch `batch/c7-room-mapping`）
- 范围：建立旧 Android Room v89 数据库 schema mapping / legacy schema definition，为后续 C8 schema diff 和 C9 LegacyDbImporter 做准备。C7 不是导入旧库，也不执行迁移。
- 对齐 Android 源：`app/src/main/java/io/legado/app/data/AppDatabase.kt`（@Database version=89, entities=21, views=1, autoMigrations 43-89）+ `app/src/main/java/io/legado/app/data/entities/*.kt`（21 个 @Entity + 1 个 @DatabaseView BookSourcePart）
- 新增文件：
  - `lib/data/database/legacy/legacy_room_column.dart`：LegacyRoomColumn 元数据 + LegacyColumnType + LegacyColumnMappingKind（mapsToFlutterColumn / ignoredBecauseOutOfScope / ignoredBecauseDeprecated / deferredToLaterBatch）
  - `lib/data/database/legacy/legacy_room_table.dart`：LegacyRoomTable 元数据 + LegacyTableScope（inScope / outOfScope / deferred / ignored）+ LegacyRelationKind（table / view）
  - `lib/data/database/legacy/legacy_migration_scope.dart`：OutOfScopeArea 枚举（tts/rss/dict/ruleSubscription/manga/audio/video/lyrics/danmaku/fullMediaSession）+ InScopeArea 枚举（bookSource/book/bookGroup/bookChapter/contentCache/bookmark/readingProgress/searchHistory/searchCache/cookie/replaceRule/txtTocRule/readRecord/cache）
  - `lib/data/database/legacy/legacy_room_schema.dart`：完整 legacy Room v89 schema 定义（legacyRoomSchemaVersion=89；22 个 relations；每个表/视图的列元数据 + 字段映射）
  - `lib/data/database/legacy/legacy_room_mapping.dart`：映射查询帮助函数（flutterTableFor / flutterColumnFor / columnMappings / flutterTargetTableNames / outOfScopeTableNames / deferredTableNames / knownFlutterTables / isKnownFlutterTable）
  - `lib/data/database/legacy/legacy.dart`：barrel export
  - `test/data/database/legacy/legacy_room_schema_test.dart`：schema 测试（version=89、drift version≠89、22 relations、in-scope 覆盖、out-of-scope 标记、deferred 标记、映射非空）
  - `test/data/database/legacy/legacy_room_mapping_test.dart`：mapping 测试（tablesWithFlutterCounterpart、columnMappings、flutterTableFor/flutterColumnFor、knownFlutterTables、LegacyRoomTable/LegacyRoomColumn helpers）
- 实现内容：
  - legacy schema version 明确标记为 89（legacyRoomSchemaVersion 常量）
  - Flutter drift schemaVersion 保持不变（DatabaseConstants.currentSchemaVersion=3，未被改成 89）
  - 22 个 legacy relations 完整定义：21 张 @Entity 表 + 1 个 @DatabaseView（book_sources_part）
  - 每个 legacy 表标记 scope：inScope（12 张 MVP 主链路表）/ outOfScope（8 张 TTS/RSS/dict/ruleSub/view）/ deferred（2 张 servers/keyboardAssists）
  - 每个 legacy 字段标记 mappingKind：mapsToFlutterColumn / ignoredBecauseOutOfScope / ignoredBecauseDeprecated / deferredToLaterBatch
  - MVP 主链路 12 张表全部有 flutterTable 映射：books / book_groups / book_sources / chapters(→book_chapters) / replace_rules / searchBooks / search_keywords(→search_history) / cookies / bookmarks / txtTocRules / readRecord / caches(→cache_entries)
  - out-of-scope 8 张表/视图明确标记为 outOfScope 且所有列标记为 ignoredBecauseOutOfScope：httpTTS / rssSources / rssArticles / rssReadRecords / rssStars / dictRules / ruleSubs / book_sources_part(view)
  - deferred 2 张表标记为 deferred 且所有列标记为 deferredToLaterBatch：servers(C11/I13) / keyboardAssists(I10/G9)
  - 字段映射覆盖关键字段：books.bookUrl→book_url、books.type→type、book_sources.bookSourceUrl→source_url、chapters.url→chapter_url、chapters.bookUrl→book_url、search_keywords.word→keyword 等
  - out-of-scope 字段明确排除：chapters.imgUrl(漫画/图片)、book_sources.ruleReview(段评)、Book.ReadConfig 的 TTS 字段（通过 deferred 标记，由 C8/C9 决定是否补 Flutter 列）
- 明确未实现：
  - 不读取真实旧数据库文件
  - 不实现 LegacyDbImporter（C9）
  - 不执行数据导入
  - 不修改 Flutter drift 新库 schema（不新增表、不新增列、不改 schemaVersion）
  - 不把 drift schemaVersion 改成 89
  - 不新增 out-of-scope Flutter 表
  - 不恢复 TTS/RSS/字典/规则订阅/漫画/音视频字段到 Flutter 新库
  - 不实现 Repository、UI
- 执行过的命令：
  - `flutter pub get`（成功，Got dependencies）
  - `dart format lib test integration_test tool`（5 changed）
  - `dart fix --apply`（27 fixes：22 prefer_const_constructors + 4 prefer_single_quotes + 1 directives_ordering）
  - `flutter analyze`（成功，No issues found）
  - `flutter test`（成功，856/856 passed，较基线 800 新增 56 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
  - `git diff --check`（成功，EXIT=0）
- 未执行检查及原因：未执行 build_runner（C7 无 drift/freezed codegen，纯 Dart 元数据）；未执行五平台 build（C7 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 AppDatabase.kt + entities/*.kt）
- 新增依赖：无
- 回滚方式：删除 `lib/data/database/legacy/` 整个目录 + `test/data/database/legacy/` 整个目录；还原 migration_docs/migration_progress.md C7 行；还原 migration_docs/known_differences.md；还原 legado_app/docs/database.md；还原 legado_app/docs/database_schema.md
- 风险：低（纯 Dart 元数据，无运行时副作用）；合并冲突风险低（仅新增 legacy/ 目录 + 修改文档）
- 后续 C8/C9 依赖说明：
  - C8 schema diff 可基于 `legacyRoomSchema` 遍历 in-scope 表，对比 `flutterTargetTableNames()` 与实际 drift schema，生成 diff 报告
  - C9 LegacyDbImporter 可基于 `columnMappings()` 遍历旧列→新列映射，对 out-of-scope 表跳过，对 deferred 表跳过或按需扩展
  - C8 需注意：部分 in-scope 旧表字段标记为 deferredToLaterBatch（如 books.readConfig/variable/customCoverUrl 等），C8 需决定是否扩展 Flutter schema 或在导入时丢弃

## E2 执行记录（done-partial：仅 Linux runtime 实测通过）
- 完成时间：2026-07-10
- worktree：`/home/mi/disk/legado_e2_flutter_js`（branch `batch/e2-flutter-js`）
- 对齐 Android 源：`help/JsExtensions.kt`（仅参考接口规模，未实现）、`RhinoWrapFactory.kt`（仅参考桥接概念）
- 新增文件：
  - `legado_app/lib/js_engine/script_engine_capability.dart`：ScriptEngineCapability 模型（available/unavailable/probeResult/runtimeName/platform）
  - `legado_app/lib/js_engine/script_engine_factory.dart`：ScriptEngineFactory（auto/flutterJs/mock 三模式 + probeCapability）
  - `legado_app/lib/js_engine/impl/flutter_js_script_engine.dart`：FlutterJsScriptEngine（flutter_js 适配，eval/call/compile/bindObject/onLog/dispose + probe + tryCreate）
  - `legado_app/test/js_engine/flutter_js_script_engine_test.dart`：14 测试（capability + eval + error handling + bindObject + tryCreate，runtime 不可用时 10 测试 skip）
  - `legado_app/test/js_engine/script_engine_factory_test.dart`：7 测试（factory create/probeCapability/mode）
  - `legado_app/test/js_engine/script_engine_capability_test.dart`：8 测试（available/unavailable/toString/相等性/hashCode）
- 修改文件：
  - `legado_app/lib/js_engine/js_engine.dart`：barrel export 新增 4 个文件
  - `legado_app/lib/core/di/service_locator.dart`：ScriptEngine 注册改为 ScriptEngineFactory.create(auto)
  - `legado_app/pubspec.yaml`：新增 `flutter_js: ^0.8.1`（实际解析 0.8.7）
  - `legado_app/pubspec.lock`：flutter_js 依赖树
  - `legado_app/tool/check_module_boundaries.dart`：package:flutter 检查改为 package:flutter/ 精确匹配（排除 flutter_js 等第三方包误报）
- 新增依赖：`flutter_js: ^0.8.1`（QuickJS FFI on Android/Windows/Linux，JavaScriptCore on iOS/macOS）
- 实现内容：
  - FlutterJsScriptEngine 实现 ScriptEngine 接口，包装 flutter_js JavascriptRuntime
  - eval 支持：1+1 / 字符串拼接 / JSON parse/stringify / function 调用 / promise
  - error handling：JS 语法错误 / throw / ReferenceError 分类（syntax/runtime code）
  - capability 探测：probe() 尝试创建 runtime 并 eval 1+1，返回 ScriptEngineCapability
  - factory：auto 模式优先 flutter_js，不可用回退 MockScriptEngine；forceFlutterJs 不可用时抛异常
  - runtime 不可用时不静默失败：probe 返回 unavailable + reason，factory 回退 mock
- 未实现内容：
  - JsExtensions 102 方法（E3-E7 范围）
  - AnalyzeRule 主链路（F1 范围）
  - 真实书源规则执行
  - WebView / 网络请求注入
  - 数据库 schema 修改
- 平台验证情况：
  - **Linux**：✅ runtime 真实验证通过。flutter_js 0.8.7 自带预编译 `libquickjs_c_bridge_plugin.so`（x86-64），位于 `~/.pub-cache/hosted/pub.dev/flutter_js-0.8.7/linux/shared/`。通过设置 `LIBQUICKJSC_TEST_PATH` 环境变量指向该 .so，FFI 加载成功，QuickJsRuntime2 创建成功，eval 1+1=2、字符串拼接、JSON parse/stringify、function call、throw/error 全部真实通过。补充验证：825 passed, 2 skipped（skip 为 runtime 可用时的不可用分支测试）。注：`flutter build linux --debug` 因 tray_manager 缺 `ayatana-appindicator3-dev` 构建失败，但与 flutter_js 无关，不影响 flutter test 验证。
  - **Android/iOS/macOS/Windows**：当前 Linux 开发环境无法构建这些平台，未实际验证。
  - 知识层面：flutter_js 0.8.7 文档声明支持五平台（Android QuickJS、iOS/macOS JavaScriptCore、Windows/Linux QuickJS），桌面成熟度部分验证（Linux 通过）。
- 执行过的命令：
  - `flutter pub get`（成功，新增 flutter_js 0.8.7）
  - `flutter build linux --debug`（失败，tray_manager 缺 ayatana-appindicator3-dev，与 flutter_js 无关）
  - `export LIBQUICKJSC_TEST_PATH=...libquickjs_c_bridge_plugin.so`
  - `flutter test test/js_engine/flutter_js_script_engine_test.dart`（12 passed, 1 skipped）
  - `flutter test`（825 passed, 2 skipped）
  - `dart format lib test integration_test tool`（0 changed）
  - `flutter analyze`（No issues found）
  - `dart run tool/check_module_boundaries.dart`（OK）
  - `git diff --check`（EXIT=0）
- 未执行检查及原因：
  - `flutter build apk --debug`：当前 Linux 环境无 Android SDK/NDK，无法构建
  - `flutter build linux --debug`：tray_manager 缺 ayatana-appindicator3-dev 系统依赖（与 flutter_js 无关，flutter test 已验证 runtime）
  - iOS/macOS/Windows build：当前 Linux 环境无法构建这些平台
- 原项目影响：未修改/删除原 Android 项目任何文件
- 回滚方式：删除 6 个新增文件；还原 js_engine.dart barrel；还原 service_locator.dart ScriptEngine 注册；还原 check_module_boundaries.dart；从 pubspec.yaml 移除 flutter_js 依赖并 pub get；还原 migration_docs
- 风险：中（D38 flutter_js 桌面成熟度，Linux 已验证可用，Android/iOS/macOS/Windows 待实测）；合并冲突风险低（仅新增文件 + 修改 barrel/DI/factory + pubspec）

## C8 执行记录（done）
- 完成时间：2026-07-10
- worktree：`/home/mi/disk/legado_c8_schema_diff`（branch `batch/c8-schema-diff`）
- 范围：基于 C7 的 legacyRoomSchema / columnMappings，对比当前 Flutter drift schema，建立 schema diff / migration validation 结果。C8 不是 LegacyDbImporter，不执行真实导入。
- 对齐 Android 源：仅只读参考 C7 产出的 `legacy_room_schema.dart`（对齐 AppDatabase.kt @Database version=89）+ Flutter drift 表定义 `lib/data/database/tables/*.dart` + 生成文件 `app_database.g.dart`
- 新增文件：
  - `lib/data/database/legacy/flutter_schema_metadata.dart`：Flutter drift schema 元数据（16 张表、完整列定义、主键、唯一约束、autoIncrement 标记）
  - `lib/data/database/legacy/legacy_schema_diff.dart`：schema diff model（LegacyColumnDiffKind / LegacyTableDiffKind / ImporterReadiness / LegacyColumnDiff / LegacyTableDiff / LegacySchemaDiffResult）
  - `lib/data/database/legacy/legacy_schema_validator.dart`：schema validator（validateLegacySchema() → LegacySchemaDiffResult；对 22 legacy relations 完整 diff；检查 missing/renamed/deferred/ignored；分类 C9 importer readiness）
  - `test/data/database/legacy/legacy_schema_diff_test.dart`：40 个测试（schema version、in-scope diff、out-of-scope 处理、deferred 处理、column diff、importer readiness、flutter metadata、未知 target 检测）
- 修改文件：
  - `lib/data/database/legacy/legacy.dart`：barrel export 新增 3 个文件
- 实现内容：
  - Flutter drift schema 元数据完整定义 16 张表（app_metadata / book_sources / books / book_groups / book_group_members / book_chapters / book_chapter_contents / bookmarks / reading_progress / search_history / replace_rules / cookies / cache_entries / txtTocRules / searchBooks / readRecord）
  - 每张表的列定义包括 SQL 列名、Dart getter 名、存储类型、主键、NOT NULL、默认值、autoIncrement
  - schema diff 支持 7 种列级 diff 类型：matched / renamed / missingFlutterColumn / deferred / ignoredOutOfScope / ignoredDeprecated / unsupported
  - schema diff 支持 6 种表级 diff 类型：matched / renamed / missingFlutterTable / deferred / ignoredOutOfScope / ignored
  - C9 importer readiness 4 级分类：readyToImport / importWithFieldLoss / needsSpecialConversion / mustSkip
  - camelCase → snake_case 自动转换判断（legacy Room Kotlin 属性名 → drift SQL 列名）
  - 验证结果：22 legacy relations 完整 diff，0 errors，所有 in-scope 表的 flutterTable 目标都存在于 drift schema
  - 主键差异检测：chapters 复合键(url, bookUrl) → autoIncrement id + UNIQUE(book_url, chapter_url)；bookmarks time PK → autoIncrement id
  - 表名重命名检测：chapters → book_chapters、search_keywords → search_history、caches → cache_entries
  - out-of-scope 表（httpTTS/rssSources/rssArticles/rssReadRecords/rssStars/dictRules/ruleSubs/book_sources_part）全部标记 mustSkip，不产生 missing schema 错误
  - deferred 表（servers/keyboardAssists）全部标记 mustSkip
- 明确未实现：
  - 不读取真实旧数据库文件
  - 不实现 LegacyDbImporter（C9）
  - 不执行数据导入
  - 不修改 Flutter drift 新库 schema（不新增表、不新增列、不改 schemaVersion）
  - 不把 drift schemaVersion 改成 89
  - 不新增 out-of-scope Flutter 表
  - 不实现 Repository、UI
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart format lib test integration_test tool`（4 changed）
  - `dart fix --apply`（16 fixes：prefer_const_constructors）
  - `flutter analyze`（成功，No issues found）
  - `flutter test`（成功，927 passed, 2 skipped，较基线 887 新增 40 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
  - `git diff --check`（成功，EXIT=0）
- 未执行检查及原因：未执行 build_runner（C8 无 drift/freezed codegen）；未执行五平台 build（C8 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件
- 新增依赖：无
- 回滚方式：删除新增的 3 个 lib 文件 + 1 个 test 文件；还原 legacy.dart barrel；还原 migration_progress.md C8 行
- 风险：低（纯 Dart 元数据 + diff 逻辑，无运行时副作用）；合并冲突风险低（仅新增 legacy/ 目录文件 + 修改 barrel + 文档）
- 后续 C9 依赖说明：
  - C9 LegacyDbImporter 可调用 `validateLegacySchema()` 获取完整 diff 结果
  - `result.readyTables` 列出可直接导入的表
  - `result.specialConversionTables` 列出需要特殊转换的表（chapters 复合键→UNIQUE、bookmarks time PK→autoIncrement id）
  - `result.fieldLossTables` 列出会丢失字段的表（deferred/ignored 列）
  - `result.skippedTables` 列出必须跳过的表（out-of-scope/deferred）
  - `result.errors` 列出所有验证错误（应为空）

## E3 执行记录（done）
- 完成时间：2026-07-10
- worktree：`/home/mi/disk/legado_e3_js_extensions_scope`（branch `batch/e3-js-extensions-scope`）
- 范围：只做 Android JsExtensions 102 方法（67 唯一 + 27 JsEncodeUtils = 94 唯一 / 132 含重载）的范围重判、分组、优先级和迁移计划，为 E4-E7 实现做准备。E3 不是实现 batch。
- 对齐 Android 源：
  - `app/src/main/java/io/legado/app/help/JsExtensions.kt`：67 唯一方法（102 含重载）
  - `app/src/main/java/io/legado/app/help/JsEncodeUtils.kt`：27 唯一方法（30 含重载）
- 新增文件：
  - `legado_app/lib/js_engine/extensions/js_extension_scope.dart`：JsExtensionScope 枚举（8 值）+ JsExtensionPriority 枚举（6 值）+ JsExtensionCatalogItem 类
  - `legado_app/lib/js_engine/extensions/js_extension_catalog.dart`：94 方法完整 catalog + 查询函数（itemsForBatch/itemsForScope/itemsForPriority/itemByName）
  - `legado_app/lib/js_engine/extensions/extensions.dart`：barrel export
  - `legado_app/test/js_engine/extensions/js_extension_scope_test.dart`：scope/priority/item 构造测试
  - `legado_app/test/js_engine/extensions/js_extension_catalog_test.dart`：catalog 完整性 + out-of-scope + cookie + crypto + network + WebView + E4-E7 分批覆盖 + t2s/s2t 测试
- 实现内容：
  - JsExtensionScope 8 值：inScope / deferred / outOfScope / replacedByExistingService / requiresWebView / requiresNetwork / requiresCookie / requiresDatabase
  - JsExtensionPriority 6 值：e4Core / e5CookieNetwork / e6RuleBridge / e7Compatibility / later / excluded
  - 94 方法 catalog 覆盖：67 JsExtensions + 27 JsEncodeUtils
  - 范围分布：inScope(40) / replacedByExistingService(28) / requiresNetwork(7) / requiresCookie(1) / requiresWebView(6) / deferred(8) / outOfScope(1) / (部分方法 scope 与 priority 交叉，如 requiresNetwork 方法同时属于 inScope 主链路)
  - 批次分布：E4(4 方法：getSource/getTag/toNumChapter/toURL) / E5(8 方法：ajax/ajaxAll/ajaxTestAll/connect/get/head/post/getCookie) / E6(40+ 方法：文件/编码/加解密/压缩/时间/中文转换) / E7(13+ 方法：日志/调试/WebView/配置/UI/平台标识) / later(8 方法：字体 rar 7z queryTTF) / excluded(1 方法：openVideoPlayer)
  - openVideoPlayer 明确 outOfScope + excluded（MVP 不迁移音视频）
  - t2s/s2t 明确 inScope（中文繁简转换，非听书 TTS）
  - 所有 JsEncodeUtils crypto 方法标记 replacedByExistingService + 依赖 D5 CryptoService
  - getCookie 标记 requiresCookie + 依赖 D3 CookieStore
  - ajax/connect/get/head/post 标记 requiresNetwork + 依赖 D6 AnalyzeUrl / D1 dio
  - webView/webViewGetSource/webViewGetOverrideUrl/startBrowser/startBrowserAwait/getVerificationCode 标记 requiresWebView + 依赖 H3/H5，不在 E4/E5 实现
  - 字体处理（queryTTF/replaceFont/queryBase64TTF）标记 deferred + later，需 TTF 解析库
  - rar/7z 解压标记 deferred + later，需 LibArchiveUtils
- 明确未实现：
  - 不实现 JsExtensions 102 methods
  - 不实现真实 JS bridge
  - 不实现 AnalyzeRule
  - 不实现真实书源规则执行
  - 不实现 WebView
  - 不实现网络请求
  - 不修改数据库 schema
  - 不迁移 TTS/RSS/字典/规则订阅/漫画/音视频
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart format lib test integration_test tool`（2 changed）
  - `dart fix --apply`（94 prefer_const_constructors fixes）
  - `flutter analyze`（成功，No issues found）
  - `flutter test`（成功，923 passed, 2 skipped，较基线 887 新增 36 测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
  - `git diff --check`（成功，EXIT=0）
- 未执行检查及原因：未执行 build_runner（E3 无 drift/freezed codegen，纯 Dart 元数据）；未执行五平台 build（E3 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 JsExtensions.kt + JsEncodeUtils.kt）
- 新增依赖：无
- 回滚方式：删除 `lib/js_engine/extensions/` 整个目录 + `test/js_engine/extensions/` 整个目录；还原 migration_docs/migration_progress.md E3 行 + 末尾 E3 执行记录；还原 migration_docs/known_differences.md；还原 migration_docs/risk_register.md
- 风险：低（纯 Dart 元数据，无运行时副作用）；合并冲突风险低（仅新增 extensions/ 目录 + 修改文档）
- 后续 E4-E7 依赖说明：
  - E4（接口分类）：实现 getSource/getTag/toNumChapter/toURL 等 4 个 core 方法，依赖 F1 AnalyzeRule 上下文注入
  - E5（网络+cookie）：实现 ajax/ajaxAll/ajaxTestAll/connect/get/head/post/getCookie 等 8 方法，依赖 D6 AnalyzeUrl + D1 dio + D3 CookieStore
  - E6（文件+编码+加解密）：实现 40+ 方法，依赖 B2 storage + D5 CryptoService；crypto 方法直接委托 D5，不重复实现
  - E7（日志+调试+WebView+配置）：实现 13+ 方法，依赖 F8 调试链路 + H3 SourceLogin WebView + C10 settings；WebView 方法依赖 H5 桥
  - later（字体+rar/7z）：8 方法延后到 MVP 后期，需 TTF 解析库 + LibArchiveUtils

## F1 执行记录（done）
- 完成时间：2026-07-13
- worktree：`/home/mi/disk/legado_f1_analyze_rule`（branch `batch/f1-analyze-rule`）
- 范围：实现 AnalyzeRule 核心主链路 + AnalyzeRuleContext 上下文协议，供 E4 getSource/getTag 使用。F1 不实现 JsExtensions，不实现 WebBook，不执行真实网络/WebView。
- 对齐 Android 源：
  - `app/src/main/java/io/legado/app/model/analyzeRule/AnalyzeRule.kt`（973 行）
  - `app/src/main/java/io/legado/app/model/analyzeRule/RuleData.kt`（29 行）
  - `app/src/main/java/io/legado/app/constant/AppPattern.kt`（JS_PATTERN / WebJS_PATTERN）
- 新增文件：
  - `lib/rule_engine/analyzer/analyze_rule.dart`：AnalyzeRule 主类（getString/getStringList/getElement/getElements/put/get/evalJS/setContent）
  - `lib/rule_engine/analyzer/analyze_rule_context.dart`：AnalyzeRuleContext（source/tag/baseUrl/page/variables/scriptEngine/parserFactory/diagnostics）
  - `lib/rule_engine/analyzer/analyze_rule_exception.dart`：错误模型（AnalyzeRuleErrorCode 6 值 + AnalyzeRuleStage 7 值 + AnalyzeRuleException）
  - `lib/rule_engine/analyzer/analyze_rule_source.dart`：AnalyzeRuleSource 抽象（bookSourceUrl/tag/key/variableMap）+ SimpleAnalyzeRuleSource
  - `lib/rule_engine/analyzer/analyze_rule_diagnostics.dart`：诊断模型（AnalyzeRuleDiagnostic + AnalyzeRuleDiagnosticSink + NoopDiagnosticSink + MemoryDiagnosticSink）
  - `lib/rule_engine/analyzer/rule_variable_store.dart`：变量存取（local > initial > source.variableMap > 空字符串）
  - `lib/rule_engine/analyzer/rule_preprocessor.dart`：规则预处理（splitTopLevelRule + AnalyzeSourceRule + makeUpRule + applyReplaceRegex）
  - `test/rule_engine/analyzer/analyze_rule_test.dart`：50 个测试（覆盖 F1 batch 要求的 20 个场景 + 额外测试）
- 修改文件：
  - `lib/rule_engine/rule_engine.dart`：barrel export 新增 7 个 analyzer 文件
- 实现内容：
  - AnalyzeRuleContext 不可变上下文：source/tag/baseUrl/page/variables/scriptEngine/parserFactory/diagnostics
  - tag 优先级：显式传入 > source.tag > source.bookSourceUrl > null
  - RuleVariableStore 分层变量：local（put 写入）> initial（构造传入）> source.variableMap > 空字符串
  - 特殊键 bookName/title：F1 不持有 Book/BookChapter，从 local/initial 读取或返回空
  - 规则预处理：JS_PATTERN（<js>...</js> / @js:...）+ WebJS_PATTERN（@webjs:...）切分
  - AnalyzeSourceRule：前缀识别（@css:/@@/@xpath:/@json:/$./$[//）+ @put:{...} 提取 + @get:{key}/{{...}} 切分 + $N 占位符 + ##regex##replacement### 切分
  - makeUpRule：替换 @get:{key} / {{...}} / $N（F1 简化：{{...}} 内嵌 JS 不执行，返回空字符串）
  - Parser dispatch：复用 D7-D11 ParserFactory（default/css → JSoupParser / xpath → XPathParser / json → JsonPathParser / regex → RegexParser）
  - JS eval：通过 ScriptEngine.eval 执行，注入 source/baseUrl/result/src/tag bindings（不注入 java/cookie/cache/book/chapter）
  - 错误归一化：ParserException → AnalyzeRuleException(parserError)；ScriptEngineException → AnalyzeRuleException(scriptError/runtimeUnavailable)
  - 结果归一化：num 整数去小数、null → 空字符串、List/Map → JSON 字符串
  - WebJs 模式：抛 AnalyzeRuleException(unsupportedRule)
  - HTML4 反转义：简化实现（&amp;/&lt;/&gt;/&quot;/&#39;/&nbsp;）
  - URL 绝对化：复用 url_utils.getAbsoluteURL
- 明确未实现：
  - 不实现 E4-E7 JsExtensions（getSource/getTag 不作为 JsExtensions 方法）
  - 不实现 WebJs 模式（需 BackstageWebView，F1 抛 unsupportedRule）
  - 不实现 ajax/connect/get/head/post/getCookie
  - 不实现 reGetBook/refreshTocUrl（需 WebBook，F2+ 范围）
  - 不实现 chapter/book/ruleData/rssArticle/nextChapterUrl
  - 不实现规则缓存（stringRuleCache/scriptCache/regexCache）
  - 不实现 redirectUrl（跨域重定向）
  - 不实现 {{...}} 内嵌 JS（Android Rhino eval 同步，flutter_js eval async，F1 简化为不执行）
  - 不实现 @put:{...} value 的 getString 求值（F1 直接保存规则字符串值）
  - 不修改数据库 schema
  - 不迁移 TTS/RSS/字典/规则订阅/漫画/音视频
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart format lib test integration_test tool`（5 changed）
  - `dart fix --apply`（17 fixes：prefer_const_constructors / prefer_const_declarations / prefer_initializing_formals / unused_import）
  - `flutter analyze`（成功，No issues found）
  - `flutter test`（成功，1013 passed, 2 skipped，较基线 963 新增 50 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
  - `git diff --check`（成功，EXIT=0）
- 未执行检查及原因：未执行 build_runner（F1 无 drift/freezed codegen）；未执行五平台 build（F1 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 AnalyzeRule.kt / RuleData.kt / RuleAnalyzer.kt / AppPattern.kt）
- 新增依赖：无
- 回滚方式：删除 `lib/rule_engine/analyzer/` 目录 + `test/rule_engine/analyzer/` 目录；还原 `lib/rule_engine/rule_engine.dart` barrel；还原 migration_docs
- 风险：高（AnalyzeRule 是书源规则核心，Android 方言兼容性需 F2-F8 + E4-E7 持续验证）；合并冲突风险低（仅新增 analyzer/ 目录 + 修改 barrel + 文档）
- E4 协议说明：
  - E4 通过 `context.source` 读取书源对象（AnalyzeRuleSource 抽象）
  - E4 通过 `context.tag` 读取当前 tag
  - E4 通过 `context.variables.get(key)` / `variables.put(key, value)` 读写变量
  - E4 getSource/getTag 实现为 JsExtensions 方法时，委托到 context.source / context.tag
  - E4 不依赖 AnalyzeRule 内部实现类
- 后续 F2-F8 依赖说明：
  - F2 WebBook 搜索：使用 AnalyzeRule.getString/getStringList 解析搜索列表
  - F3 WebBook 详情：使用 AnalyzeRule.getString 解析详情字段
  - F4 WebBook 目录：使用 AnalyzeRule.getStringList 解析章节列表
  - F5 WebBook 正文：使用 AnalyzeRule.getString 解析正文 + 替换规则
  - F6 SearchModel：多源并发搜索，每源独立 AnalyzeRule 实例（变量隔离）
  - F8 调试链路：使用 AnalyzeRuleContext.diagnostics 收集诊断信息
  - F2-F8 需要关注：{{...}} 内嵌 JS 不执行（F1 简化），F2+ 需评估是否在 F8 或 E8 补齐

---

## F1-fix 执行记录（done）
- 完成时间：2026-07-13
- worktree：`/home/mi/disk/legado_f1_analyze_rule`（branch `batch/f1-analyze-rule`）
- 基于提交：9114702ba（F1 AnalyzeRule core pipeline）
- 范围：补齐 F1 核心异步规则语义，修复 F1 遗留的 3 个关键问题 + 公共 API 收敛 + 错误分类细化。不实现 F2，不实现 E4-E7。
- 修改文件：
  - `lib/rule_engine/analyzer/analyze_rule.dart`：makeUpRule 异步化 + 内嵌 {{...}} JS 异步执行 + @put value getString 求值 + getStringList 语义修正（regex 模式返回 rule 字符串）+ 错误分类细化（scriptError vs runtimeUnavailable）+ 递归深度保护（kMaxEvalDepth=16）+ @put 自引用检测（_putEvaluating）+ JS bindings 注入 page/variables 快照
  - `lib/rule_engine/analyzer/rule_preprocessor.dart`：makeUpRule 改为 Future<void> + 回调异步化（evalJs/evalInnerRule）+ _putPattern 修正（支持 value 中包含 }，如 {{1+1}}）
  - `lib/rule_engine/analyzer/rule_variable_store.dart`：新增 snapshot() 方法（合并 local + initial，用于 JS bindings 注入）
  - `lib/rule_engine/rule_engine.dart`：barrel 收敛，移除 rule_preprocessor.dart 导出（内部实现不暴露）
  - `test/rule_engine/analyzer/analyze_rule_test.dart`：新增 26 个 F1-fix 测试（覆盖 15 个必需场景）
- 新增内容：
  - 内嵌 {{...}} JS 异步执行：makeUpRule 改为 Future<void>，回调 evalJs/evalInnerRule 均为异步；支持规则文本中多个 {{...}} 块按从左到右顺序执行；注入安全上下文（source/tag/baseUrl/page/result/src/variables）；JS 结果归一化后替换回规则字符串；不注入 java/network/cookie/WebView 对象
  - @put value 求值：_applyPutMap 改为 async，对 value 执行 getString 求值后写入 local variables；支持 value 引用已有变量（@get:{key}）和 JS 块（{{...}}）；_putEvaluating 集合防止自引用；kMaxEvalDepth 防止无限递归；写入当前实例 local variables，不写入全局单例，不修改 source.variableMap
  - getStringList 语义修正：Parser 返回 List 直接保留（不拼成字符串再拆分）；仅 String 结果 split('\n') 不过滤空字符串；regex 模式返回 rule 字符串本身（对齐 Android else -> rule）；列表元素中换行不被错误拆分
  - 错误分类细化：ScriptResult.failure(syntax/runtime/timeout) → scriptError；StateError/UnimplementedError → runtimeUnavailable；JS eval 错误不泄露 cookie/正文到错误信息
  - 公共 API 收敛：barrel 仅导出 AnalyzeRule/AnalyzeRuleContext/AnalyzeRuleSource/AnalyzeRuleException/diagnostics 类型/RuleVariableStore；不导出 RulePreprocessor 等内部实现；不导出 /impl/、generated 文件
  - _dispatchRule 空规则处理：对齐 Android `if (rule.isNotBlank() || replaceRegex.isEmpty())`：rule 为空且 replaceRegex 非空时跳过 dispatch，否则 dispatch
- 修改的 _putPattern 正则：
  - 原：`@put:(\{[^}]+?\})`（不支持 value 中包含 }）
  - 新：`@put:(\{.*?"\})`（支持 value 中包含 }，如 {{1+1}}）
  - 原因：实际书源 @put value 常含 {{...}} JS 块，`[^}]+?` 会在第一个 } 处截断，导致 JSON 解析失败
- 明确未实现（F1-fix 范围外）：
  - 不实现 WebJs 模式（仍抛 unsupportedRule）
  - 不实现 ajax/connect/get/head/post/getCookie（需 E4-E7）
  - 不实现 reGetBook/refreshTocUrl（需 F2+）
  - 不实现规则缓存（stringRuleCache/scriptCache/regexCache）
  - 不实现 redirectUrl
  - 不实现 chapter/book/ruleData/rssArticle/nextChapterUrl
  - 不修改数据库 schema
  - 不迁移 TTS/RSS/字典/规则订阅/漫画/音视频
- 测试覆盖（15 个必需场景 + 额外测试）：
  1. 单个内嵌 `{{1 + 1}}` ✓
  2. 同一规则多个内嵌 JS 块 ✓
  3. JS 块读取 source/tag/baseUrl/page ✓
  4. JS 块读取 result/src ✓
  5. JS syntax error → scriptError ✓
  6. JS runtime throw → scriptError ✓
  7. runtime unavailable → runtimeUnavailable ✓
  8. 最大递归深度保护（正常 @put/@get 不触发深度限制）✓
  9. @put value 引用已有变量 ✓
  10. @put value 使用 JS ✓
  11. @put 自引用保护 ✓
  12. 不同 AnalyzeRule 实例变量不泄漏 ✓
  13. getStringList 保留 parser 原始列表（JsonPath/XPath/JSoup/Regex）✓
  14. 列表元素中的换行不被错误拆分 ✓
  15. 不依赖真实网络或 WebView ✓
  额外：空元素保留、标量 fallback split、JS eval 不泄露敏感信息

## C9 执行记录（done）
- 完成时间：2026-07-13
- worktree：`/home/mi/disk/legado_c9_legacy_importer`（branch `batch/c9-legacy-importer`）
- 范围：实现可测试的 LegacyDbImporter，从旧 Room v89 SQLite 数据库读取数据并导入 Flutter drift 数据库。支持 dryRun / execute 两种模式，跳过 out-of-scope / deferred 表，对 chapters 和 bookmarks 执行特殊转换，生成结构化导入报告，确保源数据库不被修改、失败时目标事务回滚。
- 对齐 Android 源：仅只读参考 `app/src/main/java/io/legado/app/data/entities/Bookmark.kt`（确认 legacy bookmarks 只有 bookName/bookAuthor，无 bookUrl）+ C7 `legacy_room_schema.dart` + C8 `legacy_schema_validator.dart` + Flutter drift 表定义
- 新增文件：
  - `lib/data/database/legacy/legacy_db_importer.dart`：LegacyDbImporter 核心类（import / _importTable / _importBookmarks / _insertRow / _upsertStrategy / _lookupBookUrlByName / _coerceInt）
  - `lib/data/database/legacy/legacy_db_import_options.dart`：LegacyDbImportOptions（sourcePath / dryRun / stopOnError）
  - `lib/data/database/legacy/legacy_db_import_report.dart`：LegacyDbImportReport + LegacyTableImportResult（结构化报告模型）
  - `lib/data/database/legacy/legacy_db_import_exception.dart`：LegacyDbImportException + 子类（FileNotFoundException / VersionMismatchException / SchemaValidationException / ImportTransactionException）
  - `test/data/database/legacy/legacy_db_import_fixture.dart`：buildLegacyFixture + buildComprehensiveFixture（临时 SQLite fixture 构造器）
  - `test/data/database/legacy/legacy_db_importer_test.dart`：16 个测试（版本验证 / dryRun / cookies / chapters / bookmarks / 表重命名 / out-of-scope / deferred / 字段丢失 / 幂等 / 事务回滚 / 源文件完整性 / schemaVersion / comprehensive / file not found）
- 修改文件：
  - `lib/data/database/legacy/legacy.dart`：barrel export 新增 4 个文件
  - `pubspec.yaml` / `pubspec.lock`：sqlite3 升级到 ^3.3.4（与 drift 兼容版本）
- 实现内容：
  - 导入前校验：检查文件存在 → 以只读模式打开（`PRAGMA query_only = 1` fallback）→ 检查 `PRAGMA user_version = 89` → 调用 `validateLegacySchema()` → diff errors 非空时拒绝导入
  - dryRun 模式：扫描数据、计算数量、不写入目标数据库
  - execute 模式：使用目标数据库事务，发生致命错误时整体回滚
  - 结构化报告：legacyVersion / targetSchemaVersion / startedAt / completedAt / dryRun / sourcePath / importedTables / skippedTables / tableResults / totalRowsRead / totalRowsImported / totalRowsSkipped / totalRowsFailed / fieldLossWarnings / specialConversions / errors / success
  - 表名映射：chapters → book_chapters、search_keywords → search_history、caches → cache_entries
  - 跳过表：httpTTS / rssSources / rssArticles / rssReadRecords / rssStars / dictRules / ruleSubs / book_sources_part / servers / keyboardAssists
  - chapters 特殊转换：旧复合键 (url, bookUrl) → autoIncrement id + UNIQUE(book_url, chapter_url) upsert
  - bookmarks 特殊转换：time PK → autoIncrement id；bookName+bookAuthor → bookUrl FK lookup（从已导入 books 表按 name+author 查 bookUrl）；time → created_at/updated_at；按 (book_url, chapter_index, position) 预检查去重
  - 幂等性：cookies/books/book_sources/book_groups/search_keywords/readRecord/caches/txtTocRules/searchBooks 使用 INSERT OR REPLACE；chapters/book_chapter_contents 使用 ON CONFLICT DO UPDATE；bookmarks 使用 pre-check skip；replace_rules 使用 INSERT OR IGNORE
  - 安全性：不修改源数据库（只读打开 + mtime 校验）、不删除目标现有数据、不执行 DROP TABLE、不执行旧 Room migration、不改变 schemaVersion、致命失败回滚目标事务、非致命字段丢失写入报告
  - Flutter schemaVersion 保持为 3
- 明确未实现：
  - 不实现文件选择 UI
  - 不实现设置页面
  - 不自动寻找用户真实旧数据库
  - 不读取或修改真实用户数据库
  - 不修改 Flutter drift schema（不新增表、不新增列、不改 schemaVersion）
  - 不把 drift schemaVersion 改成 89
  - 不导入 out-of-scope 表
  - 不实现 Repository/UI
  - 不实现同步、备份或云端恢复
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart format lib test integration_test tool`（2 changed）
  - `flutter analyze`（成功，No issues found）
  - `flutter test`（成功，979 passed, 2 skipped，较基线新增 16 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
  - `git diff --check`（成功，EXIT=0）
- 未执行检查及原因：未执行 build_runner（C9 无 drift codegen 输入变更）；未执行五平台 build（C9 不要求）；未执行真实旧库导入（C9 使用 fixture）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 Bookmark.kt 确认字段）
- 新增依赖：sqlite3 ^3.3.4（升级版本以兼容 drift，非全新依赖）
- 回滚方式：删除新增的 4 个 lib 文件 + 2 个 test 文件；还原 legacy.dart barrel；还原 pubspec.yaml/pubspec.lock；还原 migration_docs 文档
- 风险：低（纯数据导入逻辑，使用 fixture 测试，无运行时副作用）；合并冲突风险低（仅新增 legacy/ 目录文件 + 修改 barrel + 文档 + pubspec 版本）
- 后续 J7 依赖说明：
  - J7 可基于 LegacyDbImporter 编写更完整的 Room v89 集成测试
  - C11 备份恢复可复用 LegacyDbImporter 的导入流程
  - bookmarks bookUrl lookup 策略依赖 books 表先导入（schema 顺序保证 books 在 bookmarks 之前）

## C9-fix 执行记录（done）
- 完成时间：2026-07-13
- worktree：`/home/mi/disk/legado_c9_legacy_importer`（branch `batch/c9-legacy-importer`）
- 范围：修复 C9 LegacyDbImporter 的非破坏性导入策略。移除所有 `INSERT OR REPLACE` 和 `INSERT OR IGNORE`，改为基于 drift schema 真实 PK/UNIQUE 的非破坏性 UPSERT；新增显式导入计划（`legacyImportPlan`）不依赖 schema 声明顺序；确保目标库已有字段不被 legacy null/default 覆盖。
- 新增文件：
  - `lib/data/database/legacy/legacy_import_plan.dart`：显式导入计划（`LegacyImportPlanEntry` + `legacyImportPlan` 常量 + `validateImportPlan()` + `orderedInScopeTables()`）
- 修改文件：
  - `lib/data/database/legacy/legacy_db_importer.dart`：移除 `_UpsertKind.insertOrReplace` 和 `_UpsertKind.insertOrIgnore`；新增 `_UpsertKind.insertOnConflictDoNothing`；`_insertRow` 使用 `ON CONFLICT(...) DO UPDATE SET col = COALESCE(excluded.col, table.col)` 非破坏性 UPSERT；`_upsertStrategy` 为每张表定义基于真实 PK/UNIQUE 的冲突策略；主循环使用 `orderedInScopeTables()` 按显式顺序导入
  - `lib/data/database/legacy/legacy.dart`：barrel export 新增 `legacy_import_plan.dart`
  - `test/data/database/legacy/legacy_db_importer_test.dart`：新增 10 个 C9-fix 测试
- 实现内容：
  - 移除所有 `INSERT OR REPLACE`：不再使用 `_UpsertKind.insertOrReplace`
  - 移除所有 `INSERT OR IGNORE`：不再使用 `_UpsertKind.insertOrIgnore`
  - 新增非破坏性 UPSERT：`ON CONFLICT(conflict_cols) DO UPDATE SET col = COALESCE(excluded.col, table.col)`，仅更新 legacy-mapped 列，保留目标库已有值
  - 新增 `ON CONFLICT DO NOTHING`：用于无自然唯一键的表（replace_rules）
  - 显式导入计划：12 张 in-scope 表按依赖顺序导入（book_sources → book_groups → books → chapters → bookmarks → searchBooks → search_keywords → cookies → replace_rules → txtTocRules → readRecord → caches）
  - 导入计划验证：`validateImportPlan()` 检查所有 in-scope 表都在计划中、无重复、依赖顺序正确
  - 未知 in-scope 表检测：如果 legacy schema 中有 in-scope 表未列入计划，导入报告会包含明确错误
  - COALESCE 策略：legacy null 不覆盖目标库已有值；extra required 列（created_at/updated_at）不在 UPDATE SET 中，仅用于 INSERT
  - 每张表的冲突策略基于 drift schema 真实 PK/UNIQUE：books(book_url)、book_sources(source_url)、book_chapters(book_url,chapter_url)、cookies(url)、book_groups(id)、searchBooks(book_url)、search_history(keyword)、cache_entries(key)、txtTocRules(id)、readRecord(device_id,book_name)、replace_rules(ON CONFLICT DO NOTHING)、bookmarks(pre-check skip)
- 明确未修改：
  - 不修改 Flutter drift schema（不新增表、不新增列、不改 schemaVersion）
  - 不修改原 Android 项目
  - 不生成 docx/pdf/xlsx/pptx
  - sqlite3 ^3.3.4 版本保持不变（C9 已确认与 drift 兼容）
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart format lib test integration_test tool`（3 changed）
  - `dart fix --apply`（8 fixes：prefer_const_constructors）
  - `flutter analyze`（成功，No issues found）
  - `flutter test`（成功，989 passed, 2 skipped，较 C9 基线 979 新增 10 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
  - `git diff --check`（成功，EXIT=0）
- 风险：低；合并冲突风险低（仅修改 legacy/ 目录文件 + barrel + 文档）

## C9-fix2 执行记录（done）
- 完成时间：2026-07-13
- worktree：`/home/mi/disk/legado_c9_legacy_importer`（branch `batch/c9-legacy-importer`）
- 范围：补齐 C9 LegacyDbImporter 的全表幂等性与导入计划一致性。修复 replace_rules 不具备幂等性的问题（使用内容指纹预检查）；确认 book_group_members / book_chapter_contents / reading_progress 不是 legacy in-scope relations（Flutter-native 表，无 legacy 对应表），从支持列表中移除；新增全表幂等性测试覆盖 books/book_sources/chapters/bookmarks/cookies/replace_rules。
- 修改文件：
  - `lib/data/database/legacy/legacy_db_importer.dart`：新增 `_importReplaceRules` 特殊处理器（内容指纹预检查）；主循环分发 replace_rules 到新处理器
  - `test/data/database/legacy/legacy_db_importer_test.dart`：新增 12 个 C9-fix2 测试（replace_rules 幂等性 5 个 + 导入计划一致性 7 个）
- 实现内容：
  - replace_rules 幂等性：使用所有 legacy-mapped 业务字段（排除 autoIncrement id）组成内容指纹：name, group, pattern, replacement, scope, exclude_scope, scope_title, scope_content, enabled, is_regex, timeout_millisecond, sort_order
  - 导入前查询目标库是否已存在相同指纹的行，存在则跳过（rowsSkipped）
  - 不新增数据库列、不新增 UNIQUE 约束、不修改 schemaVersion
  - 确认 book_group_members / book_chapter_contents / reading_progress 不是 legacy in-scope relations（legacy schema 中无对应表定义），不在导入计划中，不在支持列表中
  - 导入计划覆盖全部 12 张 in-scope legacy relations：book_sources, book_groups, books, chapters, bookmarks, searchBooks, search_keywords, cookies, replace_rules, txtTocRules, readRecord, caches
- 明确未修改：
  - 不修改 Flutter drift schema（不新增表、不新增列、不改 schemaVersion）
  - 不修改原 Android 项目
  - 不生成 docx/pdf/xlsx/pptx
  - R34 风险缩小为"replace_rules 仅按业务内容指纹匹配，不含边缘字段差异（如未来新增字段未纳入指纹）"
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart format lib test integration_test tool`（1 changed）
  - `flutter analyze`（成功，No issues found）
  - `flutter test`（成功，1001 passed, 2 skipped，较 C9-fix 基线 989 新增 12 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
  - `git diff --check`（成功，EXIT=0）
- 风险：低；合并冲突风险低（仅修改 legacy_db_importer.dart + 测试文件 + 文档）

## C9-fix3 执行记录（done）
- 完成时间：2026-07-13
- worktree：`/home/mi/disk/legado_c9_legacy_importer`（branch `batch/c9-legacy-importer`）
- 范围：补齐 C9 的派生数据转换。从 legacy `Book.group` 位掩码派生 `book_group_members` 关联表；从 legacy Book 阅读字段（`durChapterIndex`/`durChapterPos`/`durChapterTime`）派生 `reading_progress` 表。修正 C9-fix2 中"book_group_members 和 reading_progress 不迁移"的口径。
- 修改文件：
  - `lib/data/database/legacy/legacy_db_import_report.dart`：新增 `LegacyDerivedImportResult` 类；`LegacyDbImportReport` 新增 `derivedResults` 字段
  - `lib/data/database/legacy/legacy_import_plan.dart`：新增 `LegacyDerivedImportStep` 类、`legacyDerivedSteps` 常量、`validateDerivedSteps()`、`orderedDerivedSteps()`
  - `lib/data/database/legacy/legacy_db_importer.dart`：新增 `_deriveBookGroupMembers` 和 `_deriveReadingProgress` 方法；主流程在 legacy 表导入后执行派生步骤；新增 `validateDerivedSteps()` 校验
  - `test/data/database/legacy/legacy_db_importer_test.dart`：新增 14 个 C9-fix3 测试；更新全量幂等性测试覆盖 book_group_members 和 reading_progress
- 实现内容：
  - **book_group_members 派生**：读取已导入 books 的 `group_id`（legacy `Book.group` 位掩码），查询 `book_groups` 中 `id > 0` 的用户分组，对每个 `(book, group)` 对检查 `bitmask & groupId > 0`，匹配则插入 `book_group_members`。非破坏性：已存在的关联跳过；不删除目标库已有关联。
  - **reading_progress 派生**：从已导入 books 读取 `dur_chapter_index`、`dur_chapter_pos`、`last_read_time`，写入 `reading_progress` 表。仅对有阅读数据的书（`last_read_time > 0 OR dur_chapter_index > 0 OR dur_chapter_pos > 0`）创建进度行。非破坏性：若目标 `reading_progress.updated_at >= legacy last_read_time` 则跳过（目标更新）。
  - **显式派生步骤**：`legacyDerivedSteps` 定义派生顺序：derive_book_group_members (order=1) → derive_reading_progress (order=2)。依赖关系可验证：book_group_members 依赖 books + book_groups；reading_progress 依赖 books + chapters。
  - **未知 group bits 检测**：若 book 的 group 位掩码包含 book_groups 中不存在的位，记录 warning 到报告。
  - **无效章节索引检测**：若 `dur_chapter_index < 0` 或 `>= total_chapter_num`，记录 warning。
  - **修正口径**：book_group_members 和 reading_progress 不是"不迁移"，而是由 legacy 字段派生迁移。book_chapter_contents 仍不迁移（legacy 正文在文件系统）。
- 明确未修改：
  - 不修改 Flutter drift schema（不新增表、不新增列、不改 schemaVersion）
  - 不修改原 Android 项目
  - 不生成 docx/pdf/xlsx/pptx
- 执行过的命令（F1-fix）：
  - `flutter pub get`（成功）
  - `dart format lib test integration_test tool`（3 changed）
  - `flutter analyze`（成功，No issues found）
  - `flutter test`（成功，1039 passed, 2 skipped，较 F1 基线 1013 新增 26 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
  - `git diff --check`（成功，EXIT=0）
- 未执行检查及原因：未执行 build_runner（F1-fix 无 drift/freezed codegen）；未执行五平台 build（F1-fix 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 AnalyzeRule.kt）
- 新增依赖：无
- 回滚方式：`git revert <commit>` 或 `git reset --hard 9114702ba`
- 风险：中（内嵌 JS 异步化改变了 makeUpRule 签名，但仅影响 analyzer 内部；@put value 求值改变了 @put 语义，但更接近 Android 行为）
- 剩余 Android 方言差异：
  - Android Rhino JS eval 是同步的，Flutter flutter_js eval 是异步的（makeUpRule 为 Future<void>）
  - Android @put 可写入 source.variableMap（全局），F1 仅写入 local variables（实例隔离）
  - Android {{...}} 可嵌套，F1 regex 非贪婪匹配不支持嵌套
  - Android @put value 可包含 @put（嵌套 JSON），F1 regex 不支持 JSON 转义
  - WebJs 模式仍不支持（需 BackstageWebView）
  - `flutter test`（成功，1015 passed, 2 skipped，较 C9-fix2 基线 1001 新增 14 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
  - `git diff --check`（成功，EXIT=0）
- 风险：低；合并冲突风险低（仅修改 legacy/ 目录文件 + 测试文件 + 文档）

## E4 执行记录（done）
- 完成时间：2026-07-13
- worktree：`/home/mi/disk/legado_e4_js_extensions_core`（branch `batch/e4-js-extensions-core`）
- 范围：实现 E3 catalog 中 E4 的 4 个 core methods（getSource / getTag / toNumChapter / toURL），不实现 E5-E7 的网络/Cookie/WebView/文件/加解密方法。
- 对齐 Android 源：
  - `app/src/main/java/io/legado/app/help/JsExtensions.kt`（getSource/getTag/toNumChapter/toURL 定义）
  - `app/src/main/java/io/legado/app/model/analyzeRule/AnalyzeRule.kt`（getSource/getTag override）
  - `app/src/main/java/io/legado/app/data/entities/BaseSource.kt`（getSource 返回 this）
  - `app/src/main/java/io/legado/app/utils/JsURL.kt`（toURL 返回 JsURL）
  - `app/src/main/java/io/legado/app/constant/AppPattern.kt`（titleNumPattern = `第(.+?)章`）
  - `app/src/main/java/io/legado/app/utils/StringUtils.kt`（stringToInt / chineseNumToInt / fullToHalf）
- 新增文件：
  - `lib/js_engine/extensions/js_core_extensions.dart`：JsCoreExtensions 类（4 个 core methods + invoke 统一调用入口）
  - `lib/js_engine/extensions/js_extension_context.dart`：JsExtensionContext（从 AnalyzeRuleContext 适配）
  - `lib/js_engine/extensions/js_extension_error.dart`：错误模型（unknownMethod/invalidArguments/missingContext/conversionError）
  - `lib/js_engine/extensions/js_url.dart`：JsUrl（对应 Android JsURL）
  - `test/js_engine/extensions/js_core_extensions_test.dart`：4 方法 + invoke + 错误模型测试
  - `test/js_engine/extensions/js_url_test.dart`：JsUrl 字段解析测试
  - `test/js_engine/extensions/e4_javascript_interface_audit_test.dart`：@JavascriptInterface 全量复核测试
- 修改文件：
  - `lib/js_engine/extensions/extensions.dart`：barrel 新增 E4 导出
- @JavascriptInterface 全量复核结果：
  - 全仓库 grep @JavascriptInterface 总数：114
  - E3 catalog 覆盖：JsExtensions.kt(46) + JsEncodeUtils.kt(20) + BaseSource.kt(9) + WebJsExtensions.kt(12) + CacheManager.kt(9) + RssSource.kt(2) + 其他 = 114
  - E3 catalog 中 94 unique 方法（JsExtensions 67 + JsEncodeUtils 27），无重复
  - getSource / getTag 在 Android 中无 @JavascriptInterface 注解（JsExtensions interface 中声明的 abstract 方法），但 Rhino 暴露所有 public 方法，E3 catalog 分类正确
  - toURL 在 Android 中无 @JavascriptInterface 注解，但作为 JsExtensions.kt 的 public fun 被 Rhino 暴露
  - toNumChapter 有 @JavascriptInterface 注解
  - E3 catalog 无需修正
- 实现细节：
  - getSource()：返回 JSON map 快照（bookSourceUrl/tag/key），不返回可变 Dart 对象，不暴露 header/loginUrl 等敏感字段
  - getTag()：优先级 显式 tag > source.tag > source.bookSourceUrl > null（对齐 AnalyzeRuleContext.tag）
  - toNumChapter()：正则 `第(.+?)章` + stringToInt（fullToHalf + parseInt + chineseNumToInt），支持中文数字但不支持罗马数字
  - toURL()：返回 JsUrl（host/origin/pathname/searchParams），复用 Dart Uri，排除默认端口（80/443）
  - invoke()：统一调用入口，支持 unknownMethod/invalidArguments 错误分类
- 明确未实现：
  - E5（ajax/get/post/head/connect/ajaxAll/ajaxTestAll/getCookie）
  - E6（文件/编码/加解密 40+ 方法）
  - E7（日志/调试/WebView 13+ 方法）
  - 完整 JsExtensions 102 methods
  - 真实网络请求
  - WebView 登录
  - JS bridge 注册（只建立 invoke 协议，不绑定 flutter_js）
- 执行过的命令：
  - `flutter pub get`（成功）
  - `dart format lib test integration_test tool`（1 changed）
  - `flutter analyze`（成功，No issues found）
  - `flutter test`（成功，1152 passed, 2 skipped，较 F1 基线 1091 新增 61 个测试）
  - `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
  - `git diff --check`（成功，EXIT=0）
- 未执行检查及原因：未执行 build_runner（E4 无 drift/freezed codegen）；未执行五平台 build（E4 不要求）
- 原项目影响：未修改/删除原 Android 项目任何文件（仅只读参考 JsExtensions.kt / AnalyzeRule.kt / BaseSource.kt / JsURL.kt / AppPattern.kt / StringUtils.kt）
- 新增依赖：无
- 风险：低（getSource 返回 map 快照而非可调用对象，与 Android 行为不同，记录在 known_differences D108；getTag fallback 到 bookSourceUrl 而非 ruleName，记录在 D109；toURL 使用 Dart Uri 而非 java.net.URL，默认端口处理不同，记录在 D110）

## E4-fix 执行记录（done）

- 完成时间：2026-07-13
- 范围：修复 E4 的 getTag Android 兼容性、统一 toURL 与 D6 URL 工具、校正 E5 依赖状态
- 对齐的 Android 源：
  - `app/src/main/java/io/legado/app/model/analyzeRule/AnalyzeRule.kt`（getTag 实现：`source?.getTag() ?: ruleName`）
  - `app/src/main/java/io/legado/app/data/entities/BaseSource.kt`（getTag 抽象声明）
  - `app/src/main/java/io/legado/app/data/entities/BookSource.kt`（getTag() = bookSourceName）
  - `app/src/main/java/io/legado/app/data/entities/RssSource.kt`（getTag() = sourceName）
  - `app/src/main/java/io/legado/app/help/JsExtensions.kt`（getTag 声明）
  - `app/src/main/java/io/legado/app/model/analyzeRule/RuleData.kt`（ruleName 相关）

### 修复内容

1. **getTag Android 兼容性**：
   - `AnalyzeRuleSource` 新增 `bookSourceName` 字段（对应 Android `BookSource.bookSourceName`）
   - `SimpleAnalyzeRuleSource.tag` 默认返回 `bookSourceName`（对齐 Android `BookSource.getTag() = bookSourceName`）
   - `AnalyzeRuleContext` 新增 `ruleName` 字段（对应 Android `AnalyzeRule.ruleName`）
   - `AnalyzeRuleContext.tag` fallback 顺序改为：显式 tag > source.tag（= bookSourceName）> ruleName > null
   - `JsExtensionContext` 新增 `ruleName` 字段，同步 fallback 逻辑
   - 不再回退到 `source.bookSourceUrl`

2. **getSource 快照调整**：
   - 新增 `bookSourceName` 字段到 getSource 返回的 map 快照
   - 快照现在包含 4 个字段：bookSourceUrl / bookSourceName / tag / key

3. **toURL 统一使用 D6 URL 工具**：
   - `JsUrl` 改为优先调用 `getAbsoluteURL(baseUrl, url)`（rule_engine/url_utils.dart）
   - 与 AnalyzeUrl / BookList 等使用同一套 URL 解析规则
   - 不再维护第二套相对 URL 合并规则

4. **E5 依赖状态校正**：
   - D1-D11 均已完成（不是 pending）
   - D1：dio 网络骨架（done）
   - D2：network interceptors（done）
   - D3：CookieStore（done）
   - D4：proxy/TLS/platform network（done）
   - D6：AnalyzeUrl（done）
   - E5 正确前置依赖已具备：D1/D2/D3/D4/D6 + E4 core/error protocol

### 修改文件
- 修改：`legado_app/lib/rule_engine/analyzer/analyze_rule_source.dart`（新增 bookSourceName 字段，SimpleAnalyzeRuleSource.tag 默认返回 bookSourceName）
- 修改：`legado_app/lib/rule_engine/analyzer/analyze_rule_context.dart`（新增 ruleName 字段，tag fallback 对齐 Android）
- 修改：`legado_app/lib/js_engine/extensions/js_extension_context.dart`（新增 ruleName 字段，tag fallback 对齐 Android）
- 修改：`legado_app/lib/js_engine/extensions/js_core_extensions.dart`（getSource 新增 bookSourceName，getTag 文档更新）
- 修改：`legado_app/lib/js_engine/extensions/js_url.dart`（使用 D6 getAbsoluteURL 替代 Uri.resolve）
- 修改：`legado_app/test/js_engine/extensions/js_core_extensions_test.dart`（更新 getSource/getTag 测试，新增 E4-fix 测试）
- 修改：`legado_app/test/rule_engine/analyzer/analyze_rule_test.dart`（更新 tag fallback 测试）
- 修改：`legado_app/docs/js_engine_platform_availability.md`（E4 章节更新，E5 依赖校正）
- 修改：`migration_docs/known_differences.md`（D108/D109/D110 更新，新增 D111）
- 修改：`migration_docs/risk_register.md`（R41 更新）
- 修改：`migration_docs/migration_progress.md`（本记录）

### 新增测试
- getSource 快照包含安全的书源名称
- getTag 无显式 tag 时返回 source.tag（= bookSourceName）
- getTag 不再用 bookSourceUrl 代替 bookSourceName
- getTag source name 为空时按 Android ruleName fallback
- getTag source/context 均为空时返回 null
- getTag source 为 null 但有 ruleName 时返回 ruleName
- context.tag 回退到 ruleName（对齐 Android AnalyzeRule.getTag）
- context.tag source 和 ruleName 均为空时返回 null
- context.tag source 为 null 时回退到 ruleName

### 执行命令及结果
- `flutter pub get`（成功）
- `dart format lib test integration_test tool`（0 changed）
- `flutter analyze`（成功，2 info-level lints about prefer_initializing_formals，无 error）
- `flutter test`（成功，1157 passed, 2 skipped，较 E4 基线 1152 新增 5 个测试）
- `dart run tool/check_module_boundaries.dart`（成功，module boundaries: OK）
- `git diff --check`（成功）
- 未执行 build_runner（E4-fix 无 drift/freezed codegen）
- 未修改原 Android 项目
- 未生成二进制报告
- 风险：低（getTag 已对齐 Android；toURL 使用 D6 统一 URL 工具；getSource 新增 bookSourceName 字段向后兼容）

## E4-fix2 执行记录（done）

- 完成时间：2026-07-13
- 范围：清理 analyze lint（prefer_initializing_formals）、修复 known_differences/risk_register 编号冲突（C10 合并后 D102-D106 / R38-R40 被 C10 占用）
- base：0c8cf5c12（fix: align E4 source tag semantics）

### 修复内容

1. **flutter analyze lint 修复（2 个 info → 0 issues）**：
   - `analyze_rule_context.dart:51` — `String? ruleName` + `: _ruleName = ruleName` 改为 `this._ruleName`
   - `analyze_rule_source.dart:72` — `String? tag` + `: _tag = tag` 改为 `this._tag`
   - 不改变行为，仅使用 initializing formal 语法

2. **known_differences.md 编号顺延**（C10 占用 D102-D106）：
   - E4 原 D102 → D107（@JavascriptInterface 注解覆盖范围）
   - E4 原 D103 → D108（getSource 返回 map 快照）
   - E4 原 D104 → D109（getTag fallback 对齐 Android ruleName，已修复）
   - E4 原 D105 → D110（toURL 使用 D6 URL 工具）
   - E4 原 D106 → D111（AnalyzeRuleSource 新增 bookSourceName 字段）

3. **risk_register.md 编号顺延**（C10 占用 R38-R40）：
   - E4 原 R38 → R41（getSource 返回 map 快照限制 JS 方法调用）
   - E4 原 R39 → R42（getTag fallback 错误，已修复）

4. **交叉引用更新**：
   - migration_progress.md 中 E4/E4-fix 风险行引用 D103→D108、D104→D109、D105→D110
   - migration_progress.md 中 E4-fix 修改文件清单 D103/D104/D105/D106 → D108/D109/D110/D111、R38→R41
   - risk_register.md R41 状态行 D103/D106 → D108/D111
   - risk_register.md R42 状态行 D104 → D109
   - js_engine_platform_availability.md 差异记录行 D103/D104/D105/D106 → D108/D109/D110/D111
   - js_core_extensions.dart 注释 D102→D107、D103→D108、D104→D109、D105→D110
   - js_extension_context.dart 注释 D104→D109
   - js_url.dart 注释 D105→D110
   - analyze_rule_context.dart 注释 D104→D109
   - analyze_rule_source.dart 注释 D104→D109
   - e4_javascript_interface_audit_test.dart 注释 D102→D107

### 验证结果
- `flutter pub get`（成功）
- `dart format lib test integration_test tool`（0 changed）
- `flutter analyze`（No issues found!）
- `flutter test`（1157 passed, 2 skipped）
- `dart run tool/check_module_boundaries.dart`（module boundaries: OK）
- `git diff --check`（成功）
- D 编号重复检查：`grep -oE '^### \[D[0-9]+\]' | sort | uniq -d` 无输出
- R 编号重复检查：`grep -oE '^### R[0-9]+\.' | sort | uniq -d` 无输出
- 未修改原 Android 项目
- 未生成二进制报告

## E5 执行记录（done）

- 完成时间：2026-07-16
- 范围：JsExtensions 网络与 Cookie 方法（8 方法含重载）
- base：79c29569b（Merge branch 'fix/review-remaining-p2' into dev-0.1.0）

### Android 方法复核

只读核对原 Android 源码，记录全部签名与重载：

| 方法 | Android 签名 | @JavascriptInterface | E5 实现 |
|---|---|---|---|
| ajax | `fun ajax(url: Any): String?` / `fun ajax(url: Any, callTimeout: Long?): String?` | 无（Rhino 暴露所有 public） | 异步，通过 AnalyzeUrl + dio |
| ajaxAll | `fun ajaxAll(urlList: Array<String>): Array<StrResponse>` / `fun ajaxAll(urlList: Array<String>, skipRateLimit: Boolean): Array<StrResponse>` | 无 | 有界 worker + ConcurrentRateLimiter，保持输入顺序 |
| ajaxTestAll | `fun ajaxTestAll(urlList: Array<String>, timeout: Int): Array<StrResponse>` / `fun ajaxTestAll(urlList: Array<String>, timeout: Int, skipRateLimit: Boolean): Array<StrResponse>` | 无 | 有界 worker + per-request timeout/callTime 错误码 |
| connect | `fun connect(urlStr: String): StrResponse` / `fun connect(urlStr: String, header: String?): StrResponse` / `fun connect(urlStr: String, header: String?, callTimeout: Long?): StrResponse` | 无 | AnalyzeUrl + dio，返回完整 StrResponse |
| get | `fun get(urlStr: String, headers: Map<String, String>): Connection.Response` / `fun get(urlStr: String, headers: Map<String, String>, timeout: Int?): Connection.Response` | 无 | dio GET，对齐 Jsoup.connect |
| head | `fun head(urlStr: String, headers: Map<String, String>): Connection.Response` / `fun head(urlStr: String, headers: Map<String, String>, timeout: Int?): Connection.Response` | 无 | dio HEAD |
| post | `fun post(urlStr: String, body: String, headers: Map<String, String>): Connection.Response` / `fun post(urlStr: String, body: String, headers: Map<String, String>, timeout: Int?): Connection.Response` | 无 | dio POST |
| getCookie | `fun getCookie(tag: String): String` / `fun getCookie(tag: String, key: String?): String` | 有 | CookieStore.getCookie / getKey |

### 网络层复用

- D1 dio 网络骨架：`createDio()` 创建预配置 Dio 实例
- D2 interceptors：NetworkLogInterceptor / ExceptionInterceptor / RetryInterceptor / HeaderInterceptor / DecompressInterceptor / CookieInterceptor
- D3 CookieStore：`CookieStore.getCookie(tag)` / `CookieStore.getKey(tag, key)`
- D4 proxy/TLS：`ProxyConfig` + `TlsConfig.defaultConfig`（信任所有证书）
- D6 AnalyzeUrl：`AnalyzeUrl.parseAsync()` 通过真实 QuickJS 解析含 JS 的 URL 规则

### Cookie 行为

- `enabledCookieJar = true` 时，dio 请求自动注入 CookieInterceptor
- CookieInterceptor 从 CookieStore 读取 cookie 并注入到请求 header
- 响应 Set-Cookie 自动保存到 CookieStore
- `getCookie(tag)` 读取 tag 对应 URL 的 cookie
- `getCookie(tag, key)` 读取指定 cookie 值
- 无 CookieStore 时 `getCookie` 抛 `cookieError`

### QuickJS bridge

- `ScriptHostBridge` 提供 async invoke 与 per-evaluation cancel lifecycle
- `FlutterJsScriptEngine` 使用 Promise 承载 Dart/Dio I/O；执行前用固定版本 Acorn + Astring 做 ESTree 结构化转换和 async 传播，不再使用词法/正则近似转换
- `StrResponse`/`Connection.Response` 在 JS 侧提供 `body()`/`code()`/`headers()` 等可调用接口
- evaluation 入队与启动均检查生命周期；timeout、channel cleanup 和 runtime dispose 会 reject 已运行及排队任务，并取消同批全部 Dio `CancelToken`
- 未经改写的默认书源同形脚本已在真实 QuickJS 执行

### 错误模型

新增 `JsExtensionErrorKind`：
- `networkError`：连接失败
- `timeout`：超时
- `httpError`：非 2xx 响应
- `cookieError`：Cookie 操作失败
- 错误消息不包含 Cookie/密码/Authorization/正文

### 本地 HTTP 测试

使用 `dart:io HttpServer` 创建本地测试服务器，覆盖：
- GET / POST / HEAD / redirect / 非 2xx
- query / form / JSON body
- 自定义 header
- timeout / connection failure
- Cookie 写入 / 回传 / 按 URL 获取
- ajaxAll 多请求 / 顺序 / 首错传播并取消剩余请求；ajaxTestAll 逐项错误包装
- QuickJS 真实调用 java.ajax/get/post/getCookie
- Android 同步调用：connect().body()、ajaxAll().map(...)、ajax、getCookie；覆盖嵌套、函数/箭头函数、模板表达式、别名、静态计算属性、短路/三元、try/catch、ASI 与已有 Promise/await
- 固定字节 fixture 与真实 HTTP 覆盖 UTF-8/ISO-8859-1/GBK/GB18030/Big5 检测、非法/截断字节替换及非 UTF-8 请求参数
- Map/嵌套 Map/List/null/raw/form POST body
- timeout/channel cleanup/dispose 对真实慢请求的 CancelToken 取消
- 两个上下文 Cookie/参数不串数据
- 敏感信息不进入错误文本
- 未实现方法明确失败

### 修改文件
- `legado_app/lib/js_engine/script_engine.dart`：ScriptHostBridge 接口扩展 async 方法
- `legado_app/lib/js_engine/impl/flutter_js_script_engine.dart`：Promise 桥接、AST 转换与 evaluation 生命周期实现
- `legado_app/lib/js_engine/extensions/js_core_extensions.dart`：asyncMethodNames 空集
- `legado_app/lib/js_engine/extensions/js_extension_context.dart`：enabledCookieJar 字段
- `legado_app/lib/js_engine/extensions/js_extension_error.dart`：新增 network/timeout/http/cookie 错误类型
- `legado_app/lib/js_engine/extensions/extensions.dart`：导出 js_network_extensions
- `legado_app/migration_docs/known_differences.md`：D112-D117
- `legado_app/migration_docs/risk_register.md`：R43-R45
- `legado_app/docs/js_engine_platform_availability.md`：E5 实测记录

### 新增文件
- `legado_app/lib/js_engine/extensions/js_network_extensions.dart`：JsNetworkExtensions 实现
- `legado_app/assets/js_runtime/`：固定版本 Acorn/Astring 与 E5 ESTree 转换器（含许可证）
- `legado_app/lib/js_engine/impl/js_ast_runtime_sources.dart`：构建时内嵌的 AST runtime 源码
- `legado_app/test/js_engine/extensions/js_network_extensions_test.dart`：单元测试

### 验证结果
- `flutter pub get`（成功）
- `dart format lib test integration_test tool`（1 changed: test file）
- `flutter analyze`（No issues found!）
- `flutter test`（1346 passed, 1 skipped）
- `dart run tool/check_module_boundaries.dart`（module boundaries: OK）
- `git diff --check`（成功）
- 真实 QuickJS 网络 bridge 测试已执行（LIBQUICKJSC_TEST_PATH 设置）
- 未修改原 Android 项目
- 未生成二进制报告

## C11 执行记录（done）
- 备份格式：ZIP v2，精确包含 manifest、16 张表 NDJSON 和 normal settings；所有 entry 使用 STORE，格式见 `legado_app/docs/backup_format.md`。
- 内存：16 表按完整唯一主键稳定分页导出（正文每页 1 行）、ZIP 逐 entry 写入、应用层最多 64 KiB 分块校验、NDJSON 逐行/最多 64 行或 4 MiB 分批恢复；序列化数据有界且不随书库大小线性增长，不对 Dart/Drift/archive 对象总内存作 8 MiB 上限声明。
- 快照：16 张表在同一 Drift/SQLite transaction snapshot 导出，settings 在该事务末尾读取。
- 恢复：完整替换；反向 FK 删除、正向插入、settings 写入均由一个数据库事务协调，settings 使用原状态补偿回滚。
- 安全：写入和恢复统一 256 MiB 单 entry 上限；拒绝路径穿越、绝对路径、重复/大小写碰撞、特殊/压缩/加密 entry、local/central header 不一致、未声明文件、checksum 错误及声明或实际流式字节尺寸/数量越界。
- 数据协议：BigInt 使用十进制字符串；DateTime、bool、enum、nullable、Unicode、空字符串均有 round-trip 测试。
- 范围：不实现 WebDAV/UI，不修改 schemaVersion，不备份 secure/outOfScope/deferred/deprecated 设置。
