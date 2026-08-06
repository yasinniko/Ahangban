// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'metadata_search_query.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MetadataSearchQuery {

 String? get title; String? get artistName; String? get albumTitle; String? get acoustId; String? get filePath;/// Chromaprint fingerprint string (never the audio bytes).
 String? get fingerprint;/// Track duration in whole seconds (AcoustID).
 int? get durationSecs; int get limit;
/// Create a copy of MetadataSearchQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MetadataSearchQueryCopyWith<MetadataSearchQuery> get copyWith => _$MetadataSearchQueryCopyWithImpl<MetadataSearchQuery>(this as MetadataSearchQuery, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MetadataSearchQuery&&(identical(other.title, title) || other.title == title)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle)&&(identical(other.acoustId, acoustId) || other.acoustId == acoustId)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.fingerprint, fingerprint) || other.fingerprint == fingerprint)&&(identical(other.durationSecs, durationSecs) || other.durationSecs == durationSecs)&&(identical(other.limit, limit) || other.limit == limit));
}


@override
int get hashCode => Object.hash(runtimeType,title,artistName,albumTitle,acoustId,filePath,fingerprint,durationSecs,limit);

@override
String toString() {
  return 'MetadataSearchQuery(title: $title, artistName: $artistName, albumTitle: $albumTitle, acoustId: $acoustId, filePath: $filePath, fingerprint: $fingerprint, durationSecs: $durationSecs, limit: $limit)';
}


}

/// @nodoc
abstract mixin class $MetadataSearchQueryCopyWith<$Res>  {
  factory $MetadataSearchQueryCopyWith(MetadataSearchQuery value, $Res Function(MetadataSearchQuery) _then) = _$MetadataSearchQueryCopyWithImpl;
@useResult
$Res call({
 String? title, String? artistName, String? albumTitle, String? acoustId, String? filePath, String? fingerprint, int? durationSecs, int limit
});




}
/// @nodoc
class _$MetadataSearchQueryCopyWithImpl<$Res>
    implements $MetadataSearchQueryCopyWith<$Res> {
  _$MetadataSearchQueryCopyWithImpl(this._self, this._then);

  final MetadataSearchQuery _self;
  final $Res Function(MetadataSearchQuery) _then;

/// Create a copy of MetadataSearchQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? artistName = freezed,Object? albumTitle = freezed,Object? acoustId = freezed,Object? filePath = freezed,Object? fingerprint = freezed,Object? durationSecs = freezed,Object? limit = null,}) {
  return _then(_self.copyWith(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,acoustId: freezed == acoustId ? _self.acoustId : acoustId // ignore: cast_nullable_to_non_nullable
as String?,filePath: freezed == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String?,fingerprint: freezed == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String?,durationSecs: freezed == durationSecs ? _self.durationSecs : durationSecs // ignore: cast_nullable_to_non_nullable
as int?,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MetadataSearchQuery].
extension MetadataSearchQueryPatterns on MetadataSearchQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MetadataSearchQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MetadataSearchQuery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MetadataSearchQuery value)  $default,){
final _that = this;
switch (_that) {
case _MetadataSearchQuery():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MetadataSearchQuery value)?  $default,){
final _that = this;
switch (_that) {
case _MetadataSearchQuery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? title,  String? artistName,  String? albumTitle,  String? acoustId,  String? filePath,  String? fingerprint,  int? durationSecs,  int limit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MetadataSearchQuery() when $default != null:
return $default(_that.title,_that.artistName,_that.albumTitle,_that.acoustId,_that.filePath,_that.fingerprint,_that.durationSecs,_that.limit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? title,  String? artistName,  String? albumTitle,  String? acoustId,  String? filePath,  String? fingerprint,  int? durationSecs,  int limit)  $default,) {final _that = this;
switch (_that) {
case _MetadataSearchQuery():
return $default(_that.title,_that.artistName,_that.albumTitle,_that.acoustId,_that.filePath,_that.fingerprint,_that.durationSecs,_that.limit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? title,  String? artistName,  String? albumTitle,  String? acoustId,  String? filePath,  String? fingerprint,  int? durationSecs,  int limit)?  $default,) {final _that = this;
switch (_that) {
case _MetadataSearchQuery() when $default != null:
return $default(_that.title,_that.artistName,_that.albumTitle,_that.acoustId,_that.filePath,_that.fingerprint,_that.durationSecs,_that.limit);case _:
  return null;

}
}

}

/// @nodoc


class _MetadataSearchQuery implements MetadataSearchQuery {
  const _MetadataSearchQuery({this.title, this.artistName, this.albumTitle, this.acoustId, this.filePath, this.fingerprint, this.durationSecs, this.limit = 20});
  

@override final  String? title;
@override final  String? artistName;
@override final  String? albumTitle;
@override final  String? acoustId;
@override final  String? filePath;
/// Chromaprint fingerprint string (never the audio bytes).
@override final  String? fingerprint;
/// Track duration in whole seconds (AcoustID).
@override final  int? durationSecs;
@override@JsonKey() final  int limit;

/// Create a copy of MetadataSearchQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MetadataSearchQueryCopyWith<_MetadataSearchQuery> get copyWith => __$MetadataSearchQueryCopyWithImpl<_MetadataSearchQuery>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MetadataSearchQuery&&(identical(other.title, title) || other.title == title)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle)&&(identical(other.acoustId, acoustId) || other.acoustId == acoustId)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.fingerprint, fingerprint) || other.fingerprint == fingerprint)&&(identical(other.durationSecs, durationSecs) || other.durationSecs == durationSecs)&&(identical(other.limit, limit) || other.limit == limit));
}


@override
int get hashCode => Object.hash(runtimeType,title,artistName,albumTitle,acoustId,filePath,fingerprint,durationSecs,limit);

@override
String toString() {
  return 'MetadataSearchQuery(title: $title, artistName: $artistName, albumTitle: $albumTitle, acoustId: $acoustId, filePath: $filePath, fingerprint: $fingerprint, durationSecs: $durationSecs, limit: $limit)';
}


}

/// @nodoc
abstract mixin class _$MetadataSearchQueryCopyWith<$Res> implements $MetadataSearchQueryCopyWith<$Res> {
  factory _$MetadataSearchQueryCopyWith(_MetadataSearchQuery value, $Res Function(_MetadataSearchQuery) _then) = __$MetadataSearchQueryCopyWithImpl;
@override @useResult
$Res call({
 String? title, String? artistName, String? albumTitle, String? acoustId, String? filePath, String? fingerprint, int? durationSecs, int limit
});




}
/// @nodoc
class __$MetadataSearchQueryCopyWithImpl<$Res>
    implements _$MetadataSearchQueryCopyWith<$Res> {
  __$MetadataSearchQueryCopyWithImpl(this._self, this._then);

  final _MetadataSearchQuery _self;
  final $Res Function(_MetadataSearchQuery) _then;

/// Create a copy of MetadataSearchQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? artistName = freezed,Object? albumTitle = freezed,Object? acoustId = freezed,Object? filePath = freezed,Object? fingerprint = freezed,Object? durationSecs = freezed,Object? limit = null,}) {
  return _then(_MetadataSearchQuery(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,acoustId: freezed == acoustId ? _self.acoustId : acoustId // ignore: cast_nullable_to_non_nullable
as String?,filePath: freezed == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String?,fingerprint: freezed == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String?,durationSecs: freezed == durationSecs ? _self.durationSecs : durationSecs // ignore: cast_nullable_to_non_nullable
as int?,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
