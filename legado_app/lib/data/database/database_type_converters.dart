import 'dart:convert';

import 'package:drift/drift.dart';

/// Stores [DateTime] values as UTC milliseconds since epoch.
class DateTimeMillisecondsConverter extends TypeConverter<DateTime, int> {
  const DateTimeMillisecondsConverter();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.toUtc().millisecondsSinceEpoch;
}

/// Stores a list of strings as JSON text.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) {
    final Object? decoded = jsonDecode(fromDb);
    if (decoded is! List) {
      return const <String>[];
    }
    return decoded.whereType<String>().toList(growable: false);
  }

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// Stores a JSON object as text.
class JsonMapConverter extends TypeConverter<Map<String, Object?>, String> {
  const JsonMapConverter();

  @override
  Map<String, Object?> fromSql(String fromDb) {
    final Object? decoded = jsonDecode(fromDb);
    if (decoded is! Map) {
      return const <String, Object?>{};
    }
    return decoded.map(
      (Object? key, Object? value) => MapEntry(key.toString(), value),
    );
  }

  @override
  String toSql(Map<String, Object?> value) => jsonEncode(value);
}

/// Stores booleans as 0/1 integers for Room-compatible fields in later batches.
class BoolIntConverter extends TypeConverter<bool, int> {
  const BoolIntConverter();

  @override
  bool fromSql(int fromDb) => fromDb != 0;

  @override
  int toSql(bool value) => value ? 1 : 0;
}

// C6: 规则子实体的 typed TypeConverter 已移至
// `converters/rule_type_converters.dart`，使用 freezed 模型替代泛型 Map。
