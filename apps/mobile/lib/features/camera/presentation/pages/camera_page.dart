import 'package:flutter/material.dart';

import '../../../../app/router.dart';

class CameraPage extends StatelessWidget {
  const CameraPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _CameraHeader(),
            Expanded(
              child: Stack(
                children: const [
                  _PreviewArea(),
                  _GridOverlay(),
                  _PoseOverlay(),
                  _ActionRail(),
                  _ZoomSelector(),
                ],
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
              child: Text(
                'Pose鸭',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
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
  const _PreviewArea();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      decoration: BoxDecoration(
        color: const Color(0xFFCCCCCC),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

class _GridOverlay extends StatelessWidget {
  const _GridOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: List.generate(3, (row) {
                return Expanded(
                  child: Row(
                    children: List.generate(3, (col) {
                      return Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.12),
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
      ),
    );
  }
}

class _PoseOverlay extends StatelessWidget {
  const _PoseOverlay();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 180,
        height: 280,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: const Color(0xFFD7FF2F).withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        child: const Center(
          child: Text(
            'Pose Overlay',
            style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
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
      ('翻转', Icons.cameraswitch_outlined),
      ('闪光灯', Icons.flash_off_outlined),
      ('实况', Icons.motion_photos_off_outlined),
      ('倒计时', Icons.timer_outlined),
      ('网格', Icons.grid_on_outlined),
    ];

    return Positioned(
      top: 24,
      right: 22,
      child: Column(
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  children: [
                    Icon(item.$2, color: Colors.white, size: 24),
                    const SizedBox(height: 4),
                    Text(
                      item.$1,
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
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
  const _ZoomSelector();

  @override
  Widget build(BuildContext context) {
    const values = ['0.5', '1', '1.5x', '2', '5'];

    return Positioned(
      bottom: 28,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: values.map((value) {
          final selected = value == '1.5x';
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF3A3A3A) : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                value,
                style: TextStyle(
                  color: selected ? const Color(0xFFD7FF2F) : Colors.white70,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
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
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      color: Colors.black,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _BottomShortcut(
            label: 'Pose库',
            icon: Icons.photo_library_outlined,
            onTap: onPoseLibraryTap,
          ),
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF3A3A3A), width: 8),
              color: Colors.white,
            ),
          ),
          _BottomShortcut(
            label: '相册',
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
