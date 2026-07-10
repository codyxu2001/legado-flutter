import 'package:drift/drift.dart';

/// 书源类型枚举，对应 Android `BookSourceType`。
///
/// 范围 v2：仅 `text`（默认文本源）在主链路中使用。
/// `audio`、`image`、`video` 属 out-of-scope，保留枚举值用于数据库兼容
/// （不删除已有数据、不暴露 UI）。
///
/// 整数值与 Android `BookSourceType` 一致：
/// - 0: text（默认文本）
/// - 1: audio（音频，out-of-scope）
/// - 2: image（图片/漫画，out-of-scope）
/// - 3: file（只提供下载服务的网站）
/// - 4: video（视频，out-of-scope）
enum BookSourceType {
  text(0),
  audio(1),
  image(2),
  file(3),
  video(4);

  const BookSourceType(this.intValue);

  final int intValue;

  /// 从数据库整数值解析，未知值回退为 `text`。
  static BookSourceType fromInt(int value) {
    return BookSourceType.values.firstWhere(
      (type) => type.intValue == value,
      orElse: () => BookSourceType.text,
    );
  }
}

/// drift TypeConverter：在 SQLite `INTEGER` 列与 [BookSourceType] 之间转换。
class BookSourceTypeConverter extends TypeConverter<BookSourceType, int> {
  const BookSourceTypeConverter();

  @override
  BookSourceType fromSql(int fromDb) => BookSourceType.fromInt(fromDb);

  @override
  int toSql(BookSourceType value) => value.intValue;
}
