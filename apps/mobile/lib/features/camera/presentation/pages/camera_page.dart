import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/router.dart';
import '../../../pose_library/data/pose_library_models.dart';
import '../../../pose_library/presentation/pose_selection_store.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  double overlayOpacity = 0.72;
  int selectedZoom = 2;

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
                      _PreviewArea(pose: pose),
                      const _GridOverlay(),
                      _PoseOverlay(opacity: overlayOpacity),
                      _SelectedPoseChip(pose: pose),
                      const _ActionRail(),
                      _OpacitySlider(
                        value: overlayOpacity,
                        onChanged: (value) {
                          setState(() {
                            overlayOpacity = value;
                          });
                        },
                      ),
                      _ZoomSelector(
                        selectedIndex: selectedZoom,
                        onSelected: (index) {
                          setState(() {
                            selectedZoom = index;
                          });
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
            _BottomBar(
              onPoseLibraryTap: () {
                Navigator.of(context).pushNamed(AppRouter.poseLibrary);
              },
              onAlbumTap: () {
                Navigator.of(context).pushNamed(AppRouter.album);
              },
            ),
          ],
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
            onTap: () {
              Navigator.of(context).pushNamed(AppRouter.profile);
            },
          ),
          const Expanded(
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.all(Radius.circular(18)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black54,
                      blurRadius: 12,
                    ),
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

class _PreviewArea extends StatelessWidget {
  const _PreviewArea({required this.pose});

  final PoseItem? pose;

  @override
  Widget build(BuildContext context) {
    if (pose?.sampleImageUrl != null) {
      return Positioned.fill(
        child: Image.network(
          pose!.sampleImageUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return Container(color: const Color(0xFFD0D0D0));
          },
        ),
      );
    }

    return Container(color: const Color(0xFFD0D0D0));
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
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
          );
        },
      ),
    );
  }
}

class _PoseOverlay extends StatelessWidget {
  const _PoseOverlay({required this.opacity});

  final double opacity;

  @override
  Widget build(BuildContext context) {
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

class _ActionRail extends StatelessWidget {
  const _ActionRail();

  @override
  Widget build(BuildContext context) {
    const items = [
      ('Flip', Icons.cameraswitch_outlined),
      ('Flash', Icons.flash_off_outlined),
      ('Live', Icons.motion_photos_off_outlined),
      ('Timer', Icons.timer_outlined),
      ('Grid', Icons.grid_on_outlined),
    ];

    return Positioned(
      top: 20,
      right: 18,
      child: Column(
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  children: [
                    Icon(item.$2, color: Colors.white, size: 28),
                    const SizedBox(height: 6),
                    Text(
                      item.$1,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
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
                  color:
                      selected ? const Color(0xFF4A4A4A) : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  values[index],
                  style: TextStyle(
                    color: selected ? const Color(0xFFD7FF2F) : Colors.white70,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
              overlayColor: const Color(0xFFD7FF2F).withValues(alpha: 0.16),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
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
  });

  final VoidCallback onPoseLibraryTap;
  final VoidCallback onAlbumTap;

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
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF4A4A4A), width: 8),
              color: Colors.white,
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
