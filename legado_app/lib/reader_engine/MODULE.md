# reader_engine 模块

- 模块职责：自绘文本阅读引擎（layout/pagination/page_turning/selection/theme/widgets）。
- 允许依赖：core、domain；尽量 pure Dart；widgets 子目录可依赖 Flutter。
- 禁止依赖：platform impl；layout/pagination/page_turning 不得依赖 Flutter Widget。
- 是否允许 import dart:io：否。
- 是否允许 import Flutter widget：仅 widgets/ 子目录允许。
- 是否允许依赖 platform impl：否。
- 后续 batch：G1-G10 阅读器。不包含 TTS/朗读联动与朗读高亮（范围 v2）。
