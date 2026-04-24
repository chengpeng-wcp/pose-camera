import 'package:flutter/material.dart';

import '../../data/pose_detector_service.dart';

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

Color _scoreColor(double score) {
  if (score >= 0.8) return const Color(0xFF4CAF50);
  if (score >= 0.5) return const Color(0xFFFFEB3B);
  return const Color(0xFFFF7043);
}

class SkeletonOverlay extends StatelessWidget {
  const SkeletonOverlay({
    super.key,
    required this.detected,
    required this.matchScore,
    required this.matchFrames,
    required this.autoCaptureTotalFrames,
  });

  final List<DetectedKeypoint> detected;
  final double matchScore;
  final int matchFrames;
  final int autoCaptureTotalFrames;

  @override
  Widget build(BuildContext context) {
    if (detected.isEmpty) return const SizedBox.shrink();

    final color = _scoreColor(matchScore);

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _SkeletonPainter(keypoints: detected, color: color),
            ),
          ),
        ),
        // Score badge — top-center, above the pose chip on the left and
        // clear of the action rail on the right.
        Positioned(
          top: 16,
          left: 0,
          right: 0,
          child: Center(child: _ScoreBadge(score: matchScore, color: color)),
        ),
        if (matchFrames > 0)
          Positioned(
            bottom: 60,
            left: 60,
            right: 60,
            child: _AutoCaptureBar(
              frames: matchFrames,
              total: autoCaptureTotalFrames,
              color: color,
            ),
          ),
      ],
    );
  }
}

class _SkeletonPainter extends CustomPainter {
  const _SkeletonPainter({required this.keypoints, required this.color});

  final List<DetectedKeypoint> keypoints;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final map = {for (final k in keypoints) k.name: k};

    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (final (a, b) in _edges) {
      final ka = map[a];
      final kb = map[b];
      if (ka == null || kb == null) continue;
      canvas.drawLine(
        Offset(ka.x * size.width, ka.y * size.height),
        Offset(kb.x * size.width, kb.y * size.height),
        linePaint,
      );
    }

    for (final k in keypoints) {
      canvas.drawCircle(
        Offset(k.x * size.width, k.y * size.height),
        5.5,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_SkeletonPainter old) =>
      old.keypoints != keypoints || old.color != color;
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.score, required this.color});

  final double score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final pct = (score * 100).round();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            '$pct%',
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _AutoCaptureBar extends StatelessWidget {
  const _AutoCaptureBar({
    required this.frames,
    required this.total,
    required this.color,
  });

  final int frames;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final progress = (frames / total).clamp(0.0, 1.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Hold still!',
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            shadows: const [Shadow(blurRadius: 4)],
          ),
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white24,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 5,
          ),
        ),
      ],
    );
  }
}
