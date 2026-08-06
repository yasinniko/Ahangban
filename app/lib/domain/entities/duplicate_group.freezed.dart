// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'duplicate_group.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DuplicateGroupMember {

 String get songId; double get qualityScore; bool get isRecommended;
/// Create a copy of DuplicateGroupMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuplicateGroupMemberCopyWith<DuplicateGroupMember> get copyWith => _$DuplicateGroupMemberCopyWithImpl<DuplicateGroupMember>(this as DuplicateGroupMember, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DuplicateGroupMember&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.qualityScore, qualityScore) || other.qualityScore == qualityScore)&&(identical(other.isRecommended, isRecommended) || other.isRecommended == isRecommended));
}


@override
int get hashCode => Object.hash(runtimeType,songId,qualityScore,isRecommended);

@override
String toString() {
  return 'DuplicateGroupMember(songId: $songId, qualityScore: $qualityScore, isRecommended: $isRecommended)';
}


}

/// @nodoc
abstract mixin class $DuplicateGroupMemberCopyWith<$Res>  {
  factory $DuplicateGroupMemberCopyWith(DuplicateGroupMember value, $Res Function(DuplicateGroupMember) _then) = _$DuplicateGroupMemberCopyWithImpl;
@useResult
$Res call({
 String songId, double qualityScore, bool isRecommended
});




}
/// @nodoc
class _$DuplicateGroupMemberCopyWithImpl<$Res>
    implements $DuplicateGroupMemberCopyWith<$Res> {
  _$DuplicateGroupMemberCopyWithImpl(this._self, this._then);

  final DuplicateGroupMember _self;
  final $Res Function(DuplicateGroupMember) _then;

/// Create a copy of DuplicateGroupMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? songId = null,Object? qualityScore = null,Object? isRecommended = null,}) {
  return _then(_self.copyWith(
songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,qualityScore: null == qualityScore ? _self.qualityScore : qualityScore // ignore: cast_nullable_to_non_nullable
as double,isRecommended: null == isRecommended ? _self.isRecommended : isRecommended // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DuplicateGroupMember].
extension DuplicateGroupMemberPatterns on DuplicateGroupMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DuplicateGroupMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DuplicateGroupMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DuplicateGroupMember value)  $default,){
final _that = this;
switch (_that) {
case _DuplicateGroupMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DuplicateGroupMember value)?  $default,){
final _that = this;
switch (_that) {
case _DuplicateGroupMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String songId,  double qualityScore,  bool isRecommended)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DuplicateGroupMember() when $default != null:
return $default(_that.songId,_that.qualityScore,_that.isRecommended);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String songId,  double qualityScore,  bool isRecommended)  $default,) {final _that = this;
switch (_that) {
case _DuplicateGroupMember():
return $default(_that.songId,_that.qualityScore,_that.isRecommended);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String songId,  double qualityScore,  bool isRecommended)?  $default,) {final _that = this;
switch (_that) {
case _DuplicateGroupMember() when $default != null:
return $default(_that.songId,_that.qualityScore,_that.isRecommended);case _:
  return null;

}
}

}

/// @nodoc


class _DuplicateGroupMember implements DuplicateGroupMember {
  const _DuplicateGroupMember({required this.songId, required this.qualityScore, this.isRecommended = false});
  

@override final  String songId;
@override final  double qualityScore;
@override@JsonKey() final  bool isRecommended;

/// Create a copy of DuplicateGroupMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DuplicateGroupMemberCopyWith<_DuplicateGroupMember> get copyWith => __$DuplicateGroupMemberCopyWithImpl<_DuplicateGroupMember>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DuplicateGroupMember&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.qualityScore, qualityScore) || other.qualityScore == qualityScore)&&(identical(other.isRecommended, isRecommended) || other.isRecommended == isRecommended));
}


@override
int get hashCode => Object.hash(runtimeType,songId,qualityScore,isRecommended);

@override
String toString() {
  return 'DuplicateGroupMember(songId: $songId, qualityScore: $qualityScore, isRecommended: $isRecommended)';
}


}

/// @nodoc
abstract mixin class _$DuplicateGroupMemberCopyWith<$Res> implements $DuplicateGroupMemberCopyWith<$Res> {
  factory _$DuplicateGroupMemberCopyWith(_DuplicateGroupMember value, $Res Function(_DuplicateGroupMember) _then) = __$DuplicateGroupMemberCopyWithImpl;
@override @useResult
$Res call({
 String songId, double qualityScore, bool isRecommended
});




}
/// @nodoc
class __$DuplicateGroupMemberCopyWithImpl<$Res>
    implements _$DuplicateGroupMemberCopyWith<$Res> {
  __$DuplicateGroupMemberCopyWithImpl(this._self, this._then);

  final _DuplicateGroupMember _self;
  final $Res Function(_DuplicateGroupMember) _then;

/// Create a copy of DuplicateGroupMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? songId = null,Object? qualityScore = null,Object? isRecommended = null,}) {
  return _then(_DuplicateGroupMember(
songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,qualityScore: null == qualityScore ? _self.qualityScore : qualityScore // ignore: cast_nullable_to_non_nullable
as double,isRecommended: null == isRecommended ? _self.isRecommended : isRecommended // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$DuplicateGroup {

 String get id; DuplicateMatchStrategy get matchStrategy; String? get recommendedSongId; List<DuplicateGroupMember> get members; DateTime get createdAt; DateTime? get updatedAt;
/// Create a copy of DuplicateGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuplicateGroupCopyWith<DuplicateGroup> get copyWith => _$DuplicateGroupCopyWithImpl<DuplicateGroup>(this as DuplicateGroup, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DuplicateGroup&&(identical(other.id, id) || other.id == id)&&(identical(other.matchStrategy, matchStrategy) || other.matchStrategy == matchStrategy)&&(identical(other.recommendedSongId, recommendedSongId) || other.recommendedSongId == recommendedSongId)&&const DeepCollectionEquality().equals(other.members, members)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,matchStrategy,recommendedSongId,const DeepCollectionEquality().hash(members),createdAt,updatedAt);

@override
String toString() {
  return 'DuplicateGroup(id: $id, matchStrategy: $matchStrategy, recommendedSongId: $recommendedSongId, members: $members, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $DuplicateGroupCopyWith<$Res>  {
  factory $DuplicateGroupCopyWith(DuplicateGroup value, $Res Function(DuplicateGroup) _then) = _$DuplicateGroupCopyWithImpl;
@useResult
$Res call({
 String id, DuplicateMatchStrategy matchStrategy, String? recommendedSongId, List<DuplicateGroupMember> members, DateTime createdAt, DateTime? updatedAt
});




}
/// @nodoc
class _$DuplicateGroupCopyWithImpl<$Res>
    implements $DuplicateGroupCopyWith<$Res> {
  _$DuplicateGroupCopyWithImpl(this._self, this._then);

  final DuplicateGroup _self;
  final $Res Function(DuplicateGroup) _then;

/// Create a copy of DuplicateGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? matchStrategy = null,Object? recommendedSongId = freezed,Object? members = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,matchStrategy: null == matchStrategy ? _self.matchStrategy : matchStrategy // ignore: cast_nullable_to_non_nullable
as DuplicateMatchStrategy,recommendedSongId: freezed == recommendedSongId ? _self.recommendedSongId : recommendedSongId // ignore: cast_nullable_to_non_nullable
as String?,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<DuplicateGroupMember>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [DuplicateGroup].
extension DuplicateGroupPatterns on DuplicateGroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DuplicateGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DuplicateGroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DuplicateGroup value)  $default,){
final _that = this;
switch (_that) {
case _DuplicateGroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DuplicateGroup value)?  $default,){
final _that = this;
switch (_that) {
case _DuplicateGroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DuplicateMatchStrategy matchStrategy,  String? recommendedSongId,  List<DuplicateGroupMember> members,  DateTime createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DuplicateGroup() when $default != null:
return $default(_that.id,_that.matchStrategy,_that.recommendedSongId,_that.members,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DuplicateMatchStrategy matchStrategy,  String? recommendedSongId,  List<DuplicateGroupMember> members,  DateTime createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _DuplicateGroup():
return $default(_that.id,_that.matchStrategy,_that.recommendedSongId,_that.members,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DuplicateMatchStrategy matchStrategy,  String? recommendedSongId,  List<DuplicateGroupMember> members,  DateTime createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _DuplicateGroup() when $default != null:
return $default(_that.id,_that.matchStrategy,_that.recommendedSongId,_that.members,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _DuplicateGroup implements DuplicateGroup {
  const _DuplicateGroup({required this.id, required this.matchStrategy, this.recommendedSongId, required final  List<DuplicateGroupMember> members, required this.createdAt, this.updatedAt}): _members = members;
  

@override final  String id;
@override final  DuplicateMatchStrategy matchStrategy;
@override final  String? recommendedSongId;
 final  List<DuplicateGroupMember> _members;
@override List<DuplicateGroupMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}

@override final  DateTime createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of DuplicateGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DuplicateGroupCopyWith<_DuplicateGroup> get copyWith => __$DuplicateGroupCopyWithImpl<_DuplicateGroup>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DuplicateGroup&&(identical(other.id, id) || other.id == id)&&(identical(other.matchStrategy, matchStrategy) || other.matchStrategy == matchStrategy)&&(identical(other.recommendedSongId, recommendedSongId) || other.recommendedSongId == recommendedSongId)&&const DeepCollectionEquality().equals(other._members, _members)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,matchStrategy,recommendedSongId,const DeepCollectionEquality().hash(_members),createdAt,updatedAt);

@override
String toString() {
  return 'DuplicateGroup(id: $id, matchStrategy: $matchStrategy, recommendedSongId: $recommendedSongId, members: $members, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$DuplicateGroupCopyWith<$Res> implements $DuplicateGroupCopyWith<$Res> {
  factory _$DuplicateGroupCopyWith(_DuplicateGroup value, $Res Function(_DuplicateGroup) _then) = __$DuplicateGroupCopyWithImpl;
@override @useResult
$Res call({
 String id, DuplicateMatchStrategy matchStrategy, String? recommendedSongId, List<DuplicateGroupMember> members, DateTime createdAt, DateTime? updatedAt
});




}
/// @nodoc
class __$DuplicateGroupCopyWithImpl<$Res>
    implements _$DuplicateGroupCopyWith<$Res> {
  __$DuplicateGroupCopyWithImpl(this._self, this._then);

  final _DuplicateGroup _self;
  final $Res Function(_DuplicateGroup) _then;

/// Create a copy of DuplicateGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? matchStrategy = null,Object? recommendedSongId = freezed,Object? members = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(_DuplicateGroup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,matchStrategy: null == matchStrategy ? _self.matchStrategy : matchStrategy // ignore: cast_nullable_to_non_nullable
as DuplicateMatchStrategy,recommendedSongId: freezed == recommendedSongId ? _self.recommendedSongId : recommendedSongId // ignore: cast_nullable_to_non_nullable
as String?,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<DuplicateGroupMember>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
