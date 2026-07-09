# Kotlin/Java → Dart 映射规则

> 阶段：第四阶段（kotlin-to-dart-mapping）
> 目标：把 Kotlin/Java 业务逻辑映射为平台无关 Dart，保留 nullability/默认值/错误分支/异步语义。
> 核心约束：Repository/UseCase/Model/State 不依赖平台 API；平台差异经抽象接口隔离；业务层不直接 import dart:io（除经架构确认）。

## 1. 类型映射

| Kotlin/Java | Dart | 说明 |
|---|---|---|
| `data class X(var a: T, val b: U?)` | `class X { final T a; final U? b; ... copyWith/fromJson/toJson }`（freezed） | 保留可空/默认值；用 freezed 生成 ==/hashCode/copyWith |
| `data class X(...)` 带默认值 | 命名参数默认值 `{required T a, U? b, int c = 0}` | 默认值一一对应 |
| `sealed class` / `sealed interface` | `sealed class` + 工厂 / freezed union | 用 `switch` 模式穷尽 |
| `enum class E(val v: Int)` | `enum E { a(1), b(2); final int v; const E(this.v);}`（enhanced enum） | 带属性 enum |
| `T?` nullable | `T?` + null-safety | 禁止静默去空 |
| `lateinit var` | `late` / 必填参数 | 注意初始化时序 |
| `val` 只读 | `final` | — |
| `List<T>` | `List<T>` | 注意可变/不可变（用 `final List` 或 `IList`） |
| `Map<K,V>` | `Map<K,V>` | — |
| `Pair<A,B>` | record `(A, B)` 或 class | — |
| `Any` | `Object?` | — |
| `Unit` | `void` / `Future<void>` | — |
| `Int/Long` | `int` | 注意 64 位（drift 用 Int64） |
| `Double/Float` | `double` | — |
| `Boolean` | `bool` | — |
| `String` | `String` | — |
| `ByteArray` | `Uint8List` | — |
| `LocalDate` | `DateTime`（date 部分） | 待确认：日期库选型（自研或 clock） |

## 2. 异步映射

| Kotlin | Dart | 说明 |
|---|---|---|
| `suspend fun f(): T` | `Future<T> f()` | 调度器差异：Android Main/IO → Dart 单线程 + Isolate |
| `CoroutineScope` | 生命周期绑定 Controller/Service（dispose 取消订阅） | — |
| `launch{}` / `async{}` | `Future` / `Future.microtask` | — |
| `Dispatchers.IO` | `compute`/Isolate（CPU 密集） | IO 用 Future（非阻塞） |
| `Flow<T>` | `Stream<T>` | — |
| `StateFlow<T>` | `StateNotifier`/`AsyncValue`/`BehaviorSubject` | 初始值 + 状态 |
| `SharedFlow<T>` | `StreamController.broadcast` | 无初始值 |
| `LiveData<T>` | `Notifier` state / `ValueListenable` | 生命周期感知由 Riverpod autoDispose 替代 |
| `suspendCancellableCoroutine` | `Completer` | — |
| `withContext(Dispatchers.IO)` | `compute`/Isolate 或直接 Future | Dart 单线程模型差异 |
| `delay` | `Future.delayed` | — |

> 取消语义：Kotlin 结构化并发 → Dart 需显式 `Cancelable`/`Future` 配合 dispose；阅读/搜索/播放任务需可取消。

## 3. 架构层映射

| Kotlin | Dart | 说明 |
|---|---|---|
| `Repository`（abstract/impl） | `abstract class Repository` + impl | 边界保留；平台数据源经抽象注入 |
| `UseCase` | `class UseCase { Future<T> call(...) }` | 可注入 Repository |
| `ViewModel` | `Notifier`/`AsyncNotifier`（Riverpod） | 状态 + 方法 |
| `@Inject`/Hilt Module | Riverpod provider / get_it register | 无 Hilt，DI 由 Riverpod/get_it |
| `@Singleton` | get_it singleton / Riverpod provider | — |
| `@Parcelize` | 无对应（Flutter 无 Parcel） | 跨页传参用对象/路由参数，不再需 Parcel |

## 4. 网络映射

| Kotlin/Android | Dart | 说明 |
|---|---|---|
| OkHttp `okHttpClient` | dio `Dio` | Interceptor 体系对齐 |
| `Interceptor` | dio `Interceptor` | — |
| `DecompressInterceptor` | dio Interceptor（自动解压 + 自定义） | — |
| `OkHttpExceptionInterceptor` | dio `onError` | — |
| `CookieJar`（无） | dio_cookie_jar `CookieJar` | 持久化到 drift |
| Retrofit interface | typed API client（手写） | 本项目无 Retrofit |
| `RequestBody`/`ResponseBody` | `RequestBody`/`ResponseBody`（dio） | — |
| `StrResponse` | `StrResponse` class | 保留 body/headers/code |
| `AnalyzeUrl` | `AnalyzeUrl` | URL/请求规则解析 |
| hutool-crypto `SymmetricCrypto` | `pointycastle`/`encrypt` | 算法/签名一比一对齐 |
| `JsEncodeUtils` | `JsEncodeUtils`（Dart） | 同名 API |
| Cronet `CronetInterceptor` | （降级）dio 或 native_dio_adapter | 桌面降级（D01） |

## 5. 存储映射

| Kotlin/Android | Dart | 说明 |
|---|---|---|
| Room `@Entity` | drift `Table` class | 字段/类型/默认值/TypeConverter 对应 |
| Room `@Dao` | drift `@DriftAccessor` DAO | 查询语义对齐 |
| Room `@TypeConverters` | drift `TypeConverter` | JSON/枚举/嵌套 |
| Room `Migration` | drift `Migration`（Migrator） | v1..v89 逐条翻译 |
| Room `@PrimaryKey` | drift `primaryKey` | — |
| `@ColumnInfo(defaultValue=)` | drift `Column.withDefault()` | — |
| SharedPreferences `getPrefBoolean/...` | `shared_preferences` 封装 | 键名/默认值一一对应 |
| `PreferKey` | `PreferKey` 常量 | — |
| `AppConfig`/`ReadBookConfig` | `AppConfig`/`ReadBookConfig`（Riverpod provider） | — |
| `BackupAES`（AES） | `encrypt`/pointycastle AES | 一比一对齐 |
| `AppWebDav` + `lib/webdav` | `webdav_client`（dio+xml 自研） | — |

## 6. JS 引擎映射

| Kotlin/Android | Dart | 说明 |
|---|---|---|
| `RhinoScriptEngine`（com.script） | `ScriptEngine` 抽象 + impl | 不绑平台 |
| `ScriptEngine.eval/compile` | `ScriptEngine.eval/compile` | — |
| `RhinoWrapFactory.register` | `bindObject`（Dart↔JS 对象桥） | — |
| `NativeBaseSource` | `NativeBaseSource`（Dart） | JS 侧 Source 对象 |
| `JsExtensions`（102 方法） | `JsExtensions` 接口 + impl | 一比一签名 |
| `evalJS(jsStr, result)` | `evalJs(jsStr, {result})` | 宿主 API 经 JsExtensions 注入 |
| `Coroutine` 协程桥 | `Future` + bindings | JS 调异步宿主方法 |
| `ReadOnlyJavaObject` | 只读对象桥 | 规则类只读 |

## 7. 服务/Receiver/Provider 映射

| Kotlin/Android | Dart | 说明 |
|---|---|---|
| `Service`（前台） | `BackgroundTaskService` 抽象 | 前台服务/BGTask/桌面常驻 |
| `BroadcastReceiver` | `EventChannel`/Stream + 平台 | 事件接收 |
| `ContentProvider` | `ExternalApiService` 抽象 | 对外 API（IPC） |
| `WorkManager` | `BackgroundTaskService` | 后台任务 |
| `AlarmManager` | 平台定时（BackgroundTaskService） | — |
| `Notification`/`NotificationChannel` | `NotificationService`（flutter_local_notifications） | — |
| `TileService`（QS） | 仅 Android bridge | 桌面托盘替代（D03） |
| `MediaButtonReceiver` | `MediaSessionService` EventChannel | 媒体键 |

## 8. Web 服务映射

| Kotlin/Android | Dart | 说明 |
|---|---|---|
| `NanoHTTPD` | `shelf` | HTTP 服务 |
| `nanohttpd-websocket` | `shelf_web_socket` | WebSocket |
| `HttpServer.serve` | `shelf_io.serve` | — |
| `BookSourceController`（API） | shelf Route/Handler | 对齐 |
| `AssetsWeb`（assets/web） | `shelf_static`/assets | Vue 控制台复用 |

## 9. 错误处理映射

| Kotlin | Dart | 说明 |
|---|---|---|
| `try{}catch(e){}` | `try{}catch(e){}` | — |
| 自定义 Exception 层级 | `AppException` 层级 | 见 flutter_architecture §9 |
| `Result<T>`（自研） | `Result<T>`/`AsyncValue` | success/failure |
| `LiveEventBus` 错误事件 | 事件 Stream | — |
| 错误码 → 文案 | `errorCodes` map | 一比一 |

## 10. 默认值/nullability/错误分支保留要求
- **nullability**：Kotlin `?` → Dart `?`，禁止 `!` 强解空（除经确认）。
- **默认值**：构造默认值一一对应，不得丢。
- **错误分支**：catch 分支全部翻译，不得简化为吞异常。
- **API 协议**：路径/方法/参数/签名/返回结构不变。
- **Repository 边界**：方法签名/返回类型不变；数据源可换。

## 11. 平台无关性约束（强制）
1. Repository/UseCase/Model/State 不得 import Android-only 或 `dart:io`（路径用 path 包；文件/权限经 FileService）。
2. 平台差异经抽象接口（platform/services）。
3. conditional import 必须注明原因与覆盖平台。
4. JS 引擎/WebView/媒体/通知/后台/文件/托盘/窗口 必须经 service 抽象。
5. 核心业务层（rule_engine/reader_engine/manga_engine/models/repositories/domain）必须可在无平台 plugin 下单测。

## 12. 待确认
- 64 位整数跨平台（drift Int64 vs JS number）。
- LocalDate/DateTime 日期语义（阅读记录、章节时间）。
- Kotlin 内联函数/扩展函数的逐个翻译策略。
- 协程结构化并发的取消传播在 Dart 的等价实现（搜索/预下载）。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。映射规则不变；以下映射项标 out-of-scope。
- Service/Receiver/Provider 映射中：TTSReadAloudService/HttpReadAloudService/BaseReadAloudService/TTS、AudioPlayService、VideoPlayService、MediaButtonReceiver(音视频)、MediaSession → out-of-scope（不迁移）。
- 朗读协程桥/UtteranceProgressListener → out-of-scope。
- `t2s/s2t`（JsExtensions 简繁转换）**保留**（非 TTS）。
- 其余映射（网络/Room/Flow/Repository/UseCase/ViewModel/Rhino→js_engine）保留。
