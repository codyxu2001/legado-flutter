# 平台 API 契约 — Platform Channel Contracts

> 阶段：第五阶段（flutter-platform-bridge）
> 目标：可直接实现的 MethodChannel/EventChannel/PlatformView 接口契约。
> 命名规范：MethodChannel `legado/<service>`；EventChannel `legado/<service>/<event>`；PlatformView `legado/<service>_view`。
> 数据格式：MethodChannel 参数/返回用 JSON（Map/List/String/Int/Double/Bool）；Int64 经 JS 边界用 String；错误用 PlatformException(code, message, details)。
> 状态：flutter_js/flutter_inappwebview 桌面待实测；实测可用则对应 Channel 不需自研（标注“plugin 内部”）。

## 通用错误码规范
- 每个方法失败抛 `PlatformException(code=<SERVICE_ERR_CODE>, message, details={...})`。
- 通用 code 前缀：`JS_*`(js_engine) / `WV_*`(webview) / `MS_*`(media_session) / `BG_*`(background_task) / `FS_*`(file_service) / `EA_*`(external_api) / `TTS_*` / `UPD_*` / `NTF_*` / `PERM_*` / `WIN_*` / `TRAY_*` / `LINK_*` / `CLIP_*`。

---

## 1. `legado/js_engine`（自研 fallback 桥；flutter_js 模式下直接 FFI 无 Channel）

### MethodChannel `legado/js_engine`
| method | 参数 | 返回 | 错误码 |
|---|---|---|---|
| `eval` | `{script: String, bindings?: Map<String,Any>, timeout?: Int(ms, default 30000), scriptId?: String}` | `{ok: Bool, value: Any?, error?: {code,message}}` | `JS_TIMEOUT`/`JS_SYNTAX`/`JS_RUNTIME` |
| `compile` | `{script: String, scriptId: String}` | `{ok, scriptId}` | `JS_SYNTAX` |
| `call` | `{scriptId: String, fn: String, args: Array<Any>, timeout?: Int}` | `{ok, value?}` | `JS_RUNTIME`/`JS_TIMEOUT` |
| `bindObject` | `{name: String, methods: Array<String>}` | `{ok}` | `JS_BIND_NOT_FOUND` |
| `registerHostFn` | `{name: String, async: Bool}` | `{ok}` | — |
| `release` | `{scriptId?: String}` | `{ok}` | — |

> 宿主方法（JsExtensions 102）经 `registerHostFn` 注册：JS 调 `dart_fn.<name>(...)` → 平台回调 Dart → 返回（同步）或 Promise（异步，经 `resolveHostFn/{callId, result}`）。异步宿主方法超时经 `timeout`。

### EventChannel `legado/js_engine/log`
- event 类型：`log`
- payload：`{level: debug|info|warn|error, tag: String, message: String, scriptId?: String, ts: String(Int64)}`

### Int64 边界（D35）
- 所有 Int64（时间戳/group/位置）在 JS↔Dart 边界用 String 传递；Dart 侧 `int.parse`；JS 侧 BigInt 或字符串拼接。

---

## 2. `legado/webview`（自研 PlatformView fallback；flutter_inappwebview 可用时无需）

### PlatformView `legado/webview_view`
- 创建参数：`{initialUrl?: String, initialData?: {mime, encoding, data}, headers?: Map<String,String>, userAgent?: String, javaScriptEnabled: Bool=true, interceptRequests: Bool=false, cacheMode?: String}`
- 事件回调（EventChannel `legado/webview/events`，viewId 区分）：
  - `progress`：`{viewId, type:"progress", percent: Int}`
  - `title`：`{viewId, type:"title", title: String}`
  - `loadStart`：`{viewId, type:"loadStart", url: String}`
  - `loadFinished`：`{viewId, type:"loadFinished", url: String}`
  - `loadError`：`{viewId, type:"loadError", url, code: Int, description: String}`
  - `urlChanged`：`{viewId, type:"urlChanged", url}`
  - `console`：`{viewId, type:"console", level, message}`
  - `jsBridgeCall`：`{viewId, type:"jsBridgeCall", handler: String, args: Array, callId: String}`（JS 调 Dart 桥）
- 生命周期：`create`→`load/evalJs/...`→`dispose`。

### MethodChannel `legado/webview`（per-viewId）
| method | 参数 | 返回 | 错误码 |
|---|---|---|---|
| `loadUrl` | `{viewId, url, headers?}` | `{ok}` | `WV_LOAD_FAILED` |
| `loadData` | `{viewId, mime, encoding, data, baseUrl?}` | `{ok}` | `WV_LOAD_FAILED` |
| `evalJs` | `{viewId, js, callId?}` | `{ok, value?}` | `WV_JS_ERROR`/`WV_TIMEOUT` |
| `getCookies` | `{viewId?, url?}` | `{cookies: Array<{name,value,domain,path,expires(String),secure}>}` | — |
| `setCookie` | `{url, cookie: {name,value,domain,path,expires?}}` | `{ok}` | `WV_JS_ERROR` |
| `setUA` | `{viewId, userAgent}` | `{ok}` | — |
| `setHeaders` | `{viewId, headers}` | `{ok}` | — |
| `forward`/`back`/`reload`/`stop` | `{viewId}` | `{ok}` | — |
| `interceptRequest` | `{viewId, patterns: Array, handler: String}` | `{ok}` | `WV_NOT_SUPPORTED` |
| `resolveJsBridge` | `{viewId, callId, result: Any?, error?}` | `{ok}` | — |
| `headlessLoad` | `{url, js?, ua?, timeout?}` | `{ok, html?, cookies?}` | `WV_TIMEOUT`/`WV_LOAD_FAILED` |
| `dispose` | `{viewId}` | `{ok}` | — |

> BackstageWebView 桌面降级：`headlessLoad` 桌面若不可用→返回 `WV_NOT_SUPPORTED`，Dart 侧降级为 dio+JS（D09）。

---

## 3. `legado/media_session`

### MethodChannel `legado/media_session`
| method | 参数 | 返回 | 错误码 |
|---|---|---|---|
| `setMetadata` | `{title?, artist?, album?, artUri?, duration(String ms), position(String ms)}` | `{ok}` | `MS_NOT_SUPPORTED` |
| `setPlaybackState` | `{state: none|playing|paused|stopped|buffering, position(String ms), speed: Double}` | `{ok}` | `MS_NOT_SUPPORTED` |
| `setCapabilities` | `{play,pause,next,prev,seek: Bool}` | `{ok}` | `MS_NOT_SUPPORTED` |
| `activate`/`deactivate` | `{}` | `{ok}` | `MS_NOT_SUPPORTED` |

### EventChannel `legado/media_session/events`
- `mediaKey`：`{type:"mediaKey", key: play|pause|next|prev|stop|seekTo, position?(String ms)}`
- `seek`：`{type:"seek", position: String(ms)}`

---

## 4. `legado/background_task`

### MethodChannel `legado/background_task`
| method | 参数 | 返回 | 错误码 |
|---|---|---|---|
| `startTask` | `{taskId: String, type: cache|export|check|download|readAloud|audio|web, title: String, params?: Map}` | `{ok}` | `BG_NOT_SUPPORTED`/`BG_PERMISSION_DENIED`/`BG_ALREADY_RUNNING` |
| `cancel` | `{taskId}` | `{ok}` | — |
| `query` | `{taskId?}` | `{tasks: Array<{taskId,type,state,percent}>}` | — |
| `updateProgress` | `{taskId, percent, message?}` | `{ok}` | — |

### EventChannel `legado/background_task/events`
- `progress`：`{type:"progress", taskId, percent: Int, message?, state: running|completed|failed|canceled}`
- `finished`：`{type:"finished", taskId, success: Bool, error?}`

---

## 5. `legado/file_service`（SAF/外部存储/拖拽自研；file_picker 经 plugin）

### MethodChannel `legado/file_service`
| method | 参数 | 返回 | 错误码 |
|---|---|---|---|
| `safPickTree` | `{}` | `{uri: String, name: String}` | `FS_PERMISSION_DENIED` |
| `safRead` | `{uri: String}` | `{data: String(base64 or text)}` | `FS_NOT_FOUND`/`FS_IO` |
| `safWrite` | `{uri: String, data: String}` | `{ok}` | `FS_IO`/`FS_PERMISSION_DENIED` |
| `safList` | `{uri: String}` | `{items: Array<{name, uri, isDir}>}` | `FS_NOT_FOUND` |
| `safTakePersistable` | `{uri}` | `{ok}` | `FS_PERMISSION_DENIED` |
| `externalStoragePath` | `{}` | `{path: String?}` | `FS_NOT_SUPPORTED` |
| `legacyDbPath` | `{}` | `{path: String?}` | `FS_NOT_SUPPORTED`（仅 Android） |
| `registerDrop` | `{}` | `{ok}` | `FS_NOT_SUPPORTED` |

### EventChannel `legado/file_service/drop`
- `drop`：`{type:"drop", paths: Array<String>}`

---

## 6. `legado/external_api`（ContentProvider 替代）

### MethodChannel `legado/external_api`
| method | 参数 | 返回 | 错误码 |
|---|---|---|---|
| `registerProvider` | `{}` | `{ok}`（Android 注册 ContentProvider） | `EA_NOT_SUPPORTED` |
| `handleQuery` | `{api: book|bookSource|rssSource|replaceRule, op: get|list|add|update|delete, params: Map}` | `{ok, data?}` | `EA_INVALID`/`EA_PERMISSION` |

### EventChannel `legado/external_api/calls`
- `externalCall`：`{type:"externalCall", api, op, params, callId}`（外部调用到达，Dart 处理后 `respondCall`）

> 桌面：复用 WebService（shelf）暴露等价 HTTP API（`/api/book` 等），不走 ContentProvider；ExternalApiService 桥接 shelf route。

---

## 7. `legado/tts`（flutter_tts 内部 + 高亮扩展）

### MethodChannel `legado/tts`
| method | 参数 | 返回 | 错误码 |
|---|---|---|---|
| `speak` | `{text: String, utteranceId: String, language?}` | `{ok}` | `TTS_NOT_SUPPORTED`/`TTS_FAILED` |
| `stop`/`pause`/`resume` | `{}` | `{ok}` | — |
| `setSpeed` | `{speed: Double}` | `{ok}` | — |
| `setPitch` | `{pitch: Double}` | `{ok}` | — |
| `setEngine` | `{engine: String}` | `{ok}` | `TTS_ENGINE_MISSING` |
| `getEngines` | `{}` | `{engines: Array<String>}` | — |

### EventChannel `legado/tts/progress`
- `start`：`{type:"start", utteranceId}`
- `progress`：`{type:"progress", utteranceId, charStart: Int, charEnd: Int, position(String ms)}`
- `boundary`：`{type:"boundary", utteranceId, charStart, charEnd, text}`（朗读高亮联动）
- `done`：`{type:"done", utteranceId, success: Bool}`
- `error`：`{type:"error", utteranceId, code, message}`

---

## 8. `legado/update`

### MethodChannel `legado/update`
| method | 参数 | 返回 | 错误码 |
|---|---|---|---|
| `check` | `{url: String}` | `{ok, hasUpdate: Bool, version?, url?, notes?}` | `UPD_DOWNLOAD_FAILED` |
| `download` | `{url, path}` | `{ok, path}` | `UPD_DOWNLOAD_FAILED` |
| `install` | `{path}` | `{ok}` | `UPD_INSTALL_FAILED`/`UPD_NOT_SUPPORTED` |
| `canSelfUpdate` | `{}` | `{ok, canSelfUpdate: Bool}` | — |

### EventChannel `legado/update/progress`
- `progress`：`{type:"progress", percent: Int, received(String), total(String)}`

---

## 9. `legado/notification`（flutter_local_notifications 内部 + action）

### MethodChannel `legado/notification`
| method | 参数 | 返回 | 错误码 |
|---|---|---|---|
| `createChannel` | `{id, name, importance}` | `{ok}` | `NTF_CHANNEL_INVALID` |
| `notify` | `{id: Int, title, body?, channel, actions?: Array<{id,label}>, progress?: {percent, indeterminate}, ongoing?: Bool}` | `{ok}` | `NTF_PERMISSION_DENIED` |
| `cancel` | `{id}` | `{ok}` | — |
| `cancelAll` | `{}` | `{ok}` | — |
| `requestPermission` | `{}` | `{granted: Bool}` | — |

### EventChannel `legado/notification/events`
- `click`：`{type:"click", id, action?: String}`（action 为 null 表示主体点击）

---

## 10. `legado/permission`（permission_handler + 桌面自研）

### MethodChannel `legado/permission`
| method | 参数 | 返回 | 错误码 |
|---|---|---|---|
| `request` | `{permission: storage|notifications|camera|microphone|batteryOptimization|overlay|install}` | `{granted: Bool, shouldShowRationale: Bool}` | `PERM_NOT_SUPPORTED` |
| `check` | `{permission}` | `{state: granted|denied|permanentlyDenied|notSupported}` | — |
| `openSettings` | `{}` | `{ok}` | — |

---

## 11. `legado/window`（window_manager 内部）

### MethodChannel `legado/window`
| method | 参数 | 返回 | 错误码 |
|---|---|---|---|
| `setTitle` | `{title}` | `{ok}` | `WIN_NOT_SUPPORTED` |
| `setSize` | `{width, height}` | `{ok}` | — |
| `setMinSize` | `{width, height}` | `{ok}` | — |
| `setFullScreen` | `{flag: Bool}` | `{ok}` | — |
| `alwaysOnTop` | `{flag}` | `{ok}` | — |
| `minimize`/`restore`/`show`/`close` | `{}` | `{ok}` | — |
| `saveState`/`restoreState` | `{key?}` | `{ok, state?}` | — |

### EventChannel `legado/window/events`
- `resize`：`{type:"resize", width, height}`
- `close`：`{type:"close"}`（可拦截，Dart 决定最小化到托盘 or 退出）
- `focus`/`blur`：`{type:"focus"|"blur"}`

---

## 12. `legado/tray`（tray_manager 内部）

### MethodChannel `legado/tray`
| method | 参数 | 返回 | 错误码 |
|---|---|---|---|
| `setIcon` | `{iconPath}` | `{ok}` | `TRAY_NOT_SUPPORTED` |
| `setMenu` | `{items: Array<{id, label, children?}>}` | `{ok}` | — |
| `setTitle` | `{title?}` | `{ok}` | — |
| `destroy` | `{}` | `{ok}` | — |

### EventChannel `legado/tray/events`
- `click`：`{type:"click", button: left|right}`
- `menuClick`：`{type:"menuClick", id: String}`

---

## 13. `legado/app_link`（app_links + 文件关联/PROCESS_TEXT 自研）

### MethodChannel `legado/app_link`
| method | 参数 | 返回 | 错误码 |
|---|---|---|---|
| `register` | `{schemes: ["legado","yuedu"], mimeTypes: [...], fileExts: [...]}` | `{ok}` | `LINK_NOT_SUPPORTED` |
| `getInitialLink` | `{}` | `{link?, filePath?, text?}` | — |

### EventChannel `legado/app_link/events`
- `link`：`{type:"link", url: String}`
- `file`：`{type:"file", path: String, mimeType?}`
- `text`：`{type:"text", text: String}`（PROCESS_TEXT/SEND 桌面降级经此或剪贴板）

---

## 14. ClipboardService / ShareService（无自研 Channel）
- Clipboard：Flutter 内置 `Clipboard.setData/getData`（五平台）。
- ShareService：`share_plus`（五平台）；文件保存对话框经 `file_picker`；拖拽导入经 `legado/file_service/drop`。
- 无 MethodChannel/EventChannel 自研。

## 15. JsExtensions 桥接协议（102 方法）
- 同步方法（加解密/编码/转换/时间/Cookie/系统信息）：JS 调 `dart_fn.<method>(...)` → 平台同步回调 Dart → 返回值。
- 异步方法（ajax/webView/get/post/head/cacheFile/downloadFile/startBrowser*/getVerificationCode/openVideoPlayer）：JS 调 `dart_fn.<method>(...)` → 返回 Promise → 平台异步回调 Dart → `resolveHostFn({callId, result|error})` 解析。
- 超时：异步方法 default 30s（可配），超时 `JS_TIMEOUT` reject。
- 取消：书源执行取消经 `release({scriptId})` + CancellableToken。
- 并发：每书源独立 JS context；ConcurrentRateLimiter 限 ajax 并发。
- 日志：`ajaxTestAll`/调试经 `legado/js_engine/log` EC 输出。

## 待实测确认
- flutter_js 桌面可用性 → 决定 §1 是否自研。
- flutter_inappwebview 桌面+headless → 决定 §2 是否自研 PV。
- audio_service 桌面 → 决定 §3 是否全自研。
- 桌面 ContentProvider 替代（HTTP vs DBus）→ §6 桌面细节。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。Channel 契约收敛如下。

## 废弃 Channel（DEPRECATED — Closed by scope reduction）
- **§7 `legado/tts`**：废弃（TTS/朗读不迁移）。
- **§3 `legado/media_session`**：废弃（MediaSession 仅服务音视频/TTS）。
- 音视频相关 Channel（无独立 section，原并入 media）：废弃。

## 保留 Channel（核心链路）
§1 `legado/js_engine`（移除 openVideoPlayer 宿主方法）、§2 `legado/webview`（仅书源登录/调试 + BackstageWebView headless）、§4 `legado/background_task`（移除 readAloud/audio/video 任务类型）、§5 `legado/file_service`、§6 `legado/external_api`、§8 `legado/update`、§9 `legado/notification`（移除朗读渠道，保留下载/Web）、§10 `legado/permission`（移除 batteryOptimization 中朗读相关，保留存储/通知/相机扫码）、§11 `legado/window`（移除朗读浮窗置顶）、§12 `legado/tray`（移除朗读控制菜单项，保留 Web 服务/打开/退出）、§13 `legado/app_link`、§14 Clipboard/Share。

## JsExtensions 桥接协议调整
- 102 方法中 `openVideoPlayer`（视频）：out-of-scope，不注册。
- `t2s/s2t`（简繁转换）：**保留**（非 TTS）。
- `getVerificationCode`/`webView*`/`startBrowser*`：保留（书源登录/调试必需）。
- 其余（ajax/get/post/head/cookie/cacheFile/downloadFile/base64/hex/encodeURI/htmlFormat/timeFormat/getSource/getTag/getWebViewUA/importScript）：保留。
