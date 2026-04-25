import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum NativeFlashMode {
  off,
  auto,
  on,
  torch;

  String get platformValue => switch (this) {
        NativeFlashMode.off => 'off',
        NativeFlashMode.auto => 'auto',
        NativeFlashMode.on => 'on',
        NativeFlashMode.torch => 'torch',
      };

  static NativeFlashMode fromPlatform(Object? value) {
    return switch (value) {
      'auto' => NativeFlashMode.auto,
      'on' => NativeFlashMode.on,
      'torch' => NativeFlashMode.torch,
      _ => NativeFlashMode.off,
    };
  }
}

class NativeCameraState {
  const NativeCameraState({
    this.isInitialized = false,
    this.permissionDenied = false,
    this.isFrontCamera = false,
    this.minZoom = 1.0,
    this.maxZoom = 1.0,
    this.currentZoom = 1.0,
    this.flashMode = NativeFlashMode.off,
    this.zoomPresets = const [1.0],
  });

  final bool isInitialized;
  final bool permissionDenied;
  final bool isFrontCamera;
  final double minZoom;
  final double maxZoom;
  final double currentZoom;
  final NativeFlashMode flashMode;
  final List<double> zoomPresets;

  NativeCameraState copyWith({
    bool? isInitialized,
    bool? permissionDenied,
    bool? isFrontCamera,
    double? minZoom,
    double? maxZoom,
    double? currentZoom,
    NativeFlashMode? flashMode,
    List<double>? zoomPresets,
  }) {
    return NativeCameraState(
      isInitialized: isInitialized ?? this.isInitialized,
      permissionDenied: permissionDenied ?? this.permissionDenied,
      isFrontCamera: isFrontCamera ?? this.isFrontCamera,
      minZoom: minZoom ?? this.minZoom,
      maxZoom: maxZoom ?? this.maxZoom,
      currentZoom: currentZoom ?? this.currentZoom,
      flashMode: flashMode ?? this.flashMode,
      zoomPresets: zoomPresets ?? this.zoomPresets,
    );
  }

  factory NativeCameraState.fromMap(Map<Object?, Object?> map) {
    final presets = (map['zoomPresets'] as List<Object?>?)
            ?.whereType<num>()
            .map((value) => value.toDouble())
            .toList() ??
        const <double>[1.0];

    return NativeCameraState(
      isInitialized: map['isInitialized'] == true,
      permissionDenied: map['permissionDenied'] == true,
      isFrontCamera: map['isFrontCamera'] == true,
      minZoom: (map['minZoom'] as num?)?.toDouble() ?? 1.0,
      maxZoom: (map['maxZoom'] as num?)?.toDouble() ?? 1.0,
      currentZoom: (map['currentZoom'] as num?)?.toDouble() ?? 1.0,
      flashMode: NativeFlashMode.fromPlatform(map['flashMode']),
      zoomPresets: presets.isEmpty ? const [1.0] : presets,
    );
  }
}

class NativeCameraController extends ChangeNotifier {
  NativeCameraController();

  MethodChannel? _channel;
  NativeCameraState _state = const NativeCameraState();
  bool _disposed = false;
  bool _zoomInFlight = false;
  double? _pendingZoom;

  NativeCameraState get state => _state;

  Future<void> attach(int viewId) async {
    final channel = MethodChannel('pose_camera/native_camera_$viewId');
    _channel = channel;
    channel.setMethodCallHandler(_handleNativeCall);
    final rawState = await channel.invokeMapMethod<Object?, Object?>('initialize');
    _updateState(rawState);
  }

  Future<String> takePicture() async {
    final path = await _channel?.invokeMethod<String>('takePicture');
    if (path == null || path.isEmpty) {
      throw StateError('Native camera did not return a photo path');
    }
    return path;
  }

  Future<void> switchCamera() async {
    final rawState = await _channel?.invokeMapMethod<Object?, Object?>(
      'switchCamera',
    );
    _updateState(rawState);
  }

  Future<void> setFlashMode(NativeFlashMode mode) async {
    final rawState = await _channel?.invokeMapMethod<Object?, Object?>(
      'setFlashMode',
      {'mode': mode.platformValue},
    );
    _updateState(rawState);
  }

  Future<void> setPoseAssistEnabled(bool enabled) async {
    await _channel?.invokeMethod<void>('setPoseAssistEnabled', {
      'enabled': enabled,
    });
  }

  Future<void> setZoomLevel(double zoom) async {
    final clamped = zoom.clamp(_state.minZoom, _state.maxZoom).toDouble();
    _pendingZoom = clamped;
    if (_zoomInFlight) return;

    _zoomInFlight = true;
    try {
      while (_pendingZoom != null) {
        final nextZoom = _pendingZoom!;
        _pendingZoom = null;
        final rawState = await _channel?.invokeMapMethod<Object?, Object?>(
          'setZoomLevel',
          {'zoom': nextZoom},
        );
        _updateState(rawState);
      }
    } finally {
      _zoomInFlight = false;
    }
  }

  Future<void> _handleNativeCall(MethodCall call) async {
    if (call.method == 'stateChanged' && call.arguments is Map) {
      _updateState(Map<Object?, Object?>.from(call.arguments as Map));
    }
  }

  void _updateState(Map<Object?, Object?>? rawState) {
    if (rawState == null || _disposed) return;
    _state = NativeCameraState.fromMap(rawState);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _channel?.invokeMethod<void>('dispose');
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }
}
