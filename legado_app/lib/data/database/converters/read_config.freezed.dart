// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'read_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReadConfig {

/// 是否倒序目录。
 bool get reverseToc;/// 翻页动画索引。
 int? get pageAnim;/// 是否重新分段。
 bool get reSegment;/// 图片样式（默认大小居中 / FULL 最大宽度）。
 String? get imageStyle;/// 正文是否使用净化替换规则。
 bool? get useReplaceRule;/// 去除标签位标记。
 int get delTag;/// 是否拆分长章节（通用阅读用途，非 TTS 专属）。
 bool get splitLongChapter;/// 每日阅读起始日期（UTC 毫秒时间戳）。
 int? get startDate;/// 用户设置的起始章节。
 int? get startChapter;/// 用户设置的每日更新章节数。
 int get dailyChapters;
/// Create a copy of ReadConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReadConfigCopyWith<ReadConfig> get copyWith => _$ReadConfigCopyWithImpl<ReadConfig>(this as ReadConfig, _$identity);

  /// Serializes this ReadConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReadConfig&&(identical(other.reverseToc, reverseToc) || other.reverseToc == reverseToc)&&(identical(other.pageAnim, pageAnim) || other.pageAnim == pageAnim)&&(identical(other.reSegment, reSegment) || other.reSegment == reSegment)&&(identical(other.imageStyle, imageStyle) || other.imageStyle == imageStyle)&&(identical(other.useReplaceRule, useReplaceRule) || other.useReplaceRule == useReplaceRule)&&(identical(other.delTag, delTag) || other.delTag == delTag)&&(identical(other.splitLongChapter, splitLongChapter) || other.splitLongChapter == splitLongChapter)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.startChapter, startChapter) || other.startChapter == startChapter)&&(identical(other.dailyChapters, dailyChapters) || other.dailyChapters == dailyChapters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reverseToc,pageAnim,reSegment,imageStyle,useReplaceRule,delTag,splitLongChapter,startDate,startChapter,dailyChapters);

@override
String toString() {
  return 'ReadConfig(reverseToc: $reverseToc, pageAnim: $pageAnim, reSegment: $reSegment, imageStyle: $imageStyle, useReplaceRule: $useReplaceRule, delTag: $delTag, splitLongChapter: $splitLongChapter, startDate: $startDate, startChapter: $startChapter, dailyChapters: $dailyChapters)';
}


}

/// @nodoc
abstract mixin class $ReadConfigCopyWith<$Res>  {
  factory $ReadConfigCopyWith(ReadConfig value, $Res Function(ReadConfig) _then) = _$ReadConfigCopyWithImpl;
@useResult
$Res call({
 bool reverseToc, int? pageAnim, bool reSegment, String? imageStyle, bool? useReplaceRule, int delTag, bool splitLongChapter, int? startDate, int? startChapter, int dailyChapters
});




}
/// @nodoc
class _$ReadConfigCopyWithImpl<$Res>
    implements $ReadConfigCopyWith<$Res> {
  _$ReadConfigCopyWithImpl(this._self, this._then);

  final ReadConfig _self;
  final $Res Function(ReadConfig) _then;

/// Create a copy of ReadConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reverseToc = null,Object? pageAnim = freezed,Object? reSegment = null,Object? imageStyle = freezed,Object? useReplaceRule = freezed,Object? delTag = null,Object? splitLongChapter = null,Object? startDate = freezed,Object? startChapter = freezed,Object? dailyChapters = null,}) {
  return _then(_self.copyWith(
reverseToc: null == reverseToc ? _self.reverseToc : reverseToc // ignore: cast_nullable_to_non_nullable
as bool,pageAnim: freezed == pageAnim ? _self.pageAnim : pageAnim // ignore: cast_nullable_to_non_nullable
as int?,reSegment: null == reSegment ? _self.reSegment : reSegment // ignore: cast_nullable_to_non_nullable
as bool,imageStyle: freezed == imageStyle ? _self.imageStyle : imageStyle // ignore: cast_nullable_to_non_nullable
as String?,useReplaceRule: freezed == useReplaceRule ? _self.useReplaceRule : useReplaceRule // ignore: cast_nullable_to_non_nullable
as bool?,delTag: null == delTag ? _self.delTag : delTag // ignore: cast_nullable_to_non_nullable
as int,splitLongChapter: null == splitLongChapter ? _self.splitLongChapter : splitLongChapter // ignore: cast_nullable_to_non_nullable
as bool,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as int?,startChapter: freezed == startChapter ? _self.startChapter : startChapter // ignore: cast_nullable_to_non_nullable
as int?,dailyChapters: null == dailyChapters ? _self.dailyChapters : dailyChapters // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ReadConfig].
extension ReadConfigPatterns on ReadConfig {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReadConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReadConfig() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReadConfig value)  $default,){
final _that = this;
switch (_that) {
case _ReadConfig():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReadConfig value)?  $default,){
final _that = this;
switch (_that) {
case _ReadConfig() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool reverseToc,  int? pageAnim,  bool reSegment,  String? imageStyle,  bool? useReplaceRule,  int delTag,  bool splitLongChapter,  int? startDate,  int? startChapter,  int dailyChapters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReadConfig() when $default != null:
return $default(_that.reverseToc,_that.pageAnim,_that.reSegment,_that.imageStyle,_that.useReplaceRule,_that.delTag,_that.splitLongChapter,_that.startDate,_that.startChapter,_that.dailyChapters);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool reverseToc,  int? pageAnim,  bool reSegment,  String? imageStyle,  bool? useReplaceRule,  int delTag,  bool splitLongChapter,  int? startDate,  int? startChapter,  int dailyChapters)  $default,) {final _that = this;
switch (_that) {
case _ReadConfig():
return $default(_that.reverseToc,_that.pageAnim,_that.reSegment,_that.imageStyle,_that.useReplaceRule,_that.delTag,_that.splitLongChapter,_that.startDate,_that.startChapter,_that.dailyChapters);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool reverseToc,  int? pageAnim,  bool reSegment,  String? imageStyle,  bool? useReplaceRule,  int delTag,  bool splitLongChapter,  int? startDate,  int? startChapter,  int dailyChapters)?  $default,) {final _that = this;
switch (_that) {
case _ReadConfig() when $default != null:
return $default(_that.reverseToc,_that.pageAnim,_that.reSegment,_that.imageStyle,_that.useReplaceRule,_that.delTag,_that.splitLongChapter,_that.startDate,_that.startChapter,_that.dailyChapters);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReadConfig implements ReadConfig {
  const _ReadConfig({this.reverseToc = false, this.pageAnim, this.reSegment = false, this.imageStyle, this.useReplaceRule, this.delTag = 0, this.splitLongChapter = true, this.startDate, this.startChapter, this.dailyChapters = 3});
  factory _ReadConfig.fromJson(Map<String, dynamic> json) => _$ReadConfigFromJson(json);

/// 是否倒序目录。
@override@JsonKey() final  bool reverseToc;
/// 翻页动画索引。
@override final  int? pageAnim;
/// 是否重新分段。
@override@JsonKey() final  bool reSegment;
/// 图片样式（默认大小居中 / FULL 最大宽度）。
@override final  String? imageStyle;
/// 正文是否使用净化替换规则。
@override final  bool? useReplaceRule;
/// 去除标签位标记。
@override@JsonKey() final  int delTag;
/// 是否拆分长章节（通用阅读用途，非 TTS 专属）。
@override@JsonKey() final  bool splitLongChapter;
/// 每日阅读起始日期（UTC 毫秒时间戳）。
@override final  int? startDate;
/// 用户设置的起始章节。
@override final  int? startChapter;
/// 用户设置的每日更新章节数。
@override@JsonKey() final  int dailyChapters;

/// Create a copy of ReadConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReadConfigCopyWith<_ReadConfig> get copyWith => __$ReadConfigCopyWithImpl<_ReadConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReadConfigToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReadConfig&&(identical(other.reverseToc, reverseToc) || other.reverseToc == reverseToc)&&(identical(other.pageAnim, pageAnim) || other.pageAnim == pageAnim)&&(identical(other.reSegment, reSegment) || other.reSegment == reSegment)&&(identical(other.imageStyle, imageStyle) || other.imageStyle == imageStyle)&&(identical(other.useReplaceRule, useReplaceRule) || other.useReplaceRule == useReplaceRule)&&(identical(other.delTag, delTag) || other.delTag == delTag)&&(identical(other.splitLongChapter, splitLongChapter) || other.splitLongChapter == splitLongChapter)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.startChapter, startChapter) || other.startChapter == startChapter)&&(identical(other.dailyChapters, dailyChapters) || other.dailyChapters == dailyChapters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reverseToc,pageAnim,reSegment,imageStyle,useReplaceRule,delTag,splitLongChapter,startDate,startChapter,dailyChapters);

@override
String toString() {
  return 'ReadConfig(reverseToc: $reverseToc, pageAnim: $pageAnim, reSegment: $reSegment, imageStyle: $imageStyle, useReplaceRule: $useReplaceRule, delTag: $delTag, splitLongChapter: $splitLongChapter, startDate: $startDate, startChapter: $startChapter, dailyChapters: $dailyChapters)';
}


}

/// @nodoc
abstract mixin class _$ReadConfigCopyWith<$Res> implements $ReadConfigCopyWith<$Res> {
  factory _$ReadConfigCopyWith(_ReadConfig value, $Res Function(_ReadConfig) _then) = __$ReadConfigCopyWithImpl;
@override @useResult
$Res call({
 bool reverseToc, int? pageAnim, bool reSegment, String? imageStyle, bool? useReplaceRule, int delTag, bool splitLongChapter, int? startDate, int? startChapter, int dailyChapters
});




}
/// @nodoc
class __$ReadConfigCopyWithImpl<$Res>
    implements _$ReadConfigCopyWith<$Res> {
  __$ReadConfigCopyWithImpl(this._self, this._then);

  final _ReadConfig _self;
  final $Res Function(_ReadConfig) _then;

/// Create a copy of ReadConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reverseToc = null,Object? pageAnim = freezed,Object? reSegment = null,Object? imageStyle = freezed,Object? useReplaceRule = freezed,Object? delTag = null,Object? splitLongChapter = null,Object? startDate = freezed,Object? startChapter = freezed,Object? dailyChapters = null,}) {
  return _then(_ReadConfig(
reverseToc: null == reverseToc ? _self.reverseToc : reverseToc // ignore: cast_nullable_to_non_nullable
as bool,pageAnim: freezed == pageAnim ? _self.pageAnim : pageAnim // ignore: cast_nullable_to_non_nullable
as int?,reSegment: null == reSegment ? _self.reSegment : reSegment // ignore: cast_nullable_to_non_nullable
as bool,imageStyle: freezed == imageStyle ? _self.imageStyle : imageStyle // ignore: cast_nullable_to_non_nullable
as String?,useReplaceRule: freezed == useReplaceRule ? _self.useReplaceRule : useReplaceRule // ignore: cast_nullable_to_non_nullable
as bool?,delTag: null == delTag ? _self.delTag : delTag // ignore: cast_nullable_to_non_nullable
as int,splitLongChapter: null == splitLongChapter ? _self.splitLongChapter : splitLongChapter // ignore: cast_nullable_to_non_nullable
as bool,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as int?,startChapter: freezed == startChapter ? _self.startChapter : startChapter // ignore: cast_nullable_to_non_nullable
as int?,dailyChapters: null == dailyChapters ? _self.dailyChapters : dailyChapters // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
