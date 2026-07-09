# web_service 模块

- 模块职责：内置 Web 服务（server shelf/websocket/external_api/console），书源编辑/调试/导入导出。
- 允许依赖：core、shelf、shelf_web_socket。
- 禁止依赖：feature UI；platform impl（经抽象）。
- 是否允许 import dart:io：server 绑定端口谨慎使用（经抽象）。
- 是否允许 import Flutter widget：否。
- 是否允许依赖 platform impl：否。
- 后续 batch：H8-H11 Web 服务。
