// JsCoreExtensions：E4 实现的 4 个 core methods。
//
// 对应 Android `JsExtensions.kt` 中的：
// - fun getSource(): BaseSource?
// - fun getTag(): String?
// - fun toNumChapter(s: String?): String?
// - fun toURL(url: String, baseUrl: String? = null): JsURL
//
// @JavascriptInterface 复核结论（见 known_differences.md D107）：
// - getSource / getTag 在 Android 中无 @JavascriptInterface 注解
//   (JsExtensions interface 中声明的 abstract 方法)
// - toURL 在 Android 中无 @JavascriptInterface 注解
// - toNumChapter 有 @JavascriptInterface 注解
// Rhino 不要求 @JavascriptInterface，所有 public 方法都暴露给 JS；
// 因此这 4 个方法都被 JS 调用，E3 catalog 分类正确。
//
// 关键差异（见 known_differences.md D108）：
// - Android getSource() 返回 BaseSource 对象，JS 可调用 source.xxx()
// - Flutter flutter_js 不能把 Dart 对象暴露给 JS
// - E4 getSource() 返回 JSON-serializable 快照 map（只读字段）
// - JS 无法调用 source.getHeaderMap() / source.evalJS() 等方法
// - 这些方法在 E5-E7 之后由其他 bridge 注入

import '../script_engine.dart';
import 'js_extension_context.dart';
import 'js_extension_error.dart';
import 'js_url.dart';

/// JsExtensions core methods 实现（E4）。
///
/// 4 个方法：
/// - [getSource]：返回 source 快照 map（不含敏感字段）
/// - [getTag]：返回 tag（显式 tag > source.tag > source.bookSourceUrl > null）
/// - [toNumChapter]：将 `第X章` 中的 X 转为阿拉伯数字
/// - [toURL]：解析 URL，返回 [JsUrl] 对象
///
/// 调用方式：
/// - 通过 [JsCoreExtensions.invoke] 统一调用（供 JS bridge 使用）
/// - 也可直接调用具体方法（测试用）
///
/// 上下文绑定：
/// - 构造时传入 [JsExtensionContext]
/// - 不同 AnalyzeRule 实例的 JsCoreExtensions 互不共享状态
/// - 不使用全局单例保存当前规则上下文
class JsCoreExtensions implements ScriptHostBridge {
  JsCoreExtensions(this._context);

  final JsExtensionContext _context;

  @override
  Set<String> get methodNames => const {
    'getSource',
    'getTag',
    'toNumChapter',
    'toURL',
  };

  @override
  Set<String> get asyncMethodNames => const <String>{};

  @override
  Future<Object?> invokeForJsAsync(String method, List<Object?> args) async {
    return invokeForJs(method, args);
  }

  @override
  void cancelAsyncInvocations(String reason) {}

  @override
  Object? invokeForJs(String method, List<Object?> args) {
    final value = invoke(method, args);
    return value is JsUrl ? value.toMap() : value;
  }

  /// 统一调用入口（供 JS bridge）。
  ///
  /// [method] 方法名（getSource / getTag / toNumChapter / toURL）
  /// [args] 参数列表（String 或 null）
  ///
  /// 返回值类型：
  /// - getSource：`Map<String, Object?>?`
  /// - getTag：String?
  /// - toNumChapter：String?
  /// - toURL：JsUrl
  ///
  /// 抛 [JsExtensionError]：
  /// - unknownMethod：方法不在 E4 实现列表中
  /// - invalidArguments：参数数量或类型错误
  /// - missingContext：缺少必需的上下文
  /// - conversionError：值转换失败
  ///
  /// 注意：E4 只注册这 4 个方法，不提前注册 E5-E7 stub。
  Object? invoke(String method, List<Object?> args) {
    switch (method) {
      case 'getSource':
        _expectArgCount(method, args, 0);
        return getSource();
      case 'getTag':
        _expectArgCount(method, args, 0);
        return getTag();
      case 'toNumChapter':
        _expectArgCount(method, args, 1);
        final s = _coerceNullableString(args[0], method);
        return toNumChapter(s);
      case 'toURL':
        // Android 有两个重载：
        //   fun toURL(urlStr: String): JsURL
        //   fun toURL(url: String, baseUrl: String? = null): JsURL
        if (args.isEmpty || args.length > 2) {
          throw JsExtensionError(
            JsExtensionErrorKind.invalidArguments,
            'toURL expects 1 or 2 args, got ${args.length}',
            methodName: 'toURL',
          );
        }
        final url = _coerceNonNullableString(args[0], 'toURL', 'url');
        final baseUrl = args.length == 2
            ? _coerceNullableString(args[1], 'toURL')
            : null;
        return toURL(url, baseUrl);
      default:
        throw JsExtensionError(
          JsExtensionErrorKind.unknownMethod,
          'Method "$method" is not registered in E4 core extensions',
          methodName: method,
        );
    }
  }

  /// 返回 source 的可序列化快照 map。
  ///
  /// 对应 Android `JsExtensions.getSource(): BaseSource?`。
  ///
  /// 差异（见 known_differences.md D108）：
  /// - Android 返回 BaseSource 对象，JS 可调用 source.xxx()
  /// - Flutter 返回 JSON map 快照，JS 只能读取字段，不能调用方法
  ///
  /// 字段（仅包含非敏感公开字段）：
  /// - bookSourceUrl
  /// - bookSourceName（E4-fix 新增，对应 Android BookSource.bookSourceName）
  /// - tag（= source.getTag() = bookSourceName）
  /// - key（= bookSourceUrl）
  /// - 不包含 header / loginUrl / loginUi / loginCheckJs / coverDecodeJs
  ///   等敏感或需要 evalJS 的字段
  Map<String, Object?>? getSource() {
    final source = _context.source;
    if (source == null) return null;

    return <String, Object?>{
      'bookSourceUrl': source.bookSourceUrl,
      'bookSourceName': source.bookSourceName,
      'tag': source.tag,
      'key': source.key ?? source.bookSourceUrl,
    };
  }

  /// 返回 tag。
  ///
  /// 对应 Android `JsExtensions.getTag(): String?`。
  ///
  /// 优先级（对齐 Android `AnalyzeRule.getTag()`，见 E4-fix）：
  /// 1. 显式传入的 tag（context 构造参数）
  /// 2. source.getTag()（即 source.tag，默认 = bookSourceName）
  /// 3. ruleName（对应 Android `?: ruleName`）
  /// 4. null
  ///
  /// E4-fix：不再回退到 source.bookSourceUrl。
  /// 详见 known_differences.md D109（已修复）。
  String? getTag() => _context.tag;

  /// 将 `第X章` 中的 X 转为阿拉伯数字。
  ///
  /// 对应 Android `JsExtensions.toNumChapter(s: String?): String?`。
  ///
  /// 算法（对齐 Android）：
  /// 1. s 为 null → 返回 null
  /// 2. 正则匹配 `第(.+?)章`（非贪婪）
  /// 3. group(1) 为前缀 "第"，group(2) 为数字部分，group(3) 为后缀 "章"
  ///    实际 Android 的 matcher.group(1)/(2)/(3) 对应
  ///    pattern: `(第)(.+?)(章)`，group(1)="第", group(2)=数字, group(3)="章"
  /// 4. stringToInt(group(2))：
  ///    a. fullToHalf（全角转半角）
  ///    b. 去空格
  ///    c. 尝试 Integer.parseInt
  ///    d. 失败则 chineseNumToInt
  /// 5. 返回 `${group(1)}${intStr}${group(3)}`
  /// 6. 不匹配则原样返回 s
  ///
  /// 中文数字支持（对齐 Android ChnMap）：
  /// - 零一二三四五六七八九十
  /// - 〇壹贰叁肆伍陆柒捌玖拾
  /// - 两百佰千仟万亿
  /// - 不支持罗马数字（Android 也不支持）
  ///
  /// 不支持的场景（Android 也不支持）：
  /// - 罗马数字（如 "第XII章" 不转换）
  /// - 卷章组合（如 "第一卷第十二章" 只匹配第一个 "第一卷"）
  /// - 小数或负数（stringToInt 不支持）
  String? toNumChapter(String? s) {
    if (s == null) return null;

    final match = _titleNumPattern.firstMatch(s);
    if (match == null) return s;

    final prefix = match.group(1)!; // "第"
    final numStr = match.group(2)!; // 数字部分
    final suffix = match.group(3)!; // "章"

    final converted = _stringToInt(numStr);
    if (converted < 0) return s; // 转换失败，原样返回

    return '$prefix$converted$suffix';
  }

  /// 解析 URL，返回 [JsUrl] 对象。
  ///
  /// 对应 Android `JsExtensions.toURL(url: String, baseUrl: String? = null): JsURL`。
  ///
  /// [url] URL 字符串
  /// [baseUrl] 可选的基础 URL，用于解析相对路径
  ///
  /// 返回 JsUrl，包含 host / origin / pathname / searchParams。
  ///
  /// 不执行网络请求。
  ///
  /// 差异（见 known_differences.md D110）：
  /// - Android 使用 java.net.URL，Flutter 使用 Dart Uri
  /// - java.net.URL 对非法 URL 抛 MalformedURLException；
  ///   Dart Uri.parse 不抛，但后续访问 host 可能为空
  /// - E4 对无法解析的 baseUrl 抛 JsExtensionError(conversionError)
  JsUrl toURL(String url, [String? baseUrl]) {
    try {
      return JsUrl(url, baseUrl);
    } catch (e) {
      throw JsExtensionError(
        JsExtensionErrorKind.conversionError,
        'Failed to parse URL or baseUrl',
        methodName: 'toURL',
        cause: e,
      );
    }
  }
}

// ---- 正则 ----

/// `第(.+?)章`，对齐 Android `AppPattern.titleNumPattern`。
///
/// 注意：Android 使用 Java Pattern，`.+?` 非贪婪匹配；
/// Dart RegExp 语义一致。
final RegExp _titleNumPattern = RegExp(r'(第)(.+?)(章)');

// ---- stringToInt ----

/// 对应 Android `StringUtils.stringToInt(str: String?): Int`。
///
/// 1. null → -1
/// 2. fullToHalf + 去空格
/// 3. 尝试 parseInt
/// 4. 失败则 chineseNumToInt
int _stringToInt(String? str) {
  if (str == null) return -1;
  final num = _fullToHalf(str).replaceAll(RegExp(r'\s+'), '');
  return int.tryParse(num) ?? _chineseNumToInt(num);
}

/// 全角转半角。
///
/// 对应 Android `StringUtils.fullToHalf`：
/// - 12288（全角空格）→ 32
/// - 65281..65374 → - 65248
String _fullToHalf(String input) {
  final buf = <int>[];
  for (final code in input.codeUnits) {
    if (code == 12288) {
      buf.add(32);
    } else if (code >= 65281 && code <= 65374) {
      buf.add(code - 65248);
    } else {
      buf.add(code);
    }
  }
  return String.fromCharCodes(buf);
}

/// 中文数字转 int。
///
/// 对应 Android `StringUtils.chineseNumToInt`。
///
/// 支持的形式：
/// - "一零二五"（逐字符）
/// - "一千零二十五"
/// - "一千二"（简写）
/// - "一百二十三"
///
/// 不支持的字符返回 -1。
int _chineseNumToInt(String chNum) {
  var result = 0;
  var tmp = 0;
  var billion = 0;
  final cn = chNum.split('');

  // "一零二五" 形式
  if (cn.length > 1 && RegExp(r'^[〇零一二三四五六七八九壹贰叁肆伍陆柒捌玖]+$').hasMatch(chNum)) {
    final buf = <int>[];
    for (final c in cn) {
      final v = _chnMap[c];
      if (v == null) return -1;
      buf.add(48 + v); // '0' = 48
    }
    return int.parse(String.fromCharCodes(buf));
  }

  // "一千零二十五", "一千二" 形式
  try {
    for (var i = 0; i < cn.length; i++) {
      final c = cn[i];
      final tmpNum = _chnMap[c];
      if (tmpNum == null) return -1;

      if (tmpNum == 100000000) {
        result += tmp;
        result *= tmpNum;
        billion = billion * 100000000 + result;
        result = 0;
        tmp = 0;
      } else if (tmpNum == 10000) {
        result += tmp;
        result *= tmpNum;
        tmp = 0;
      } else if (tmpNum >= 10) {
        if (tmp == 0) tmp = 1;
        result += tmpNum * tmp;
        tmp = 0;
      } else {
        if (i >= 2 && i == cn.length - 1 && (_chnMap[cn[i - 1]] ?? 0) > 10) {
          tmp = (tmpNum * (_chnMap[cn[i - 1]]!)) ~/ 10;
        } else {
          tmp = tmp * 10 + tmpNum;
        }
      }
    }
    return result + tmp + billion;
  } catch (_) {
    return -1;
  }
}

/// 中文数字映射，对齐 Android `chnMap`。
const Map<String, int> _chnMap = <String, int>{
  // 零一二三四五六七八九十
  '零': 0,
  '一': 1,
  '二': 2,
  '三': 3,
  '四': 4,
  '五': 5,
  '六': 6,
  '七': 7,
  '八': 8,
  '九': 9,
  '十': 10,
  // 〇壹贰叁肆伍陆柒捌玖拾
  '〇': 0,
  '壹': 1,
  '贰': 2,
  '叁': 3,
  '肆': 4,
  '伍': 5,
  '陆': 6,
  '柒': 7,
  '捌': 8,
  '玖': 9,
  '拾': 10,
  // 单位
  '两': 2,
  '百': 100,
  '佰': 100,
  '千': 1000,
  '仟': 1000,
  '万': 10000,
  '亿': 100000000,
};

// ---- 参数校验 ----

void _expectArgCount(String method, List<Object?> args, int expected) {
  if (args.length != expected) {
    throw JsExtensionError(
      JsExtensionErrorKind.invalidArguments,
      '$method expects $expected arg(s), got ${args.length}',
      methodName: method,
    );
  }
}

String _coerceNonNullableString(Object? v, String method, String argName) {
  if (v == null) {
    throw JsExtensionError(
      JsExtensionErrorKind.invalidArguments,
      '$method.$argName must not be null',
      methodName: method,
    );
  }
  if (v is String) return v;
  // 对齐 Android：JS 字符串传给 Java/Kotlin 时自动为 String
  // flutter_js 中可能传入 num/bool，统一 toString
  return v.toString();
}

String? _coerceNullableString(Object? v, String method) {
  if (v == null) return null;
  if (v is String) return v;
  return v.toString();
}
