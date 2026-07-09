---
name: kotlin-to-dart-mapping
description: Use this skill when converting Kotlin or Java Android business logic into platform-independent Dart while preserving behavior. It maps data classes, sealed classes, coroutines, Flow, LiveData, repositories, use cases, DI, JSON models, exceptions, nullability, async behavior, error handling, and platform abstractions for Android, iOS, Windows, macOS, and Linux/Ubuntu.
---

# Kotlin/Java 到 Dart 映射 Skill

本 skill 服务于“Android 项目一比一迁移为支持 Android、iOS、Windows、macOS、Linux/Ubuntu 的 Flutter 项目”。它把 Kotlin/Java 业务逻辑映射为**平台无关**的 Dart，不写 Flutter Widget，不改产品逻辑。

## 使用时机

- 在 `android-source-inventory` 与 `android-ui-parity` 之后使用。
- 当需要把数据模型、Repository、UseCase、ViewModel、网络层、存储、异常处理、埋点从 Kotlin/Java 翻译到 Dart 时调用。
- 作为 `android-to-flutter-orchestrator` 第四阶段（Flutter 架构设计）被调用。
- 当用户要求“映射 data class”“翻译 Repository”“Flow 怎么转 Dart”“DI 怎么办”时。

## 目标

产出一份从 Kotlin/Java 到 Dart 的逐项映射规范，确保：

1. 业务逻辑行为一比一保留（nullability、默认值、错误分支、异步语义）。
2. 核心业务层（Model / Repository / UseCase / State）平台无关，可同时服务 Android、iOS、Windows、macOS、Linux/Ubuntu。
3. 平台差异通过抽象接口隔离，业务层不直接依赖平台 API。

## 工作流程

逐项覆盖以下映射，每项给出 Kotlin/Java 原文片段 → Dart 目标片段 → 行为差异说明：

1. `data class` → Dart model（含 `copyWith`、`==`/`hashCode`、`fromJson`/`toJson`）。
2. `sealed class` / `sealed interface` → Dart sealed class 或 union-like model（含 `when`/`switch` 模式）。
3. `enum` 映射（含带属性的 enum、`valueOf` 容错）。
4. nullable 类型映射（保留 `?`，禁止静默去空）。
5. 默认值映射（构造参数默认值、`@JvmOverloads`）。
6. `suspend fun` → `Future`（标注调度器、取消语义差异）。
7. `Flow` / `StateFlow` / `SharedFlow` → `Stream` 或状态管理方案（Riverpod / Bloc / ValueNotifier，选型需说明）。
8. `LiveData` → Flutter 侧状态（可观察对象）。
9. Repository 映射（接口边界、缓存策略、错误传播）。
10. UseCase 映射（调用约定、参数封装、返回类型）。
11. ViewModel 映射（生命周期、状态持有、清理）。
12. Retrofit API interface → Dart HTTP client interface（标注请求方法、路径、查询、body、header、返回类型）。
13. OkHttp interceptor → Dart interceptor 链（日志、鉴权、签名、重试、缓存）。
14. 请求签名、加密、编码逻辑映射（算法、密钥来源、编码方式必须一比一，注意 `dart:crypto` / `pointycastle` 选型与平台无关性）。
15. SharedPreferences / DataStore / Room → Dart 持久化抽象（接口 + 平台实现，标注 Hive/Isar/sqflite/drift 选型与全平台支持）。
16. Hilt / Dagger / Koin → Dart DI 方案（Riverpod / get_it / injectable，标注 Scope 与生命周期）。
17. 异常处理映射（try/catch、自定义异常层级、`Result` 模式）。
18. 错误码和用户提示映射（错误码 → 文案 → 是否重试 → 是否上报）。
19. 日志和埋点映射（日志接口抽象、埋点事件清单、上报时机）。

### 平台无关性约束

1. Repository、UseCase、Model、State **不得**依赖 Android-only API。
2. 平台差异必须通过抽象接口隔离（定义 `interface`/`abstract class`，实现放 platform adapter）。
3. 业务层**不能**直接 `import 'dart:io'`，除非经过架构确认并记录原因（如路径拼接可用 `path` 包替代）。
4. 文件、权限、通知、WebView、deeplink、剪贴板等必须通过 platform service 抽象。
5. 对不同平台的实现放在 platform adapter / service 层。
6. 如果使用 conditional import，必须写明原因和覆盖平台。

## 必须输出的文档

```text
migration_docs/kotlin_dart_mapping.md
migration_docs/model_mapping_table.md
migration_docs/repository_mapping_table.md
migration_docs/platform_abstraction_plan.md
```

- `kotlin_dart_mapping.md`：上述 1–19 逐项映射规范与差异说明。
- `model_mapping_table.md`：Kotlin 类 ↔ Dart 类 ↔ 字段 ↔ nullability ↔ 默认值 ↔ JSON key。
- `repository_mapping_table.md`：Repository/UseCase/ViewModel ↔ Dart 对应 ↔ 依赖接口。
- `platform_abstraction_plan.md`：每个平台能力 → 抽象接口 → 五平台实现位置 → conditional import 说明。

## 禁止事项

- 不要把业务逻辑塞进 Flutter Widget。
- 不要丢弃 nullability。
- 不要丢弃默认值。
- 不要丢弃错误分支。
- 不要擅自改变 API 协议（路径、方法、参数、签名、返回结构必须一致）。
- 不要擅自改变 Repository 边界。
- 不要让业务层直接依赖 Android-only API 或未经确认的 `dart:io` 调用。
- 不要只写 Android 实现，必须给出五平台实现位置或抽象方案。

## 验收标准

- Kotlin/Java 到 Dart 的类型、状态、异步、错误、Repository、UseCase、ViewModel 映射清晰，每项有原文片段与目标片段。
- 平台差异通过抽象层隔离，业务层无平台依赖。
- 核心业务层可以服务于 Android、iOS、Windows、macOS、Linux/Ubuntu（通过 platform adapter 注入实现）。
- nullability、默认值、错误分支全部保留，无静默丢失。
