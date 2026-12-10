// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'frame_selection_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FrameState {

 int get remainingSeconds; FrameModel? get selectedFrame; bool get isExpired;
/// Create a copy of FrameState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrameStateCopyWith<FrameState> get copyWith => _$FrameStateCopyWithImpl<FrameState>(this as FrameState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FrameState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrameState&&(identical(other.remainingSeconds, _this.remainingSeconds) || other.remainingSeconds == _this.remainingSeconds)&&(identical(other.selectedFrame, _this.selectedFrame) || other.selectedFrame == _this.selectedFrame)&&(identical(other.isExpired, _this.isExpired) || other.isExpired == _this.isExpired));
}


@override
int get hashCode {
  final _this = this as FrameState;
  return Object.hash(runtimeType,_this.remainingSeconds,_this.selectedFrame,_this.isExpired);
}

@override
String toString() {
  final _this = this as FrameState;
  return 'FrameState(remainingSeconds: ${_this.remainingSeconds}, selectedFrame: ${_this.selectedFrame}, isExpired: ${_this.isExpired})';
}


}

/// @nodoc
abstract mixin class $FrameStateCopyWith<$Res>  {
  factory $FrameStateCopyWith(FrameState value, $Res Function(FrameState) _then) = _$FrameStateCopyWithImpl;
@useResult
$Res call({
 int remainingSeconds, FrameModel? selectedFrame, bool isExpired
});




}
/// @nodoc
class _$FrameStateCopyWithImpl<$Res>
    implements $FrameStateCopyWith<$Res> {
  _$FrameStateCopyWithImpl(this._self, this._then);

  final FrameState _self;
  final $Res Function(FrameState) _then;

/// Create a copy of FrameState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? remainingSeconds = null,Object? selectedFrame = freezed,Object? isExpired = null,}) {
  return _then(FrameState(
remainingSeconds: null == remainingSeconds ? _self.remainingSeconds : remainingSeconds // ignore: cast_nullable_to_non_nullable
as int,selectedFrame: freezed == selectedFrame ? _self.selectedFrame : selectedFrame // ignore: cast_nullable_to_non_nullable
as FrameModel?,isExpired: null == isExpired ? _self.isExpired : isExpired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FrameState].
extension FrameStatePatterns on FrameState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrameState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrameState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrameState value)  $default,){
final _that = this;
switch (_that) {
case _FrameState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrameState value)?  $default,){
final _that = this;
switch (_that) {
case _FrameState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int remainingSeconds,  FrameModel? selectedFrame,  bool isExpired)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrameState() when $default != null:
return $default(_that.remainingSeconds,_that.selectedFrame,_that.isExpired);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int remainingSeconds,  FrameModel? selectedFrame,  bool isExpired)  $default,) {final _that = this;
switch (_that) {
case _FrameState():
return $default(_that.remainingSeconds,_that.selectedFrame,_that.isExpired);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int remainingSeconds,  FrameModel? selectedFrame,  bool isExpired)?  $default,) {final _that = this;
switch (_that) {
case _FrameState() when $default != null:
return $default(_that.remainingSeconds,_that.selectedFrame,_that.isExpired);case _:
  return null;

}
}

}

/// @nodoc


class _FrameState implements FrameState {
  const _FrameState({this.remainingSeconds = 60, this.selectedFrame, this.isExpired = false});
  

@override@JsonKey() final  int remainingSeconds;
@override final  FrameModel? selectedFrame;
@override@JsonKey() final  bool isExpired;

/// Create a copy of FrameState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrameStateCopyWith<_FrameState> get copyWith => __$FrameStateCopyWithImpl<_FrameState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrameState&&(identical(other.remainingSeconds, remainingSeconds) || other.remainingSeconds == remainingSeconds)&&(identical(other.selectedFrame, selectedFrame) || other.selectedFrame == selectedFrame)&&(identical(other.isExpired, isExpired) || other.isExpired == isExpired));
}


@override
int get hashCode {
    return Object.hash(runtimeType,remainingSeconds,selectedFrame,isExpired);
}

@override
String toString() {
    return 'FrameState(remainingSeconds: $remainingSeconds, selectedFrame: $selectedFrame, isExpired: $isExpired)';
}


}

/// @nodoc
abstract mixin class _$FrameStateCopyWith<$Res> implements $FrameStateCopyWith<$Res> {
  factory _$FrameStateCopyWith(_FrameState value, $Res Function(_FrameState) _then) = __$FrameStateCopyWithImpl;
@override @useResult
$Res call({
 int remainingSeconds, FrameModel? selectedFrame, bool isExpired
});




}
/// @nodoc
class __$FrameStateCopyWithImpl<$Res>
    implements _$FrameStateCopyWith<$Res> {
  __$FrameStateCopyWithImpl(this._self, this._then);

  final _FrameState _self;
  final $Res Function(_FrameState) _then;

/// Create a copy of FrameState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? remainingSeconds = null,Object? selectedFrame = freezed,Object? isExpired = null,}) {
  return _then(_FrameState(
remainingSeconds: null == remainingSeconds ? _self.remainingSeconds : remainingSeconds // ignore: cast_nullable_to_non_nullable
as int,selectedFrame: freezed == selectedFrame ? _self.selectedFrame : selectedFrame // ignore: cast_nullable_to_non_nullable
as FrameModel?,isExpired: null == isExpired ? _self.isExpired : isExpired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
