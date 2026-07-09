# core 模块

- 模块职责：跨模块基础设施（错误/结果/状态/日志/DI/路由/主题/工具）。
- 允许依赖：flutter_riverpod、get_it、freezed、 Dart 基础包；可被所有模块依赖。
- 禁止依赖：feature、data 实现、platform impl、业务模型。
- 是否允许 import dart:io：仅 core/utils 谨慎使用；其余否。
- 是否允许 import Flutter widget：仅 core/theme、core/router 谨慎使用；其余否。
- 是否允许依赖 platform impl：否（只依赖 core/platform/services 抽象）。
- 后续 batch：A5 主题、A6 响应式、A7 桌面输入、B 起平台抽象。
