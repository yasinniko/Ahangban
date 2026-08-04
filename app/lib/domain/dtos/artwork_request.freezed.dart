// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'artwork_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ArtworkRequest {

 String? get songId; String? get albumTitle; String? get artistName; String? get artworkUrl;
/// Create a copy of ArtworkRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArtworkRequestCopyWith<ArtworkRequest> get copyWith => _$ArtworkRequestCopyWithImpl<ArtworkRequest>(this as ArtworkRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ArtworkRequest&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.artworkUrl, artworkUrl) || other.artworkUrl == artworkUrl));
}


@override
int get hashCode => Object.hash(runtimeType,songId,albumTitle,artistName,artworkUrl);

@override
String toString() {
  return 'ArtworkRequest(songId: $songId, albumTitle: $albumTitle, artistName: $artistName, artworkUrl: $artworkUrl)';
}


}

/// @nodoc
abstract mixin class $ArtworkRequestCopyWith<$Res>  {
  factory $ArtworkRequestCopyWith(ArtworkRequest value, $Res Function(ArtworkRequest) _then) = _$ArtworkRequestCopyWithImpl;
@useResult
$Res call({
 String? songId, String? albumTitle, String? artistName, String? artworkUrl
});




}
/// @nodoc
class _$ArtworkRequestCopyWithImpl<$Res>
    implements $ArtworkRequestCopyWith<$Res> {
  _$ArtworkRequestCopyWithImpl(this._self, this._then);

  final ArtworkRequest _self;
  final $Res Function(ArtworkRequest) _then;

/// Create a copy of ArtworkRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? songId = freezed,Object? albumTitle = freezed,Object? artistName = freezed,Object? artworkUrl = freezed,}) {
  return _then(_self.copyWith(
songId: freezed == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,artworkUrl: freezed == artworkUrl ? _self.artworkUrl : artworkUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ArtworkRequest].
extension ArtworkRequestPatterns on ArtworkRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ArtworkRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ArtworkRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ArtworkRequest value)  $default,){
final _that = this;
switch (_that) {
case _ArtworkRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ArtworkRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ArtworkRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? songId,  String? albumTitle,  String? artistName,  String? artworkUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ArtworkRequest() when $default != null:
return $default(_that.songId,_that.albumTitle,_that.artistName,_that.artworkUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? songId,  String? albumTitle,  String? artistName,  String? artworkUrl)  $default,) {final _that = this;
switch (_that) {
case _ArtworkRequest():
return $default(_that.songId,_that.albumTitle,_that.artistName,_that.artworkUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? songId,  String? albumTitle,  String? artistName,  String? artworkUrl)?  $default,) {final _that = this;
switch (_that) {
case _ArtworkRequest() when $default != null:
return $default(_that.songId,_that.albumTitle,_that.artistName,_that.artworkUrl);case _:
  return null;

}
}

}

/// @nodoc


class _ArtworkRequest implements ArtworkRequest {
  const _ArtworkRequest({this.songId, this.albumTitle, this.artistName, this.artworkUrl});
  

@override final  String? songId;
@override final  String? albumTitle;
@override final  String? artistName;
@override final  String? artworkUrl;

/// Create a copy of ArtworkRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ArtworkRequestCopyWith<_ArtworkRequest> get copyWith => __$ArtworkRequestCopyWithImpl<_ArtworkRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ArtworkRequest&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.artworkUrl, artworkUrl) || other.artworkUrl == artworkUrl));
}


@override
int get hashCode => Object.hash(runtimeType,songId,albumTitle,artistName,artworkUrl);

@override
String toString() {
  return 'ArtworkRequest(songId: $songId, albumTitle: $albumTitle, artistName: $artistName, artworkUrl: $artworkUrl)';
}


}

/// @nodoc
abstract mixin class _$ArtworkRequestCopyWith<$Res> implements $ArtworkRequestCopyWith<$Res> {
  factory _$ArtworkRequestCopyWith(_ArtworkRequest value, $Res Function(_ArtworkRequest) _then) = __$ArtworkRequestCopyWithImpl;
@override @useResult
$Res call({
 String? songId, String? albumTitle, String? artistName, String? artworkUrl
});




}
/// @nodoc
class __$ArtworkRequestCopyWithImpl<$Res>
    implements _$ArtworkRequestCopyWith<$Res> {
  __$ArtworkRequestCopyWithImpl(this._self, this._then);

  final _ArtworkRequest _self;
  final $Res Function(_ArtworkRequest) _then;

/// Create a copy of ArtworkRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? songId = freezed,Object? albumTitle = freezed,Object? artistName = freezed,Object? artworkUrl = freezed,}) {
  return _then(_ArtworkRequest(
songId: freezed == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,artworkUrl: freezed == artworkUrl ? _self.artworkUrl : artworkUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
