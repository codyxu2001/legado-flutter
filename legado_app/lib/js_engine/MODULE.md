# js_engine 模块

- 模块职责：JS 引擎抽象（runtime/extensions/bridge/testing）+ JsExtensions 宿主 API。
- 允许依赖：core；宿主方法通过抽象 service 注入（不直接依赖 platform impl）。
- 禁止依赖：Flutter Widget、直接 platform impl。
- 是否允许 import dart:io：否（经 service 抽象）。
- 是否允许 import Flutter widget：否。
- 是否允许依赖 platform impl：否（经 ScriptEngine 抽象 + impl 注入）。
- 后续 batch：E1-E9 JS 引擎。不实现 openVideoPlayer/TTS/音视频宿主方法（范围 v2）。
