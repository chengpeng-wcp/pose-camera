import 'package:flutter/material.dart';

import '../../../pose_library/data/pose_library_models.dart';

const _edges = [
  ('nose', 'leftShoulder'),
  ('nose', 'rightShoulder'),
  ('leftShoulder', 'rightShoulder'),
  ('leftShoulder', 'leftElbow'),
  ('rightShoulder', 'rightElbow'),
  ('leftElbow', 'leftWrist'),
  ('rightElbow', 'rightWrist'),
  ('leftShoulder', 'leftHip'),
  ('rightShoulder', 'rightHip'),
  ('leftHip', 'rightHip'),
  ('leftHip', 'leftKnee'),
  ('rightHip', 'rightKnee'),
  ('leftKnee', 'leftAnkle'),
  ('rightKnee', 'rightAnkle'),
];

/// MVP：仅叠放模板姿势（骨架或示例图），不做实时人体检测。
class TemplatePoseOverlay extends StatelessWidget {
  const TemplatePoseOverlay({super.key, required this.pose});

  final PoseItem? pose;

  @override
  Widget build(BuildContext context) {
    final p = pose;
    if (p == null) return const SizedBox.shrink();

    final keypoints = p.keypoints;
    if (keypoints != null && keypoints.isNotEmpty) {
      return Positioned.fill(
        child: IgnorePointer(
          child: CustomPaint(
            painter: _TemplateSkeletonPainter(keypoints: keypoints),
          ),
        ),
      );
    }

    final url = p.sampleImageUrl ?? p.coverUrl;
    if (url == null || url.isEmpty) return const SizedBox.shrink();

    return Positioned.fill(
      child: IgnorePointer(
        child: Opacity(
          opacity: 0.38,
          child: Image.network(
            url,
            fit: BoxFit.contain,
            alignment: Alignment.center,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

class _TemplateSkeletonPainter extends CustomPainter {
  _TemplateSkeletonPainter({required this.keypoints});

  final List<Map<String, dynamic>> keypoints;

  @override
  void paint(Canvas canvas, Size size) {
    final map = <String, Offset>{};
    for (final t in keypoints) {
      final name = t['name'] as String?;
      if (name == null) continue;
      final x = (t['x'] as num?)?.toDouble();
      final y = (t['y'] as num?)?.toDouble();
      if (x == null || y == null) continue;
      map[name] = Offset(x * size.width, y * size.height);
    }

    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    for (final (a, b) in _edges) {
      final pa = map[a];
      final pb = map[b];
      if (pa == null || pb == null) continue;
      canvas.drawLine(pa, pb, linePaint);
    }

    for (final o in map.values) {
      canvas.drawCircle(o, 5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TemplateSkeletonPainter oldDelegate) =>
      oldDelegate.keypoints != keypoints;
}
