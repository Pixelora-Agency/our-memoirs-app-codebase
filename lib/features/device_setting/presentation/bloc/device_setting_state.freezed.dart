// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device_setting_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeviceSettingState {

 int get activeTabIndex; CameraConnectionMode get cameraMode; List<CameraDescription> get cameras; CameraDescription? get selectedCamera; bool get isCameraReady; bool get isInitializingCamera; String? get cameraErrorMessage; List<String> get availablePrinters; String? get selectedPrinter; PrinterConfig get printerConfig; bool get isPrinterConnected; bool get isConnectingPrinter; String? get printerErrorMessage; List<DetectedGphotoCamera> get gphotoCameras; DetectedGphotoCamera? get selectedGphotoCamera; bool get isDetectingCameras; String? get gphotoErrorMessage;
/// Create a copy of DeviceSettingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceSettingStateCopyWith<DeviceSettingState> get copyWith => _$DeviceSettingStateCopyWithImpl<DeviceSettingState>(this as DeviceSettingState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DeviceSettingState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceSettingState&&(identical(other.activeTabIndex, _this.activeTabIndex) || other.activeTabIndex == _this.activeTabIndex)&&(identical(other.cameraMode, _this.cameraMode) || other.cameraMode == _this.cameraMode)&&const DeepCollectionEquality().equals(other.cameras, _this.cameras)&&(identical(other.selectedCamera, _this.selectedCamera) || other.selectedCamera == _this.selectedCamera)&&(identical(other.isCameraReady, _this.isCameraReady) || other.isCameraReady == _this.isCameraReady)&&(identical(other.isInitializingCamera, _this.isInitializingCamera) || other.isInitializingCamera == _this.isInitializingCamera)&&(identical(other.cameraErrorMessage, _this.cameraErrorMessage) || other.cameraErrorMessage == _this.cameraErrorMessage)&&const DeepCollectionEquality().equals(other.availablePrinters, _this.availablePrinters)&&(identical(other.selectedPrinter, _this.selectedPrinter) || other.selectedPrinter == _this.selectedPrinter)&&(identical(other.printerConfig, _this.printerConfig) || other.printerConfig == _this.printerConfig)&&(identical(other.isPrinterConnected, _this.isPrinterConnected) || other.isPrinterConnected == _this.isPrinterConnected)&&(identical(other.isConnectingPrinter, _this.isConnectingPrinter) || other.isConnectingPrinter == _this.isConnectingPrinter)&&(identical(other.printerErrorMessage, _this.printerErrorMessage) || other.printerErrorMessage == _this.printerErrorMessage)&&const DeepCollectionEquality().equals(other.gphotoCameras, _this.gphotoCameras)&&(identical(other.selectedGphotoCamera, _this.selectedGphotoCamera) || other.selectedGphotoCamera == _this.selectedGphotoCamera)&&(identical(other.isDetectingCameras, _this.isDetectingCameras) || other.isDetectingCameras == _this.isDetectingCameras)&&(identical(other.gphotoErrorMessage, _this.gphotoErrorMessage) || other.gphotoErrorMessage == _this.gphotoErrorMessage));
}


@override
int get hashCode {
  final _this = this as DeviceSettingState;
  return Object.hash(runtimeType,_this.activeTabIndex,_this.cameraMode,const DeepCollectionEquality().hash(_this.cameras),_this.selectedCamera,_this.isCameraReady,_this.isInitializingCamera,_this.cameraErrorMessage,const DeepCollectionEquality().hash(_this.availablePrinters),_this.selectedPrinter,_this.printerConfig,_this.isPrinterConnected,_this.isConnectingPrinter,_this.printerErrorMessage,const DeepCollectionEquality().hash(_this.gphotoCameras),_this.selectedGphotoCamera,_this.isDetectingCameras,_this.gphotoErrorMessage);
}

@override
String toString() {
  final _this = this as DeviceSettingState;
  return 'DeviceSettingState(activeTabIndex: ${_this.activeTabIndex}, cameraMode: ${_this.cameraMode}, cameras: ${_this.cameras}, selectedCamera: ${_this.selectedCamera}, isCameraReady: ${_this.isCameraReady}, isInitializingCamera: ${_this.isInitializingCamera}, cameraErrorMessage: ${_this.cameraErrorMessage}, availablePrinters: ${_this.availablePrinters}, selectedPrinter: ${_this.selectedPrinter}, printerConfig: ${_this.printerConfig}, isPrinterConnected: ${_this.isPrinterConnected}, isConnectingPrinter: ${_this.isConnectingPrinter}, printerErrorMessage: ${_this.printerErrorMessage}, gphotoCameras: ${_this.gphotoCameras}, selectedGphotoCamera: ${_this.selectedGphotoCamera}, isDetectingCameras: ${_this.isDetectingCameras}, gphotoErrorMessage: ${_this.gphotoErrorMessage})';
}


}

/// @nodoc
abstract mixin class $DeviceSettingStateCopyWith<$Res>  {
  factory $DeviceSettingStateCopyWith(DeviceSettingState value, $Res Function(DeviceSettingState) _then) = _$DeviceSettingStateCopyWithImpl;
@useResult
$Res call({
 int activeTabIndex, CameraConnectionMode cameraMode, List<CameraDescription> cameras, CameraDescription? selectedCamera, bool isCameraReady, bool isInitializingCamera, String? cameraErrorMessage, List<String> availablePrinters, String? selectedPrinter, PrinterConfig printerConfig, bool isPrinterConnected, bool isConnectingPrinter, String? printerErrorMessage, List<DetectedGphotoCamera> gphotoCameras, DetectedGphotoCamera? selectedGphotoCamera, bool isDetectingCameras, String? gphotoErrorMessage
});




}
/// @nodoc
class _$DeviceSettingStateCopyWithImpl<$Res>
    implements $DeviceSettingStateCopyWith<$Res> {
  _$DeviceSettingStateCopyWithImpl(this._self, this._then);

  final DeviceSettingState _self;
  final $Res Function(DeviceSettingState) _then;

/// Create a copy of DeviceSettingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? activeTabIndex = null,Object? cameraMode = null,Object? cameras = null,Object? selectedCamera = freezed,Object? isCameraReady = null,Object? isInitializingCamera = null,Object? cameraErrorMessage = freezed,Object? availablePrinters = null,Object? selectedPrinter = freezed,Object? printerConfig = null,Object? isPrinterConnected = null,Object? isConnectingPrinter = null,Object? printerErrorMessage = freezed,Object? gphotoCameras = null,Object? selectedGphotoCamera = freezed,Object? isDetectingCameras = null,Object? gphotoErrorMessage = freezed,}) {
  return _then(DeviceSettingState(
activeTabIndex: null == activeTabIndex ? _self.activeTabIndex : activeTabIndex // ignore: cast_nullable_to_non_nullable
as int,cameraMode: null == cameraMode ? _self.cameraMode : cameraMode // ignore: cast_nullable_to_non_nullable
as CameraConnectionMode,cameras: null == cameras ? _self.cameras : cameras // ignore: cast_nullable_to_non_nullable
as List<CameraDescription>,selectedCamera: freezed == selectedCamera ? _self.selectedCamera : selectedCamera // ignore: cast_nullable_to_non_nullable
as CameraDescription?,isCameraReady: null == isCameraReady ? _self.isCameraReady : isCameraReady // ignore: cast_nullable_to_non_nullable
as bool,isInitializingCamera: null == isInitializingCamera ? _self.isInitializingCamera : isInitializingCamera // ignore: cast_nullable_to_non_nullable
as bool,cameraErrorMessage: freezed == cameraErrorMessage ? _self.cameraErrorMessage : cameraErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,availablePrinters: null == availablePrinters ? _self.availablePrinters : availablePrinters // ignore: cast_nullable_to_non_nullable
as List<String>,selectedPrinter: freezed == selectedPrinter ? _self.selectedPrinter : selectedPrinter // ignore: cast_nullable_to_non_nullable
as String?,printerConfig: null == printerConfig ? _self.printerConfig : printerConfig // ignore: cast_nullable_to_non_nullable
as PrinterConfig,isPrinterConnected: null == isPrinterConnected ? _self.isPrinterConnected : isPrinterConnected // ignore: cast_nullable_to_non_nullable
as bool,isConnectingPrinter: null == isConnectingPrinter ? _self.isConnectingPrinter : isConnectingPrinter // ignore: cast_nullable_to_non_nullable
as bool,printerErrorMessage: freezed == printerErrorMessage ? _self.printerErrorMessage : printerErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,gphotoCameras: null == gphotoCameras ? _self.gphotoCameras : gphotoCameras // ignore: cast_nullable_to_non_nullable
as List<DetectedGphotoCamera>,selectedGphotoCamera: freezed == selectedGphotoCamera ? _self.selectedGphotoCamera : selectedGphotoCamera // ignore: cast_nullable_to_non_nullable
as DetectedGphotoCamera?,isDetectingCameras: null == isDetectingCameras ? _self.isDetectingCameras : isDetectingCameras // ignore: cast_nullable_to_non_nullable
as bool,gphotoErrorMessage: freezed == gphotoErrorMessage ? _self.gphotoErrorMessage : gphotoErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceSettingState].
extension DeviceSettingStatePatterns on DeviceSettingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceSettingState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceSettingState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceSettingState value)  $default,){
final _that = this;
switch (_that) {
case _DeviceSettingState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceSettingState value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceSettingState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int activeTabIndex,  CameraConnectionMode cameraMode,  List<CameraDescription> cameras,  CameraDescription? selectedCamera,  bool isCameraReady,  bool isInitializingCamera,  String? cameraErrorMessage,  List<String> availablePrinters,  String? selectedPrinter,  PrinterConfig printerConfig,  bool isPrinterConnected,  bool isConnectingPrinter,  String? printerErrorMessage,  List<DetectedGphotoCamera> gphotoCameras,  DetectedGphotoCamera? selectedGphotoCamera,  bool isDetectingCameras,  String? gphotoErrorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceSettingState() when $default != null:
return $default(_that.activeTabIndex,_that.cameraMode,_that.cameras,_that.selectedCamera,_that.isCameraReady,_that.isInitializingCamera,_that.cameraErrorMessage,_that.availablePrinters,_that.selectedPrinter,_that.printerConfig,_that.isPrinterConnected,_that.isConnectingPrinter,_that.printerErrorMessage,_that.gphotoCameras,_that.selectedGphotoCamera,_that.isDetectingCameras,_that.gphotoErrorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int activeTabIndex,  CameraConnectionMode cameraMode,  List<CameraDescription> cameras,  CameraDescription? selectedCamera,  bool isCameraReady,  bool isInitializingCamera,  String? cameraErrorMessage,  List<String> availablePrinters,  String? selectedPrinter,  PrinterConfig printerConfig,  bool isPrinterConnected,  bool isConnectingPrinter,  String? printerErrorMessage,  List<DetectedGphotoCamera> gphotoCameras,  DetectedGphotoCamera? selectedGphotoCamera,  bool isDetectingCameras,  String? gphotoErrorMessage)  $default,) {final _that = this;
switch (_that) {
case _DeviceSettingState():
return $default(_that.activeTabIndex,_that.cameraMode,_that.cameras,_that.selectedCamera,_that.isCameraReady,_that.isInitializingCamera,_that.cameraErrorMessage,_that.availablePrinters,_that.selectedPrinter,_that.printerConfig,_that.isPrinterConnected,_that.isConnectingPrinter,_that.printerErrorMessage,_that.gphotoCameras,_that.selectedGphotoCamera,_that.isDetectingCameras,_that.gphotoErrorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int activeTabIndex,  CameraConnectionMode cameraMode,  List<CameraDescription> cameras,  CameraDescription? selectedCamera,  bool isCameraReady,  bool isInitializingCamera,  String? cameraErrorMessage,  List<String> availablePrinters,  String? selectedPrinter,  PrinterConfig printerConfig,  bool isPrinterConnected,  bool isConnectingPrinter,  String? printerErrorMessage,  List<DetectedGphotoCamera> gphotoCameras,  DetectedGphotoCamera? selectedGphotoCamera,  bool isDetectingCameras,  String? gphotoErrorMessage)?  $default,) {final _that = this;
switch (_that) {
case _DeviceSettingState() when $default != null:
return $default(_that.activeTabIndex,_that.cameraMode,_that.cameras,_that.selectedCamera,_that.isCameraReady,_that.isInitializingCamera,_that.cameraErrorMessage,_that.availablePrinters,_that.selectedPrinter,_that.printerConfig,_that.isPrinterConnected,_that.isConnectingPrinter,_that.printerErrorMessage,_that.gphotoCameras,_that.selectedGphotoCamera,_that.isDetectingCameras,_that.gphotoErrorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _DeviceSettingState implements DeviceSettingState {
  const _DeviceSettingState({this.activeTabIndex = 0, this.cameraMode = CameraConnectionMode.webcam,  List<CameraDescription> cameras = const [], this.selectedCamera, this.isCameraReady = false, this.isInitializingCamera = false, this.cameraErrorMessage,  List<String> availablePrinters = const [], this.selectedPrinter, this.printerConfig = const PrinterConfig(), this.isPrinterConnected = false, this.isConnectingPrinter = false, this.printerErrorMessage,  List<DetectedGphotoCamera> gphotoCameras = const [], this.selectedGphotoCamera, this.isDetectingCameras = false, this.gphotoErrorMessage}): _cameras = cameras,_availablePrinters = availablePrinters,_gphotoCameras = gphotoCameras;
  

@override@JsonKey() final  int activeTabIndex;
@override@JsonKey() final  CameraConnectionMode cameraMode;
 final  List<CameraDescription> _cameras;
@override@JsonKey() List<CameraDescription> get cameras {
  if (_cameras is EqualUnmodifiableListView) return _cameras;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cameras);
}

@override final  CameraDescription? selectedCamera;
@override@JsonKey() final  bool isCameraReady;
@override@JsonKey() final  bool isInitializingCamera;
@override final  String? cameraErrorMessage;
 final  List<String> _availablePrinters;
@override@JsonKey() List<String> get availablePrinters {
  if (_availablePrinters is EqualUnmodifiableListView) return _availablePrinters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availablePrinters);
}

@override final  String? selectedPrinter;
@override@JsonKey() final  PrinterConfig printerConfig;
@override@JsonKey() final  bool isPrinterConnected;
@override@JsonKey() final  bool isConnectingPrinter;
@override final  String? printerErrorMessage;
 final  List<DetectedGphotoCamera> _gphotoCameras;
@override@JsonKey() List<DetectedGphotoCamera> get gphotoCameras {
  if (_gphotoCameras is EqualUnmodifiableListView) return _gphotoCameras;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gphotoCameras);
}

@override final  DetectedGphotoCamera? selectedGphotoCamera;
@override@JsonKey() final  bool isDetectingCameras;
@override final  String? gphotoErrorMessage;

/// Create a copy of DeviceSettingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceSettingStateCopyWith<_DeviceSettingState> get copyWith => __$DeviceSettingStateCopyWithImpl<_DeviceSettingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceSettingState&&(identical(other.activeTabIndex, activeTabIndex) || other.activeTabIndex == activeTabIndex)&&(identical(other.cameraMode, cameraMode) || other.cameraMode == cameraMode)&&const DeepCollectionEquality().equals(other.cameras, _cameras)&&(identical(other.selectedCamera, selectedCamera) || other.selectedCamera == selectedCamera)&&(identical(other.isCameraReady, isCameraReady) || other.isCameraReady == isCameraReady)&&(identical(other.isInitializingCamera, isInitializingCamera) || other.isInitializingCamera == isInitializingCamera)&&(identical(other.cameraErrorMessage, cameraErrorMessage) || other.cameraErrorMessage == cameraErrorMessage)&&const DeepCollectionEquality().equals(other.availablePrinters, _availablePrinters)&&(identical(other.selectedPrinter, selectedPrinter) || other.selectedPrinter == selectedPrinter)&&(identical(other.printerConfig, printerConfig) || other.printerConfig == printerConfig)&&(identical(other.isPrinterConnected, isPrinterConnected) || other.isPrinterConnected == isPrinterConnected)&&(identical(other.isConnectingPrinter, isConnectingPrinter) || other.isConnectingPrinter == isConnectingPrinter)&&(identical(other.printerErrorMessage, printerErrorMessage) || other.printerErrorMessage == printerErrorMessage)&&const DeepCollectionEquality().equals(other.gphotoCameras, _gphotoCameras)&&(identical(other.selectedGphotoCamera, selectedGphotoCamera) || other.selectedGphotoCamera == selectedGphotoCamera)&&(identical(other.isDetectingCameras, isDetectingCameras) || other.isDetectingCameras == isDetectingCameras)&&(identical(other.gphotoErrorMessage, gphotoErrorMessage) || other.gphotoErrorMessage == gphotoErrorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,activeTabIndex,cameraMode,const DeepCollectionEquality().hash(_cameras),selectedCamera,isCameraReady,isInitializingCamera,cameraErrorMessage,const DeepCollectionEquality().hash(_availablePrinters),selectedPrinter,printerConfig,isPrinterConnected,isConnectingPrinter,printerErrorMessage,const DeepCollectionEquality().hash(_gphotoCameras),selectedGphotoCamera,isDetectingCameras,gphotoErrorMessage);
}

@override
String toString() {
    return 'DeviceSettingState(activeTabIndex: $activeTabIndex, cameraMode: $cameraMode, cameras: $cameras, selectedCamera: $selectedCamera, isCameraReady: $isCameraReady, isInitializingCamera: $isInitializingCamera, cameraErrorMessage: $cameraErrorMessage, availablePrinters: $availablePrinters, selectedPrinter: $selectedPrinter, printerConfig: $printerConfig, isPrinterConnected: $isPrinterConnected, isConnectingPrinter: $isConnectingPrinter, printerErrorMessage: $printerErrorMessage, gphotoCameras: $gphotoCameras, selectedGphotoCamera: $selectedGphotoCamera, isDetectingCameras: $isDetectingCameras, gphotoErrorMessage: $gphotoErrorMessage)';
}


}

/// @nodoc
abstract mixin class _$DeviceSettingStateCopyWith<$Res> implements $DeviceSettingStateCopyWith<$Res> {
  factory _$DeviceSettingStateCopyWith(_DeviceSettingState value, $Res Function(_DeviceSettingState) _then) = __$DeviceSettingStateCopyWithImpl;
@override @useResult
$Res call({
 int activeTabIndex, CameraConnectionMode cameraMode, List<CameraDescription> cameras, CameraDescription? selectedCamera, bool isCameraReady, bool isInitializingCamera, String? cameraErrorMessage, List<String> availablePrinters, String? selectedPrinter, PrinterConfig printerConfig, bool isPrinterConnected, bool isConnectingPrinter, String? printerErrorMessage, List<DetectedGphotoCamera> gphotoCameras, DetectedGphotoCamera? selectedGphotoCamera, bool isDetectingCameras, String? gphotoErrorMessage
});




}
/// @nodoc
class __$DeviceSettingStateCopyWithImpl<$Res>
    implements _$DeviceSettingStateCopyWith<$Res> {
  __$DeviceSettingStateCopyWithImpl(this._self, this._then);

  final _DeviceSettingState _self;
  final $Res Function(_DeviceSettingState) _then;

/// Create a copy of DeviceSettingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? activeTabIndex = null,Object? cameraMode = null,Object? cameras = null,Object? selectedCamera = freezed,Object? isCameraReady = null,Object? isInitializingCamera = null,Object? cameraErrorMessage = freezed,Object? availablePrinters = null,Object? selectedPrinter = freezed,Object? printerConfig = null,Object? isPrinterConnected = null,Object? isConnectingPrinter = null,Object? printerErrorMessage = freezed,Object? gphotoCameras = null,Object? selectedGphotoCamera = freezed,Object? isDetectingCameras = null,Object? gphotoErrorMessage = freezed,}) {
  return _then(_DeviceSettingState(
activeTabIndex: null == activeTabIndex ? _self.activeTabIndex : activeTabIndex // ignore: cast_nullable_to_non_nullable
as int,cameraMode: null == cameraMode ? _self.cameraMode : cameraMode // ignore: cast_nullable_to_non_nullable
as CameraConnectionMode,cameras: null == cameras ? _self._cameras : cameras // ignore: cast_nullable_to_non_nullable
as List<CameraDescription>,selectedCamera: freezed == selectedCamera ? _self.selectedCamera : selectedCamera // ignore: cast_nullable_to_non_nullable
as CameraDescription?,isCameraReady: null == isCameraReady ? _self.isCameraReady : isCameraReady // ignore: cast_nullable_to_non_nullable
as bool,isInitializingCamera: null == isInitializingCamera ? _self.isInitializingCamera : isInitializingCamera // ignore: cast_nullable_to_non_nullable
as bool,cameraErrorMessage: freezed == cameraErrorMessage ? _self.cameraErrorMessage : cameraErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,availablePrinters: null == availablePrinters ? _self._availablePrinters : availablePrinters // ignore: cast_nullable_to_non_nullable
as List<String>,selectedPrinter: freezed == selectedPrinter ? _self.selectedPrinter : selectedPrinter // ignore: cast_nullable_to_non_nullable
as String?,printerConfig: null == printerConfig ? _self.printerConfig : printerConfig // ignore: cast_nullable_to_non_nullable
as PrinterConfig,isPrinterConnected: null == isPrinterConnected ? _self.isPrinterConnected : isPrinterConnected // ignore: cast_nullable_to_non_nullable
as bool,isConnectingPrinter: null == isConnectingPrinter ? _self.isConnectingPrinter : isConnectingPrinter // ignore: cast_nullable_to_non_nullable
as bool,printerErrorMessage: freezed == printerErrorMessage ? _self.printerErrorMessage : printerErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,gphotoCameras: null == gphotoCameras ? _self._gphotoCameras : gphotoCameras // ignore: cast_nullable_to_non_nullable
as List<DetectedGphotoCamera>,selectedGphotoCamera: freezed == selectedGphotoCamera ? _self.selectedGphotoCamera : selectedGphotoCamera // ignore: cast_nullable_to_non_nullable
as DetectedGphotoCamera?,isDetectingCameras: null == isDetectingCameras ? _self.isDetectingCameras : isDetectingCameras // ignore: cast_nullable_to_non_nullable
as bool,gphotoErrorMessage: freezed == gphotoErrorMessage ? _self.gphotoErrorMessage : gphotoErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
