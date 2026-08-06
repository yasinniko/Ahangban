// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'analyzed_track.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AnalyzedTrack {

 Song get song; AudioAnalysis get analysis; String? get artistName; String? get albumTitle;
/// Create a copy of AnalyzedTrack
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnalyzedTrackCopyWith<AnalyzedTrack> get copyWith => _$AnalyzedTrackCopyWithImpl<AnalyzedTrack>(this as AnalyzedTrack, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnalyzedTrack&&(identical(other.song, song) || other.song == song)&&(identical(other.analysis, analysis) || other.analysis == analysis)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle));
}


@override
int get hashCode => Object.hash(runtimeType,song,analysis,artistName,albumTitle);

@override
String toString() {
  return 'AnalyzedTrack(song: $song, analysis: $analysis, artistName: $artistName, albumTitle: $albumTitle)';
}


}

/// @nodoc
abstract mixin class $AnalyzedTrackCopyWith<$Res>  {
  factory $AnalyzedTrackCopyWith(AnalyzedTrack value, $Res Function(AnalyzedTrack) _then) = _$AnalyzedTrackCopyWithImpl;
@useResult
$Res call({
 Song song, AudioAnalysis analysis, String? artistName, String? albumTitle
});


$SongCopyWith<$Res> get song;$AudioAnalysisCopyWith<$Res> get analysis;

}
/// @nodoc
class _$AnalyzedTrackCopyWithImpl<$Res>
    implements $AnalyzedTrackCopyWith<$Res> {
  _$AnalyzedTrackCopyWithImpl(this._self, this._then);

  final AnalyzedTrack _self;
  final $Res Function(AnalyzedTrack) _then;

/// Create a copy of AnalyzedTrack
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? song = null,Object? analysis = null,Object? artistName = freezed,Object? albumTitle = freezed,}) {
  return _then(_self.copyWith(
song: null == song ? _self.song : song // ignore: cast_nullable_to_non_nullable
as Song,analysis: null == analysis ? _self.analysis : analysis // ignore: cast_nullable_to_non_nullable
as AudioAnalysis,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of AnalyzedTrack
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SongCopyWith<$Res> get song {
  
  return $SongCopyWith<$Res>(_self.song, (value) {
    return _then(_self.copyWith(song: value));
  });
}/// Create a copy of AnalyzedTrack
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AudioAnalysisCopyWith<$Res> get analysis {
  
  return $AudioAnalysisCopyWith<$Res>(_self.analysis, (value) {
    return _then(_self.copyWith(analysis: value));
  });
}
}


/// Adds pattern-matching-related methods to [AnalyzedTrack].
extension AnalyzedTrackPatterns on AnalyzedTrack {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnalyzedTrack value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnalyzedTrack() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnalyzedTrack value)  $default,){
final _that = this;
switch (_that) {
case _AnalyzedTrack():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnalyzedTrack value)?  $default,){
final _that = this;
switch (_that) {
case _AnalyzedTrack() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Song song,  AudioAnalysis analysis,  String? artistName,  String? albumTitle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnalyzedTrack() when $default != null:
return $default(_that.song,_that.analysis,_that.artistName,_that.albumTitle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Song song,  AudioAnalysis analysis,  String? artistName,  String? albumTitle)  $default,) {final _that = this;
switch (_that) {
case _AnalyzedTrack():
return $default(_that.song,_that.analysis,_that.artistName,_that.albumTitle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Song song,  AudioAnalysis analysis,  String? artistName,  String? albumTitle)?  $default,) {final _that = this;
switch (_that) {
case _AnalyzedTrack() when $default != null:
return $default(_that.song,_that.analysis,_that.artistName,_that.albumTitle);case _:
  return null;

}
}

}

/// @nodoc


class _AnalyzedTrack extends AnalyzedTrack {
  const _AnalyzedTrack({required this.song, required this.analysis, this.artistName, this.albumTitle}): super._();
  

@override final  Song song;
@override final  AudioAnalysis analysis;
@override final  String? artistName;
@override final  String? albumTitle;

/// Create a copy of AnalyzedTrack
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnalyzedTrackCopyWith<_AnalyzedTrack> get copyWith => __$AnalyzedTrackCopyWithImpl<_AnalyzedTrack>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnalyzedTrack&&(identical(other.song, song) || other.song == song)&&(identical(other.analysis, analysis) || other.analysis == analysis)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.albumTitle, albumTitle) || other.albumTitle == albumTitle));
}


@override
int get hashCode => Object.hash(runtimeType,song,analysis,artistName,albumTitle);

@override
String toString() {
  return 'AnalyzedTrack(song: $song, analysis: $analysis, artistName: $artistName, albumTitle: $albumTitle)';
}


}

/// @nodoc
abstract mixin class _$AnalyzedTrackCopyWith<$Res> implements $AnalyzedTrackCopyWith<$Res> {
  factory _$AnalyzedTrackCopyWith(_AnalyzedTrack value, $Res Function(_AnalyzedTrack) _then) = __$AnalyzedTrackCopyWithImpl;
@override @useResult
$Res call({
 Song song, AudioAnalysis analysis, String? artistName, String? albumTitle
});


@override $SongCopyWith<$Res> get song;@override $AudioAnalysisCopyWith<$Res> get analysis;

}
/// @nodoc
class __$AnalyzedTrackCopyWithImpl<$Res>
    implements _$AnalyzedTrackCopyWith<$Res> {
  __$AnalyzedTrackCopyWithImpl(this._self, this._then);

  final _AnalyzedTrack _self;
  final $Res Function(_AnalyzedTrack) _then;

/// Create a copy of AnalyzedTrack
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? song = null,Object? analysis = null,Object? artistName = freezed,Object? albumTitle = freezed,}) {
  return _then(_AnalyzedTrack(
song: null == song ? _self.song : song // ignore: cast_nullable_to_non_nullable
as Song,analysis: null == analysis ? _self.analysis : analysis // ignore: cast_nullable_to_non_nullable
as AudioAnalysis,artistName: freezed == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String?,albumTitle: freezed == albumTitle ? _self.albumTitle : albumTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of AnalyzedTrack
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SongCopyWith<$Res> get song {
  
  return $SongCopyWith<$Res>(_self.song, (value) {
    return _then(_self.copyWith(song: value));
  });
}/// Create a copy of AnalyzedTrack
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AudioAnalysisCopyWith<$Res> get analysis {
  
  return $AudioAnalysisCopyWith<$Res>(_self.analysis, (value) {
    return _then(_self.copyWith(analysis: value));
  });
}
}

// dart format on
