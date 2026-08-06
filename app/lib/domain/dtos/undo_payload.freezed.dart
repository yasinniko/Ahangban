// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'undo_payload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UndoPayload {

 UndoOperation get operation; String get songId; String get beforePath; String get afterPath;/// JSON map of previous tag fields (title/artist/...).
 String get beforeTagsJson; String get afterTagsJson;
/// Create a copy of UndoPayload
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UndoPayloadCopyWith<UndoPayload> get copyWith => _$UndoPayloadCopyWithImpl<UndoPayload>(this as UndoPayload, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UndoPayload&&(identical(other.operation, operation) || other.operation == operation)&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.beforePath, beforePath) || other.beforePath == beforePath)&&(identical(other.afterPath, afterPath) || other.afterPath == afterPath)&&(identical(other.beforeTagsJson, beforeTagsJson) || other.beforeTagsJson == beforeTagsJson)&&(identical(other.afterTagsJson, afterTagsJson) || other.afterTagsJson == afterTagsJson));
}


@override
int get hashCode => Object.hash(runtimeType,operation,songId,beforePath,afterPath,beforeTagsJson,afterTagsJson);

@override
String toString() {
  return 'UndoPayload(operation: $operation, songId: $songId, beforePath: $beforePath, afterPath: $afterPath, beforeTagsJson: $beforeTagsJson, afterTagsJson: $afterTagsJson)';
}


}

/// @nodoc
abstract mixin class $UndoPayloadCopyWith<$Res>  {
  factory $UndoPayloadCopyWith(UndoPayload value, $Res Function(UndoPayload) _then) = _$UndoPayloadCopyWithImpl;
@useResult
$Res call({
 UndoOperation operation, String songId, String beforePath, String afterPath, String beforeTagsJson, String afterTagsJson
});




}
/// @nodoc
class _$UndoPayloadCopyWithImpl<$Res>
    implements $UndoPayloadCopyWith<$Res> {
  _$UndoPayloadCopyWithImpl(this._self, this._then);

  final UndoPayload _self;
  final $Res Function(UndoPayload) _then;

/// Create a copy of UndoPayload
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? operation = null,Object? songId = null,Object? beforePath = null,Object? afterPath = null,Object? beforeTagsJson = null,Object? afterTagsJson = null,}) {
  return _then(_self.copyWith(
operation: null == operation ? _self.operation : operation // ignore: cast_nullable_to_non_nullable
as UndoOperation,songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,beforePath: null == beforePath ? _self.beforePath : beforePath // ignore: cast_nullable_to_non_nullable
as String,afterPath: null == afterPath ? _self.afterPath : afterPath // ignore: cast_nullable_to_non_nullable
as String,beforeTagsJson: null == beforeTagsJson ? _self.beforeTagsJson : beforeTagsJson // ignore: cast_nullable_to_non_nullable
as String,afterTagsJson: null == afterTagsJson ? _self.afterTagsJson : afterTagsJson // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UndoPayload].
extension UndoPayloadPatterns on UndoPayload {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UndoPayload value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UndoPayload() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UndoPayload value)  $default,){
final _that = this;
switch (_that) {
case _UndoPayload():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UndoPayload value)?  $default,){
final _that = this;
switch (_that) {
case _UndoPayload() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UndoOperation operation,  String songId,  String beforePath,  String afterPath,  String beforeTagsJson,  String afterTagsJson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UndoPayload() when $default != null:
return $default(_that.operation,_that.songId,_that.beforePath,_that.afterPath,_that.beforeTagsJson,_that.afterTagsJson);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UndoOperation operation,  String songId,  String beforePath,  String afterPath,  String beforeTagsJson,  String afterTagsJson)  $default,) {final _that = this;
switch (_that) {
case _UndoPayload():
return $default(_that.operation,_that.songId,_that.beforePath,_that.afterPath,_that.beforeTagsJson,_that.afterTagsJson);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UndoOperation operation,  String songId,  String beforePath,  String afterPath,  String beforeTagsJson,  String afterTagsJson)?  $default,) {final _that = this;
switch (_that) {
case _UndoPayload() when $default != null:
return $default(_that.operation,_that.songId,_that.beforePath,_that.afterPath,_that.beforeTagsJson,_that.afterTagsJson);case _:
  return null;

}
}

}

/// @nodoc


class _UndoPayload extends UndoPayload {
  const _UndoPayload({required this.operation, required this.songId, required this.beforePath, required this.afterPath, this.beforeTagsJson = '{}', this.afterTagsJson = '{}'}): super._();
  

@override final  UndoOperation operation;
@override final  String songId;
@override final  String beforePath;
@override final  String afterPath;
/// JSON map of previous tag fields (title/artist/...).
@override@JsonKey() final  String beforeTagsJson;
@override@JsonKey() final  String afterTagsJson;

/// Create a copy of UndoPayload
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UndoPayloadCopyWith<_UndoPayload> get copyWith => __$UndoPayloadCopyWithImpl<_UndoPayload>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UndoPayload&&(identical(other.operation, operation) || other.operation == operation)&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.beforePath, beforePath) || other.beforePath == beforePath)&&(identical(other.afterPath, afterPath) || other.afterPath == afterPath)&&(identical(other.beforeTagsJson, beforeTagsJson) || other.beforeTagsJson == beforeTagsJson)&&(identical(other.afterTagsJson, afterTagsJson) || other.afterTagsJson == afterTagsJson));
}


@override
int get hashCode => Object.hash(runtimeType,operation,songId,beforePath,afterPath,beforeTagsJson,afterTagsJson);

@override
String toString() {
  return 'UndoPayload(operation: $operation, songId: $songId, beforePath: $beforePath, afterPath: $afterPath, beforeTagsJson: $beforeTagsJson, afterTagsJson: $afterTagsJson)';
}


}

/// @nodoc
abstract mixin class _$UndoPayloadCopyWith<$Res> implements $UndoPayloadCopyWith<$Res> {
  factory _$UndoPayloadCopyWith(_UndoPayload value, $Res Function(_UndoPayload) _then) = __$UndoPayloadCopyWithImpl;
@override @useResult
$Res call({
 UndoOperation operation, String songId, String beforePath, String afterPath, String beforeTagsJson, String afterTagsJson
});




}
/// @nodoc
class __$UndoPayloadCopyWithImpl<$Res>
    implements _$UndoPayloadCopyWith<$Res> {
  __$UndoPayloadCopyWithImpl(this._self, this._then);

  final _UndoPayload _self;
  final $Res Function(_UndoPayload) _then;

/// Create a copy of UndoPayload
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? operation = null,Object? songId = null,Object? beforePath = null,Object? afterPath = null,Object? beforeTagsJson = null,Object? afterTagsJson = null,}) {
  return _then(_UndoPayload(
operation: null == operation ? _self.operation : operation // ignore: cast_nullable_to_non_nullable
as UndoOperation,songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,beforePath: null == beforePath ? _self.beforePath : beforePath // ignore: cast_nullable_to_non_nullable
as String,afterPath: null == afterPath ? _self.afterPath : afterPath // ignore: cast_nullable_to_non_nullable
as String,beforeTagsJson: null == beforeTagsJson ? _self.beforeTagsJson : beforeTagsJson // ignore: cast_nullable_to_non_nullable
as String,afterTagsJson: null == afterTagsJson ? _self.afterTagsJson : afterTagsJson // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
