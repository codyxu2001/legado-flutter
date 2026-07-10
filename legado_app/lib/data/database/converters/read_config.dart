import 'package:freezed_annotation/freezed_annotation.dart';

part 'read_config.freezed.dart';
part 'read_config.g.dart';

/// 阅读配置，对应 Android `Book.ReadConfig`。
///
/// 范围 v2：已排除 TTS/音频字段（`ttsEngine`、`readSimulating`、
/// `openCredits`、`closeCredits`、`playMode`、`playSpeed`）。
/// 保留的为通用文本阅读配置（翻页、排版、替换规则、每日阅读目标等）。
///
/// `includeIfNull: false` 对齐 Gson 默认行为。
@freezed
abstract class ReadConfig with _$ReadConfig {
  const factory ReadConfig({
    /// 是否倒序目录。
    @Default(false) bool reverseToc,

    /// 翻页动画索引。
    int? pageAnim,

    /// 是否重新分段。
    @Default(false) bool reSegment,

    /// 图片样式（默认大小居中 / FULL 最大宽度）。
    String? imageStyle,

    /// 正文是否使用净化替换规则。
    bool? useReplaceRule,

    /// 去除标签位标记。
    @Default(0) int delTag,

    /// 是否拆分长章节（通用阅读用途，非 TTS 专属）。
    @Default(true) bool splitLongChapter,

    /// 每日阅读起始日期（UTC 毫秒时间戳）。
    int? startDate,

    /// 用户设置的起始章节。
    int? startChapter,

    /// 用户设置的每日更新章节数。
    @Default(3) int dailyChapters,
  }) = _ReadConfig;

  factory ReadConfig.fromJson(Map<String, Object?> json) =>
      _$ReadConfigFromJson(json);
}
