// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'corrupted_file_log.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CorruptedFileLog {

 String get id; String get filePath; String? get songId; List<String> get reasons; DateTime get detectedAt; String? get inspectionJson; bool get ignored;
/// Create a copy of CorruptedFileLog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CorruptedFileLogCopyWith<CorruptedFileLog> get copyWith => _$CorruptedFileLogCopyWithImpl<CorruptedFileLog>(this as CorruptedFileLog, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CorruptedFileLog&&(identical(other.id, id) || other.id == id)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.songId, songId) || other.songId == songId)&&const DeepCollectionEquality().equals(other.reasons, reasons)&&(identical(other.detectedAt, detectedAt) || other.detectedAt == detectedAt)&&(identical(other.inspectionJson, inspectionJson) || other.inspectionJson == inspectionJson)&&(identical(other.ignored, ignored) || other.ignored == ignored));
}


@override
int get hashCode => Object.hash(runtimeType,id,filePath,songId,const DeepCollectionEquality().hash(reasons),detectedAt,inspectionJson,ignored);

@override
String toString() {
  return 'CorruptedFileLog(id: $id, filePath: $filePath, songId: $songId, reasons: $reasons, detectedAt: $detectedAt, inspectionJson: $inspectionJson, ignored: $ignored)';
}


}

/// @nodoc
abstract mixin class $CorruptedFileLogCopyWith<$Res>  {
  factory $CorruptedFileLogCopyWith(CorruptedFileLog value, $Res Function(CorruptedFileLog) _then) = _$CorruptedFileLogCopyWithImpl;
@useResult
$Res call({
 String id, String filePath, String? songId, List<String> reasons, DateTime detectedAt, String? inspectionJson, bool ignored
});




}
/// @nodoc
class _$CorruptedFileLogCopyWithImpl<$Res>
    implements $CorruptedFileLogCopyWith<$Res> {
  _$CorruptedFileLogCopyWithImpl(this._self, this._then);

  final CorruptedFileLog _self;
  final $Res Function(CorruptedFileLog) _then;

/// Create a copy of CorruptedFileLog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? filePath = null,Object? songId = freezed,Object? reasons = null,Object? detectedAt = null,Object? inspectionJson = freezed,Object? ignored = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,songId: freezed == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String?,reasons: null == reasons ? _self.reasons : reasons // ignore: cast_nullable_to_non_nullable
as List<String>,detectedAt: null == detectedAt ? _self.detectedAt : detectedAt // ignore: cast_nullable_to_non_nullable
as DateTime,inspectionJson: freezed == inspectionJson ? _self.inspectionJson : inspectionJson // ignore: cast_nullable_to_non_nullable
as String?,ignored: null == ignored ? _self.ignored : ignored // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CorruptedFileLog].
extension CorruptedFileLogPatterns on CorruptedFileLog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CorruptedFileLog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CorruptedFileLog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CorruptedFileLog value)  $default,){
final _that = this;
switch (_that) {
case _CorruptedFileLog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CorruptedFileLog value)?  $default,){
final _that = this;
switch (_that) {
case _CorruptedFileLog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String filePath,  String? songId,  List<String> reasons,  DateTime detectedAt,  String? inspectionJson,  bool ignored)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CorruptedFileLog() when $default != null:
return $default(_that.id,_that.filePath,_that.songId,_that.reasons,_that.detectedAt,_that.inspectionJson,_that.ignored);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String filePath,  String? songId,  List<String> reasons,  DateTime detectedAt,  String? inspectionJson,  bool ignored)  $default,) {final _that = this;
switch (_that) {
case _CorruptedFileLog():
return $default(_that.id,_that.filePath,_that.songId,_that.reasons,_that.detectedAt,_that.inspectionJson,_that.ignored);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String filePath,  String? songId,  List<String> reasons,  DateTime detectedAt,  String? inspectionJson,  bool ignored)?  $default,) {final _that = this;
switch (_that) {
case _CorruptedFileLog() when $default != null:
return $default(_that.id,_that.filePath,_that.songId,_that.reasons,_that.detectedAt,_that.inspectionJson,_that.ignored);case _:
  return null;

}
}

}

/// @nodoc


class _CorruptedFileLog implements CorruptedFileLog {
  const _CorruptedFileLog({required this.id, required this.filePath, this.songId, required final  List<String> reasons, required this.detectedAt, this.inspectionJson, this.ignored = false}): _reasons = reasons;
  

@override final  String id;
@override final  String filePath;
@override final  String? songId;
 final  List<String> _reasons;
@override List<String> get reasons {
  if (_reasons is EqualUnmodifiableListView) return _reasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reasons);
}

@override final  DateTime detectedAt;
@override final  String? inspectionJson;
@override@JsonKey() final  bool ignored;

/// Create a copy of CorruptedFileLog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CorruptedFileLogCopyWith<_CorruptedFileLog> get copyWith => __$CorruptedFileLogCopyWithImpl<_CorruptedFileLog>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CorruptedFileLog&&(identical(other.id, id) || other.id == id)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.songId, songId) || other.songId == songId)&&const DeepCollectionEquality().equals(other._reasons, _reasons)&&(identical(other.detectedAt, detectedAt) || other.detectedAt == detectedAt)&&(identical(other.inspectionJson, inspectionJson) || other.inspectionJson == inspectionJson)&&(identical(other.ignored, ignored) || other.ignored == ignored));
}


@override
int get hashCode => Object.hash(runtimeType,id,filePath,songId,const DeepCollectionEquality().hash(_reasons),detectedAt,inspectionJson,ignored);

@override
String toString() {
  return 'CorruptedFileLog(id: $id, filePath: $filePath, songId: $songId, reasons: $reasons, detectedAt: $detectedAt, inspectionJson: $inspectionJson, ignored: $ignored)';
}


}

/// @nodoc
abstract mixin class _$CorruptedFileLogCopyWith<$Res> implements $CorruptedFileLogCopyWith<$Res> {
  factory _$CorruptedFileLogCopyWith(_CorruptedFileLog value, $Res Function(_CorruptedFileLog) _then) = __$CorruptedFileLogCopyWithImpl;
@override @useResult
$Res call({
 String id, String filePath, String? songId, List<String> reasons, DateTime detectedAt, String? inspectionJson, bool ignored
});




}
/// @nodoc
class __$CorruptedFileLogCopyWithImpl<$Res>
    implements _$CorruptedFileLogCopyWith<$Res> {
  __$CorruptedFileLogCopyWithImpl(this._self, this._then);

  final _CorruptedFileLog _self;
  final $Res Function(_CorruptedFileLog) _then;

/// Create a copy of CorruptedFileLog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? filePath = null,Object? songId = freezed,Object? reasons = null,Object? detectedAt = null,Object? inspectionJson = freezed,Object? ignored = null,}) {
  return _then(_CorruptedFileLog(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,songId: freezed == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String?,reasons: null == reasons ? _self._reasons : reasons // ignore: cast_nullable_to_non_nullable
as List<String>,detectedAt: null == detectedAt ? _self.detectedAt : detectedAt // ignore: cast_nullable_to_non_nullable
as DateTime,inspectionJson: freezed == inspectionJson ? _self.inspectionJson : inspectionJson // ignore: cast_nullable_to_non_nullable
as String?,ignored: null == ignored ? _self.ignored : ignored // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
