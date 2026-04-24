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
  int selectedZoom = 2;
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isTakingPhoto = false;
  bool _permissionDenied = false;
  int _cameraIndex = 0;
  List<CameraDescription> _cameras = [];

  late final PoseDetectorService _poseDetector;
  List<DetectedKeypoint> _detectedKeypoints = const [];
  double _matchScore = 0.0;
  int _matchFrames = 0;
  int _frameCount = 0;
  bool _streamActive = false;

  static const _autoCaptureTotalFrames = 15;

  @override
  void initState() {
    super.initState();
    _poseDetector = PoseDetectorService();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    _poseDetector.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
      _streamActive = false;
    } else if (state == AppLifecycleState.resumed && _cameras.isNotEmpty) {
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
    final controller = CameraController(
      _cameras[index],
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await controller.initialize();
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _controller = controller;
      _isInitialized = true;
    });
    await controller.startImageStream(_onCameraImage);
    _streamActive = true;
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) return;
    _streamActive = false;
    await _controller?.dispose();
    if (mounted) setState(() => _isInitialized = false);
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _startCamera(_cameraIndex);
  }

  void _onCameraImage(CameraImage image) {
    _frameCount++;
    if (_frameCount % 3 != 0) return;

    _poseDetector.detect(image, _cameras[_cameraIndex]).then((keypoints) {
      if (!mounted || keypoints == null) return;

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
      AlbumStore.add(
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
      if (mounted && _isInitialized && _controller != null) {
        await _controller!.startImageStream(_onCameraImage);
        _streamActive = true;
      }
      if (mounted) setState(() => _isTakingPhoto = false);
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
                      const _GridOverlay(),
                      Positioned.fill(
                        child: SkeletonOverlay(
                          detected: _detectedKeypoints,
                          matchScore: _matchScore,
                          matchFrames: _matchFrames,
                          autoCaptureTotalFrames: _autoCaptureTotalFrames,
                        ),
                      ),
                      _SelectedPoseChip(pose: pose),
                      _ActionRail(onFlip: _flipCamera),
                      _OpacitySlider(
                        value: overlayOpacity,
                        onChanged: (value) =>
                            setState(() => overlayOpacity = value),
                      ),
                      _ZoomSelector(
                        selectedIndex: selectedZoom,
                        onSelected: (index) =>
                            setState(() => selectedZoom = index),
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
              onShoot: _takePicture,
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

class _ActionRail extends StatelessWidget {
  const _ActionRail({required this.onFlip});

  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 20,
      right: 18,
      child: Column(
        children: [
          _RailItem(icon: Icons.cameraswitch_outlined, label: 'Flip', onTap: onFlip),
          _RailItem(icon: Icons.flash_off_outlined, label: 'Flash'),
          _RailItem(icon: Icons.motion_photos_off_outlined, label: 'Live'),
          _RailItem(icon: Icons.timer_outlined, label: 'Timer'),
          _RailItem(icon: Icons.grid_on_outlined, label: 'Grid'),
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
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    const values = ['0.5', '1', '1.5x', '2', '5'];

    return Positioned(
      bottom: 16,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(values.length, (index) {
          final selected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onSelected(index),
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
                  values[index],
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
