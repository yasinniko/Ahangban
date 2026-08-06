// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'song_naming_context.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SongNamingContext {

 Song get song; String? get artistName; String? get albumTitle;/// Including leading dot, e.g. `.mp3`.
 String get extension;
/// Create a copy of SongNamingContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SongNamingContextCopyWith<SongNamingContext> get copyWith => _$SongNamingContextCopyWithImpl<SongNamingContext>(this as SongNamingContext, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SongNamingContext&&(identical(other.song, song) || other.song == song)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle)&&(identical(other.extension, extension) || other.extension == extension));
}


@override
int get hashCode => Object.hash(runtimeType,song,artistName,albumTitle,extension);

@override
String toString() {
  return 'SongNamingContext(song: $song, artistName: $artistName, albumTitle: $albumTitle, extension: $extension)';
}


}

/// @nodoc
abstract mixin class $SongNamingContextCopyWith<$Res>  {
  factory $SongNamingContextCopyWith(SongNamingContext value, $Res Function(SongNamingContext) _then) = _$SongNamingContextCopyWithImpl;
@useResult
$Res call({
 Song song, String? artistName, String? albumTitle, String extension
});


$SongCopyWith<$Res> get song;

}
/// @nodoc
class _$SongNamingContextCopyWithImpl<$Res>
    implements $SongNamingContextCopyWith<$Res> {
  _$SongNamingContextCopyWithImpl(this._self, this._then);

  final SongNamingContext _self;
  final $Res Function(SongNamingContext) _then;

/// Create a copy of SongNamingContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? song = null,Object? artistName = freezed,Object? albumTitle = freezed,Object? extension = null,}) {
  return _then(_self.copyWith(
song: null == song ? _self.song : song // ignore: cast_nullable_to_non_nullable
as Song,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,extension: null == extension ? _self.extension : extension // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of SongNamingContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SongCopyWith<$Res> get song {
  
  return $SongCopyWith<$Res>(_self.song, (value) {
    return _then(_self.copyWith(song: value));
  });
}
}


/// Adds pattern-matching-related methods to [SongNamingContext].
extension SongNamingContextPatterns on SongNamingContext {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SongNamingContext value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SongNamingContext() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SongNamingContext value)  $default,){
final _that = this;
switch (_that) {
case _SongNamingContext():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SongNamingContext value)?  $default,){
final _that = this;
switch (_that) {
case _SongNamingContext() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Song song,  String? artistName,  String? albumTitle,  String extension)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SongNamingContext() when $default != null:
return $default(_that.song,_that.artistName,_that.albumTitle,_that.extension);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Song song,  String? artistName,  String? albumTitle,  String extension)  $default,) {final _that = this;
switch (_that) {
case _SongNamingContext():
return $default(_that.song,_that.artistName,_that.albumTitle,_that.extension);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Song song,  String? artistName,  String? albumTitle,  String extension)?  $default,) {final _that = this;
switch (_that) {
case _SongNamingContext() when $default != null:
return $default(_that.song,_that.artistName,_that.albumTitle,_that.extension);case _:
  return null;

}
}

}

/// @nodoc


class _SongNamingContext implements SongNamingContext {
  const _SongNamingContext({required this.song, this.artistName, this.albumTitle, this.extension = ''});
  

@override final  Song song;
@override final  String? artistName;
@override final  String? albumTitle;
/// Including leading dot, e.g. `.mp3`.
@override@JsonKey() final  String extension;

/// Create a copy of SongNamingContext
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SongNamingContextCopyWith<_SongNamingContext> get copyWith => __$SongNamingContextCopyWithImpl<_SongNamingContext>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SongNamingContext&&(identical(other.song, song) || other.song == song)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle)&&(identical(other.extension, extension) || other.extension == extension));
}


@override
int get hashCode => Object.hash(runtimeType,song,artistName,albumTitle,extension);

@override
String toString() {
  return 'SongNamingContext(song: $song, artistName: $artistName, albumTitle: $albumTitle, extension: $extension)';
}


}

/// @nodoc
abstract mixin class _$SongNamingContextCopyWith<$Res> implements $SongNamingContextCopyWith<$Res> {
  factory _$SongNamingContextCopyWith(_SongNamingContext value, $Res Function(_SongNamingContext) _then) = __$SongNamingContextCopyWithImpl;
@override @useResult
$Res call({
 Song song, String? artistName, String? albumTitle, String extension
});


@override $SongCopyWith<$Res> get song;

}
/// @nodoc
class __$SongNamingContextCopyWithImpl<$Res>
    implements _$SongNamingContextCopyWith<$Res> {
  __$SongNamingContextCopyWithImpl(this._self, this._then);

  final _SongNamingContext _self;
  final $Res Function(_SongNamingContext) _then;

/// Create a copy of SongNamingContext
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? song = null,Object? artistName = freezed,Object? albumTitle = freezed,Object? extension = null,}) {
  return _then(_SongNamingContext(
song: null == song ? _self.song : song // ignore: cast_nullable_to_non_nullable
as Song,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,extension: null == extension ? _self.extension : extension // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of SongNamingContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SongCopyWith<$Res> get song {
  
  return $SongCopyWith<$Res>(_self.song, (value) {
    return _then(_self.copyWith(song: value));
  });
}
}

// dart format on
