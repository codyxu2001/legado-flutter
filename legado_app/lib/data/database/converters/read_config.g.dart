// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReadConfig _$ReadConfigFromJson(Map<String, dynamic> json) => _ReadConfig(
  reverseToc: json['reverseToc'] as bool? ?? false,
  pageAnim: (json['pageAnim'] as num?)?.toInt(),
  reSegment: json['reSegment'] as bool? ?? false,
  imageStyle: json['imageStyle'] as String?,
  useReplaceRule: json['useReplaceRule'] as bool?,
  delTag: (json['delTag'] as num?)?.toInt() ?? 0,
  splitLongChapter: json['splitLongChapter'] as bool? ?? true,
  startDate: (json['startDate'] as num?)?.toInt(),
  startChapter: (json['startChapter'] as num?)?.toInt(),
  dailyChapters: (json['dailyChapters'] as num?)?.toInt() ?? 3,
);

Map<String, dynamic> _$ReadConfigToJson(_ReadConfig instance) =>
    <String, dynamic>{
      'reverseToc': instance.reverseToc,
      'pageAnim': ?instance.pageAnim,
      'reSegment': instance.reSegment,
      'imageStyle': ?instance.imageStyle,
      'useReplaceRule': ?instance.useReplaceRule,
      'delTag': instance.delTag,
      'splitLongChapter': instance.splitLongChapter,
      'startDate': ?instance.startDate,
      'startChapter': ?instance.startChapter,
      'dailyChapters': instance.dailyChapters,
    };
