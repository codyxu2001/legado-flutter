---
name: android-source-inventory
description: Use this skill when analyzing an Android project before migrating it to a cross-platform Flutter app. It inventories Gradle modules, AndroidManifest entries, app startup flow, Activities, Fragments, custom Views, XML layouts, resources, networking, storage, permissions, services, receivers, providers, SDKs, Android-only behaviors, and evaluates whether each capability can be supported on Android, iOS, Windows, macOS, and Linux/Ubuntu.
---

# Android 源码盘点 Skill

本 skill 服务于“Android 项目一比一迁移为支持 Android、iOS、Windows、macOS、Linux/Ubuntu 的 Flutter 项目”。它只做**盘点与可行性判断**，不写 Flutter 代码，不重构 Android 代码，不执行迁移。

## 使用时机

在迁移的最开始阶段使用。当需要回答“这个 Android 项目到底有哪些结构、页面、资源、网络、存储、平台能力、SDK，以及它们能否在五个目标平台上等价实现”时调用本 skill。

典型触发场景：

- 用户要求“盘点 Android 项目”“分析原项目结构”“列出所有页面/能力”。
- 作为 `android-to-flutter-orchestrator` 第一阶段被调用。
- 在写任何 Flutter 代码或迁移计划之前。

## 目标

为整个迁移建立事实基线：

1. 完整盘点 Android 项目结构、页面、资源、架构、数据层、平台能力、SDK。
2. 对每一个 Android 原能力，判断在 Android / iOS / Windows / macOS / Linux/Ubuntu 上的可行性。
3. 把不确定项与高风险项写入风险登记表。

## 工作流程

### 1. 盘点 Gradle 结构

读取并记录：

- `settings.gradle` / `settings.gradle.kts`（include 的模块、pluginManagement、dependencyResolutionManagement）。
- root `build.gradle` / `build.gradle.kts`。
- app/module `build.gradle`（每个模块）。
- `buildSrc`。
- convention plugins。
- version catalogs（`gradle/libs.versions.toml`）。
- productFlavors。
- buildTypes。
- 自定义 Gradle 任务、签名配置、ABI 拆分。

### 2. 盘点 Android 入口

- `AndroidManifest.xml`（application 节点、所有组件声明、权限、meta-data）。
- Application class（初始化逻辑、SDK 初始化顺序、注册的回调）。
- MainActivity / launcher activity。
- deep links / app links。
- intent filters。
- exported components（exported=true 的 activity/service/receiver/provider）。

### 3. 盘点页面与 UI

- Activity（每个页面）。
- Fragment。
- Dialog。
- BottomSheet。
- custom View。
- XML layout（`res/layout`）。
- RecyclerView Adapter / ListAdapter / PagingAdapter。
- ViewBinding / DataBinding。
- Compose screen，如果存在（记录 composable 树与状态持有）。

### 4. 盘点资源

- drawable / mipmap。
- color（状态颜色、选择器）。
- dimen。
- style / theme。
- font。
- animation / animator。
- raw。
- assets。

### 5. 盘点架构

- 架构模式：MVI / MVVM / MVP。
- Repository / UseCase / ViewModel。
- Coroutine（作用域、调度器、异常处理）。
- Flow / StateFlow / SharedFlow。
- LiveData。
- RxJava（如有）。
- DI 框架：Hilt / Dagger / Koin（记录注入图、@Module、@Provides、Scope）。

### 6. 盘点数据层

- HTTP 客户端：Retrofit / OkHttp / Volley / 自研 HTTP。
- interceptor（日志、鉴权、签名、重试、缓存）。
- 请求签名算法。
- 加密 / 解密（对称/非对称、算法、密钥存储）。
- BaseUrl 切换逻辑。
- 错误码映射。
- 本地存储：SharedPreferences / DataStore / Room（实体、DAO、迁移）。
- 文件缓存（目录、清理策略）。

### 7. 盘点平台能力

逐项记录：权限、Service、BroadcastReceiver、ContentProvider、WorkManager、AlarmManager、Notification、WebView、文件选择、相机/相册、Push、登录、支付、广告、埋点、崩溃收集。

### 8. 全平台可行性判断

对**每一个** Android 原能力，按以下模板记录（写入 `platform_capability_inventory.md`）：

```text
Android 原能力：
源文件：
是否纯 Dart 可实现：
是否需要 Flutter plugin：
是否需要 MethodChannel：
是否支持 Android：
是否支持 iOS：
是否支持 Windows：
是否支持 macOS：
是否支持 Linux/Ubuntu：
风险：
替代方案：
```

证据来源必须是实际读取的源文件。读不到证据的项标记为“待确认”。

### 9. 汇总风险

把“待确认”“跨平台实现困难”“依赖闭源 SDK”“依赖平台独有能力”的项写入 `risk_register.md`。

## 必须输出的文档

```text
migration_docs/android_inventory.md
migration_docs/risk_register.md
migration_docs/platform_capability_inventory.md
```

`android_inventory.md` 结构建议：Gradle 结构 / 入口 / 页面与 UI / 资源 / 架构 / 数据层 / 平台能力 / SDK 集成，每节列出实际发现的文件路径与关键事实。

## 禁止事项

- 不要写 Flutter 代码。
- 不要重构 Android 代码。
- 不要凭经验猜测行为；所有结论必须有源文件证据。
- 找不到证据的地方必须标记为“待确认”，不得编造。
- 不要跳过任何一个 Android 平台能力类别。
- 不要在本阶段就下“某平台不支持”的最终结论——本阶段只盘点与初判。

## 验收标准

- Android 项目结构、页面、资源、网络、存储、平台能力、SDK 集成均被盘点，且每项有源文件路径。
- 每个关键 Android 能力都有 Android / iOS / Windows / macOS / Linux/Ubuntu 的可行性判断。
- 不确定项都进入 `risk_register.md`，并标注“待确认”。
- `platform_capability_inventory.md` 覆盖全部平台能力，模板字段无空缺（无证据处写“待确认”）。
