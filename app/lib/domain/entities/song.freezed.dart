// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'song.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Song {

 String get id; String get filePath; String get title; String? get albumId; String? get artistId;/// Display / tag artist name (optional; may be unresolved from library ids).
 String? get artistName;/// Display / tag album title.
 String? get albumTitle; int? get trackNumber; int? get discNumber; int? get durationMs; int? get year; String? get genre; String? get acousticFingerprintId; DateTime? get lastScannedAt;
/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SongCopyWith<Song> get copyWith => _$SongCopyWithImpl<Song>(this as Song, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Song&&(identical(other.id, id) || other.id == id)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.title, title) || other.title == title)&&(identical(other.albumId, albumId) || other.albumId == albumId)&&(identical(other.artistId, artistId) || other.artistId == artistId)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle)&&(identical(other.trackNumber, trackNumber) || other.trackNumber == trackNumber)&&(identical(other.discNumber, discNumber) || other.discNumber == discNumber)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.year, year) || other.year == year)&&(identical(other.genre, genre) || other.genre == genre)&&(identical(other.acousticFingerprintId, acousticFingerprintId) || other.acousticFingerprintId == acousticFingerprintId)&&(identical(other.lastScannedAt, lastScannedAt) || other.lastScannedAt == lastScannedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,filePath,title,albumId,artistId,artistName,albumTitle,trackNumber,discNumber,durationMs,year,genre,acousticFingerprintId,lastScannedAt);

@override
String toString() {
  return 'Song(id: $id, filePath: $filePath, title: $title, albumId: $albumId, artistId: $artistId, artistName: $artistName, albumTitle: $albumTitle, trackNumber: $trackNumber, discNumber: $discNumber, durationMs: $durationMs, year: $year, genre: $genre, acousticFingerprintId: $acousticFingerprintId, lastScannedAt: $lastScannedAt)';
}


}

/// @nodoc
abstract mixin class $SongCopyWith<$Res>  {
  factory $SongCopyWith(Song value, $Res Function(Song) _then) = _$SongCopyWithImpl;
@useResult
$Res call({
 String id, String filePath, String title, String? albumId, String? artistId, String? artistName, String? albumTitle, int? trackNumber, int? discNumber, int? durationMs, int? year, String? genre, String? acousticFingerprintId, DateTime? lastScannedAt
});




}
/// @nodoc
class _$SongCopyWithImpl<$Res>
    implements $SongCopyWith<$Res> {
  _$SongCopyWithImpl(this._self, this._then);

  final Song _self;
  final $Res Function(Song) _then;

/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? filePath = null,Object? title = null,Object? albumId = freezed,Object? artistId = freezed,Object? artistName = freezed,Object? albumTitle = freezed,Object? trackNumber = freezed,Object? discNumber = freezed,Object? durationMs = freezed,Object? year = freezed,Object? genre = freezed,Object? acousticFingerprintId = freezed,Object? lastScannedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,albumId: freezed == albumId ? _self.albumId : albumId // ignore: cast_nullable_to_non_nullable
as String?,artistId: freezed == artistId ? _self.artistId : artistId // ignore: cast_nullable_to_non_nullable
as String?,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,trackNumber: freezed == trackNumber ? _self.trackNumber : trackNumber // ignore: cast_nullable_to_non_nullable
as int?,discNumber: freezed == discNumber ? _self.discNumber : discNumber // ignore: cast_nullable_to_non_nullable
as int?,durationMs: freezed == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,genre: freezed == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as String?,acousticFingerprintId: freezed == acousticFingerprintId ? _self.acousticFingerprintId : acousticFingerprintId // ignore: cast_nullable_to_non_nullable
as String?,lastScannedAt: freezed == lastScannedAt ? _self.lastScannedAt : lastScannedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Song].
extension SongPatterns on Song {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Song value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Song() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Song value)  $default,){
final _that = this;
switch (_that) {
case _Song():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Song value)?  $default,){
final _that = this;
switch (_that) {
case _Song() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String filePath,  String title,  String? albumId,  String? artistId,  String? artistName,  String? albumTitle,  int? trackNumber,  int? discNumber,  int? durationMs,  int? year,  String? genre,  String? acousticFingerprintId,  DateTime? lastScannedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Song() when $default != null:
return $default(_that.id,_that.filePath,_that.title,_that.albumId,_that.artistId,_that.artistName,_that.albumTitle,_that.trackNumber,_that.discNumber,_that.durationMs,_that.year,_that.genre,_that.acousticFingerprintId,_that.lastScannedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String filePath,  String title,  String? albumId,  String? artistId,  String? artistName,  String? albumTitle,  int? trackNumber,  int? discNumber,  int? durationMs,  int? year,  String? genre,  String? acousticFingerprintId,  DateTime? lastScannedAt)  $default,) {final _that = this;
switch (_that) {
case _Song():
return $default(_that.id,_that.filePath,_that.title,_that.albumId,_that.artistId,_that.artistName,_that.albumTitle,_that.trackNumber,_that.discNumber,_that.durationMs,_that.year,_that.genre,_that.acousticFingerprintId,_that.lastScannedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String filePath,  String title,  String? albumId,  String? artistId,  String? artistName,  String? albumTitle,  int? trackNumber,  int? discNumber,  int? durationMs,  int? year,  String? genre,  String? acousticFingerprintId,  DateTime? lastScannedAt)?  $default,) {final _that = this;
switch (_that) {
case _Song() when $default != null:
return $default(_that.id,_that.filePath,_that.title,_that.albumId,_that.artistId,_that.artistName,_that.albumTitle,_that.trackNumber,_that.discNumber,_that.durationMs,_that.year,_that.genre,_that.acousticFingerprintId,_that.lastScannedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Song implements Song {
  const _Song({required this.id, required this.filePath, required this.title, this.albumId, this.artistId, this.artistName, this.albumTitle, this.trackNumber, this.discNumber, this.durationMs, this.year, this.genre, this.acousticFingerprintId, this.lastScannedAt});
  

@override final  String id;
@override final  String filePath;
@override final  String title;
@override final  String? albumId;
@override final  String? artistId;
/// Display / tag artist name (optional; may be unresolved from library ids).
@override final  String? artistName;
/// Display / tag album title.
@override final  String? albumTitle;
@override final  int? trackNumber;
@override final  int? discNumber;
@override final  int? durationMs;
@override final  int? year;
@override final  String? genre;
@override final  String? acousticFingerprintId;
@override final  DateTime? lastScannedAt;

/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SongCopyWith<_Song> get copyWith => __$SongCopyWithImpl<_Song>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Song&&(identical(other.id, id) || other.id == id)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.title, title) || other.title == title)&&(identical(other.albumId, albumId) || other.albumId == albumId)&&(identical(other.artistId, artistId) || other.artistId == artistId)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle)&&(identical(other.trackNumber, trackNumber) || other.trackNumber == trackNumber)&&(identical(other.discNumber, discNumber) || other.discNumber == discNumber)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.year, year) || other.year == year)&&(identical(other.genre, genre) || other.genre == genre)&&(identical(other.acousticFingerprintId, acousticFingerprintId) || other.acousticFingerprintId == acousticFingerprintId)&&(identical(other.lastScannedAt, lastScannedAt) || other.lastScannedAt == lastScannedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,filePath,title,albumId,artistId,artistName,albumTitle,trackNumber,discNumber,durationMs,year,genre,acousticFingerprintId,lastScannedAt);

@override
String toString() {
  return 'Song(id: $id, filePath: $filePath, title: $title, albumId: $albumId, artistId: $artistId, artistName: $artistName, albumTitle: $albumTitle, trackNumber: $trackNumber, discNumber: $discNumber, durationMs: $durationMs, year: $year, genre: $genre, acousticFingerprintId: $acousticFingerprintId, lastScannedAt: $lastScannedAt)';
}


}

/// @nodoc
abstract mixin class _$SongCopyWith<$Res> implements $SongCopyWith<$Res> {
  factory _$SongCopyWith(_Song value, $Res Function(_Song) _then) = __$SongCopyWithImpl;
@override @useResult
$Res call({
 String id, String filePath, String title, String? albumId, String? artistId, String? artistName, String? albumTitle, int? trackNumber, int? discNumber, int? durationMs, int? year, String? genre, String? acousticFingerprintId, DateTime? lastScannedAt
});




}
/// @nodoc
class __$SongCopyWithImpl<$Res>
    implements _$SongCopyWith<$Res> {
  __$SongCopyWithImpl(this._self, this._then);

  final _Song _self;
  final $Res Function(_Song) _then;

/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? filePath = null,Object? title = null,Object? albumId = freezed,Object? artistId = freezed,Object? artistName = freezed,Object? albumTitle = freezed,Object? trackNumber = freezed,Object? discNumber = freezed,Object? durationMs = freezed,Object? year = freezed,Object? genre = freezed,Object? acousticFingerprintId = freezed,Object? lastScannedAt = freezed,}) {
  return _then(_Song(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,albumId: freezed == albumId ? _self.albumId : albumId // ignore: cast_nullable_to_non_nullable
as String?,artistId: freezed == artistId ? _self.artistId : artistId // ignore: cast_nullable_to_non_nullable
as String?,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,trackNumber: freezed == trackNumber ? _self.trackNumber : trackNumber // ignore: cast_nullable_to_non_nullable
as int?,discNumber: freezed == discNumber ? _self.discNumber : discNumber // ignore: cast_nullable_to_non_nullable
as int?,durationMs: freezed == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,genre: freezed == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as String?,acousticFingerprintId: freezed == acousticFingerprintId ? _self.acousticFingerprintId : acousticFingerprintId // ignore: cast_nullable_to_non_nullable
as String?,lastScannedAt: freezed == lastScannedAt ? _self.lastScannedAt : lastScannedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
