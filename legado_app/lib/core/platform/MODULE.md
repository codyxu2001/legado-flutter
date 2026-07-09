# core/platform 模块

- 模块职责：平台抽象层。services 定义 Dart 抽象接口；impl 放各平台实现；channels 放 MethodChannel/EventChannel 常量与协议。
- 允许依赖：core；services 仅纯 Dart 抽象；impl 可依赖 plugin/dart:ffi/MethodChannel。
- 禁止依赖：feature、UI；services 不得依赖 impl。
- 是否允许 import dart:io：services 否；impl 按平台需要是。
- 是否允许 import Flutter widget：否（impl 用 MethodChannel/PlatformView，不直接用 Widget）。
- 是否允许依赖 platform impl：services 否；impl 是自身。
- 后续 batch：B1-B7 各 platform service。
