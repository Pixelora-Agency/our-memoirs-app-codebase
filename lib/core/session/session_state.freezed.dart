// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SessionState {

 SessionPhase get phase; String? get objectId; int get sessionCount; int get completedSessions; String? get frameId; List<String> get photoPaths; String? get imageUrl; bool get isAdmin;
/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionStateCopyWith<SessionState> get copyWith => _$SessionStateCopyWithImpl<SessionState>(this as SessionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SessionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.objectId, _this.objectId) || other.objectId == _this.objectId)&&(identical(other.sessionCount, _this.sessionCount) || other.sessionCount == _this.sessionCount)&&(identical(other.completedSessions, _this.completedSessions) || other.completedSessions == _this.completedSessions)&&(identical(other.frameId, _this.frameId) || other.frameId == _this.frameId)&&const DeepCollectionEquality().equals(other.photoPaths, _this.photoPaths)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.isAdmin, _this.isAdmin) || other.isAdmin == _this.isAdmin));
}


@override
int get hashCode {
  final _this = this as SessionState;
  return Object.hash(runtimeType,_this.phase,_this.objectId,_this.sessionCount,_this.completedSessions,_this.frameId,const DeepCollectionEquality().hash(_this.photoPaths),_this.imageUrl,_this.isAdmin);
}

@override
String toString() {
  final _this = this as SessionState;
  return 'SessionState(phase: ${_this.phase}, objectId: ${_this.objectId}, sessionCount: ${_this.sessionCount}, completedSessions: ${_this.completedSessions}, frameId: ${_this.frameId}, photoPaths: ${_this.photoPaths}, imageUrl: ${_this.imageUrl}, isAdmin: ${_this.isAdmin})';
}


}

/// @nodoc
abstract mixin class $SessionStateCopyWith<$Res>  {
  factory $SessionStateCopyWith(SessionState value, $Res Function(SessionState) _then) = _$SessionStateCopyWithImpl;
@useResult
$Res call({
 SessionPhase phase, String? objectId, int sessionCount, int completedSessions, String? frameId, List<String> photoPaths, String? imageUrl, bool isAdmin
});




}
/// @nodoc
class _$SessionStateCopyWithImpl<$Res>
    implements $SessionStateCopyWith<$Res> {
  _$SessionStateCopyWithImpl(this._self, this._then);

  final SessionState _self;
  final $Res Function(SessionState) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? objectId = freezed,Object? sessionCount = null,Object? completedSessions = null,Object? frameId = freezed,Object? photoPaths = null,Object? imageUrl = freezed,Object? isAdmin = null,}) {
  return _then(SessionState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SessionPhase,objectId: freezed == objectId ? _self.objectId : objectId // ignore: cast_nullable_to_non_nullable
as String?,sessionCount: null == sessionCount ? _self.sessionCount : sessionCount // ignore: cast_nullable_to_non_nullable
as int,completedSessions: null == completedSessions ? _self.completedSessions : completedSessions // ignore: cast_nullable_to_non_nullable
as int,frameId: freezed == frameId ? _self.frameId : frameId // ignore: cast_nullable_to_non_nullable
as String?,photoPaths: null == photoPaths ? _self.photoPaths : photoPaths // ignore: cast_nullable_to_non_nullable
as List<String>,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,isAdmin: null == isAdmin ? _self.isAdmin : isAdmin // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SessionState].
extension SessionStatePatterns on SessionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionState value)  $default,){
final _that = this;
switch (_that) {
case _SessionState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionState value)?  $default,){
final _that = this;
switch (_that) {
case _SessionState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SessionPhase phase,  String? objectId,  int sessionCount,  int completedSessions,  String? frameId,  List<String> photoPaths,  String? imageUrl,  bool isAdmin)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionState() when $default != null:
return $default(_that.phase,_that.objectId,_that.sessionCount,_that.completedSessions,_that.frameId,_that.photoPaths,_that.imageUrl,_that.isAdmin);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SessionPhase phase,  String? objectId,  int sessionCount,  int completedSessions,  String? frameId,  List<String> photoPaths,  String? imageUrl,  bool isAdmin)  $default,) {final _that = this;
switch (_that) {
case _SessionState():
return $default(_that.phase,_that.objectId,_that.sessionCount,_that.completedSessions,_that.frameId,_that.photoPaths,_that.imageUrl,_that.isAdmin);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SessionPhase phase,  String? objectId,  int sessionCount,  int completedSessions,  String? frameId,  List<String> photoPaths,  String? imageUrl,  bool isAdmin)?  $default,) {final _that = this;
switch (_that) {
case _SessionState() when $default != null:
return $default(_that.phase,_that.objectId,_that.sessionCount,_that.completedSessions,_that.frameId,_that.photoPaths,_that.imageUrl,_that.isAdmin);case _:
  return null;

}
}

}

/// @nodoc


class _SessionState extends SessionState {
  const _SessionState({this.phase = SessionPhase.idle, this.objectId, this.sessionCount = 0, this.completedSessions = 0, this.frameId,  List<String> photoPaths = const [], this.imageUrl, this.isAdmin = false}): _photoPaths = photoPaths,super._();
  

@override@JsonKey() final  SessionPhase phase;
@override final  String? objectId;
@override@JsonKey() final  int sessionCount;
@override@JsonKey() final  int completedSessions;
@override final  String? frameId;
 final  List<String> _photoPaths;
@override@JsonKey() List<String> get photoPaths {
  if (_photoPaths is EqualUnmodifiableListView) return _photoPaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photoPaths);
}

@override final  String? imageUrl;
@override@JsonKey() final  bool isAdmin;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionStateCopyWith<_SessionState> get copyWith => __$SessionStateCopyWithImpl<_SessionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.objectId, objectId) || other.objectId == objectId)&&(identical(other.sessionCount, sessionCount) || other.sessionCount == sessionCount)&&(identical(other.completedSessions, completedSessions) || other.completedSessions == completedSessions)&&(identical(other.frameId, frameId) || other.frameId == frameId)&&const DeepCollectionEquality().equals(other.photoPaths, _photoPaths)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.isAdmin, isAdmin) || other.isAdmin == isAdmin));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,objectId,sessionCount,completedSessions,frameId,const DeepCollectionEquality().hash(_photoPaths),imageUrl,isAdmin);
}

@override
String toString() {
    return 'SessionState(phase: $phase, objectId: $objectId, sessionCount: $sessionCount, completedSessions: $completedSessions, frameId: $frameId, photoPaths: $photoPaths, imageUrl: $imageUrl, isAdmin: $isAdmin)';
}


}

/// @nodoc
abstract mixin class _$SessionStateCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory _$SessionStateCopyWith(_SessionState value, $Res Function(_SessionState) _then) = __$SessionStateCopyWithImpl;
@override @useResult
$Res call({
 SessionPhase phase, String? objectId, int sessionCount, int completedSessions, String? frameId, List<String> photoPaths, String? imageUrl, bool isAdmin
});




}
/// @nodoc
class __$SessionStateCopyWithImpl<$Res>
    implements _$SessionStateCopyWith<$Res> {
  __$SessionStateCopyWithImpl(this._self, this._then);

  final _SessionState _self;
  final $Res Function(_SessionState) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? objectId = freezed,Object? sessionCount = null,Object? completedSessions = null,Object? frameId = freezed,Object? photoPaths = null,Object? imageUrl = freezed,Object? isAdmin = null,}) {
  return _then(_SessionState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SessionPhase,objectId: freezed == objectId ? _self.objectId : objectId // ignore: cast_nullable_to_non_nullable
as String?,sessionCount: null == sessionCount ? _self.sessionCount : sessionCount // ignore: cast_nullable_to_non_nullable
as int,completedSessions: null == completedSessions ? _self.completedSessions : completedSessions // ignore: cast_nullable_to_non_nullable
as int,frameId: freezed == frameId ? _self.frameId : frameId // ignore: cast_nullable_to_non_nullable
as String?,photoPaths: null == photoPaths ? _self._photoPaths : photoPaths // ignore: cast_nullable_to_non_nullable
as List<String>,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,isAdmin: null == isAdmin ? _self.isAdmin : isAdmin // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
