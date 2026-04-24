import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class DetectedKeypoint {
  const DetectedKeypoint({
    required this.name,
    required this.x,
    required this.y,
    required this.likelihood,
  });

  final String name;
  final double x;
  final double y;
  final double likelihood;
}

class PoseDetectorService {
  static const _landmarkMap = <String, PoseLandmarkType>{
    'nose': PoseLandmarkType.nose,
    'leftShoulder': PoseLandmarkType.leftShoulder,
    'rightShoulder': PoseLandmarkType.rightShoulder,
    'leftElbow': PoseLandmarkType.leftElbow,
    'rightElbow': PoseLandmarkType.rightElbow,
    'leftWrist': PoseLandmarkType.leftWrist,
    'rightWrist': PoseLandmarkType.rightWrist,
    'leftHip': PoseLandmarkType.leftHip,
    'rightHip': PoseLandmarkType.rightHip,
    'leftKnee': PoseLandmarkType.leftKnee,
    'rightKnee': PoseLandmarkType.rightKnee,
    'leftAnkle': PoseLandmarkType.leftAnkle,
    'rightAnkle': PoseLandmarkType.rightAnkle,
  };

  final PoseDetector _detector = PoseDetector(
    options: PoseDetectorOptions(mode: PoseDetectionMode.stream),
  );
  bool _busy = false;

  Future<List<DetectedKeypoint>?> detect(
    CameraImage image,
    CameraDescription camera,
  ) async {
    if (_busy) return null;
    _busy = true;
    try {
      final inputImage = _toInputImage(image, camera);
      if (inputImage == null) return null;

      final poses = await _detector.processImage(inputImage);
      if (poses.isEmpty) return const [];

      final rotation =
          InputImageRotationValue.fromRawValue(camera.sensorOrientation) ??
              InputImageRotation.rotation0deg;
      final w = image.width.toDouble();
      final h = image.height.toDouble();

      final results = <DetectedKeypoint>[];
      for (final entry in _landmarkMap.entries) {
        final lm = poses.first.landmarks[entry.value];
        if (lm == null || lm.likelihood < 0.5) continue;
        final (nx, ny) = _rotateCoords(lm.x, lm.y, w, h, rotation);
        results.add(DetectedKeypoint(
          name: entry.key,
          x: nx.clamp(0.0, 1.0),
          y: ny.clamp(0.0, 1.0),
          likelihood: lm.likelihood,
        ));
      }
      return results;
    } catch (_) {
      return null;
    } finally {
      _busy = false;
    }
  }

  // Transforms landmark pixel coords (in raw camera image space) to
  // normalized [0,1] coords matching the portrait CameraPreview display.
  static (double, double) _rotateCoords(
    double x,
    double y,
    double w,
    double h,
    InputImageRotation rotation,
  ) =>
      switch (rotation) {
        InputImageRotation.rotation90deg => (y / h, 1.0 - x / w),
        InputImageRotation.rotation270deg => (1.0 - y / h, x / w),
        InputImageRotation.rotation180deg => (1.0 - x / w, 1.0 - y / h),
        _ => (x / w, y / h),
      };

  static InputImage? _toInputImage(
    CameraImage image,
    CameraDescription camera,
  ) {
    final rotation =
        InputImageRotationValue.fromRawValue(camera.sensorOrientation);
    if (rotation == null) return null;

    final Uint8List bytes;
    final InputImageFormat format;

    if (Platform.isAndroid) {
      format = InputImageFormat.nv21;
      final yPlane = image.planes[0];
      final uvPlane = image.planes[1];
      final ySize = yPlane.bytesPerRow * image.height;
      final uvSize = uvPlane.bytesPerRow * (image.height ~/ 2);
      bytes = Uint8List(ySize + uvSize)
        ..setRange(0, ySize, yPlane.bytes)
        ..setRange(ySize, ySize + uvSize, uvPlane.bytes);
    } else {
      final rawFmt = InputImageFormatValue.fromRawValue(image.format.raw);
      if (rawFmt == null) return null;
      format = rawFmt;
      bytes = image.planes[0].bytes;
    }

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  void dispose() => _detector.close();
}
