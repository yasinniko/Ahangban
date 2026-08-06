// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'preview_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FileChangePreview {

 String get songId; String get currentPath; String get proposedPath; TagWriteRequest? get tagChanges;
/// Create a copy of FileChangePreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FileChangePreviewCopyWith<FileChangePreview> get copyWith => _$FileChangePreviewCopyWithImpl<FileChangePreview>(this as FileChangePreview, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FileChangePreview&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.currentPath, currentPath) || other.currentPath == currentPath)&&(identical(other.proposedPath, proposedPath) || other.proposedPath == proposedPath)&&(identical(other.tagChanges, tagChanges) || other.tagChanges == tagChanges));
}


@override
int get hashCode => Object.hash(runtimeType,songId,currentPath,proposedPath,tagChanges);

@override
String toString() {
  return 'FileChangePreview(songId: $songId, currentPath: $currentPath, proposedPath: $proposedPath, tagChanges: $tagChanges)';
}


}

/// @nodoc
abstract mixin class $FileChangePreviewCopyWith<$Res>  {
  factory $FileChangePreviewCopyWith(FileChangePreview value, $Res Function(FileChangePreview) _then) = _$FileChangePreviewCopyWithImpl;
@useResult
$Res call({
 String songId, String currentPath, String proposedPath, TagWriteRequest? tagChanges
});


$TagWriteRequestCopyWith<$Res>? get tagChanges;

}
/// @nodoc
class _$FileChangePreviewCopyWithImpl<$Res>
    implements $FileChangePreviewCopyWith<$Res> {
  _$FileChangePreviewCopyWithImpl(this._self, this._then);

  final FileChangePreview _self;
  final $Res Function(FileChangePreview) _then;

/// Create a copy of FileChangePreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? songId = null,Object? currentPath = null,Object? proposedPath = null,Object? tagChanges = freezed,}) {
  return _then(_self.copyWith(
songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,currentPath: null == currentPath ? _self.currentPath : currentPath // ignore: cast_nullable_to_non_nullable
as String,proposedPath: null == proposedPath ? _self.proposedPath : proposedPath // ignore: cast_nullable_to_non_nullable
as String,tagChanges: freezed == tagChanges ? _self.tagChanges : tagChanges // ignore: cast_nullable_to_non_nullable
as TagWriteRequest?,
  ));
}
/// Create a copy of FileChangePreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TagWriteRequestCopyWith<$Res>? get tagChanges {
    if (_self.tagChanges == null) {
    return null;
  }

  return $TagWriteRequestCopyWith<$Res>(_self.tagChanges!, (value) {
    return _then(_self.copyWith(tagChanges: value));
  });
}
}


/// Adds pattern-matching-related methods to [FileChangePreview].
extension FileChangePreviewPatterns on FileChangePreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FileChangePreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FileChangePreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FileChangePreview value)  $default,){
final _that = this;
switch (_that) {
case _FileChangePreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FileChangePreview value)?  $default,){
final _that = this;
switch (_that) {
case _FileChangePreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String songId,  String currentPath,  String proposedPath,  TagWriteRequest? tagChanges)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FileChangePreview() when $default != null:
return $default(_that.songId,_that.currentPath,_that.proposedPath,_that.tagChanges);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String songId,  String currentPath,  String proposedPath,  TagWriteRequest? tagChanges)  $default,) {final _that = this;
switch (_that) {
case _FileChangePreview():
return $default(_that.songId,_that.currentPath,_that.proposedPath,_that.tagChanges);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String songId,  String currentPath,  String proposedPath,  TagWriteRequest? tagChanges)?  $default,) {final _that = this;
switch (_that) {
case _FileChangePreview() when $default != null:
return $default(_that.songId,_that.currentPath,_that.proposedPath,_that.tagChanges);case _:
  return null;

}
}

}

/// @nodoc


class _FileChangePreview extends FileChangePreview {
  const _FileChangePreview({required this.songId, required this.currentPath, required this.proposedPath, this.tagChanges}): super._();
  

@override final  String songId;
@override final  String currentPath;
@override final  String proposedPath;
@override final  TagWriteRequest? tagChanges;

/// Create a copy of FileChangePreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FileChangePreviewCopyWith<_FileChangePreview> get copyWith => __$FileChangePreviewCopyWithImpl<_FileChangePreview>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FileChangePreview&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.currentPath, currentPath) || other.currentPath == currentPath)&&(identical(other.proposedPath, proposedPath) || other.proposedPath == proposedPath)&&(identical(other.tagChanges, tagChanges) || other.tagChanges == tagChanges));
}


@override
int get hashCode => Object.hash(runtimeType,songId,currentPath,proposedPath,tagChanges);

@override
String toString() {
  return 'FileChangePreview(songId: $songId, currentPath: $currentPath, proposedPath: $proposedPath, tagChanges: $tagChanges)';
}


}

/// @nodoc
abstract mixin class _$FileChangePreviewCopyWith<$Res> implements $FileChangePreviewCopyWith<$Res> {
  factory _$FileChangePreviewCopyWith(_FileChangePreview value, $Res Function(_FileChangePreview) _then) = __$FileChangePreviewCopyWithImpl;
@override @useResult
$Res call({
 String songId, String currentPath, String proposedPath, TagWriteRequest? tagChanges
});


@override $TagWriteRequestCopyWith<$Res>? get tagChanges;

}
/// @nodoc
class __$FileChangePreviewCopyWithImpl<$Res>
    implements _$FileChangePreviewCopyWith<$Res> {
  __$FileChangePreviewCopyWithImpl(this._self, this._then);

  final _FileChangePreview _self;
  final $Res Function(_FileChangePreview) _then;

/// Create a copy of FileChangePreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? songId = null,Object? currentPath = null,Object? proposedPath = null,Object? tagChanges = freezed,}) {
  return _then(_FileChangePreview(
songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,currentPath: null == currentPath ? _self.currentPath : currentPath // ignore: cast_nullable_to_non_nullable
as String,proposedPath: null == proposedPath ? _self.proposedPath : proposedPath // ignore: cast_nullable_to_non_nullable
as String,tagChanges: freezed == tagChanges ? _self.tagChanges : tagChanges // ignore: cast_nullable_to_non_nullable
as TagWriteRequest?,
  ));
}

/// Create a copy of FileChangePreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TagWriteRequestCopyWith<$Res>? get tagChanges {
    if (_self.tagChanges == null) {
    return null;
  }

  return $TagWriteRequestCopyWith<$Res>(_self.tagChanges!, (value) {
    return _then(_self.copyWith(tagChanges: value));
  });
}
}

/// @nodoc
mixin _$PreviewResult {

 List<FileChangePreview> get changes; bool get isDryRun;
/// Create a copy of PreviewResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PreviewResultCopyWith<PreviewResult> get copyWith => _$PreviewResultCopyWithImpl<PreviewResult>(this as PreviewResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PreviewResult&&const DeepCollectionEquality().equals(other.changes, changes)&&(identical(other.isDryRun, isDryRun) || other.isDryRun == isDryRun));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(changes),isDryRun);

@override
String toString() {
  return 'PreviewResult(changes: $changes, isDryRun: $isDryRun)';
}


}

/// @nodoc
abstract mixin class $PreviewResultCopyWith<$Res>  {
  factory $PreviewResultCopyWith(PreviewResult value, $Res Function(PreviewResult) _then) = _$PreviewResultCopyWithImpl;
@useResult
$Res call({
 List<FileChangePreview> changes, bool isDryRun
});




}
/// @nodoc
class _$PreviewResultCopyWithImpl<$Res>
    implements $PreviewResultCopyWith<$Res> {
  _$PreviewResultCopyWithImpl(this._self, this._then);

  final PreviewResult _self;
  final $Res Function(PreviewResult) _then;

/// Create a copy of PreviewResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? changes = null,Object? isDryRun = null,}) {
  return _then(_self.copyWith(
changes: null == changes ? _self.changes : changes // ignore: cast_nullable_to_non_nullable
as List<FileChangePreview>,isDryRun: null == isDryRun ? _self.isDryRun : isDryRun // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PreviewResult].
extension PreviewResultPatterns on PreviewResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PreviewResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PreviewResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PreviewResult value)  $default,){
final _that = this;
switch (_that) {
case _PreviewResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PreviewResult value)?  $default,){
final _that = this;
switch (_that) {
case _PreviewResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<FileChangePreview> changes,  bool isDryRun)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PreviewResult() when $default != null:
return $default(_that.changes,_that.isDryRun);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<FileChangePreview> changes,  bool isDryRun)  $default,) {final _that = this;
switch (_that) {
case _PreviewResult():
return $default(_that.changes,_that.isDryRun);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<FileChangePreview> changes,  bool isDryRun)?  $default,) {final _that = this;
switch (_that) {
case _PreviewResult() when $default != null:
return $default(_that.changes,_that.isDryRun);case _:
  return null;

}
}

}

/// @nodoc


class _PreviewResult implements PreviewResult {
  const _PreviewResult({required final  List<FileChangePreview> changes, this.isDryRun = true}): _changes = changes;
  

 final  List<FileChangePreview> _changes;
@override List<FileChangePreview> get changes {
  if (_changes is EqualUnmodifiableListView) return _changes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_changes);
}

@override@JsonKey() final  bool isDryRun;

/// Create a copy of PreviewResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PreviewResultCopyWith<_PreviewResult> get copyWith => __$PreviewResultCopyWithImpl<_PreviewResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PreviewResult&&const DeepCollectionEquality().equals(other._changes, _changes)&&(identical(other.isDryRun, isDryRun) || other.isDryRun == isDryRun));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_changes),isDryRun);

@override
String toString() {
  return 'PreviewResult(changes: $changes, isDryRun: $isDryRun)';
}


}

/// @nodoc
abstract mixin class _$PreviewResultCopyWith<$Res> implements $PreviewResultCopyWith<$Res> {
  factory _$PreviewResultCopyWith(_PreviewResult value, $Res Function(_PreviewResult) _then) = __$PreviewResultCopyWithImpl;
@override @useResult
$Res call({
 List<FileChangePreview> changes, bool isDryRun
});




}
/// @nodoc
class __$PreviewResultCopyWithImpl<$Res>
    implements _$PreviewResultCopyWith<$Res> {
  __$PreviewResultCopyWithImpl(this._self, this._then);

  final _PreviewResult _self;
  final $Res Function(_PreviewResult) _then;

/// Create a copy of PreviewResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? changes = null,Object? isDryRun = null,}) {
  return _then(_PreviewResult(
changes: null == changes ? _self._changes : changes // ignore: cast_nullable_to_non_nullable
as List<FileChangePreview>,isDryRun: null == isDryRun ? _self.isDryRun : isDryRun // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
