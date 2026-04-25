import 'dart:async';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../app/router.dart';
import '../../../album/data/album_models.dart';
import '../../../album/data/album_store.dart';
import '../../../pose_library/presentation/pose_selection_store.dart';
import '../../native_camera/native_camera_controller.dart';
import '../../native_camera/native_camera_view.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  final NativeCameraController _cameraController = NativeCameraController();
  bool _permissionDenied = false;
  bool _isTakingPhoto = false;
  bool _showGrid = true;
  bool _poseAssistEnabled = true;
  int _timerSeconds = 0;
  int _countdownRemaining = 0;
  double _baseScaleZoom = 1.0;
  double _liveZoom = 1.0;
  Timer? _zoomTimer;
  static const _timerOptions = [0, 3, 10];

  @override
  void initState() {
    super.initState();
    _cameraController.addListener(_onCameraStateChanged);
    _initPermission();
  }

  @override
  void dispose() {
    _zoomTimer?.cancel();
    _cameraController.removeListener(_onCameraStateChanged);
    _cameraController.dispose();
    super.dispose();
  }

  Future<void> _initPermission() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    setState(() => _permissionDenied = !status.isGranted);
  }

  void _onCameraStateChanged() {
    if (!mounted) return;
    final state = _cameraController.state;
    setState(() {
      _permissionDenied = state.permissionDenied;
      _liveZoom = state.currentZoom;
    });
  }

  Future<void> _switchCamera() async {
    if (_cameraController.state.isInitialized) {
      await _cameraController.switchCamera();
    }
  }

  Future<void> _cycleFlash() async {
    final state = _cameraController.state;
    if (!state.isInitialized) return;
    final next = switch (state.flashMode) {
      NativeFlashMode.off => NativeFlashMode.auto,
      NativeFlashMode.auto => NativeFlashMode.on,
      NativeFlashMode.on => NativeFlashMode.torch,
      NativeFlashMode.torch => NativeFlashMode.off,
    };
    await _cameraController.setFlashMode(next);
  }

  Future<void> _togglePoseAssist() async {
    final next = !_poseAssistEnabled;
    setState(() => _poseAssistEnabled = next);
    await _cameraController.setPoseAssistEnabled(next);
  }

  void _onScaleStart(ScaleStartDetails details) {
    _zoomTimer?.cancel();
    _baseScaleZoom = _cameraController.state.currentZoom;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount < 2) return;
    final state = _cameraController.state;
    final zoom = (_baseScaleZoom * details.scale)
        .clamp(state.minZoom, state.maxZoom)
        .toDouble();
    setState(() => _liveZoom = zoom);
    _zoomTimer?.cancel();
    _zoomTimer = Timer(const Duration(milliseconds: 24), () {
      unawaited(_cameraController.setZoomLevel(zoom));
    });
  }

  Future<void> _takePicture() async {
    if (_isTakingPhoto) return;
    setState(() => _isTakingPhoto = true);
    try {
      final path = await _cameraController.takePicture();
      final pose = PoseSelectionStore.selectedPose.value;
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      unawaited(
        AlbumStore.add(
          CapturedPhoto(
            id: id,
            filePath: path,
            poseTitle: pose?.title,
            capturedAt: DateTime.now(),
          ),
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('照片已保存到相册')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('拍照失败: $e')));
    } finally {
      if (mounted) setState(() => _isTakingPhoto = false);
    }
  }

  Future<void> _onShootPressed() async {
    if (_isTakingPhoto || _countdownRemaining > 0) return;
    if (_timerSeconds == 0) {
      await _takePicture();
      return;
    }
    setState(() => _countdownRemaining = _timerSeconds);
    while (mounted && _countdownRemaining > 0) {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() => _countdownRemaining -= 1);
    }
    if (!mounted) return;
    await _takePicture();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _cameraController,
      builder: (context, _) {
        final state = _cameraController.state;
        final zoomOptions = <double>{
          ...state.zoomPresets,
          state.minZoom,
          1.0,
          2.0,
          3.0,
          state.maxZoom,
        }
            .where((v) => v >= state.minZoom && v <= state.maxZoom)
            .toList()
          ..sort();
        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 8),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: _permissionDenied
                            ? const Center(
                                child: Text(
                                  '需要相机权限\n请在系统设置中开启',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white70),
                                ),
                              )
                            : NativeCameraView(controller: _cameraController),
                      ),
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onScaleStart: _onScaleStart,
                          onScaleUpdate: _onScaleUpdate,
                        ),
                      ),
                      if (_showGrid) const Positioned.fill(child: _GridOverlay()),
                      if (_countdownRemaining > 0)
                        Positioned.fill(
                          child: Center(
                            child: Text(
                              '$_countdownRemaining',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 64,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        right: 16,
                        top: 16,
                        child: _ActionRail(
                          flashMode: state.flashMode,
                          timerSeconds: _timerSeconds,
                          showGrid: _showGrid,
                          poseAssistEnabled: _poseAssistEnabled,
                          onFlip: _switchCamera,
                          onFlash: _cycleFlash,
                          onTimer: () {
                            final idx = (_timerOptions.indexOf(_timerSeconds) + 1) % _timerOptions.length;
                            setState(() => _timerSeconds = _timerOptions[idx]);
                          },
                          onGrid: () => setState(() => _showGrid = !_showGrid),
                          onPose: _togglePoseAssist,
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 20,
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 10,
                          children: zoomOptions.map((z) {
                            final selected = (_liveZoom - z).abs() < 0.05;
                            return GestureDetector(
                              onTap: () async {
                                setState(() => _liveZoom = z);
                                await _cameraController.setZoomLevel(z);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: selected ? const Color(0xFF4A4A4A) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  z % 1 == 0 ? '${z.toInt()}x' : '${z.toStringAsFixed(1)}x',
                                  style: TextStyle(
                                    color: selected ? const Color(0xFFD7FF2F) : Colors.white70,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                _BottomBar(
                  isTakingPhoto: _isTakingPhoto,
                  onPoseLibrary: () => Navigator.of(context).pushNamed(AppRouter.poseLibrary),
                  onAlbum: () => Navigator.of(context).pushNamed(AppRouter.album),
                  onShoot: _onShootPressed,
                ),
              ],
            ),
          ),
        );
      },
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
                      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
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
    required this.onPose,
  });

  final NativeFlashMode flashMode;
  final int timerSeconds;
  final bool showGrid;
  final bool poseAssistEnabled;
  final VoidCallback onFlip;
  final VoidCallback onFlash;
  final VoidCallback onTimer;
  final VoidCallback onGrid;
  final VoidCallback onPose;

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String label, VoidCallback onTap) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: GestureDetector(
          onTap: onTap,
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ),
      );
    }

    final flash = switch (flashMode) {
      NativeFlashMode.auto => (Icons.flash_auto_outlined, 'Flash Auto'),
      NativeFlashMode.on => (Icons.flash_on_outlined, 'Flash On'),
      NativeFlashMode.torch => (Icons.flashlight_on_outlined, 'Torch'),
      NativeFlashMode.off => (Icons.flash_off_outlined, 'Flash Off'),
    };

    return Column(
      children: [
        item(Icons.cameraswitch_outlined, 'Flip', onFlip),
        item(flash.$1, flash.$2, onFlash),
        item(Icons.timer_outlined, timerSeconds == 0 ? 'Timer Off' : 'Timer ${timerSeconds}s', onTimer),
        item(showGrid ? Icons.grid_on_outlined : Icons.grid_off_outlined, showGrid ? 'Grid On' : 'Grid Off', onGrid),
        item(poseAssistEnabled ? Icons.self_improvement_outlined : Icons.self_improvement, poseAssistEnabled ? 'Pose On' : 'Pose Off', onPose),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.isTakingPhoto,
    required this.onPoseLibrary,
    required this.onAlbum,
    required this.onShoot,
  });

  final bool isTakingPhoto;
  final VoidCallback onPoseLibrary;
  final VoidCallback onAlbum;
  final VoidCallback onShoot;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _BottomItem(label: 'Pose Library', icon: Icons.photo_library_outlined, onTap: onPoseLibrary),
          GestureDetector(
            onTap: isTakingPhoto ? null : onShoot,
            child: Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: isTakingPhoto ? Colors.grey.shade400 : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF4A4A4A), width: 8),
              ),
            ),
          ),
          _BottomItem(label: 'Album', icon: Icons.image_outlined, onTap: onAlbum),
        ],
      ),
    );
  }
}

class _BottomItem extends StatelessWidget {
  const _BottomItem({required this.label, required this.icon, required this.onTap});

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