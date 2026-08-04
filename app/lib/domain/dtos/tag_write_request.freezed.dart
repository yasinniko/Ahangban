// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tag_write_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TagWriteRequest {

 String get songId; String get filePath; String? get title; String? get artistName; String? get albumTitle; int? get year; int? get trackNumber; String? get genre;
/// Create a copy of TagWriteRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TagWriteRequestCopyWith<TagWriteRequest> get copyWith => _$TagWriteRequestCopyWithImpl<TagWriteRequest>(this as TagWriteRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TagWriteRequest&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.title, title) || other.title == title)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle)&&(identical(other.year, year) || other.year == year)&&(identical(other.trackNumber, trackNumber) || other.trackNumber == trackNumber)&&(identical(other.genre, genre) || other.genre == genre));
}


@override
int get hashCode => Object.hash(runtimeType,songId,filePath,title,artistName,albumTitle,year,trackNumber,genre);

@override
String toString() {
  return 'TagWriteRequest(songId: $songId, filePath: $filePath, title: $title, artistName: $artistName, albumTitle: $albumTitle, year: $year, trackNumber: $trackNumber, genre: $genre)';
}


}

/// @nodoc
abstract mixin class $TagWriteRequestCopyWith<$Res>  {
  factory $TagWriteRequestCopyWith(TagWriteRequest value, $Res Function(TagWriteRequest) _then) = _$TagWriteRequestCopyWithImpl;
@useResult
$Res call({
 String songId, String filePath, String? title, String? artistName, String? albumTitle, int? year, int? trackNumber, String? genre
});




}
/// @nodoc
class _$TagWriteRequestCopyWithImpl<$Res>
    implements $TagWriteRequestCopyWith<$Res> {
  _$TagWriteRequestCopyWithImpl(this._self, this._then);

  final TagWriteRequest _self;
  final $Res Function(TagWriteRequest) _then;

/// Create a copy of TagWriteRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? songId = null,Object? filePath = null,Object? title = freezed,Object? artistName = freezed,Object? albumTitle = freezed,Object? year = freezed,Object? trackNumber = freezed,Object? genre = freezed,}) {
  return _then(_self.copyWith(
songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,trackNumber: freezed == trackNumber ? _self.trackNumber : trackNumber // ignore: cast_nullable_to_non_nullable
as int?,genre: freezed == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TagWriteRequest].
extension TagWriteRequestPatterns on TagWriteRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TagWriteRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TagWriteRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TagWriteRequest value)  $default,){
final _that = this;
switch (_that) {
case _TagWriteRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TagWriteRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TagWriteRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String songId,  String filePath,  String? title,  String? artistName,  String? albumTitle,  int? year,  int? trackNumber,  String? genre)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TagWriteRequest() when $default != null:
return $default(_that.songId,_that.filePath,_that.title,_that.artistName,_that.albumTitle,_that.year,_that.trackNumber,_that.genre);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String songId,  String filePath,  String? title,  String? artistName,  String? albumTitle,  int? year,  int? trackNumber,  String? genre)  $default,) {final _that = this;
switch (_that) {
case _TagWriteRequest():
return $default(_that.songId,_that.filePath,_that.title,_that.artistName,_that.albumTitle,_that.year,_that.trackNumber,_that.genre);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String songId,  String filePath,  String? title,  String? artistName,  String? albumTitle,  int? year,  int? trackNumber,  String? genre)?  $default,) {final _that = this;
switch (_that) {
case _TagWriteRequest() when $default != null:
return $default(_that.songId,_that.filePath,_that.title,_that.artistName,_that.albumTitle,_that.year,_that.trackNumber,_that.genre);case _:
  return null;

}
}

}

/// @nodoc


class _TagWriteRequest implements TagWriteRequest {
  const _TagWriteRequest({required this.songId, required this.filePath, this.title, this.artistName, this.albumTitle, this.year, this.trackNumber, this.genre});
  

@override final  String songId;
@override final  String filePath;
@override final  String? title;
@override final  String? artistName;
@override final  String? albumTitle;
@override final  int? year;
@override final  int? trackNumber;
@override final  String? genre;

/// Create a copy of TagWriteRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TagWriteRequestCopyWith<_TagWriteRequest> get copyWith => __$TagWriteRequestCopyWithImpl<_TagWriteRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TagWriteRequest&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.title, title) || other.title == title)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle)&&(identical(other.year, year) || other.year == year)&&(identical(other.trackNumber, trackNumber) || other.trackNumber == trackNumber)&&(identical(other.genre, genre) || other.genre == genre));
}


@override
int get hashCode => Object.hash(runtimeType,songId,filePath,title,artistName,albumTitle,year,trackNumber,genre);

@override
String toString() {
  return 'TagWriteRequest(songId: $songId, filePath: $filePath, title: $title, artistName: $artistName, albumTitle: $albumTitle, year: $year, trackNumber: $trackNumber, genre: $genre)';
}


}

/// @nodoc
abstract mixin class _$TagWriteRequestCopyWith<$Res> implements $TagWriteRequestCopyWith<$Res> {
  factory _$TagWriteRequestCopyWith(_TagWriteRequest value, $Res Function(_TagWriteRequest) _then) = __$TagWriteRequestCopyWithImpl;
@override @useResult
$Res call({
 String songId, String filePath, String? title, String? artistName, String? albumTitle, int? year, int? trackNumber, String? genre
});




}
/// @nodoc
class __$TagWriteRequestCopyWithImpl<$Res>
    implements _$TagWriteRequestCopyWith<$Res> {
  __$TagWriteRequestCopyWithImpl(this._self, this._then);

  final _TagWriteRequest _self;
  final $Res Function(_TagWriteRequest) _then;

/// Create a copy of TagWriteRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? songId = null,Object? filePath = null,Object? title = freezed,Object? artistName = freezed,Object? albumTitle = freezed,Object? year = freezed,Object? trackNumber = freezed,Object? genre = freezed,}) {
  return _then(_TagWriteRequest(
songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,trackNumber: freezed == trackNumber ? _self.trackNumber : trackNumber // ignore: cast_nullable_to_non_nullable
as int?,genre: freezed == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
