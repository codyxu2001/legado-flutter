# domain 模块

- 模块职责：领域层（models、entities、repositories 抽象、usecases）。纯业务，平台无关。
- 允许依赖：core。
- 禁止依赖：Flutter Widget、data 实现、platform impl、dart:io。
- 是否允许 import dart:io：否。
- 是否允许 import Flutter widget：否。
- 是否允许依赖 platform impl：否。
- 后续 batch：C/D 后随业务模型建立。
