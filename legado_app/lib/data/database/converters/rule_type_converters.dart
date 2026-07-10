import 'dart:convert';

import 'package:drift/drift.dart';

import 'read_config.dart';
import 'rule_models.dart';

// ---------------------------------------------------------------------------
// 规则子实体 TypeConverter
//
// 每个 converter 在 SQLite `TEXT` 列与对应的 freezed 规则模型之间转换。
// JSON 序列化行为对齐 Android Gson 默认（省略 null 字段）。
// 无效 JSON / 非 Map JSON / "null" 字符串安全降级为 null。
// ---------------------------------------------------------------------------

/// 安全解析 JSON 字符串为 Map。无效输入返回 null。
Map<String, Object?>? _decodeJsonMap(String? fromDb) {
  if (fromDb == null || fromDb.isEmpty || fromDb == 'null') return null;
  try {
    final decoded = jsonDecode(fromDb);
    if (decoded is! Map<String, Object?>) return null;
    return decoded;
  } on FormatException {
    return null;
  }
}

/// 搜索结果规则 converter。
class SearchRuleConverter extends TypeConverter<SearchRule?, String?> {
  const SearchRuleConverter();

  @override
  SearchRule? fromSql(String? fromDb) {
    final map = _decodeJsonMap(fromDb);
    return map == null ? null : SearchRule.fromJson(map);
  }

  @override
  String? toSql(SearchRule? value) {
    if (value == null) return null;
    return jsonEncode(value.toJson());
  }
}

/// 发现结果规则 converter。
class ExploreRuleConverter extends TypeConverter<ExploreRule?, String?> {
  const ExploreRuleConverter();

  @override
  ExploreRule? fromSql(String? fromDb) {
    final map = _decodeJsonMap(fromDb);
    return map == null ? null : ExploreRule.fromJson(map);
  }

  @override
  String? toSql(ExploreRule? value) {
    if (value == null) return null;
    return jsonEncode(value.toJson());
  }
}

/// 书籍详情规则 converter。
class BookInfoRuleConverter extends TypeConverter<BookInfoRule?, String?> {
  const BookInfoRuleConverter();

  @override
  BookInfoRule? fromSql(String? fromDb) {
    final map = _decodeJsonMap(fromDb);
    return map == null ? null : BookInfoRule.fromJson(map);
  }

  @override
  String? toSql(BookInfoRule? value) {
    if (value == null) return null;
    return jsonEncode(value.toJson());
  }
}

/// 目录规则 converter。
class TocRuleConverter extends TypeConverter<TocRule?, String?> {
  const TocRuleConverter();

  @override
  TocRule? fromSql(String? fromDb) {
    final map = _decodeJsonMap(fromDb);
    return map == null ? null : TocRule.fromJson(map);
  }

  @override
  String? toSql(TocRule? value) {
    if (value == null) return null;
    return jsonEncode(value.toJson());
  }
}

/// 正文规则 converter。
class ContentRuleConverter extends TypeConverter<ContentRule?, String?> {
  const ContentRuleConverter();

  @override
  ContentRule? fromSql(String? fromDb) {
    final map = _decodeJsonMap(fromDb);
    return map == null ? null : ContentRule.fromJson(map);
  }

  @override
  String? toSql(ContentRule? value) {
    if (value == null) return null;
    return jsonEncode(value.toJson());
  }
}

/// 段评规则 converter。
///
/// 注意：原 Android `ReviewRule` 的 TypeConverter 固定写入 `"null"` 字符串、
/// 读取时固定返回 `null`（未实现段评序列化）。Flutter 侧实现完整的 round-trip，
/// 旧数据中的 `"null"` 字符串会被安全降级为 `null`。
class ReviewRuleConverter extends TypeConverter<ReviewRule?, String?> {
  const ReviewRuleConverter();

  @override
  ReviewRule? fromSql(String? fromDb) {
    final map = _decodeJsonMap(fromDb);
    return map == null ? null : ReviewRule.fromJson(map);
  }

  @override
  String? toSql(ReviewRule? value) {
    if (value == null) return null;
    return jsonEncode(value.toJson());
  }
}

/// 阅读配置 converter。对应 Android `Book.Converters.readConfigToString`。
///
/// 范围 v2：排除了 TTS/音频字段，仅保留通用文本阅读配置。
class ReadConfigConverter extends TypeConverter<ReadConfig?, String?> {
  const ReadConfigConverter();

  @override
  ReadConfig? fromSql(String? fromDb) {
    final map = _decodeJsonMap(fromDb);
    return map == null ? null : ReadConfig.fromJson(map);
  }

  @override
  String? toSql(ReadConfig? value) {
    if (value == null) return null;
    return jsonEncode(value.toJson());
  }
}
