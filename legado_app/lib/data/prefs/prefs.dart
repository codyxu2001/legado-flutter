// 设置层 barrel。
//
// 导出公开 API（抽象 + 模型 + 异常 + key 常量）。
// 不导出具体实现（shared_preferences / flutter_secure_storage），
// 实现通过 DI 注入。
// 不导出 fake 实现（测试直接 import fake 文件）。

export 'app_config.dart';
export 'prefer_keys.dart';
export 'read_book_config.dart';
export 'secure_settings_store.dart';
export 'settings_exception.dart';
export 'settings_store.dart';
export 'theme_store.dart';
