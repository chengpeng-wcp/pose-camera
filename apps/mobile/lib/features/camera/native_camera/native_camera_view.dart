import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'native_camera_controller.dart';

class NativeCameraView extends StatelessWidget {
  const NativeCameraView({
    super.key,
    required this.controller,
  });

  static const viewType = 'pose_camera/native_camera_view';

  final NativeCameraController controller;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return const _UnsupportedCameraView();
    }

    if (Platform.isAndroid) {
      return AndroidView(
        viewType: viewType,
        layoutDirection: TextDirection.ltr,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: controller.attach,
      );
    }

    if (Platform.isIOS) {
      return UiKitView(
        viewType: viewType,
        layoutDirection: TextDirection.ltr,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: controller.attach,
      );
    }

    return const _UnsupportedCameraView();
  }
}

class _UnsupportedCameraView extends StatelessWidget {
  const _UnsupportedCameraView();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Colors.black,
      child: Center(
        child: Text(
          '当前平台不支持原生相机',
          style: TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}
