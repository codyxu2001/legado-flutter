// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_async_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppAsyncState<T> {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppAsyncState<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AppAsyncState<$T>()';
}


}

/// @nodoc
class $AppAsyncStateCopyWith<T,$Res>  {
$AppAsyncStateCopyWith(AppAsyncState<T> _, $Res Function(AppAsyncState<T>) __);
}


/// Adds pattern-matching-related methods to [AppAsyncState].
extension AppAsyncStatePatterns<T> on AppAsyncState<T> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( StateLoading<T> value)?  loading,TResult Function( StateSuccess<T> value)?  success,TResult Function( StateEmpty<T> value)?  empty,TResult Function( StateError<T> value)?  error,TResult Function( StateNoNetwork<T> value)?  noNetwork,TResult Function( StatePermissionDenied<T> value)?  permissionDenied,required TResult orElse(),}){
final _that = this;
switch (_that) {
case StateLoading() when loading != null:
return loading(_that);case StateSuccess() when success != null:
return success(_that);case StateEmpty() when empty != null:
return empty(_that);case StateError() when error != null:
return error(_that);case StateNoNetwork() when noNetwork != null:
return noNetwork(_that);case StatePermissionDenied() when permissionDenied != null:
return permissionDenied(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( StateLoading<T> value)  loading,required TResult Function( StateSuccess<T> value)  success,required TResult Function( StateEmpty<T> value)  empty,required TResult Function( StateError<T> value)  error,required TResult Function( StateNoNetwork<T> value)  noNetwork,required TResult Function( StatePermissionDenied<T> value)  permissionDenied,}){
final _that = this;
switch (_that) {
case StateLoading():
return loading(_that);case StateSuccess():
return success(_that);case StateEmpty():
return empty(_that);case StateError():
return error(_that);case StateNoNetwork():
return noNetwork(_that);case StatePermissionDenied():
return permissionDenied(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( StateLoading<T> value)?  loading,TResult? Function( StateSuccess<T> value)?  success,TResult? Function( StateEmpty<T> value)?  empty,TResult? Function( StateError<T> value)?  error,TResult? Function( StateNoNetwork<T> value)?  noNetwork,TResult? Function( StatePermissionDenied<T> value)?  permissionDenied,}){
final _that = this;
switch (_that) {
case StateLoading() when loading != null:
return loading(_that);case StateSuccess() when success != null:
return success(_that);case StateEmpty() when empty != null:
return empty(_that);case StateError() when error != null:
return error(_that);case StateNoNetwork() when noNetwork != null:
return noNetwork(_that);case StatePermissionDenied() when permissionDenied != null:
return permissionDenied(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( T value)?  success,TResult Function()?  empty,TResult Function( AppException error)?  error,TResult Function()?  noNetwork,TResult Function()?  permissionDenied,required TResult orElse(),}) {final _that = this;
switch (_that) {
case StateLoading() when loading != null:
return loading();case StateSuccess() when success != null:
return success(_that.value);case StateEmpty() when empty != null:
return empty();case StateError() when error != null:
return error(_that.error);case StateNoNetwork() when noNetwork != null:
return noNetwork();case StatePermissionDenied() when permissionDenied != null:
return permissionDenied();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( T value)  success,required TResult Function()  empty,required TResult Function( AppException error)  error,required TResult Function()  noNetwork,required TResult Function()  permissionDenied,}) {final _that = this;
switch (_that) {
case StateLoading():
return loading();case StateSuccess():
return success(_that.value);case StateEmpty():
return empty();case StateError():
return error(_that.error);case StateNoNetwork():
return noNetwork();case StatePermissionDenied():
return permissionDenied();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( T value)?  success,TResult? Function()?  empty,TResult? Function( AppException error)?  error,TResult? Function()?  noNetwork,TResult? Function()?  permissionDenied,}) {final _that = this;
switch (_that) {
case StateLoading() when loading != null:
return loading();case StateSuccess() when success != null:
return success(_that.value);case StateEmpty() when empty != null:
return empty();case StateError() when error != null:
return error(_that.error);case StateNoNetwork() when noNetwork != null:
return noNetwork();case StatePermissionDenied() when permissionDenied != null:
return permissionDenied();case _:
  return null;

}
}

}

/// @nodoc


class StateLoading<T> implements AppAsyncState<T> {
  const StateLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StateLoading<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AppAsyncState<$T>.loading()';
}


}




/// @nodoc


class StateSuccess<T> implements AppAsyncState<T> {
  const StateSuccess(this.value);
  

 final  T value;

/// Create a copy of AppAsyncState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StateSuccessCopyWith<T, StateSuccess<T>> get copyWith => _$StateSuccessCopyWithImpl<T, StateSuccess<T>>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StateSuccess<T>&&const DeepCollectionEquality().equals(other.value, value));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(value));

@override
String toString() {
  return 'AppAsyncState<$T>.success(value: $value)';
}


}

/// @nodoc
abstract mixin class $StateSuccessCopyWith<T,$Res> implements $AppAsyncStateCopyWith<T, $Res> {
  factory $StateSuccessCopyWith(StateSuccess<T> value, $Res Function(StateSuccess<T>) _then) = _$StateSuccessCopyWithImpl;
@useResult
$Res call({
 T value
});




}
/// @nodoc
class _$StateSuccessCopyWithImpl<T,$Res>
    implements $StateSuccessCopyWith<T, $Res> {
  _$StateSuccessCopyWithImpl(this._self, this._then);

  final StateSuccess<T> _self;
  final $Res Function(StateSuccess<T>) _then;

/// Create a copy of AppAsyncState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = freezed,}) {
  return _then(StateSuccess<T>(
freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as T,
  ));
}


}

/// @nodoc


class StateEmpty<T> implements AppAsyncState<T> {
  const StateEmpty();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StateEmpty<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AppAsyncState<$T>.empty()';
}


}




/// @nodoc


class StateError<T> implements AppAsyncState<T> {
  const StateError(this.error);
  

 final  AppException error;

/// Create a copy of AppAsyncState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StateErrorCopyWith<T, StateError<T>> get copyWith => _$StateErrorCopyWithImpl<T, StateError<T>>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StateError<T>&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,error);

@override
String toString() {
  return 'AppAsyncState<$T>.error(error: $error)';
}


}

/// @nodoc
abstract mixin class $StateErrorCopyWith<T,$Res> implements $AppAsyncStateCopyWith<T, $Res> {
  factory $StateErrorCopyWith(StateError<T> value, $Res Function(StateError<T>) _then) = _$StateErrorCopyWithImpl;
@useResult
$Res call({
 AppException error
});




}
/// @nodoc
class _$StateErrorCopyWithImpl<T,$Res>
    implements $StateErrorCopyWith<T, $Res> {
  _$StateErrorCopyWithImpl(this._self, this._then);

  final StateError<T> _self;
  final $Res Function(StateError<T>) _then;

/// Create a copy of AppAsyncState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(StateError<T>(
null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppException,
  ));
}


}

/// @nodoc


class StateNoNetwork<T> implements AppAsyncState<T> {
  const StateNoNetwork();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StateNoNetwork<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AppAsyncState<$T>.noNetwork()';
}


}




/// @nodoc


class StatePermissionDenied<T> implements AppAsyncState<T> {
  const StatePermissionDenied();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StatePermissionDenied<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AppAsyncState<$T>.permissionDenied()';
}


}




// dart format on
