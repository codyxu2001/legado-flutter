import 'package:freezed_annotation/freezed_annotation.dart';

part 'rule_models.freezed.dart';
part 'rule_models.g.dart';

/// 搜索结果处理规则。对应 Android `SearchRule`。
///
/// 所有字段为可空规则字符串，与原 Room TypeConverter 的 Gson JSON 格式一致。
/// `includeIfNull: false`（在 build.yaml 中全局配置）对齐 Gson 默认行为
/// （序列化时省略 null 字段）。
@freezed
abstract class SearchRule with _$SearchRule {
  const factory SearchRule({
    /// 校验关键字。
    String? checkKeyWord,

    /// 列表规则（继承自 BookListRule）。
    String? bookList,
    String? name,
    String? author,
    String? intro,
    String? kind,
    String? lastChapter,
    String? updateTime,
    String? bookUrl,
    String? coverUrl,
    String? wordCount,
  }) = _SearchRule;

  factory SearchRule.fromJson(Map<String, Object?> json) =>
      _$SearchRuleFromJson(json);
}

/// 发现结果规则。对应 Android `ExploreRule`。
@freezed
abstract class ExploreRule with _$ExploreRule {
  const factory ExploreRule({
    String? bookList,
    String? name,
    String? author,
    String? intro,
    String? kind,
    String? lastChapter,
    String? updateTime,
    String? bookUrl,
    String? coverUrl,
    String? wordCount,
  }) = _ExploreRule;

  factory ExploreRule.fromJson(Map<String, Object?> json) =>
      _$ExploreRuleFromJson(json);
}

/// 书籍详情页规则。对应 Android `BookInfoRule`。
@freezed
abstract class BookInfoRule with _$BookInfoRule {
  const factory BookInfoRule({
    String? init,
    String? name,
    String? author,
    String? intro,
    String? kind,
    String? lastChapter,
    String? updateTime,
    String? coverUrl,
    String? tocUrl,
    String? wordCount,
    String? canReName,
    String? downloadUrls,
  }) = _BookInfoRule;

  factory BookInfoRule.fromJson(Map<String, Object?> json) =>
      _$BookInfoRuleFromJson(json);
}

/// 目录页规则。对应 Android `TocRule`。
@freezed
abstract class TocRule with _$TocRule {
  const factory TocRule({
    String? preUpdateJs,
    String? chapterList,
    String? chapterName,
    String? chapterUrl,
    String? formatJs,
    String? isVolume,
    String? isVip,
    String? isPay,
    String? updateTime,
    String? nextTocUrl,
  }) = _TocRule;

  factory TocRule.fromJson(Map<String, Object?> json) =>
      _$TocRuleFromJson(json);
}

/// 正文处理规则。对应 Android `ContentRule`。
///
/// 注意：`subContent` 字段的歌词用途属 out-of-scope（范围 v2 不迁移歌词），
/// 但字段本身保留用于通用副文规则（拼接在正文后面）。
@freezed
abstract class ContentRule with _$ContentRule {
  const factory ContentRule({
    String? content,

    /// 副文规则，拼接在正文后面（歌词用途属 out-of-scope）。
    String? subContent,

    /// 有些网站只能在正文中获取标题。
    String? title,
    String? nextContentUrl,
    String? webJs,
    String? sourceRegex,

    /// 替换规则。
    String? replaceRegex,

    /// 默认大小居中，FULL 最大宽度。
    String? imageStyle,

    /// 图片 bytes 二次解密 js，返回解密后的 bytes。
    String? imageDecode,

    /// 购买操作，js 或者包含 `{{js}}` 的 url。
    String? payAction,

    /// 监听到事件后执行的回调 js 代码。
    String? callBackJs,
  }) = _ContentRule;

  factory ContentRule.fromJson(Map<String, Object?> json) =>
      _$ContentRuleFromJson(json);
}

/// 段评规则。对应 Android `ReviewRule`。
///
/// 属文本阅读链路（章节段评），非音频/视频/TTS。
@freezed
abstract class ReviewRule with _$ReviewRule {
  const factory ReviewRule({
    /// 段评 URL。
    String? reviewUrl,

    /// 段评发布者头像。
    String? avatarRule,

    /// 段评内容。
    String? contentRule,

    /// 段评发布时间。
    String? postTimeRule,

    /// 获取段评回复 URL。
    String? reviewQuoteUrl,

    /// 点赞 URL。
    String? voteUpUrl,

    /// 点踩 URL。
    String? voteDownUrl,

    /// 发送回复 URL。
    String? postReviewUrl,

    /// 发送回复段评 URL。
    String? postQuoteUrl,

    /// 删除段评 URL。
    String? deleteUrl,
  }) = _ReviewRule;

  factory ReviewRule.fromJson(Map<String, Object?> json) =>
      _$ReviewRuleFromJson(json);
}
