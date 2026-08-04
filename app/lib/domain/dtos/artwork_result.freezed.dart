// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'artwork_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ArtworkResult {

 String get providerId; String get imageUrl; String? get localCachePath; int? get width; int? get height;
/// Create a copy of ArtworkResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArtworkResultCopyWith<ArtworkResult> get copyWith => _$ArtworkResultCopyWithImpl<ArtworkResult>(this as ArtworkResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ArtworkResult&&(identical(other.providerId, providerId) || other.providerId == providerId)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.localCachePath, localCachePath) || other.localCachePath == localCachePath)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height));
}


@override
int get hashCode => Object.hash(runtimeType,providerId,imageUrl,localCachePath,width,height);

@override
String toString() {
  return 'ArtworkResult(providerId: $providerId, imageUrl: $imageUrl, localCachePath: $localCachePath, width: $width, height: $height)';
}


}

/// @nodoc
abstract mixin class $ArtworkResultCopyWith<$Res>  {
  factory $ArtworkResultCopyWith(ArtworkResult value, $Res Function(ArtworkResult) _then) = _$ArtworkResultCopyWithImpl;
@useResult
$Res call({
 String providerId, String imageUrl, String? localCachePath, int? width, int? height
});




}
/// @nodoc
class _$ArtworkResultCopyWithImpl<$Res>
    implements $ArtworkResultCopyWith<$Res> {
  _$ArtworkResultCopyWithImpl(this._self, this._then);

  final ArtworkResult _self;
  final $Res Function(ArtworkResult) _then;

/// Create a copy of ArtworkResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? providerId = null,Object? imageUrl = null,Object? localCachePath = freezed,Object? width = freezed,Object? height = freezed,}) {
  return _then(_self.copyWith(
providerId: null == providerId ? _self.providerId : providerId // ignore: cast_nullable_to_non_nullable
as String,imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String,localCachePath: freezed == localCachePath ? _self.localCachePath : localCachePath // ignore: cast_nullable_to_non_nullable
as String?,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ArtworkResult].
extension ArtworkResultPatterns on ArtworkResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ArtworkResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ArtworkResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ArtworkResult value)  $default,){
final _that = this;
switch (_that) {
case _ArtworkResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ArtworkResult value)?  $default,){
final _that = this;
switch (_that) {
case _ArtworkResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String providerId,  String imageUrl,  String? localCachePath,  int? width,  int? height)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ArtworkResult() when $default != null:
return $default(_that.providerId,_that.imageUrl,_that.localCachePath,_that.width,_that.height);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String providerId,  String imageUrl,  String? localCachePath,  int? width,  int? height)  $default,) {final _that = this;
switch (_that) {
case _ArtworkResult():
return $default(_that.providerId,_that.imageUrl,_that.localCachePath,_that.width,_that.height);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String providerId,  String imageUrl,  String? localCachePath,  int? width,  int? height)?  $default,) {final _that = this;
switch (_that) {
case _ArtworkResult() when $default != null:
return $default(_that.providerId,_that.imageUrl,_that.localCachePath,_that.width,_that.height);case _:
  return null;

}
}

}

/// @nodoc


class _ArtworkResult implements ArtworkResult {
  const _ArtworkResult({required this.providerId, required this.imageUrl, this.localCachePath, this.width, this.height});
  

@override final  String providerId;
@override final  String imageUrl;
@override final  String? localCachePath;
@override final  int? width;
@override final  int? height;

/// Create a copy of ArtworkResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ArtworkResultCopyWith<_ArtworkResult> get copyWith => __$ArtworkResultCopyWithImpl<_ArtworkResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ArtworkResult&&(identical(other.providerId, providerId) || other.providerId == providerId)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.localCachePath, localCachePath) || other.localCachePath == localCachePath)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height));
}


@override
int get hashCode => Object.hash(runtimeType,providerId,imageUrl,localCachePath,width,height);

@override
String toString() {
  return 'ArtworkResult(providerId: $providerId, imageUrl: $imageUrl, localCachePath: $localCachePath, width: $width, height: $height)';
}


}

/// @nodoc
abstract mixin class _$ArtworkResultCopyWith<$Res> implements $ArtworkResultCopyWith<$Res> {
  factory _$ArtworkResultCopyWith(_ArtworkResult value, $Res Function(_ArtworkResult) _then) = __$ArtworkResultCopyWithImpl;
@override @useResult
$Res call({
 String providerId, String imageUrl, String? localCachePath, int? width, int? height
});




}
/// @nodoc
class __$ArtworkResultCopyWithImpl<$Res>
    implements _$ArtworkResultCopyWith<$Res> {
  __$ArtworkResultCopyWithImpl(this._self, this._then);

  final _ArtworkResult _self;
  final $Res Function(_ArtworkResult) _then;

/// Create a copy of ArtworkResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? providerId = null,Object? imageUrl = null,Object? localCachePath = freezed,Object? width = freezed,Object? height = freezed,}) {
  return _then(_ArtworkResult(
providerId: null == providerId ? _self.providerId : providerId // ignore: cast_nullable_to_non_nullable
as String,imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String,localCachePath: freezed == localCachePath ? _self.localCachePath : localCachePath // ignore: cast_nullable_to_non_nullable
as String?,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
