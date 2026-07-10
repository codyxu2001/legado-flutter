// 网络模块共享常量。
//
// 对齐 Android 端 OkHttp 配置（HttpHelper.kt）。
// 独立文件以避免拦截器与 dio_client 之间的循环导入。

/// 默认连接超时。
const Duration kDefaultConnectTimeout = Duration(seconds: 15);

/// 默认发送超时。
const Duration kDefaultSendTimeout = Duration(seconds: 15);

/// 默认接收超时。
const Duration kDefaultReceiveTimeout = Duration(seconds: 60);

/// 默认 User-Agent（对齐 Android AppConfig.getPrefUserAgent）。
const String kDefaultUserAgent =
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
    '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';

/// 默认最大重试次数。
const int kDefaultMaxRetries = 1;
