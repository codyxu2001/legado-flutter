# data 模块

- 模块职责：数据层（network dio、database drift、cache、datasources、repositories 实现）。
- 允许依赖：core、domain（实现 domain 定义的 repository 抽象）、dio、drift。
- 禁止依赖：feature UI、platform impl（经 services 抽象）。
- 是否允许 import dart:io：network/database 经抽象；不直接。
- 是否允许 import Flutter widget：否。
- 是否允许依赖 platform impl：否（经 FileService/PathService 抽象）。
- 后续 batch：C 数据层、D 网络与解析。
