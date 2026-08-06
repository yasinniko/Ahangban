// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audio_analysis.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AudioAnalysis {

 String get songId; String? get audioPayloadSha256; String? get acousticFingerprint; int? get durationMs; int? get bitrateKbps; String? get format; bool get isLossless; bool get isCorrupted; String get corruptionReasons; DateTime get analyzedAt;
/// Create a copy of AudioAnalysis
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AudioAnalysisCopyWith<AudioAnalysis> get copyWith => _$AudioAnalysisCopyWithImpl<AudioAnalysis>(this as AudioAnalysis, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AudioAnalysis&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.audioPayloadSha256, audioPayloadSha256) || other.audioPayloadSha256 == audioPayloadSha256)&&(identical(other.acousticFingerprint, acousticFingerprint) || other.acousticFingerprint == acousticFingerprint)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.bitrateKbps, bitrateKbps) || other.bitrateKbps == bitrateKbps)&&(identical(other.format, format) || other.format == format)&&(identical(other.isLossless, isLossless) || other.isLossless == isLossless)&&(identical(other.isCorrupted, isCorrupted) || other.isCorrupted == isCorrupted)&&(identical(other.corruptionReasons, corruptionReasons) || other.corruptionReasons == corruptionReasons)&&(identical(other.analyzedAt, analyzedAt) || other.analyzedAt == analyzedAt));
}


@override
int get hashCode => Object.hash(runtimeType,songId,audioPayloadSha256,acousticFingerprint,durationMs,bitrateKbps,format,isLossless,isCorrupted,corruptionReasons,analyzedAt);

@override
String toString() {
  return 'AudioAnalysis(songId: $songId, audioPayloadSha256: $audioPayloadSha256, acousticFingerprint: $acousticFingerprint, durationMs: $durationMs, bitrateKbps: $bitrateKbps, format: $format, isLossless: $isLossless, isCorrupted: $isCorrupted, corruptionReasons: $corruptionReasons, analyzedAt: $analyzedAt)';
}


}

/// @nodoc
abstract mixin class $AudioAnalysisCopyWith<$Res>  {
  factory $AudioAnalysisCopyWith(AudioAnalysis value, $Res Function(AudioAnalysis) _then) = _$AudioAnalysisCopyWithImpl;
@useResult
$Res call({
 String songId, String? audioPayloadSha256, String? acousticFingerprint, int? durationMs, int? bitrateKbps, String? format, bool isLossless, bool isCorrupted, String corruptionReasons, DateTime analyzedAt
});




}
/// @nodoc
class _$AudioAnalysisCopyWithImpl<$Res>
    implements $AudioAnalysisCopyWith<$Res> {
  _$AudioAnalysisCopyWithImpl(this._self, this._then);

  final AudioAnalysis _self;
  final $Res Function(AudioAnalysis) _then;

/// Create a copy of AudioAnalysis
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? songId = null,Object? audioPayloadSha256 = freezed,Object? acousticFingerprint = freezed,Object? durationMs = freezed,Object? bitrateKbps = freezed,Object? format = freezed,Object? isLossless = null,Object? isCorrupted = null,Object? corruptionReasons = null,Object? analyzedAt = null,}) {
  return _then(_self.copyWith(
songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,audioPayloadSha256: freezed == audioPayloadSha256 ? _self.audioPayloadSha256 : audioPayloadSha256 // ignore: cast_nullable_to_non_nullable
as String?,acousticFingerprint: freezed == acousticFingerprint ? _self.acousticFingerprint : acousticFingerprint // ignore: cast_nullable_to_non_nullable
as String?,durationMs: freezed == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int?,bitrateKbps: freezed == bitrateKbps ? _self.bitrateKbps : bitrateKbps // ignore: cast_nullable_to_non_nullable
as int?,format: freezed == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String?,isLossless: null == isLossless ? _self.isLossless : isLossless // ignore: cast_nullable_to_non_nullable
as bool,isCorrupted: null == isCorrupted ? _self.isCorrupted : isCorrupted // ignore: cast_nullable_to_non_nullable
as bool,corruptionReasons: null == corruptionReasons ? _self.corruptionReasons : corruptionReasons // ignore: cast_nullable_to_non_nullable
as String,analyzedAt: null == analyzedAt ? _self.analyzedAt : analyzedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AudioAnalysis].
extension AudioAnalysisPatterns on AudioAnalysis {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AudioAnalysis value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AudioAnalysis() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AudioAnalysis value)  $default,){
final _that = this;
switch (_that) {
case _AudioAnalysis():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AudioAnalysis value)?  $default,){
final _that = this;
switch (_that) {
case _AudioAnalysis() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String songId,  String? audioPayloadSha256,  String? acousticFingerprint,  int? durationMs,  int? bitrateKbps,  String? format,  bool isLossless,  bool isCorrupted,  String corruptionReasons,  DateTime analyzedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AudioAnalysis() when $default != null:
return $default(_that.songId,_that.audioPayloadSha256,_that.acousticFingerprint,_that.durationMs,_that.bitrateKbps,_that.format,_that.isLossless,_that.isCorrupted,_that.corruptionReasons,_that.analyzedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String songId,  String? audioPayloadSha256,  String? acousticFingerprint,  int? durationMs,  int? bitrateKbps,  String? format,  bool isLossless,  bool isCorrupted,  String corruptionReasons,  DateTime analyzedAt)  $default,) {final _that = this;
switch (_that) {
case _AudioAnalysis():
return $default(_that.songId,_that.audioPayloadSha256,_that.acousticFingerprint,_that.durationMs,_that.bitrateKbps,_that.format,_that.isLossless,_that.isCorrupted,_that.corruptionReasons,_that.analyzedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String songId,  String? audioPayloadSha256,  String? acousticFingerprint,  int? durationMs,  int? bitrateKbps,  String? format,  bool isLossless,  bool isCorrupted,  String corruptionReasons,  DateTime analyzedAt)?  $default,) {final _that = this;
switch (_that) {
case _AudioAnalysis() when $default != null:
return $default(_that.songId,_that.audioPayloadSha256,_that.acousticFingerprint,_that.durationMs,_that.bitrateKbps,_that.format,_that.isLossless,_that.isCorrupted,_that.corruptionReasons,_that.analyzedAt);case _:
  return null;

}
}

}

/// @nodoc


class _AudioAnalysis implements AudioAnalysis {
  const _AudioAnalysis({required this.songId, this.audioPayloadSha256, this.acousticFingerprint, this.durationMs, this.bitrateKbps, this.format, this.isLossless = false, this.isCorrupted = false, this.corruptionReasons = '', required this.analyzedAt});
  

@override final  String songId;
@override final  String? audioPayloadSha256;
@override final  String? acousticFingerprint;
@override final  int? durationMs;
@override final  int? bitrateKbps;
@override final  String? format;
@override@JsonKey() final  bool isLossless;
@override@JsonKey() final  bool isCorrupted;
@override@JsonKey() final  String corruptionReasons;
@override final  DateTime analyzedAt;

/// Create a copy of AudioAnalysis
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AudioAnalysisCopyWith<_AudioAnalysis> get copyWith => __$AudioAnalysisCopyWithImpl<_AudioAnalysis>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AudioAnalysis&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.audioPayloadSha256, audioPayloadSha256) || other.audioPayloadSha256 == audioPayloadSha256)&&(identical(other.acousticFingerprint, acousticFingerprint) || other.acousticFingerprint == acousticFingerprint)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.bitrateKbps, bitrateKbps) || other.bitrateKbps == bitrateKbps)&&(identical(other.format, format) || other.format == format)&&(identical(other.isLossless, isLossless) || other.isLossless == isLossless)&&(identical(other.isCorrupted, isCorrupted) || other.isCorrupted == isCorrupted)&&(identical(other.corruptionReasons, corruptionReasons) || other.corruptionReasons == corruptionReasons)&&(identical(other.analyzedAt, analyzedAt) || other.analyzedAt == analyzedAt));
}


@override
int get hashCode => Object.hash(runtimeType,songId,audioPayloadSha256,acousticFingerprint,durationMs,bitrateKbps,format,isLossless,isCorrupted,corruptionReasons,analyzedAt);

@override
String toString() {
  return 'AudioAnalysis(songId: $songId, audioPayloadSha256: $audioPayloadSha256, acousticFingerprint: $acousticFingerprint, durationMs: $durationMs, bitrateKbps: $bitrateKbps, format: $format, isLossless: $isLossless, isCorrupted: $isCorrupted, corruptionReasons: $corruptionReasons, analyzedAt: $analyzedAt)';
}


}

/// @nodoc
abstract mixin class _$AudioAnalysisCopyWith<$Res> implements $AudioAnalysisCopyWith<$Res> {
  factory _$AudioAnalysisCopyWith(_AudioAnalysis value, $Res Function(_AudioAnalysis) _then) = __$AudioAnalysisCopyWithImpl;
@override @useResult
$Res call({
 String songId, String? audioPayloadSha256, String? acousticFingerprint, int? durationMs, int? bitrateKbps, String? format, bool isLossless, bool isCorrupted, String corruptionReasons, DateTime analyzedAt
});




}
/// @nodoc
class __$AudioAnalysisCopyWithImpl<$Res>
    implements _$AudioAnalysisCopyWith<$Res> {
  __$AudioAnalysisCopyWithImpl(this._self, this._then);

  final _AudioAnalysis _self;
  final $Res Function(_AudioAnalysis) _then;

/// Create a copy of AudioAnalysis
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? songId = null,Object? audioPayloadSha256 = freezed,Object? acousticFingerprint = freezed,Object? durationMs = freezed,Object? bitrateKbps = freezed,Object? format = freezed,Object? isLossless = null,Object? isCorrupted = null,Object? corruptionReasons = null,Object? analyzedAt = null,}) {
  return _then(_AudioAnalysis(
songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,audioPayloadSha256: freezed == audioPayloadSha256 ? _self.audioPayloadSha256 : audioPayloadSha256 // ignore: cast_nullable_to_non_nullable
as String?,acousticFingerprint: freezed == acousticFingerprint ? _self.acousticFingerprint : acousticFingerprint // ignore: cast_nullable_to_non_nullable
as String?,durationMs: freezed == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int?,bitrateKbps: freezed == bitrateKbps ? _self.bitrateKbps : bitrateKbps // ignore: cast_nullable_to_non_nullable
as int?,format: freezed == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String?,isLossless: null == isLossless ? _self.isLossless : isLossless // ignore: cast_nullable_to_non_nullable
as bool,isCorrupted: null == isCorrupted ? _self.isCorrupted : isCorrupted // ignore: cast_nullable_to_non_nullable
as bool,corruptionReasons: null == corruptionReasons ? _self.corruptionReasons : corruptionReasons // ignore: cast_nullable_to_non_nullable
as String,analyzedAt: null == analyzedAt ? _self.analyzedAt : analyzedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
