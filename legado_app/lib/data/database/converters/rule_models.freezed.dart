// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rule_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SearchRule {

/// 校验关键字。
 String? get checkKeyWord;/// 列表规则（继承自 BookListRule）。
 String? get bookList; String? get name; String? get author; String? get intro; String? get kind; String? get lastChapter; String? get updateTime; String? get bookUrl; String? get coverUrl; String? get wordCount;
/// Create a copy of SearchRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchRuleCopyWith<SearchRule> get copyWith => _$SearchRuleCopyWithImpl<SearchRule>(this as SearchRule, _$identity);

  /// Serializes this SearchRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchRule&&(identical(other.checkKeyWord, checkKeyWord) || other.checkKeyWord == checkKeyWord)&&(identical(other.bookList, bookList) || other.bookList == bookList)&&(identical(other.name, name) || other.name == name)&&(identical(other.author, author) || other.author == author)&&(identical(other.intro, intro) || other.intro == intro)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.lastChapter, lastChapter) || other.lastChapter == lastChapter)&&(identical(other.updateTime, updateTime) || other.updateTime == updateTime)&&(identical(other.bookUrl, bookUrl) || other.bookUrl == bookUrl)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.wordCount, wordCount) || other.wordCount == wordCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,checkKeyWord,bookList,name,author,intro,kind,lastChapter,updateTime,bookUrl,coverUrl,wordCount);

@override
String toString() {
  return 'SearchRule(checkKeyWord: $checkKeyWord, bookList: $bookList, name: $name, author: $author, intro: $intro, kind: $kind, lastChapter: $lastChapter, updateTime: $updateTime, bookUrl: $bookUrl, coverUrl: $coverUrl, wordCount: $wordCount)';
}


}

/// @nodoc
abstract mixin class $SearchRuleCopyWith<$Res>  {
  factory $SearchRuleCopyWith(SearchRule value, $Res Function(SearchRule) _then) = _$SearchRuleCopyWithImpl;
@useResult
$Res call({
 String? checkKeyWord, String? bookList, String? name, String? author, String? intro, String? kind, String? lastChapter, String? updateTime, String? bookUrl, String? coverUrl, String? wordCount
});




}
/// @nodoc
class _$SearchRuleCopyWithImpl<$Res>
    implements $SearchRuleCopyWith<$Res> {
  _$SearchRuleCopyWithImpl(this._self, this._then);

  final SearchRule _self;
  final $Res Function(SearchRule) _then;

/// Create a copy of SearchRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? checkKeyWord = freezed,Object? bookList = freezed,Object? name = freezed,Object? author = freezed,Object? intro = freezed,Object? kind = freezed,Object? lastChapter = freezed,Object? updateTime = freezed,Object? bookUrl = freezed,Object? coverUrl = freezed,Object? wordCount = freezed,}) {
  return _then(_self.copyWith(
checkKeyWord: freezed == checkKeyWord ? _self.checkKeyWord : checkKeyWord // ignore: cast_nullable_to_non_nullable
as String?,bookList: freezed == bookList ? _self.bookList : bookList // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,intro: freezed == intro ? _self.intro : intro // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,lastChapter: freezed == lastChapter ? _self.lastChapter : lastChapter // ignore: cast_nullable_to_non_nullable
as String?,updateTime: freezed == updateTime ? _self.updateTime : updateTime // ignore: cast_nullable_to_non_nullable
as String?,bookUrl: freezed == bookUrl ? _self.bookUrl : bookUrl // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,wordCount: freezed == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchRule].
extension SearchRulePatterns on SearchRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchRule value)  $default,){
final _that = this;
switch (_that) {
case _SearchRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchRule value)?  $default,){
final _that = this;
switch (_that) {
case _SearchRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? checkKeyWord,  String? bookList,  String? name,  String? author,  String? intro,  String? kind,  String? lastChapter,  String? updateTime,  String? bookUrl,  String? coverUrl,  String? wordCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchRule() when $default != null:
return $default(_that.checkKeyWord,_that.bookList,_that.name,_that.author,_that.intro,_that.kind,_that.lastChapter,_that.updateTime,_that.bookUrl,_that.coverUrl,_that.wordCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? checkKeyWord,  String? bookList,  String? name,  String? author,  String? intro,  String? kind,  String? lastChapter,  String? updateTime,  String? bookUrl,  String? coverUrl,  String? wordCount)  $default,) {final _that = this;
switch (_that) {
case _SearchRule():
return $default(_that.checkKeyWord,_that.bookList,_that.name,_that.author,_that.intro,_that.kind,_that.lastChapter,_that.updateTime,_that.bookUrl,_that.coverUrl,_that.wordCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? checkKeyWord,  String? bookList,  String? name,  String? author,  String? intro,  String? kind,  String? lastChapter,  String? updateTime,  String? bookUrl,  String? coverUrl,  String? wordCount)?  $default,) {final _that = this;
switch (_that) {
case _SearchRule() when $default != null:
return $default(_that.checkKeyWord,_that.bookList,_that.name,_that.author,_that.intro,_that.kind,_that.lastChapter,_that.updateTime,_that.bookUrl,_that.coverUrl,_that.wordCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SearchRule implements SearchRule {
  const _SearchRule({this.checkKeyWord, this.bookList, this.name, this.author, this.intro, this.kind, this.lastChapter, this.updateTime, this.bookUrl, this.coverUrl, this.wordCount});
  factory _SearchRule.fromJson(Map<String, dynamic> json) => _$SearchRuleFromJson(json);

/// 校验关键字。
@override final  String? checkKeyWord;
/// 列表规则（继承自 BookListRule）。
@override final  String? bookList;
@override final  String? name;
@override final  String? author;
@override final  String? intro;
@override final  String? kind;
@override final  String? lastChapter;
@override final  String? updateTime;
@override final  String? bookUrl;
@override final  String? coverUrl;
@override final  String? wordCount;

/// Create a copy of SearchRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchRuleCopyWith<_SearchRule> get copyWith => __$SearchRuleCopyWithImpl<_SearchRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SearchRuleToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchRule&&(identical(other.checkKeyWord, checkKeyWord) || other.checkKeyWord == checkKeyWord)&&(identical(other.bookList, bookList) || other.bookList == bookList)&&(identical(other.name, name) || other.name == name)&&(identical(other.author, author) || other.author == author)&&(identical(other.intro, intro) || other.intro == intro)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.lastChapter, lastChapter) || other.lastChapter == lastChapter)&&(identical(other.updateTime, updateTime) || other.updateTime == updateTime)&&(identical(other.bookUrl, bookUrl) || other.bookUrl == bookUrl)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.wordCount, wordCount) || other.wordCount == wordCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,checkKeyWord,bookList,name,author,intro,kind,lastChapter,updateTime,bookUrl,coverUrl,wordCount);

@override
String toString() {
  return 'SearchRule(checkKeyWord: $checkKeyWord, bookList: $bookList, name: $name, author: $author, intro: $intro, kind: $kind, lastChapter: $lastChapter, updateTime: $updateTime, bookUrl: $bookUrl, coverUrl: $coverUrl, wordCount: $wordCount)';
}


}

/// @nodoc
abstract mixin class _$SearchRuleCopyWith<$Res> implements $SearchRuleCopyWith<$Res> {
  factory _$SearchRuleCopyWith(_SearchRule value, $Res Function(_SearchRule) _then) = __$SearchRuleCopyWithImpl;
@override @useResult
$Res call({
 String? checkKeyWord, String? bookList, String? name, String? author, String? intro, String? kind, String? lastChapter, String? updateTime, String? bookUrl, String? coverUrl, String? wordCount
});




}
/// @nodoc
class __$SearchRuleCopyWithImpl<$Res>
    implements _$SearchRuleCopyWith<$Res> {
  __$SearchRuleCopyWithImpl(this._self, this._then);

  final _SearchRule _self;
  final $Res Function(_SearchRule) _then;

/// Create a copy of SearchRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? checkKeyWord = freezed,Object? bookList = freezed,Object? name = freezed,Object? author = freezed,Object? intro = freezed,Object? kind = freezed,Object? lastChapter = freezed,Object? updateTime = freezed,Object? bookUrl = freezed,Object? coverUrl = freezed,Object? wordCount = freezed,}) {
  return _then(_SearchRule(
checkKeyWord: freezed == checkKeyWord ? _self.checkKeyWord : checkKeyWord // ignore: cast_nullable_to_non_nullable
as String?,bookList: freezed == bookList ? _self.bookList : bookList // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,intro: freezed == intro ? _self.intro : intro // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,lastChapter: freezed == lastChapter ? _self.lastChapter : lastChapter // ignore: cast_nullable_to_non_nullable
as String?,updateTime: freezed == updateTime ? _self.updateTime : updateTime // ignore: cast_nullable_to_non_nullable
as String?,bookUrl: freezed == bookUrl ? _self.bookUrl : bookUrl // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,wordCount: freezed == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ExploreRule {

 String? get bookList; String? get name; String? get author; String? get intro; String? get kind; String? get lastChapter; String? get updateTime; String? get bookUrl; String? get coverUrl; String? get wordCount;
/// Create a copy of ExploreRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExploreRuleCopyWith<ExploreRule> get copyWith => _$ExploreRuleCopyWithImpl<ExploreRule>(this as ExploreRule, _$identity);

  /// Serializes this ExploreRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExploreRule&&(identical(other.bookList, bookList) || other.bookList == bookList)&&(identical(other.name, name) || other.name == name)&&(identical(other.author, author) || other.author == author)&&(identical(other.intro, intro) || other.intro == intro)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.lastChapter, lastChapter) || other.lastChapter == lastChapter)&&(identical(other.updateTime, updateTime) || other.updateTime == updateTime)&&(identical(other.bookUrl, bookUrl) || other.bookUrl == bookUrl)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.wordCount, wordCount) || other.wordCount == wordCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bookList,name,author,intro,kind,lastChapter,updateTime,bookUrl,coverUrl,wordCount);

@override
String toString() {
  return 'ExploreRule(bookList: $bookList, name: $name, author: $author, intro: $intro, kind: $kind, lastChapter: $lastChapter, updateTime: $updateTime, bookUrl: $bookUrl, coverUrl: $coverUrl, wordCount: $wordCount)';
}


}

/// @nodoc
abstract mixin class $ExploreRuleCopyWith<$Res>  {
  factory $ExploreRuleCopyWith(ExploreRule value, $Res Function(ExploreRule) _then) = _$ExploreRuleCopyWithImpl;
@useResult
$Res call({
 String? bookList, String? name, String? author, String? intro, String? kind, String? lastChapter, String? updateTime, String? bookUrl, String? coverUrl, String? wordCount
});




}
/// @nodoc
class _$ExploreRuleCopyWithImpl<$Res>
    implements $ExploreRuleCopyWith<$Res> {
  _$ExploreRuleCopyWithImpl(this._self, this._then);

  final ExploreRule _self;
  final $Res Function(ExploreRule) _then;

/// Create a copy of ExploreRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookList = freezed,Object? name = freezed,Object? author = freezed,Object? intro = freezed,Object? kind = freezed,Object? lastChapter = freezed,Object? updateTime = freezed,Object? bookUrl = freezed,Object? coverUrl = freezed,Object? wordCount = freezed,}) {
  return _then(_self.copyWith(
bookList: freezed == bookList ? _self.bookList : bookList // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,intro: freezed == intro ? _self.intro : intro // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,lastChapter: freezed == lastChapter ? _self.lastChapter : lastChapter // ignore: cast_nullable_to_non_nullable
as String?,updateTime: freezed == updateTime ? _self.updateTime : updateTime // ignore: cast_nullable_to_non_nullable
as String?,bookUrl: freezed == bookUrl ? _self.bookUrl : bookUrl // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,wordCount: freezed == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExploreRule].
extension ExploreRulePatterns on ExploreRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExploreRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExploreRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExploreRule value)  $default,){
final _that = this;
switch (_that) {
case _ExploreRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExploreRule value)?  $default,){
final _that = this;
switch (_that) {
case _ExploreRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? bookList,  String? name,  String? author,  String? intro,  String? kind,  String? lastChapter,  String? updateTime,  String? bookUrl,  String? coverUrl,  String? wordCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExploreRule() when $default != null:
return $default(_that.bookList,_that.name,_that.author,_that.intro,_that.kind,_that.lastChapter,_that.updateTime,_that.bookUrl,_that.coverUrl,_that.wordCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? bookList,  String? name,  String? author,  String? intro,  String? kind,  String? lastChapter,  String? updateTime,  String? bookUrl,  String? coverUrl,  String? wordCount)  $default,) {final _that = this;
switch (_that) {
case _ExploreRule():
return $default(_that.bookList,_that.name,_that.author,_that.intro,_that.kind,_that.lastChapter,_that.updateTime,_that.bookUrl,_that.coverUrl,_that.wordCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? bookList,  String? name,  String? author,  String? intro,  String? kind,  String? lastChapter,  String? updateTime,  String? bookUrl,  String? coverUrl,  String? wordCount)?  $default,) {final _that = this;
switch (_that) {
case _ExploreRule() when $default != null:
return $default(_that.bookList,_that.name,_that.author,_that.intro,_that.kind,_that.lastChapter,_that.updateTime,_that.bookUrl,_that.coverUrl,_that.wordCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExploreRule implements ExploreRule {
  const _ExploreRule({this.bookList, this.name, this.author, this.intro, this.kind, this.lastChapter, this.updateTime, this.bookUrl, this.coverUrl, this.wordCount});
  factory _ExploreRule.fromJson(Map<String, dynamic> json) => _$ExploreRuleFromJson(json);

@override final  String? bookList;
@override final  String? name;
@override final  String? author;
@override final  String? intro;
@override final  String? kind;
@override final  String? lastChapter;
@override final  String? updateTime;
@override final  String? bookUrl;
@override final  String? coverUrl;
@override final  String? wordCount;

/// Create a copy of ExploreRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExploreRuleCopyWith<_ExploreRule> get copyWith => __$ExploreRuleCopyWithImpl<_ExploreRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExploreRuleToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExploreRule&&(identical(other.bookList, bookList) || other.bookList == bookList)&&(identical(other.name, name) || other.name == name)&&(identical(other.author, author) || other.author == author)&&(identical(other.intro, intro) || other.intro == intro)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.lastChapter, lastChapter) || other.lastChapter == lastChapter)&&(identical(other.updateTime, updateTime) || other.updateTime == updateTime)&&(identical(other.bookUrl, bookUrl) || other.bookUrl == bookUrl)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.wordCount, wordCount) || other.wordCount == wordCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bookList,name,author,intro,kind,lastChapter,updateTime,bookUrl,coverUrl,wordCount);

@override
String toString() {
  return 'ExploreRule(bookList: $bookList, name: $name, author: $author, intro: $intro, kind: $kind, lastChapter: $lastChapter, updateTime: $updateTime, bookUrl: $bookUrl, coverUrl: $coverUrl, wordCount: $wordCount)';
}


}

/// @nodoc
abstract mixin class _$ExploreRuleCopyWith<$Res> implements $ExploreRuleCopyWith<$Res> {
  factory _$ExploreRuleCopyWith(_ExploreRule value, $Res Function(_ExploreRule) _then) = __$ExploreRuleCopyWithImpl;
@override @useResult
$Res call({
 String? bookList, String? name, String? author, String? intro, String? kind, String? lastChapter, String? updateTime, String? bookUrl, String? coverUrl, String? wordCount
});




}
/// @nodoc
class __$ExploreRuleCopyWithImpl<$Res>
    implements _$ExploreRuleCopyWith<$Res> {
  __$ExploreRuleCopyWithImpl(this._self, this._then);

  final _ExploreRule _self;
  final $Res Function(_ExploreRule) _then;

/// Create a copy of ExploreRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookList = freezed,Object? name = freezed,Object? author = freezed,Object? intro = freezed,Object? kind = freezed,Object? lastChapter = freezed,Object? updateTime = freezed,Object? bookUrl = freezed,Object? coverUrl = freezed,Object? wordCount = freezed,}) {
  return _then(_ExploreRule(
bookList: freezed == bookList ? _self.bookList : bookList // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,intro: freezed == intro ? _self.intro : intro // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,lastChapter: freezed == lastChapter ? _self.lastChapter : lastChapter // ignore: cast_nullable_to_non_nullable
as String?,updateTime: freezed == updateTime ? _self.updateTime : updateTime // ignore: cast_nullable_to_non_nullable
as String?,bookUrl: freezed == bookUrl ? _self.bookUrl : bookUrl // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,wordCount: freezed == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$BookInfoRule {

 String? get init; String? get name; String? get author; String? get intro; String? get kind; String? get lastChapter; String? get updateTime; String? get coverUrl; String? get tocUrl; String? get wordCount; String? get canReName; String? get downloadUrls;
/// Create a copy of BookInfoRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookInfoRuleCopyWith<BookInfoRule> get copyWith => _$BookInfoRuleCopyWithImpl<BookInfoRule>(this as BookInfoRule, _$identity);

  /// Serializes this BookInfoRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookInfoRule&&(identical(other.init, init) || other.init == init)&&(identical(other.name, name) || other.name == name)&&(identical(other.author, author) || other.author == author)&&(identical(other.intro, intro) || other.intro == intro)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.lastChapter, lastChapter) || other.lastChapter == lastChapter)&&(identical(other.updateTime, updateTime) || other.updateTime == updateTime)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.tocUrl, tocUrl) || other.tocUrl == tocUrl)&&(identical(other.wordCount, wordCount) || other.wordCount == wordCount)&&(identical(other.canReName, canReName) || other.canReName == canReName)&&(identical(other.downloadUrls, downloadUrls) || other.downloadUrls == downloadUrls));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,init,name,author,intro,kind,lastChapter,updateTime,coverUrl,tocUrl,wordCount,canReName,downloadUrls);

@override
String toString() {
  return 'BookInfoRule(init: $init, name: $name, author: $author, intro: $intro, kind: $kind, lastChapter: $lastChapter, updateTime: $updateTime, coverUrl: $coverUrl, tocUrl: $tocUrl, wordCount: $wordCount, canReName: $canReName, downloadUrls: $downloadUrls)';
}


}

/// @nodoc
abstract mixin class $BookInfoRuleCopyWith<$Res>  {
  factory $BookInfoRuleCopyWith(BookInfoRule value, $Res Function(BookInfoRule) _then) = _$BookInfoRuleCopyWithImpl;
@useResult
$Res call({
 String? init, String? name, String? author, String? intro, String? kind, String? lastChapter, String? updateTime, String? coverUrl, String? tocUrl, String? wordCount, String? canReName, String? downloadUrls
});




}
/// @nodoc
class _$BookInfoRuleCopyWithImpl<$Res>
    implements $BookInfoRuleCopyWith<$Res> {
  _$BookInfoRuleCopyWithImpl(this._self, this._then);

  final BookInfoRule _self;
  final $Res Function(BookInfoRule) _then;

/// Create a copy of BookInfoRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? init = freezed,Object? name = freezed,Object? author = freezed,Object? intro = freezed,Object? kind = freezed,Object? lastChapter = freezed,Object? updateTime = freezed,Object? coverUrl = freezed,Object? tocUrl = freezed,Object? wordCount = freezed,Object? canReName = freezed,Object? downloadUrls = freezed,}) {
  return _then(_self.copyWith(
init: freezed == init ? _self.init : init // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,intro: freezed == intro ? _self.intro : intro // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,lastChapter: freezed == lastChapter ? _self.lastChapter : lastChapter // ignore: cast_nullable_to_non_nullable
as String?,updateTime: freezed == updateTime ? _self.updateTime : updateTime // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,tocUrl: freezed == tocUrl ? _self.tocUrl : tocUrl // ignore: cast_nullable_to_non_nullable
as String?,wordCount: freezed == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as String?,canReName: freezed == canReName ? _self.canReName : canReName // ignore: cast_nullable_to_non_nullable
as String?,downloadUrls: freezed == downloadUrls ? _self.downloadUrls : downloadUrls // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BookInfoRule].
extension BookInfoRulePatterns on BookInfoRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookInfoRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookInfoRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookInfoRule value)  $default,){
final _that = this;
switch (_that) {
case _BookInfoRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookInfoRule value)?  $default,){
final _that = this;
switch (_that) {
case _BookInfoRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? init,  String? name,  String? author,  String? intro,  String? kind,  String? lastChapter,  String? updateTime,  String? coverUrl,  String? tocUrl,  String? wordCount,  String? canReName,  String? downloadUrls)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookInfoRule() when $default != null:
return $default(_that.init,_that.name,_that.author,_that.intro,_that.kind,_that.lastChapter,_that.updateTime,_that.coverUrl,_that.tocUrl,_that.wordCount,_that.canReName,_that.downloadUrls);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? init,  String? name,  String? author,  String? intro,  String? kind,  String? lastChapter,  String? updateTime,  String? coverUrl,  String? tocUrl,  String? wordCount,  String? canReName,  String? downloadUrls)  $default,) {final _that = this;
switch (_that) {
case _BookInfoRule():
return $default(_that.init,_that.name,_that.author,_that.intro,_that.kind,_that.lastChapter,_that.updateTime,_that.coverUrl,_that.tocUrl,_that.wordCount,_that.canReName,_that.downloadUrls);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? init,  String? name,  String? author,  String? intro,  String? kind,  String? lastChapter,  String? updateTime,  String? coverUrl,  String? tocUrl,  String? wordCount,  String? canReName,  String? downloadUrls)?  $default,) {final _that = this;
switch (_that) {
case _BookInfoRule() when $default != null:
return $default(_that.init,_that.name,_that.author,_that.intro,_that.kind,_that.lastChapter,_that.updateTime,_that.coverUrl,_that.tocUrl,_that.wordCount,_that.canReName,_that.downloadUrls);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BookInfoRule implements BookInfoRule {
  const _BookInfoRule({this.init, this.name, this.author, this.intro, this.kind, this.lastChapter, this.updateTime, this.coverUrl, this.tocUrl, this.wordCount, this.canReName, this.downloadUrls});
  factory _BookInfoRule.fromJson(Map<String, dynamic> json) => _$BookInfoRuleFromJson(json);

@override final  String? init;
@override final  String? name;
@override final  String? author;
@override final  String? intro;
@override final  String? kind;
@override final  String? lastChapter;
@override final  String? updateTime;
@override final  String? coverUrl;
@override final  String? tocUrl;
@override final  String? wordCount;
@override final  String? canReName;
@override final  String? downloadUrls;

/// Create a copy of BookInfoRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookInfoRuleCopyWith<_BookInfoRule> get copyWith => __$BookInfoRuleCopyWithImpl<_BookInfoRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookInfoRuleToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookInfoRule&&(identical(other.init, init) || other.init == init)&&(identical(other.name, name) || other.name == name)&&(identical(other.author, author) || other.author == author)&&(identical(other.intro, intro) || other.intro == intro)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.lastChapter, lastChapter) || other.lastChapter == lastChapter)&&(identical(other.updateTime, updateTime) || other.updateTime == updateTime)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.tocUrl, tocUrl) || other.tocUrl == tocUrl)&&(identical(other.wordCount, wordCount) || other.wordCount == wordCount)&&(identical(other.canReName, canReName) || other.canReName == canReName)&&(identical(other.downloadUrls, downloadUrls) || other.downloadUrls == downloadUrls));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,init,name,author,intro,kind,lastChapter,updateTime,coverUrl,tocUrl,wordCount,canReName,downloadUrls);

@override
String toString() {
  return 'BookInfoRule(init: $init, name: $name, author: $author, intro: $intro, kind: $kind, lastChapter: $lastChapter, updateTime: $updateTime, coverUrl: $coverUrl, tocUrl: $tocUrl, wordCount: $wordCount, canReName: $canReName, downloadUrls: $downloadUrls)';
}


}

/// @nodoc
abstract mixin class _$BookInfoRuleCopyWith<$Res> implements $BookInfoRuleCopyWith<$Res> {
  factory _$BookInfoRuleCopyWith(_BookInfoRule value, $Res Function(_BookInfoRule) _then) = __$BookInfoRuleCopyWithImpl;
@override @useResult
$Res call({
 String? init, String? name, String? author, String? intro, String? kind, String? lastChapter, String? updateTime, String? coverUrl, String? tocUrl, String? wordCount, String? canReName, String? downloadUrls
});




}
/// @nodoc
class __$BookInfoRuleCopyWithImpl<$Res>
    implements _$BookInfoRuleCopyWith<$Res> {
  __$BookInfoRuleCopyWithImpl(this._self, this._then);

  final _BookInfoRule _self;
  final $Res Function(_BookInfoRule) _then;

/// Create a copy of BookInfoRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? init = freezed,Object? name = freezed,Object? author = freezed,Object? intro = freezed,Object? kind = freezed,Object? lastChapter = freezed,Object? updateTime = freezed,Object? coverUrl = freezed,Object? tocUrl = freezed,Object? wordCount = freezed,Object? canReName = freezed,Object? downloadUrls = freezed,}) {
  return _then(_BookInfoRule(
init: freezed == init ? _self.init : init // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,intro: freezed == intro ? _self.intro : intro // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,lastChapter: freezed == lastChapter ? _self.lastChapter : lastChapter // ignore: cast_nullable_to_non_nullable
as String?,updateTime: freezed == updateTime ? _self.updateTime : updateTime // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,tocUrl: freezed == tocUrl ? _self.tocUrl : tocUrl // ignore: cast_nullable_to_non_nullable
as String?,wordCount: freezed == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as String?,canReName: freezed == canReName ? _self.canReName : canReName // ignore: cast_nullable_to_non_nullable
as String?,downloadUrls: freezed == downloadUrls ? _self.downloadUrls : downloadUrls // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$TocRule {

 String? get preUpdateJs; String? get chapterList; String? get chapterName; String? get chapterUrl; String? get formatJs; String? get isVolume; String? get isVip; String? get isPay; String? get updateTime; String? get nextTocUrl;
/// Create a copy of TocRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TocRuleCopyWith<TocRule> get copyWith => _$TocRuleCopyWithImpl<TocRule>(this as TocRule, _$identity);

  /// Serializes this TocRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TocRule&&(identical(other.preUpdateJs, preUpdateJs) || other.preUpdateJs == preUpdateJs)&&(identical(other.chapterList, chapterList) || other.chapterList == chapterList)&&(identical(other.chapterName, chapterName) || other.chapterName == chapterName)&&(identical(other.chapterUrl, chapterUrl) || other.chapterUrl == chapterUrl)&&(identical(other.formatJs, formatJs) || other.formatJs == formatJs)&&(identical(other.isVolume, isVolume) || other.isVolume == isVolume)&&(identical(other.isVip, isVip) || other.isVip == isVip)&&(identical(other.isPay, isPay) || other.isPay == isPay)&&(identical(other.updateTime, updateTime) || other.updateTime == updateTime)&&(identical(other.nextTocUrl, nextTocUrl) || other.nextTocUrl == nextTocUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,preUpdateJs,chapterList,chapterName,chapterUrl,formatJs,isVolume,isVip,isPay,updateTime,nextTocUrl);

@override
String toString() {
  return 'TocRule(preUpdateJs: $preUpdateJs, chapterList: $chapterList, chapterName: $chapterName, chapterUrl: $chapterUrl, formatJs: $formatJs, isVolume: $isVolume, isVip: $isVip, isPay: $isPay, updateTime: $updateTime, nextTocUrl: $nextTocUrl)';
}


}

/// @nodoc
abstract mixin class $TocRuleCopyWith<$Res>  {
  factory $TocRuleCopyWith(TocRule value, $Res Function(TocRule) _then) = _$TocRuleCopyWithImpl;
@useResult
$Res call({
 String? preUpdateJs, String? chapterList, String? chapterName, String? chapterUrl, String? formatJs, String? isVolume, String? isVip, String? isPay, String? updateTime, String? nextTocUrl
});




}
/// @nodoc
class _$TocRuleCopyWithImpl<$Res>
    implements $TocRuleCopyWith<$Res> {
  _$TocRuleCopyWithImpl(this._self, this._then);

  final TocRule _self;
  final $Res Function(TocRule) _then;

/// Create a copy of TocRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? preUpdateJs = freezed,Object? chapterList = freezed,Object? chapterName = freezed,Object? chapterUrl = freezed,Object? formatJs = freezed,Object? isVolume = freezed,Object? isVip = freezed,Object? isPay = freezed,Object? updateTime = freezed,Object? nextTocUrl = freezed,}) {
  return _then(_self.copyWith(
preUpdateJs: freezed == preUpdateJs ? _self.preUpdateJs : preUpdateJs // ignore: cast_nullable_to_non_nullable
as String?,chapterList: freezed == chapterList ? _self.chapterList : chapterList // ignore: cast_nullable_to_non_nullable
as String?,chapterName: freezed == chapterName ? _self.chapterName : chapterName // ignore: cast_nullable_to_non_nullable
as String?,chapterUrl: freezed == chapterUrl ? _self.chapterUrl : chapterUrl // ignore: cast_nullable_to_non_nullable
as String?,formatJs: freezed == formatJs ? _self.formatJs : formatJs // ignore: cast_nullable_to_non_nullable
as String?,isVolume: freezed == isVolume ? _self.isVolume : isVolume // ignore: cast_nullable_to_non_nullable
as String?,isVip: freezed == isVip ? _self.isVip : isVip // ignore: cast_nullable_to_non_nullable
as String?,isPay: freezed == isPay ? _self.isPay : isPay // ignore: cast_nullable_to_non_nullable
as String?,updateTime: freezed == updateTime ? _self.updateTime : updateTime // ignore: cast_nullable_to_non_nullable
as String?,nextTocUrl: freezed == nextTocUrl ? _self.nextTocUrl : nextTocUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TocRule].
extension TocRulePatterns on TocRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TocRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TocRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TocRule value)  $default,){
final _that = this;
switch (_that) {
case _TocRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TocRule value)?  $default,){
final _that = this;
switch (_that) {
case _TocRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? preUpdateJs,  String? chapterList,  String? chapterName,  String? chapterUrl,  String? formatJs,  String? isVolume,  String? isVip,  String? isPay,  String? updateTime,  String? nextTocUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TocRule() when $default != null:
return $default(_that.preUpdateJs,_that.chapterList,_that.chapterName,_that.chapterUrl,_that.formatJs,_that.isVolume,_that.isVip,_that.isPay,_that.updateTime,_that.nextTocUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? preUpdateJs,  String? chapterList,  String? chapterName,  String? chapterUrl,  String? formatJs,  String? isVolume,  String? isVip,  String? isPay,  String? updateTime,  String? nextTocUrl)  $default,) {final _that = this;
switch (_that) {
case _TocRule():
return $default(_that.preUpdateJs,_that.chapterList,_that.chapterName,_that.chapterUrl,_that.formatJs,_that.isVolume,_that.isVip,_that.isPay,_that.updateTime,_that.nextTocUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? preUpdateJs,  String? chapterList,  String? chapterName,  String? chapterUrl,  String? formatJs,  String? isVolume,  String? isVip,  String? isPay,  String? updateTime,  String? nextTocUrl)?  $default,) {final _that = this;
switch (_that) {
case _TocRule() when $default != null:
return $default(_that.preUpdateJs,_that.chapterList,_that.chapterName,_that.chapterUrl,_that.formatJs,_that.isVolume,_that.isVip,_that.isPay,_that.updateTime,_that.nextTocUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TocRule implements TocRule {
  const _TocRule({this.preUpdateJs, this.chapterList, this.chapterName, this.chapterUrl, this.formatJs, this.isVolume, this.isVip, this.isPay, this.updateTime, this.nextTocUrl});
  factory _TocRule.fromJson(Map<String, dynamic> json) => _$TocRuleFromJson(json);

@override final  String? preUpdateJs;
@override final  String? chapterList;
@override final  String? chapterName;
@override final  String? chapterUrl;
@override final  String? formatJs;
@override final  String? isVolume;
@override final  String? isVip;
@override final  String? isPay;
@override final  String? updateTime;
@override final  String? nextTocUrl;

/// Create a copy of TocRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TocRuleCopyWith<_TocRule> get copyWith => __$TocRuleCopyWithImpl<_TocRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TocRuleToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TocRule&&(identical(other.preUpdateJs, preUpdateJs) || other.preUpdateJs == preUpdateJs)&&(identical(other.chapterList, chapterList) || other.chapterList == chapterList)&&(identical(other.chapterName, chapterName) || other.chapterName == chapterName)&&(identical(other.chapterUrl, chapterUrl) || other.chapterUrl == chapterUrl)&&(identical(other.formatJs, formatJs) || other.formatJs == formatJs)&&(identical(other.isVolume, isVolume) || other.isVolume == isVolume)&&(identical(other.isVip, isVip) || other.isVip == isVip)&&(identical(other.isPay, isPay) || other.isPay == isPay)&&(identical(other.updateTime, updateTime) || other.updateTime == updateTime)&&(identical(other.nextTocUrl, nextTocUrl) || other.nextTocUrl == nextTocUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,preUpdateJs,chapterList,chapterName,chapterUrl,formatJs,isVolume,isVip,isPay,updateTime,nextTocUrl);

@override
String toString() {
  return 'TocRule(preUpdateJs: $preUpdateJs, chapterList: $chapterList, chapterName: $chapterName, chapterUrl: $chapterUrl, formatJs: $formatJs, isVolume: $isVolume, isVip: $isVip, isPay: $isPay, updateTime: $updateTime, nextTocUrl: $nextTocUrl)';
}


}

/// @nodoc
abstract mixin class _$TocRuleCopyWith<$Res> implements $TocRuleCopyWith<$Res> {
  factory _$TocRuleCopyWith(_TocRule value, $Res Function(_TocRule) _then) = __$TocRuleCopyWithImpl;
@override @useResult
$Res call({
 String? preUpdateJs, String? chapterList, String? chapterName, String? chapterUrl, String? formatJs, String? isVolume, String? isVip, String? isPay, String? updateTime, String? nextTocUrl
});




}
/// @nodoc
class __$TocRuleCopyWithImpl<$Res>
    implements _$TocRuleCopyWith<$Res> {
  __$TocRuleCopyWithImpl(this._self, this._then);

  final _TocRule _self;
  final $Res Function(_TocRule) _then;

/// Create a copy of TocRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? preUpdateJs = freezed,Object? chapterList = freezed,Object? chapterName = freezed,Object? chapterUrl = freezed,Object? formatJs = freezed,Object? isVolume = freezed,Object? isVip = freezed,Object? isPay = freezed,Object? updateTime = freezed,Object? nextTocUrl = freezed,}) {
  return _then(_TocRule(
preUpdateJs: freezed == preUpdateJs ? _self.preUpdateJs : preUpdateJs // ignore: cast_nullable_to_non_nullable
as String?,chapterList: freezed == chapterList ? _self.chapterList : chapterList // ignore: cast_nullable_to_non_nullable
as String?,chapterName: freezed == chapterName ? _self.chapterName : chapterName // ignore: cast_nullable_to_non_nullable
as String?,chapterUrl: freezed == chapterUrl ? _self.chapterUrl : chapterUrl // ignore: cast_nullable_to_non_nullable
as String?,formatJs: freezed == formatJs ? _self.formatJs : formatJs // ignore: cast_nullable_to_non_nullable
as String?,isVolume: freezed == isVolume ? _self.isVolume : isVolume // ignore: cast_nullable_to_non_nullable
as String?,isVip: freezed == isVip ? _self.isVip : isVip // ignore: cast_nullable_to_non_nullable
as String?,isPay: freezed == isPay ? _self.isPay : isPay // ignore: cast_nullable_to_non_nullable
as String?,updateTime: freezed == updateTime ? _self.updateTime : updateTime // ignore: cast_nullable_to_non_nullable
as String?,nextTocUrl: freezed == nextTocUrl ? _self.nextTocUrl : nextTocUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ContentRule {

 String? get content;/// 副文规则，拼接在正文后面（歌词用途属 out-of-scope）。
 String? get subContent;/// 有些网站只能在正文中获取标题。
 String? get title; String? get nextContentUrl; String? get webJs; String? get sourceRegex;/// 替换规则。
 String? get replaceRegex;/// 默认大小居中，FULL 最大宽度。
 String? get imageStyle;/// 图片 bytes 二次解密 js，返回解密后的 bytes。
 String? get imageDecode;/// 购买操作，js 或者包含 `{{js}}` 的 url。
 String? get payAction;/// 监听到事件后执行的回调 js 代码。
 String? get callBackJs;
/// Create a copy of ContentRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentRuleCopyWith<ContentRule> get copyWith => _$ContentRuleCopyWithImpl<ContentRule>(this as ContentRule, _$identity);

  /// Serializes this ContentRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentRule&&(identical(other.content, content) || other.content == content)&&(identical(other.subContent, subContent) || other.subContent == subContent)&&(identical(other.title, title) || other.title == title)&&(identical(other.nextContentUrl, nextContentUrl) || other.nextContentUrl == nextContentUrl)&&(identical(other.webJs, webJs) || other.webJs == webJs)&&(identical(other.sourceRegex, sourceRegex) || other.sourceRegex == sourceRegex)&&(identical(other.replaceRegex, replaceRegex) || other.replaceRegex == replaceRegex)&&(identical(other.imageStyle, imageStyle) || other.imageStyle == imageStyle)&&(identical(other.imageDecode, imageDecode) || other.imageDecode == imageDecode)&&(identical(other.payAction, payAction) || other.payAction == payAction)&&(identical(other.callBackJs, callBackJs) || other.callBackJs == callBackJs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,content,subContent,title,nextContentUrl,webJs,sourceRegex,replaceRegex,imageStyle,imageDecode,payAction,callBackJs);

@override
String toString() {
  return 'ContentRule(content: $content, subContent: $subContent, title: $title, nextContentUrl: $nextContentUrl, webJs: $webJs, sourceRegex: $sourceRegex, replaceRegex: $replaceRegex, imageStyle: $imageStyle, imageDecode: $imageDecode, payAction: $payAction, callBackJs: $callBackJs)';
}


}

/// @nodoc
abstract mixin class $ContentRuleCopyWith<$Res>  {
  factory $ContentRuleCopyWith(ContentRule value, $Res Function(ContentRule) _then) = _$ContentRuleCopyWithImpl;
@useResult
$Res call({
 String? content, String? subContent, String? title, String? nextContentUrl, String? webJs, String? sourceRegex, String? replaceRegex, String? imageStyle, String? imageDecode, String? payAction, String? callBackJs
});




}
/// @nodoc
class _$ContentRuleCopyWithImpl<$Res>
    implements $ContentRuleCopyWith<$Res> {
  _$ContentRuleCopyWithImpl(this._self, this._then);

  final ContentRule _self;
  final $Res Function(ContentRule) _then;

/// Create a copy of ContentRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? content = freezed,Object? subContent = freezed,Object? title = freezed,Object? nextContentUrl = freezed,Object? webJs = freezed,Object? sourceRegex = freezed,Object? replaceRegex = freezed,Object? imageStyle = freezed,Object? imageDecode = freezed,Object? payAction = freezed,Object? callBackJs = freezed,}) {
  return _then(_self.copyWith(
content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,subContent: freezed == subContent ? _self.subContent : subContent // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,nextContentUrl: freezed == nextContentUrl ? _self.nextContentUrl : nextContentUrl // ignore: cast_nullable_to_non_nullable
as String?,webJs: freezed == webJs ? _self.webJs : webJs // ignore: cast_nullable_to_non_nullable
as String?,sourceRegex: freezed == sourceRegex ? _self.sourceRegex : sourceRegex // ignore: cast_nullable_to_non_nullable
as String?,replaceRegex: freezed == replaceRegex ? _self.replaceRegex : replaceRegex // ignore: cast_nullable_to_non_nullable
as String?,imageStyle: freezed == imageStyle ? _self.imageStyle : imageStyle // ignore: cast_nullable_to_non_nullable
as String?,imageDecode: freezed == imageDecode ? _self.imageDecode : imageDecode // ignore: cast_nullable_to_non_nullable
as String?,payAction: freezed == payAction ? _self.payAction : payAction // ignore: cast_nullable_to_non_nullable
as String?,callBackJs: freezed == callBackJs ? _self.callBackJs : callBackJs // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentRule].
extension ContentRulePatterns on ContentRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentRule value)  $default,){
final _that = this;
switch (_that) {
case _ContentRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentRule value)?  $default,){
final _that = this;
switch (_that) {
case _ContentRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? content,  String? subContent,  String? title,  String? nextContentUrl,  String? webJs,  String? sourceRegex,  String? replaceRegex,  String? imageStyle,  String? imageDecode,  String? payAction,  String? callBackJs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentRule() when $default != null:
return $default(_that.content,_that.subContent,_that.title,_that.nextContentUrl,_that.webJs,_that.sourceRegex,_that.replaceRegex,_that.imageStyle,_that.imageDecode,_that.payAction,_that.callBackJs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? content,  String? subContent,  String? title,  String? nextContentUrl,  String? webJs,  String? sourceRegex,  String? replaceRegex,  String? imageStyle,  String? imageDecode,  String? payAction,  String? callBackJs)  $default,) {final _that = this;
switch (_that) {
case _ContentRule():
return $default(_that.content,_that.subContent,_that.title,_that.nextContentUrl,_that.webJs,_that.sourceRegex,_that.replaceRegex,_that.imageStyle,_that.imageDecode,_that.payAction,_that.callBackJs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? content,  String? subContent,  String? title,  String? nextContentUrl,  String? webJs,  String? sourceRegex,  String? replaceRegex,  String? imageStyle,  String? imageDecode,  String? payAction,  String? callBackJs)?  $default,) {final _that = this;
switch (_that) {
case _ContentRule() when $default != null:
return $default(_that.content,_that.subContent,_that.title,_that.nextContentUrl,_that.webJs,_that.sourceRegex,_that.replaceRegex,_that.imageStyle,_that.imageDecode,_that.payAction,_that.callBackJs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContentRule implements ContentRule {
  const _ContentRule({this.content, this.subContent, this.title, this.nextContentUrl, this.webJs, this.sourceRegex, this.replaceRegex, this.imageStyle, this.imageDecode, this.payAction, this.callBackJs});
  factory _ContentRule.fromJson(Map<String, dynamic> json) => _$ContentRuleFromJson(json);

@override final  String? content;
/// 副文规则，拼接在正文后面（歌词用途属 out-of-scope）。
@override final  String? subContent;
/// 有些网站只能在正文中获取标题。
@override final  String? title;
@override final  String? nextContentUrl;
@override final  String? webJs;
@override final  String? sourceRegex;
/// 替换规则。
@override final  String? replaceRegex;
/// 默认大小居中，FULL 最大宽度。
@override final  String? imageStyle;
/// 图片 bytes 二次解密 js，返回解密后的 bytes。
@override final  String? imageDecode;
/// 购买操作，js 或者包含 `{{js}}` 的 url。
@override final  String? payAction;
/// 监听到事件后执行的回调 js 代码。
@override final  String? callBackJs;

/// Create a copy of ContentRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentRuleCopyWith<_ContentRule> get copyWith => __$ContentRuleCopyWithImpl<_ContentRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContentRuleToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentRule&&(identical(other.content, content) || other.content == content)&&(identical(other.subContent, subContent) || other.subContent == subContent)&&(identical(other.title, title) || other.title == title)&&(identical(other.nextContentUrl, nextContentUrl) || other.nextContentUrl == nextContentUrl)&&(identical(other.webJs, webJs) || other.webJs == webJs)&&(identical(other.sourceRegex, sourceRegex) || other.sourceRegex == sourceRegex)&&(identical(other.replaceRegex, replaceRegex) || other.replaceRegex == replaceRegex)&&(identical(other.imageStyle, imageStyle) || other.imageStyle == imageStyle)&&(identical(other.imageDecode, imageDecode) || other.imageDecode == imageDecode)&&(identical(other.payAction, payAction) || other.payAction == payAction)&&(identical(other.callBackJs, callBackJs) || other.callBackJs == callBackJs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,content,subContent,title,nextContentUrl,webJs,sourceRegex,replaceRegex,imageStyle,imageDecode,payAction,callBackJs);

@override
String toString() {
  return 'ContentRule(content: $content, subContent: $subContent, title: $title, nextContentUrl: $nextContentUrl, webJs: $webJs, sourceRegex: $sourceRegex, replaceRegex: $replaceRegex, imageStyle: $imageStyle, imageDecode: $imageDecode, payAction: $payAction, callBackJs: $callBackJs)';
}


}

/// @nodoc
abstract mixin class _$ContentRuleCopyWith<$Res> implements $ContentRuleCopyWith<$Res> {
  factory _$ContentRuleCopyWith(_ContentRule value, $Res Function(_ContentRule) _then) = __$ContentRuleCopyWithImpl;
@override @useResult
$Res call({
 String? content, String? subContent, String? title, String? nextContentUrl, String? webJs, String? sourceRegex, String? replaceRegex, String? imageStyle, String? imageDecode, String? payAction, String? callBackJs
});




}
/// @nodoc
class __$ContentRuleCopyWithImpl<$Res>
    implements _$ContentRuleCopyWith<$Res> {
  __$ContentRuleCopyWithImpl(this._self, this._then);

  final _ContentRule _self;
  final $Res Function(_ContentRule) _then;

/// Create a copy of ContentRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? content = freezed,Object? subContent = freezed,Object? title = freezed,Object? nextContentUrl = freezed,Object? webJs = freezed,Object? sourceRegex = freezed,Object? replaceRegex = freezed,Object? imageStyle = freezed,Object? imageDecode = freezed,Object? payAction = freezed,Object? callBackJs = freezed,}) {
  return _then(_ContentRule(
content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,subContent: freezed == subContent ? _self.subContent : subContent // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,nextContentUrl: freezed == nextContentUrl ? _self.nextContentUrl : nextContentUrl // ignore: cast_nullable_to_non_nullable
as String?,webJs: freezed == webJs ? _self.webJs : webJs // ignore: cast_nullable_to_non_nullable
as String?,sourceRegex: freezed == sourceRegex ? _self.sourceRegex : sourceRegex // ignore: cast_nullable_to_non_nullable
as String?,replaceRegex: freezed == replaceRegex ? _self.replaceRegex : replaceRegex // ignore: cast_nullable_to_non_nullable
as String?,imageStyle: freezed == imageStyle ? _self.imageStyle : imageStyle // ignore: cast_nullable_to_non_nullable
as String?,imageDecode: freezed == imageDecode ? _self.imageDecode : imageDecode // ignore: cast_nullable_to_non_nullable
as String?,payAction: freezed == payAction ? _self.payAction : payAction // ignore: cast_nullable_to_non_nullable
as String?,callBackJs: freezed == callBackJs ? _self.callBackJs : callBackJs // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ReviewRule {

/// 段评 URL。
 String? get reviewUrl;/// 段评发布者头像。
 String? get avatarRule;/// 段评内容。
 String? get contentRule;/// 段评发布时间。
 String? get postTimeRule;/// 获取段评回复 URL。
 String? get reviewQuoteUrl;/// 点赞 URL。
 String? get voteUpUrl;/// 点踩 URL。
 String? get voteDownUrl;/// 发送回复 URL。
 String? get postReviewUrl;/// 发送回复段评 URL。
 String? get postQuoteUrl;/// 删除段评 URL。
 String? get deleteUrl;
/// Create a copy of ReviewRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewRuleCopyWith<ReviewRule> get copyWith => _$ReviewRuleCopyWithImpl<ReviewRule>(this as ReviewRule, _$identity);

  /// Serializes this ReviewRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewRule&&(identical(other.reviewUrl, reviewUrl) || other.reviewUrl == reviewUrl)&&(identical(other.avatarRule, avatarRule) || other.avatarRule == avatarRule)&&(identical(other.contentRule, contentRule) || other.contentRule == contentRule)&&(identical(other.postTimeRule, postTimeRule) || other.postTimeRule == postTimeRule)&&(identical(other.reviewQuoteUrl, reviewQuoteUrl) || other.reviewQuoteUrl == reviewQuoteUrl)&&(identical(other.voteUpUrl, voteUpUrl) || other.voteUpUrl == voteUpUrl)&&(identical(other.voteDownUrl, voteDownUrl) || other.voteDownUrl == voteDownUrl)&&(identical(other.postReviewUrl, postReviewUrl) || other.postReviewUrl == postReviewUrl)&&(identical(other.postQuoteUrl, postQuoteUrl) || other.postQuoteUrl == postQuoteUrl)&&(identical(other.deleteUrl, deleteUrl) || other.deleteUrl == deleteUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reviewUrl,avatarRule,contentRule,postTimeRule,reviewQuoteUrl,voteUpUrl,voteDownUrl,postReviewUrl,postQuoteUrl,deleteUrl);

@override
String toString() {
  return 'ReviewRule(reviewUrl: $reviewUrl, avatarRule: $avatarRule, contentRule: $contentRule, postTimeRule: $postTimeRule, reviewQuoteUrl: $reviewQuoteUrl, voteUpUrl: $voteUpUrl, voteDownUrl: $voteDownUrl, postReviewUrl: $postReviewUrl, postQuoteUrl: $postQuoteUrl, deleteUrl: $deleteUrl)';
}


}

/// @nodoc
abstract mixin class $ReviewRuleCopyWith<$Res>  {
  factory $ReviewRuleCopyWith(ReviewRule value, $Res Function(ReviewRule) _then) = _$ReviewRuleCopyWithImpl;
@useResult
$Res call({
 String? reviewUrl, String? avatarRule, String? contentRule, String? postTimeRule, String? reviewQuoteUrl, String? voteUpUrl, String? voteDownUrl, String? postReviewUrl, String? postQuoteUrl, String? deleteUrl
});




}
/// @nodoc
class _$ReviewRuleCopyWithImpl<$Res>
    implements $ReviewRuleCopyWith<$Res> {
  _$ReviewRuleCopyWithImpl(this._self, this._then);

  final ReviewRule _self;
  final $Res Function(ReviewRule) _then;

/// Create a copy of ReviewRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reviewUrl = freezed,Object? avatarRule = freezed,Object? contentRule = freezed,Object? postTimeRule = freezed,Object? reviewQuoteUrl = freezed,Object? voteUpUrl = freezed,Object? voteDownUrl = freezed,Object? postReviewUrl = freezed,Object? postQuoteUrl = freezed,Object? deleteUrl = freezed,}) {
  return _then(_self.copyWith(
reviewUrl: freezed == reviewUrl ? _self.reviewUrl : reviewUrl // ignore: cast_nullable_to_non_nullable
as String?,avatarRule: freezed == avatarRule ? _self.avatarRule : avatarRule // ignore: cast_nullable_to_non_nullable
as String?,contentRule: freezed == contentRule ? _self.contentRule : contentRule // ignore: cast_nullable_to_non_nullable
as String?,postTimeRule: freezed == postTimeRule ? _self.postTimeRule : postTimeRule // ignore: cast_nullable_to_non_nullable
as String?,reviewQuoteUrl: freezed == reviewQuoteUrl ? _self.reviewQuoteUrl : reviewQuoteUrl // ignore: cast_nullable_to_non_nullable
as String?,voteUpUrl: freezed == voteUpUrl ? _self.voteUpUrl : voteUpUrl // ignore: cast_nullable_to_non_nullable
as String?,voteDownUrl: freezed == voteDownUrl ? _self.voteDownUrl : voteDownUrl // ignore: cast_nullable_to_non_nullable
as String?,postReviewUrl: freezed == postReviewUrl ? _self.postReviewUrl : postReviewUrl // ignore: cast_nullable_to_non_nullable
as String?,postQuoteUrl: freezed == postQuoteUrl ? _self.postQuoteUrl : postQuoteUrl // ignore: cast_nullable_to_non_nullable
as String?,deleteUrl: freezed == deleteUrl ? _self.deleteUrl : deleteUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewRule].
extension ReviewRulePatterns on ReviewRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewRule value)  $default,){
final _that = this;
switch (_that) {
case _ReviewRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewRule value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? reviewUrl,  String? avatarRule,  String? contentRule,  String? postTimeRule,  String? reviewQuoteUrl,  String? voteUpUrl,  String? voteDownUrl,  String? postReviewUrl,  String? postQuoteUrl,  String? deleteUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewRule() when $default != null:
return $default(_that.reviewUrl,_that.avatarRule,_that.contentRule,_that.postTimeRule,_that.reviewQuoteUrl,_that.voteUpUrl,_that.voteDownUrl,_that.postReviewUrl,_that.postQuoteUrl,_that.deleteUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? reviewUrl,  String? avatarRule,  String? contentRule,  String? postTimeRule,  String? reviewQuoteUrl,  String? voteUpUrl,  String? voteDownUrl,  String? postReviewUrl,  String? postQuoteUrl,  String? deleteUrl)  $default,) {final _that = this;
switch (_that) {
case _ReviewRule():
return $default(_that.reviewUrl,_that.avatarRule,_that.contentRule,_that.postTimeRule,_that.reviewQuoteUrl,_that.voteUpUrl,_that.voteDownUrl,_that.postReviewUrl,_that.postQuoteUrl,_that.deleteUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? reviewUrl,  String? avatarRule,  String? contentRule,  String? postTimeRule,  String? reviewQuoteUrl,  String? voteUpUrl,  String? voteDownUrl,  String? postReviewUrl,  String? postQuoteUrl,  String? deleteUrl)?  $default,) {final _that = this;
switch (_that) {
case _ReviewRule() when $default != null:
return $default(_that.reviewUrl,_that.avatarRule,_that.contentRule,_that.postTimeRule,_that.reviewQuoteUrl,_that.voteUpUrl,_that.voteDownUrl,_that.postReviewUrl,_that.postQuoteUrl,_that.deleteUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReviewRule implements ReviewRule {
  const _ReviewRule({this.reviewUrl, this.avatarRule, this.contentRule, this.postTimeRule, this.reviewQuoteUrl, this.voteUpUrl, this.voteDownUrl, this.postReviewUrl, this.postQuoteUrl, this.deleteUrl});
  factory _ReviewRule.fromJson(Map<String, dynamic> json) => _$ReviewRuleFromJson(json);

/// 段评 URL。
@override final  String? reviewUrl;
/// 段评发布者头像。
@override final  String? avatarRule;
/// 段评内容。
@override final  String? contentRule;
/// 段评发布时间。
@override final  String? postTimeRule;
/// 获取段评回复 URL。
@override final  String? reviewQuoteUrl;
/// 点赞 URL。
@override final  String? voteUpUrl;
/// 点踩 URL。
@override final  String? voteDownUrl;
/// 发送回复 URL。
@override final  String? postReviewUrl;
/// 发送回复段评 URL。
@override final  String? postQuoteUrl;
/// 删除段评 URL。
@override final  String? deleteUrl;

/// Create a copy of ReviewRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewRuleCopyWith<_ReviewRule> get copyWith => __$ReviewRuleCopyWithImpl<_ReviewRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReviewRuleToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewRule&&(identical(other.reviewUrl, reviewUrl) || other.reviewUrl == reviewUrl)&&(identical(other.avatarRule, avatarRule) || other.avatarRule == avatarRule)&&(identical(other.contentRule, contentRule) || other.contentRule == contentRule)&&(identical(other.postTimeRule, postTimeRule) || other.postTimeRule == postTimeRule)&&(identical(other.reviewQuoteUrl, reviewQuoteUrl) || other.reviewQuoteUrl == reviewQuoteUrl)&&(identical(other.voteUpUrl, voteUpUrl) || other.voteUpUrl == voteUpUrl)&&(identical(other.voteDownUrl, voteDownUrl) || other.voteDownUrl == voteDownUrl)&&(identical(other.postReviewUrl, postReviewUrl) || other.postReviewUrl == postReviewUrl)&&(identical(other.postQuoteUrl, postQuoteUrl) || other.postQuoteUrl == postQuoteUrl)&&(identical(other.deleteUrl, deleteUrl) || other.deleteUrl == deleteUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reviewUrl,avatarRule,contentRule,postTimeRule,reviewQuoteUrl,voteUpUrl,voteDownUrl,postReviewUrl,postQuoteUrl,deleteUrl);

@override
String toString() {
  return 'ReviewRule(reviewUrl: $reviewUrl, avatarRule: $avatarRule, contentRule: $contentRule, postTimeRule: $postTimeRule, reviewQuoteUrl: $reviewQuoteUrl, voteUpUrl: $voteUpUrl, voteDownUrl: $voteDownUrl, postReviewUrl: $postReviewUrl, postQuoteUrl: $postQuoteUrl, deleteUrl: $deleteUrl)';
}


}

/// @nodoc
abstract mixin class _$ReviewRuleCopyWith<$Res> implements $ReviewRuleCopyWith<$Res> {
  factory _$ReviewRuleCopyWith(_ReviewRule value, $Res Function(_ReviewRule) _then) = __$ReviewRuleCopyWithImpl;
@override @useResult
$Res call({
 String? reviewUrl, String? avatarRule, String? contentRule, String? postTimeRule, String? reviewQuoteUrl, String? voteUpUrl, String? voteDownUrl, String? postReviewUrl, String? postQuoteUrl, String? deleteUrl
});




}
/// @nodoc
class __$ReviewRuleCopyWithImpl<$Res>
    implements _$ReviewRuleCopyWith<$Res> {
  __$ReviewRuleCopyWithImpl(this._self, this._then);

  final _ReviewRule _self;
  final $Res Function(_ReviewRule) _then;

/// Create a copy of ReviewRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reviewUrl = freezed,Object? avatarRule = freezed,Object? contentRule = freezed,Object? postTimeRule = freezed,Object? reviewQuoteUrl = freezed,Object? voteUpUrl = freezed,Object? voteDownUrl = freezed,Object? postReviewUrl = freezed,Object? postQuoteUrl = freezed,Object? deleteUrl = freezed,}) {
  return _then(_ReviewRule(
reviewUrl: freezed == reviewUrl ? _self.reviewUrl : reviewUrl // ignore: cast_nullable_to_non_nullable
as String?,avatarRule: freezed == avatarRule ? _self.avatarRule : avatarRule // ignore: cast_nullable_to_non_nullable
as String?,contentRule: freezed == contentRule ? _self.contentRule : contentRule // ignore: cast_nullable_to_non_nullable
as String?,postTimeRule: freezed == postTimeRule ? _self.postTimeRule : postTimeRule // ignore: cast_nullable_to_non_nullable
as String?,reviewQuoteUrl: freezed == reviewQuoteUrl ? _self.reviewQuoteUrl : reviewQuoteUrl // ignore: cast_nullable_to_non_nullable
as String?,voteUpUrl: freezed == voteUpUrl ? _self.voteUpUrl : voteUpUrl // ignore: cast_nullable_to_non_nullable
as String?,voteDownUrl: freezed == voteDownUrl ? _self.voteDownUrl : voteDownUrl // ignore: cast_nullable_to_non_nullable
as String?,postReviewUrl: freezed == postReviewUrl ? _self.postReviewUrl : postReviewUrl // ignore: cast_nullable_to_non_nullable
as String?,postQuoteUrl: freezed == postQuoteUrl ? _self.postQuoteUrl : postQuoteUrl // ignore: cast_nullable_to_non_nullable
as String?,deleteUrl: freezed == deleteUrl ? _self.deleteUrl : deleteUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
