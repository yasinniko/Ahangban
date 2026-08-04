// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'acoustic_fingerprint.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AcousticFingerprint {

 String get id; String get songId; String get fingerprint; int get durationMs; String? get acoustId; DateTime? get createdAt;
/// Create a copy of AcousticFingerprint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AcousticFingerprintCopyWith<AcousticFingerprint> get copyWith => _$AcousticFingerprintCopyWithImpl<AcousticFingerprint>(this as AcousticFingerprint, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AcousticFingerprint&&(identical(other.id, id) || other.id == id)&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.fingerprint, fingerprint) || other.fingerprint == fingerprint)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.acoustId, acoustId) || other.acoustId == acoustId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,songId,fingerprint,durationMs,acoustId,createdAt);

@override
String toString() {
  return 'AcousticFingerprint(id: $id, songId: $songId, fingerprint: $fingerprint, durationMs: $durationMs, acoustId: $acoustId, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $AcousticFingerprintCopyWith<$Res>  {
  factory $AcousticFingerprintCopyWith(AcousticFingerprint value, $Res Function(AcousticFingerprint) _then) = _$AcousticFingerprintCopyWithImpl;
@useResult
$Res call({
 String id, String songId, String fingerprint, int durationMs, String? acoustId, DateTime? createdAt
});




}
/// @nodoc
class _$AcousticFingerprintCopyWithImpl<$Res>
    implements $AcousticFingerprintCopyWith<$Res> {
  _$AcousticFingerprintCopyWithImpl(this._self, this._then);

  final AcousticFingerprint _self;
  final $Res Function(AcousticFingerprint) _then;

/// Create a copy of AcousticFingerprint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? songId = null,Object? fingerprint = null,Object? durationMs = null,Object? acoustId = freezed,Object? createdAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,durationMs: null == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int,acoustId: freezed == acoustId ? _self.acoustId : acoustId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AcousticFingerprint].
extension AcousticFingerprintPatterns on AcousticFingerprint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AcousticFingerprint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AcousticFingerprint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AcousticFingerprint value)  $default,){
final _that = this;
switch (_that) {
case _AcousticFingerprint():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AcousticFingerprint value)?  $default,){
final _that = this;
switch (_that) {
case _AcousticFingerprint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String songId,  String fingerprint,  int durationMs,  String? acoustId,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AcousticFingerprint() when $default != null:
return $default(_that.id,_that.songId,_that.fingerprint,_that.durationMs,_that.acoustId,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String songId,  String fingerprint,  int durationMs,  String? acoustId,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _AcousticFingerprint():
return $default(_that.id,_that.songId,_that.fingerprint,_that.durationMs,_that.acoustId,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String songId,  String fingerprint,  int durationMs,  String? acoustId,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AcousticFingerprint() when $default != null:
return $default(_that.id,_that.songId,_that.fingerprint,_that.durationMs,_that.acoustId,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _AcousticFingerprint implements AcousticFingerprint {
  const _AcousticFingerprint({required this.id, required this.songId, required this.fingerprint, required this.durationMs, this.acoustId, this.createdAt});
  

@override final  String id;
@override final  String songId;
@override final  String fingerprint;
@override final  int durationMs;
@override final  String? acoustId;
@override final  DateTime? createdAt;

/// Create a copy of AcousticFingerprint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AcousticFingerprintCopyWith<_AcousticFingerprint> get copyWith => __$AcousticFingerprintCopyWithImpl<_AcousticFingerprint>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AcousticFingerprint&&(identical(other.id, id) || other.id == id)&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.fingerprint, fingerprint) || other.fingerprint == fingerprint)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.acoustId, acoustId) || other.acoustId == acoustId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,songId,fingerprint,durationMs,acoustId,createdAt);

@override
String toString() {
  return 'AcousticFingerprint(id: $id, songId: $songId, fingerprint: $fingerprint, durationMs: $durationMs, acoustId: $acoustId, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AcousticFingerprintCopyWith<$Res> implements $AcousticFingerprintCopyWith<$Res> {
  factory _$AcousticFingerprintCopyWith(_AcousticFingerprint value, $Res Function(_AcousticFingerprint) _then) = __$AcousticFingerprintCopyWithImpl;
@override @useResult
$Res call({
 String id, String songId, String fingerprint, int durationMs, String? acoustId, DateTime? createdAt
});




}
/// @nodoc
class __$AcousticFingerprintCopyWithImpl<$Res>
    implements _$AcousticFingerprintCopyWith<$Res> {
  __$AcousticFingerprintCopyWithImpl(this._self, this._then);

  final _AcousticFingerprint _self;
  final $Res Function(_AcousticFingerprint) _then;

/// Create a copy of AcousticFingerprint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? songId = null,Object? fingerprint = null,Object? durationMs = null,Object? acoustId = freezed,Object? createdAt = freezed,}) {
  return _then(_AcousticFingerprint(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,durationMs: null == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int,acoustId: freezed == acoustId ? _self.acoustId : acoustId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
