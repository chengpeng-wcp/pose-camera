import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../app/router.dart';
import '../../../album/data/album_models.dart';
import '../../../album/data/album_store.dart';
import '../../../pose_library/data/pose_library_models.dart';
import '../../../pose_library/presentation/pose_selection_store.dart';
import '../../data/pose_detector_service.dart';
import '../../data/pose_similarity.dart';
import '../widgets/skeleton_overlay.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> with WidgetsBindingObserver {
  double overlayOpacity = 0.72;
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isTakingPhoto = false;
  bool _isCountDownRunning = false;
  bool _permissionDenied = false;
  bool _showGrid = true;
  bool _poseAssistEnabled = true;
  int _cameraIndex = 0;
  int _timerSeconds = 0;
  int _countdownRemaining = 0;
  List<CameraDescription> _cameras = [];
  double _minZoomLevel = 1.0;
  double _maxZoomLevel = 1.0;
  double _currentZoomLevel = 1.0;
  FlashMode _flashMode = FlashMode.off;

  late final PoseDetectorService _poseDetector;
  List<DetectedKeypoint> _detectedKeypoints = const [];
  double _matchScore = 0.0;
  int _matchFrames = 0;
  int _frameCount = 0;
  bool _streamActive = false;

  static const _autoCaptureTotalFrames = 15;
  static const _detectionFrameInterval = 4;
  static const _timerOptions = [0, 3, 10];

  @override
  void initState() {
    super.initState();
    _poseDetector = PoseDetectorService();
    WidgetsBinding.instance.addObserver(this);
    PoseSelectionStore.selectedPose.addListener(_handlePoseChanged);
    _initCamera();
  }

  @override
  void dispose() {
    _poseDetector.dispose();
    WidgetsBinding.instance.removeObserver(this);
    PoseSelectionStore.selectedPose.removeListener(_handlePoseChanged);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
      _streamActive = false;
      _controller = null;
      _isInitialized = false;
    } else if (state == AppLifecycleState.resumed &&
        _cameras.isNotEmpty &&
        !_permissionDenied) {
      _startCamera(_cameraIndex);
    }
  }

  Future<void> _initCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (mounted) setState(() => _permissionDenied = true);
      return;
    }
    _cameras = await availableCameras();
    if (_cameras.isEmpty) return;
    await _startCamera(_cameraIndex);
  }

  Future<void> _startCamera(int index) async {
    _streamActive = false;
    final controller = CameraController(
      _cameras[index],
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await controller.initialize();
      final minZoomLevel = await controller.getMinZoomLevel();
      final maxZoomLevel = await controller.getMaxZoomLevel();
      final zoomLevel = _clampZoom(
        _currentZoomLevel,
        minZoomLevel,
        maxZoomLevel,
      );
      await controller.setZoomLevel(zoomLevel);
      try {
        await controller.setFlashMode(_flashMode);
      } catch (_) {
        _flashMode = FlashMode.off;
        await controller.setFlashMode(_flashMode);
      }
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _isInitialized = true;
        _minZoomLevel = minZoomLevel;
        _maxZoomLevel = maxZoomLevel;
        _currentZoomLevel = zoomLevel;
      });
      await _refreshImageStream();
    } catch (_) {
      await controller.dispose();
      return;
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) return;
    _streamActive = false;
    await _controller?.dispose();
    if (mounted) setState(() => _isInitialized = false);
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _startCamera(_cameraIndex);
  }

  void _handlePoseChanged() {
    _resetPoseState();
    unawaited(_refreshImageStream());
  }

  bool get _shouldRunPoseDetection {
    final pose = PoseSelectionStore.selectedPose.value;
    return _poseAssistEnabled &&
        pose != null &&
        pose.keypoints != null &&
        pose.keypoints!.isNotEmpty &&
        !_isTakingPhoto &&
        !_isCountDownRunning &&
        _isInitialized &&
        _controller != null;
  }

  Future<void> _refreshImageStream() async {
    final controller = _controller;
    if (controller == null || !_isInitialized) return;

    if (_shouldRunPoseDetection) {
      if (_streamActive) return;
      try {
        await controller.startImageStream(_onCameraImage);
        _streamActive = true;
      } catch (_) {}
      return;
    }

    if (_streamActive) {
      try {
        await controller.stopImageStream();
      } catch (_) {}
      _streamActive = false;
    }
    _resetPoseState();
  }

  void _resetPoseState() {
    _frameCount = 0;
    if (_detectedKeypoints.isEmpty && _matchScore == 0 && _matchFrames == 0) {
      return;
    }
    if (!mounted) {
      _detectedKeypoints = const [];
      _matchScore = 0.0;
      _matchFrames = 0;
      return;
    }
    setState(() {
      _detectedKeypoints = const [];
      _matchScore = 0.0;
      _matchFrames = 0;
    });
  }

  Future<void> _cycleFlashMode() async {
    final controller = _controller;
    if (controller == null || !_isInitialized) return;

    const flashModes = [
      FlashMode.off,
      FlashMode.auto,
      FlashMode.always,
      FlashMode.torch,
    ];
    final nextIndex = (flashModes.indexOf(_flashMode) + 1) % flashModes.length;
    final nextMode = flashModes[nextIndex];
    try {
      await controller.setFlashMode(nextMode);
      if (!mounted) return;
      setState(() => _flashMode = nextMode);
    } catch (_) {
      _showMessage('当前设备不支持闪光灯切换');
    }
  }

  void _cycleTimer() {
    final nextIndex = (_timerOptions.indexOf(_timerSeconds) + 1) % _timerOptions.length;
    setState(() => _timerSeconds = _timerOptions[nextIndex]);
  }

  void _toggleGrid() {
    setState(() => _showGrid = !_showGrid);
  }

  Future<void> _togglePoseAssist() async {
    setState(() => _poseAssistEnabled = !_poseAssistEnabled);
    await _refreshImageStream();
  }

  Future<void> _setZoomLevel(double value) async {
    final controller = _controller;
    if (controller == null || !_isInitialized) return;
    final zoom = _clampZoom(value, _minZoomLevel, _maxZoomLevel);
    try {
      await controller.setZoomLevel(zoom);
      if (!mounted) return;
      setState(() => _currentZoomLevel = zoom);
    } catch (_) {
      _showMessage('当前设备不支持该缩放倍率');
    }
  }

  Future<void> _handleShoot() async {
    if (_isTakingPhoto || _isCountDownRunning) return;

    if (_timerSeconds <= 0) {
      await _takePicture();
      return;
    }

    setState(() {
      _isCountDownRunning = true;
      _countdownRemaining = _timerSeconds;
    });

    await _refreshImageStream();

    while (mounted && _countdownRemaining > 0) {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() => _countdownRemaining -= 1);
    }

    if (!mounted) return;
    setState(() => _isCountDownRunning = false);
    await _takePicture();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  List<double> _buildZoomPresets() {
    final values = <double>[
      _minZoomLevel,
      1.0,
      2.0,
      3.0,
      5.0,
      _maxZoomLevel,
    ]
        .where((value) => value >= _minZoomLevel && value <= _maxZoomLevel)
        .toList()
      ..sort();

    final presets = <double>[];
    for (final value in values) {
      if (presets.any((item) => (item - value).abs() < 0.05)) continue;
      presets.add(value);
    }
    return presets.isEmpty ? [1.0] : presets;
  }

  static double _clampZoom(double value, double min, double max) {
    return value.clamp(min, max).toDouble();
  }

  void _onCameraImage(CameraImage image) {
    _frameCount++;
    if (_frameCount % _detectionFrameInterval != 0) return;

    _poseDetector.detect(image, _cameras[_cameraIndex]).then((keypoints) {
      if (!mounted || keypoints == null || !_shouldRunPoseDetection) return;

      final pose = PoseSelectionStore.selectedPose.value;
      double score = 0.0;
      if (pose != null && pose.keypoints != null && keypoints.isNotEmpty) {
        score = PoseSimilarity.compute(pose.keypoints!, keypoints);
      }

      bool shouldAutoCapture = false;
      int newMatchFrames = 0;

      if (pose != null && score >= 0.85) {
        newMatchFrames = _matchFrames + 1;
        if (newMatchFrames >= _autoCaptureTotalFrames && !_isTakingPhoto) {
          shouldAutoCapture = true;
          newMatchFrames = 0;
        }
      }

      setState(() {
        _detectedKeypoints = keypoints;
        _matchScore = score;
        _matchFrames = newMatchFrames;
      });

      if (shouldAutoCapture) {
        _takePicture();
      }
    });
  }

  Future<void> _takePicture() async {
    if (_isTakingPhoto || !_isInitialized || _controller == null) return;

    if (_streamActive) {
      await _controller!.stopImageStream();
      _streamActive = false;
    }

    setState(() => _isTakingPhoto = true);
    try {
      final xFile = await _controller!.takePicture();
      final dir = await getApplicationDocumentsDirectory();
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final dest = '${dir.path}/pose_duck_$id.jpg';
      await File(xFile.path).copy(dest);

      final pose = PoseSelectionStore.selectedPose.value;
      await AlbumStore.add(
        CapturedPhoto(
          id: id,
          filePath: dest,
          poseTitle: pose?.title,
          capturedAt: DateTime.now(),
        ),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('照片已保存到相册'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('拍照失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isTakingPhoto = false);
      await _refreshImageStream();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const _CameraHeader(),
            Expanded(
              child: ValueListenableBuilder<PoseItem?>(
                valueListenable: PoseSelectionStore.selectedPose,
                builder: (context, pose, child) {
                  return Stack(
                    children: [
                      _CameraPreviewWidget(
                        controller: _controller,
                        isInitialized: _isInitialized,
                        permissionDenied: _permissionDenied,
                      ),
                      _PoseOverlay(pose: pose, opacity: overlayOpacity),
                      if (_showGrid) const _GridOverlay(),
                      Positioned.fill(
                        child: SkeletonOverlay(
                          detected: _detectedKeypoints,
                          matchScore: _matchScore,
                          matchFrames: _matchFrames,
                          autoCaptureTotalFrames: _autoCaptureTotalFrames,
                        ),
                      ),
                      if (_countdownRemaining > 0)
                        _CountdownOverlay(seconds: _countdownRemaining),
                      _SelectedPoseChip(pose: pose),
                      _ActionRail(
                        flashMode: _flashMode,
                        timerSeconds: _timerSeconds,
                        showGrid: _showGrid,
                        poseAssistEnabled: _poseAssistEnabled,
                        onFlip: _flipCamera,
                        onFlash: _cycleFlashMode,
                        onTimer: _cycleTimer,
                        onGrid: _toggleGrid,
                        onPoseAssist: _togglePoseAssist,
                      ),
                      _OpacitySlider(
                        value: overlayOpacity,
                        onChanged: (value) =>
                            setState(() => overlayOpacity = value),
                      ),
                      _ZoomSelector(
                        zoomLevels: _buildZoomPresets(),
                        currentZoomLevel: _currentZoomLevel,
                        onSelected: _setZoomLevel,
                      ),
                    ],
                  );
                },
              ),
            ),
            _BottomBar(
              isTakingPhoto: _isTakingPhoto,
              onPoseLibraryTap: () =>
                  Navigator.of(context).pushNamed(AppRouter.poseLibrary),
              onAlbumTap: () =>
                  Navigator.of(context).pushNamed(AppRouter.album),
              onShoot: _handleShoot,
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraPreviewWidget extends StatelessWidget {
  const _CameraPreviewWidget({
    required this.controller,
    required this.isInitialized,
    required this.permissionDenied,
  });

  final CameraController? controller;
  final bool isInitialized;
  final bool permissionDenied;

  @override
  Widget build(BuildContext context) {
    if (permissionDenied) {
      return Positioned.fill(
        child: Container(
          color: Colors.black,
          child: const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                '需要相机权限\n请在系统设置中开启',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ),
          ),
        ),
      );
    }

    if (!isInitialized || controller == null) {
      return Positioned.fill(
        child: Container(
          color: const Color(0xFF1A1A1A),
          child: const Center(
            child: CircularProgressIndicator(color: Color(0xFFD7FF2F)),
          ),
        ),
      );
    }

    return Positioned.fill(
      child: ClipRect(
        child: OverflowBox(
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: controller!.value.previewSize?.height ?? 1,
              height: controller!.value.previewSize?.width ?? 1,
              child: CameraPreview(controller!),
            ),
          ),
        ),
      ),
    );
  }
}

class _CameraHeader extends StatelessWidget {
  const _CameraHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: Row(
        children: [
          _CircleIconButton(
            icon: Icons.menu,
            onTap: () => Navigator.of(context).pushNamed(AppRouter.profile),
          ),
          const Expanded(
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.all(Radius.circular(18)),
                  boxShadow: [
                    BoxShadow(color: Colors.black54, blurRadius: 12),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Text(
                    'PoseDuck',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFD7FF2F),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }
}

class _PoseOverlay extends StatelessWidget {
  const _PoseOverlay({required this.pose, required this.opacity});

  final PoseItem? pose;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    if (pose?.sampleImageUrl != null) {
      return Positioned.fill(
        child: Opacity(
          opacity: opacity,
          child: Image.network(
            pose!.sampleImageUrl!,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _defaultGuide(opacity),
          ),
        ),
      );
    }
    return _defaultGuide(opacity);
  }

  Widget _defaultGuide(double opacity) {
    return Center(
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: -math.pi / 24,
          child: Container(
            width: 188,
            height: 316,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(110),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.7),
                width: 2.5,
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.14),
                  const Color(0xFFD7FF2F).withValues(alpha: 0.22),
                  Colors.white.withValues(alpha: 0.1),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.18),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectedPoseChip extends StatelessWidget {
  const _SelectedPoseChip({required this.pose});

  final PoseItem? pose;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 18,
      top: 18,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.54),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white24),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selected Pose',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                pose?.title ?? 'Pick one from Pose Library',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (pose?.tips != null) ...[
                const SizedBox(height: 4),
                SizedBox(
                  width: 220,
                  child: Text(
                    pose!.tips!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GridOverlay extends StatelessWidget {
  const _GridOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Column(
        children: List.generate(3, (_) {
          return Expanded(
            child: Row(
              children: List.generate(3, (_) {
                return Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }
}

class _CountdownOverlay extends StatelessWidget {
  const _CountdownOverlay({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Center(
          child: Container(
            width: 116,
            height: 116,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.52),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              '$seconds',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionRail extends StatelessWidget {
  const _ActionRail({
    required this.flashMode,
    required this.timerSeconds,
    required this.showGrid,
    required this.poseAssistEnabled,
    required this.onFlip,
    required this.onFlash,
    required this.onTimer,
    required this.onGrid,
    required this.onPoseAssist,
  });

  final FlashMode flashMode;
  final int timerSeconds;
  final bool showGrid;
  final bool poseAssistEnabled;
  final VoidCallback onFlip;
  final VoidCallback onFlash;
  final VoidCallback onTimer;
  final VoidCallback onGrid;
  final VoidCallback onPoseAssist;

  @override
  Widget build(BuildContext context) {
    final flashLabel = switch (flashMode) {
      FlashMode.auto => 'Flash Auto',
      FlashMode.always => 'Flash On',
      FlashMode.torch => 'Torch',
      _ => 'Flash Off',
    };

    return Positioned(
      top: 20,
      right: 18,
      child: Column(
        children: [
          _RailItem(icon: Icons.cameraswitch_outlined, label: 'Flip', onTap: onFlip),
          _RailItem(
            icon: flashMode == FlashMode.off
                ? Icons.flash_off_outlined
                : flashMode == FlashMode.auto
                    ? Icons.flash_auto_outlined
                    : flashMode == FlashMode.torch
                        ? Icons.flashlight_on_outlined
                        : Icons.flash_on_outlined,
            label: flashLabel,
            onTap: onFlash,
          ),
          _RailItem(
            icon: poseAssistEnabled
                ? Icons.self_improvement_outlined
                : Icons.self_improvement,
            label: poseAssistEnabled ? 'Pose On' : 'Pose Off',
            onTap: onPoseAssist,
          ),
          _RailItem(
            icon: Icons.timer_outlined,
            label: timerSeconds == 0 ? 'Timer Off' : 'Timer ${timerSeconds}s',
            onTap: onTimer,
          ),
          _RailItem(
            icon: showGrid ? Icons.grid_on_outlined : Icons.grid_off_outlined,
            label: showGrid ? 'Grid On' : 'Grid Off',
            onTap: onGrid,
          ),
        ],
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoomSelector extends StatelessWidget {
  const _ZoomSelector({
    required this.zoomLevels,
    required this.currentZoomLevel,
    required this.onSelected,
  });

  final List<double> zoomLevels;
  final double currentZoomLevel;
  final ValueChanged<double> onSelected;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 16,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(zoomLevels.length, (index) {
          final value = zoomLevels[index];
          final selected = (currentZoomLevel - value).abs() < 0.05;
          return GestureDetector(
            onTap: () => onSelected(value),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF4A4A4A)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  value % 1 == 0 ? '${value.toInt()}x' : '${value.toStringAsFixed(1)}x',
                  style: TextStyle(
                    color: selected
                        ? const Color(0xFFD7FF2F)
                        : Colors.white70,
                    fontWeight:
                        selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _OpacitySlider extends StatelessWidget {
  const _OpacitySlider({
    required this.value,
    required this.onChanged,
  });

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 24,
      bottom: 36,
      child: SizedBox(
        height: 122,
        child: RotatedBox(
          quarterTurns: 3,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              activeTrackColor: Colors.white,
              inactiveTrackColor: Colors.white24,
              thumbColor: const Color(0xFFD7FF2F),
              overlayColor:
                  const Color(0xFFD7FF2F).withValues(alpha: 0.16),
              thumbShape:
                  const RoundSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: Slider(
              value: value,
              min: 0.2,
              max: 1,
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.onPoseLibraryTap,
    required this.onAlbumTap,
    required this.onShoot,
    required this.isTakingPhoto,
  });

  final VoidCallback onPoseLibraryTap;
  final VoidCallback onAlbumTap;
  final VoidCallback onShoot;
  final bool isTakingPhoto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
      color: Colors.black,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _BottomShortcut(
            label: 'Pose Library',
            icon: Icons.photo_library_outlined,
            onTap: onPoseLibraryTap,
          ),
          GestureDetector(
            onTap: isTakingPhoto ? null : onShoot,
            child: Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF4A4A4A), width: 8),
                color: isTakingPhoto ? Colors.grey.shade400 : Colors.white,
              ),
              child: isTakingPhoto
                  ? const Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.black54,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
          _BottomShortcut(
            label: 'Album',
            icon: Icons.image_outlined,
            onTap: onAlbumTap,
          ),
        ],
      ),
    );
  }
}

class _BottomShortcut extends StatelessWidget {
  const _BottomShortcut({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 30),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFF232323),
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}
