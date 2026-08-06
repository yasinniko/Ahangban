// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'metadata_candidate.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MetadataCandidate {

 String get providerId; String? get title; String? get artistName; String? get albumTitle; int? get year; int? get trackNumber; String? get genre; String? get artworkUrl; String? get externalId; ConfidenceScore get confidence;
/// Create a copy of MetadataCandidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MetadataCandidateCopyWith<MetadataCandidate> get copyWith => _$MetadataCandidateCopyWithImpl<MetadataCandidate>(this as MetadataCandidate, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MetadataCandidate&&(identical(other.providerId, providerId) || other.providerId == providerId)&&(identical(other.title, title) || other.title == title)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle)&&(identical(other.year, year) || other.year == year)&&(identical(other.trackNumber, trackNumber) || other.trackNumber == trackNumber)&&(identical(other.genre, genre) || other.genre == genre)&&(identical(other.artworkUrl, artworkUrl) || other.artworkUrl == artworkUrl)&&(identical(other.externalId, externalId) || other.externalId == externalId)&&(identical(other.confidence, confidence) || other.confidence == confidence));
}


@override
int get hashCode => Object.hash(runtimeType,providerId,title,artistName,albumTitle,year,trackNumber,genre,artworkUrl,externalId,confidence);

@override
String toString() {
  return 'MetadataCandidate(providerId: $providerId, title: $title, artistName: $artistName, albumTitle: $albumTitle, year: $year, trackNumber: $trackNumber, genre: $genre, artworkUrl: $artworkUrl, externalId: $externalId, confidence: $confidence)';
}


}

/// @nodoc
abstract mixin class $MetadataCandidateCopyWith<$Res>  {
  factory $MetadataCandidateCopyWith(MetadataCandidate value, $Res Function(MetadataCandidate) _then) = _$MetadataCandidateCopyWithImpl;
@useResult
$Res call({
 String providerId, String? title, String? artistName, String? albumTitle, int? year, int? trackNumber, String? genre, String? artworkUrl, String? externalId, ConfidenceScore confidence
});


$ConfidenceScoreCopyWith<$Res> get confidence;

}
/// @nodoc
class _$MetadataCandidateCopyWithImpl<$Res>
    implements $MetadataCandidateCopyWith<$Res> {
  _$MetadataCandidateCopyWithImpl(this._self, this._then);

  final MetadataCandidate _self;
  final $Res Function(MetadataCandidate) _then;

/// Create a copy of MetadataCandidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? providerId = null,Object? title = freezed,Object? artistName = freezed,Object? albumTitle = freezed,Object? year = freezed,Object? trackNumber = freezed,Object? genre = freezed,Object? artworkUrl = freezed,Object? externalId = freezed,Object? confidence = null,}) {
  return _then(_self.copyWith(
providerId: null == providerId ? _self.providerId : providerId // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,trackNumber: freezed == trackNumber ? _self.trackNumber : trackNumber // ignore: cast_nullable_to_non_nullable
as int?,genre: freezed == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as String?,artworkUrl: freezed == artworkUrl ? _self.artworkUrl : artworkUrl // ignore: cast_nullable_to_non_nullable
as String?,externalId: freezed == externalId ? _self.externalId : externalId // ignore: cast_nullable_to_non_nullable
as String?,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as ConfidenceScore,
  ));
}
/// Create a copy of MetadataCandidate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConfidenceScoreCopyWith<$Res> get confidence {
  
  return $ConfidenceScoreCopyWith<$Res>(_self.confidence, (value) {
    return _then(_self.copyWith(confidence: value));
  });
}
}


/// Adds pattern-matching-related methods to [MetadataCandidate].
extension MetadataCandidatePatterns on MetadataCandidate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MetadataCandidate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MetadataCandidate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MetadataCandidate value)  $default,){
final _that = this;
switch (_that) {
case _MetadataCandidate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MetadataCandidate value)?  $default,){
final _that = this;
switch (_that) {
case _MetadataCandidate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String providerId,  String? title,  String? artistName,  String? albumTitle,  int? year,  int? trackNumber,  String? genre,  String? artworkUrl,  String? externalId,  ConfidenceScore confidence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MetadataCandidate() when $default != null:
return $default(_that.providerId,_that.title,_that.artistName,_that.albumTitle,_that.year,_that.trackNumber,_that.genre,_that.artworkUrl,_that.externalId,_that.confidence);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String providerId,  String? title,  String? artistName,  String? albumTitle,  int? year,  int? trackNumber,  String? genre,  String? artworkUrl,  String? externalId,  ConfidenceScore confidence)  $default,) {final _that = this;
switch (_that) {
case _MetadataCandidate():
return $default(_that.providerId,_that.title,_that.artistName,_that.albumTitle,_that.year,_that.trackNumber,_that.genre,_that.artworkUrl,_that.externalId,_that.confidence);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String providerId,  String? title,  String? artistName,  String? albumTitle,  int? year,  int? trackNumber,  String? genre,  String? artworkUrl,  String? externalId,  ConfidenceScore confidence)?  $default,) {final _that = this;
switch (_that) {
case _MetadataCandidate() when $default != null:
return $default(_that.providerId,_that.title,_that.artistName,_that.albumTitle,_that.year,_that.trackNumber,_that.genre,_that.artworkUrl,_that.externalId,_that.confidence);case _:
  return null;

}
}

}

/// @nodoc


class _MetadataCandidate implements MetadataCandidate {
  const _MetadataCandidate({required this.providerId, this.title, this.artistName, this.albumTitle, this.year, this.trackNumber, this.genre, this.artworkUrl, this.externalId, required this.confidence});
  

@override final  String providerId;
@override final  String? title;
@override final  String? artistName;
@override final  String? albumTitle;
@override final  int? year;
@override final  int? trackNumber;
@override final  String? genre;
@override final  String? artworkUrl;
@override final  String? externalId;
@override final  ConfidenceScore confidence;

/// Create a copy of MetadataCandidate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MetadataCandidateCopyWith<_MetadataCandidate> get copyWith => __$MetadataCandidateCopyWithImpl<_MetadataCandidate>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MetadataCandidate&&(identical(other.providerId, providerId) || other.providerId == providerId)&&(identical(other.title, title) || other.title == title)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle)&&(identical(other.year, year) || other.year == year)&&(identical(other.trackNumber, trackNumber) || other.trackNumber == trackNumber)&&(identical(other.genre, genre) || other.genre == genre)&&(identical(other.artworkUrl, artworkUrl) || other.artworkUrl == artworkUrl)&&(identical(other.externalId, externalId) || other.externalId == externalId)&&(identical(other.confidence, confidence) || other.confidence == confidence));
}


@override
int get hashCode => Object.hash(runtimeType,providerId,title,artistName,albumTitle,year,trackNumber,genre,artworkUrl,externalId,confidence);

@override
String toString() {
  return 'MetadataCandidate(providerId: $providerId, title: $title, artistName: $artistName, albumTitle: $albumTitle, year: $year, trackNumber: $trackNumber, genre: $genre, artworkUrl: $artworkUrl, externalId: $externalId, confidence: $confidence)';
}


}

/// @nodoc
abstract mixin class _$MetadataCandidateCopyWith<$Res> implements $MetadataCandidateCopyWith<$Res> {
  factory _$MetadataCandidateCopyWith(_MetadataCandidate value, $Res Function(_MetadataCandidate) _then) = __$MetadataCandidateCopyWithImpl;
@override @useResult
$Res call({
 String providerId, String? title, String? artistName, String? albumTitle, int? year, int? trackNumber, String? genre, String? artworkUrl, String? externalId, ConfidenceScore confidence
});


@override $ConfidenceScoreCopyWith<$Res> get confidence;

}
/// @nodoc
class __$MetadataCandidateCopyWithImpl<$Res>
    implements _$MetadataCandidateCopyWith<$Res> {
  __$MetadataCandidateCopyWithImpl(this._self, this._then);

  final _MetadataCandidate _self;
  final $Res Function(_MetadataCandidate) _then;

/// Create a copy of MetadataCandidate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? providerId = null,Object? title = freezed,Object? artistName = freezed,Object? albumTitle = freezed,Object? year = freezed,Object? trackNumber = freezed,Object? genre = freezed,Object? artworkUrl = freezed,Object? externalId = freezed,Object? confidence = null,}) {
  return _then(_MetadataCandidate(
providerId: null == providerId ? _self.providerId : providerId // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,trackNumber: freezed == trackNumber ? _self.trackNumber : trackNumber // ignore: cast_nullable_to_non_nullable
as int?,genre: freezed == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as String?,artworkUrl: freezed == artworkUrl ? _self.artworkUrl : artworkUrl // ignore: cast_nullable_to_non_nullable
as String?,externalId: freezed == externalId ? _self.externalId : externalId // ignore: cast_nullable_to_non_nullable
as String?,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as ConfidenceScore,
  ));
}

/// Create a copy of MetadataCandidate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConfidenceScoreCopyWith<$Res> get confidence {
  
  return $ConfidenceScoreCopyWith<$Res>(_self.confidence, (value) {
    return _then(_self.copyWith(confidence: value));
  });
}
}

// dart format on
