# features 模块

- 模块职责：功能/页面层（bookshelf/search/book_detail/book_source/book_source_editor/toc/reader/settings/import_export）。
- 允许依赖：core、domain、shared；通过 provider/usecase/repository 使用业务能力。
- 禁止依赖：直接访问 data/database/dio、platform impl。
- 是否允许 import dart:io：否（经 service）。
- 是否允许 import Flutter widget：是（pages/widgets）。
- 是否允许依赖 platform impl：否。
- 后续 batch：I1-I15 页面迁移。不含漫画/音频/视频/TTS/RSS/字典/规则订阅页面（范围 v2）。
