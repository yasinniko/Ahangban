// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'metadata_match_scorer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MatchDecision {

 MetadataCandidate get candidate;/// Integer score in `[0, 100]`.
 int get score; MatchAction get action;
/// Create a copy of MatchDecision
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchDecisionCopyWith<MatchDecision> get copyWith => _$MatchDecisionCopyWithImpl<MatchDecision>(this as MatchDecision, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchDecision&&(identical(other.candidate, candidate) || other.candidate == candidate)&&(identical(other.score, score) || other.score == score)&&(identical(other.action, action) || other.action == action));
}


@override
int get hashCode => Object.hash(runtimeType,candidate,score,action);

@override
String toString() {
  return 'MatchDecision(candidate: $candidate, score: $score, action: $action)';
}


}

/// @nodoc
abstract mixin class $MatchDecisionCopyWith<$Res>  {
  factory $MatchDecisionCopyWith(MatchDecision value, $Res Function(MatchDecision) _then) = _$MatchDecisionCopyWithImpl;
@useResult
$Res call({
 MetadataCandidate candidate, int score, MatchAction action
});


$MetadataCandidateCopyWith<$Res> get candidate;

}
/// @nodoc
class _$MatchDecisionCopyWithImpl<$Res>
    implements $MatchDecisionCopyWith<$Res> {
  _$MatchDecisionCopyWithImpl(this._self, this._then);

  final MatchDecision _self;
  final $Res Function(MatchDecision) _then;

/// Create a copy of MatchDecision
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? candidate = null,Object? score = null,Object? action = null,}) {
  return _then(_self.copyWith(
candidate: null == candidate ? _self.candidate : candidate // ignore: cast_nullable_to_non_nullable
as MetadataCandidate,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as MatchAction,
  ));
}
/// Create a copy of MatchDecision
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCandidateCopyWith<$Res> get candidate {
  
  return $MetadataCandidateCopyWith<$Res>(_self.candidate, (value) {
    return _then(_self.copyWith(candidate: value));
  });
}
}


/// Adds pattern-matching-related methods to [MatchDecision].
extension MatchDecisionPatterns on MatchDecision {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchDecision value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchDecision() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchDecision value)  $default,){
final _that = this;
switch (_that) {
case _MatchDecision():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchDecision value)?  $default,){
final _that = this;
switch (_that) {
case _MatchDecision() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MetadataCandidate candidate,  int score,  MatchAction action)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchDecision() when $default != null:
return $default(_that.candidate,_that.score,_that.action);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MetadataCandidate candidate,  int score,  MatchAction action)  $default,) {final _that = this;
switch (_that) {
case _MatchDecision():
return $default(_that.candidate,_that.score,_that.action);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MetadataCandidate candidate,  int score,  MatchAction action)?  $default,) {final _that = this;
switch (_that) {
case _MatchDecision() when $default != null:
return $default(_that.candidate,_that.score,_that.action);case _:
  return null;

}
}

}

/// @nodoc


class _MatchDecision implements MatchDecision {
  const _MatchDecision({required this.candidate, required this.score, required this.action});
  

@override final  MetadataCandidate candidate;
/// Integer score in `[0, 100]`.
@override final  int score;
@override final  MatchAction action;

/// Create a copy of MatchDecision
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchDecisionCopyWith<_MatchDecision> get copyWith => __$MatchDecisionCopyWithImpl<_MatchDecision>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchDecision&&(identical(other.candidate, candidate) || other.candidate == candidate)&&(identical(other.score, score) || other.score == score)&&(identical(other.action, action) || other.action == action));
}


@override
int get hashCode => Object.hash(runtimeType,candidate,score,action);

@override
String toString() {
  return 'MatchDecision(candidate: $candidate, score: $score, action: $action)';
}


}

/// @nodoc
abstract mixin class _$MatchDecisionCopyWith<$Res> implements $MatchDecisionCopyWith<$Res> {
  factory _$MatchDecisionCopyWith(_MatchDecision value, $Res Function(_MatchDecision) _then) = __$MatchDecisionCopyWithImpl;
@override @useResult
$Res call({
 MetadataCandidate candidate, int score, MatchAction action
});


@override $MetadataCandidateCopyWith<$Res> get candidate;

}
/// @nodoc
class __$MatchDecisionCopyWithImpl<$Res>
    implements _$MatchDecisionCopyWith<$Res> {
  __$MatchDecisionCopyWithImpl(this._self, this._then);

  final _MatchDecision _self;
  final $Res Function(_MatchDecision) _then;

/// Create a copy of MatchDecision
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? candidate = null,Object? score = null,Object? action = null,}) {
  return _then(_MatchDecision(
candidate: null == candidate ? _self.candidate : candidate // ignore: cast_nullable_to_non_nullable
as MetadataCandidate,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as MatchAction,
  ));
}

/// Create a copy of MatchDecision
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCandidateCopyWith<$Res> get candidate {
  
  return $MetadataCandidateCopyWith<$Res>(_self.candidate, (value) {
    return _then(_self.copyWith(candidate: value));
  });
}
}

// dart format on
