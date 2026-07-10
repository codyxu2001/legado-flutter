// cookie 模块 barrel export（D3）。
//
// 对齐 Android `CookieManager` + `CookieStore`：
// - [CookieStore]：按二级域名持久化（drift CookieDao）+ 会话 cookie（内存）。
// - [CookieInterceptor]：dio 拦截器，请求注入 Cookie 头、响应解析 Set-Cookie。
// - domain_utils：getSubDomain / getBaseUrl / isIPAddress。
export 'cookie_interceptor.dart';
export 'cookie_store.dart';
export 'domain_utils.dart';
