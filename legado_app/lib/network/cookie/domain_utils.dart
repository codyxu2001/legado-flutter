// Cookie 域名工具，对齐 Android `NetworkUtils.getSubDomain` / `getBaseUrl`。
//
// 差异（见 known_differences.md D52）：Android 使用 OkHttp `PublicSuffixDatabase`
// 计算 eTLD+1；Flutter 无等价离线库，这里用一份常见二级 TLD 后缀表做启发式
// 近似，覆盖 .com.cn/.co.uk 等常见多段 TLD，其余取最后两段。
// cookie 存储只需一致的域名 key，近似不影响主链路功能。

/// 常见「两段 TLD」后缀（eTLD 为两段，如 `com.cn`、`co.uk`）。
///
/// 命中时 registrable domain = 最后三段；否则取最后两段。
const Set<String> _kTwoLabelSuffixes = <String>{
  'com.cn',
  'net.cn',
  'org.cn',
  'gov.cn',
  'edu.cn',
  'ac.cn',
  'com.hk',
  'net.hk',
  'org.hk',
  'com.tw',
  'net.tw',
  'org.tw',
  'co.jp',
  'co.uk',
  'ac.uk',
  'gov.uk',
  'co.kr',
  'com.au',
  'net.au',
  'org.au',
  'com.br',
  'com.sg',
  'com.mx',
  'co.in',
  'org.in',
  'co.nz',
  'com.tr',
  'com.ru',
  'com.ua',
  'com.pl',
};

/// 从 url 提取 `scheme://host[:port]`，对齐 Android `NetworkUtils.getBaseUrl`。
String? getBaseUrl(String url) {
  if (url.startsWith('http://', 0) || url.startsWith('https://', 0)) {
    // 大小写不敏感判断
    final lower = url.toLowerCase();
    final slash = lower.indexOf('/', 8); // 跳过 'https://'
    return slash == -1 ? url : url.substring(0, slash);
  }
  final lower = url.toLowerCase();
  if (lower.startsWith('http://') || lower.startsWith('https://')) {
    final slash = lower.indexOf('/', 8);
    return slash == -1 ? url : url.substring(0, slash);
  }
  return null;
}

/// 判断是否为 IPv4 / IPv6 地址。
bool isIPAddress(String host) {
  if (host.isEmpty) return false;
  // IPv6 含冒号
  if (host.contains(':')) return true;
  // IPv4：四段数字
  final parts = host.split('.');
  if (parts.length != 4) return false;
  for (final p in parts) {
    if (p.isEmpty) return false;
    final n = int.tryParse(p);
    if (n == null || n < 0 || n > 255) return false;
  }
  return true;
}

/// 从 url 提取 host（不含端口）。
String? _hostOf(String url) {
  final base = getBaseUrl(url);
  if (base == null) return null;
  // 去掉 scheme
  final lower = base.toLowerCase();
  String rest;
  if (lower.startsWith('https://')) {
    rest = base.substring(8);
  } else if (lower.startsWith('http://')) {
    rest = base.substring(7);
  } else {
    rest = base;
  }
  // 去掉端口
  final colon = rest.indexOf(':');
  final bracket = rest.indexOf(']');
  if (bracket != -1) {
    // IPv6 [::1]:port
    return rest.substring(1, bracket);
  }
  if (colon != -1) {
    return rest.substring(0, colon);
  }
  return rest;
}

/// 获取 url 所属二级域名（eTLD+1），供 cookie 保存/读取使用。
///
/// 对齐 Android `NetworkUtils.getSubDomain`：
/// - `http://1.2.3.4` → `1.2.3.4`
/// - `https://www.example.com` → `example.com`
/// - `http://www.biquge.com.cn` → `biquge.com.cn`
/// - `http://www.content.example.com` → `example.com`
///
/// 处理失败时返回传入 url（对齐 Android fallback）。
String getSubDomain(String url) {
  final host = _hostOf(url);
  if (host == null || host.isEmpty) return url;
  if (isIPAddress(host) || host == 'localhost') return host;

  // 域名大小写不敏感，统一小写（对齐 PublicSuffixDatabase 行为）。
  final labels = host.toLowerCase().split('.');
  if (labels.length <= 2) return host.toLowerCase();

  final lastTwo = '${labels[labels.length - 2]}.${labels.last}';
  if (_kTwoLabelSuffixes.contains(lastTwo.toLowerCase()) &&
      labels.length >= 3) {
    return '${labels[labels.length - 3]}.$lastTwo';
  }
  return '${labels[labels.length - 2]}.${labels.last}';
}
