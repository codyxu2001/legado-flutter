# shared 模块

- 模块职责：跨 feature 共享（widgets/extensions/constants）。
- 允许依赖：core、Flutter。
- 禁止依赖：feature、data 实现、platform impl。
- 是否允许 import dart:io：否。
- 是否允许 import Flutter widget：是。
- 是否允许依赖 platform impl：否。
- 后续 batch：随页面迁移建立共享组件。
