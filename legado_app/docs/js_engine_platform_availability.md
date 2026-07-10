# JS 引擎平台可用性

> E2 产出：flutter_js 五平台实测记录。
> 范围：仅记录 flutter_js / QuickJS / JavaScriptCore 可用性，不涉及 JsExtensions。

## flutter_js 0.8.7

- 包：`flutter_js: ^0.8.1`（实际解析 0.8.7）
- 运行时：
  - Android：QuickJS via Dart FFI
  - iOS：JavaScriptCore（系统内置）
  - macOS：JavaScriptCore（系统内置）
  - Windows：QuickJS via FFI
  - Linux：QuickJS via FFI

## E2 实测结论

| 平台 | 状态 | 验证方式 | 说明 |
|---|---|---|---|
| Linux | ❌ build 失败 | flutter build linux --debug | tray_manager 缺 ayatana-appindicator3-0.1 系统依赖，构建失败，QuickJS FFI .so 未生成。flutter test 10 测试 skip。 |
| Android | 🧪 未验证 | — | 当前 Linux 环境无 Android SDK/NDK |
| iOS | 🧪 未验证 | — | 当前 Linux 环境无法构建 iOS |
| macOS | 🧪 未验证 | — | 当前 Linux 环境无法构建 macOS |
| Windows | 🧪 未验证 | — | 当前 Linux 环境无法构建 Windows |

## 接入架构

```
ScriptEngine（抽象接口）
├── FlutterJsScriptEngine（flutter_js 适配）
│   ├── eval / call / compile / bindObject / onLog / dispose
│   ├── probe() → ScriptEngineCapability
│   └── tryCreate() → FlutterJsScriptEngine? (null on FFI failure)
└── MockScriptEngine（测试用，内存存储）

ScriptEngineFactory
├── create(mode: auto) → 优先 flutter_js，不可用回退 mock
├── create(mode: flutterJs) → flutter_js，不可用回退 mock（forceFlutterJs=true 时抛异常）
├── create(mode: mock) → 强制 mock
└── probeCapability() → ScriptEngineCapability

ScriptEngineCapability
├── available: bool（runtime 可用且 eval 1+1=2）
├── platform: String
├── runtimeName: String（QuickJsRuntime2 / JavascriptCoreRuntime）
├── unavailableReason: String?（FFI 库缺失等）
└── probeResult: String?（eval 结果）
```

## 后续验证建议

1. **Linux**：安装 `ayatana-appindicator3-0.1`（`sudo apt install libayatana-appindicator3-dev`），重新 `flutter build linux --debug` 生成 .so，设置 `LIBQUICKJSC_TEST_PATH`，运行 `flutter test` 验证真实 JS 执行。
2. **Android**：在 Android Studio / Flutter 环境构建 APK，验证 QuickJS FFI 加载。
3. **iOS/macOS**：在 macOS 环境构建，验证 JavaScriptCore。
4. **Windows**：在 Windows 环境构建，验证 QuickJS FFI + PATH 配置。

## Fallback 方案

若某平台 flutter_js 不可用：
- ScriptEngineFactory auto 模式自动回退 MockScriptEngine（不执行真实 JS）
- 后续可自研 `legado/js_engine` 原生桥（MethodChannel + EventChannel）
- Dart 侧 ScriptEngine 接口不变，业务代码无感知
