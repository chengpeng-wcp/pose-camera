import 'dart:math' as math;

import 'pose_detector_service.dart';

class PoseSimilarity {
  // Normalized distance above which a joint contributes 0 to score.
  static const _maxDist = 0.25;

  /// Returns a [0, 1] match score between [templateKeypoints] (from API) and
  /// [detected] (from ML Kit). Only joints present in both lists are compared.
  static double compute(
    List<Map<String, dynamic>> templateKeypoints,
    List<DetectedKeypoint> detected,
  ) {
    if (templateKeypoints.isEmpty || detected.isEmpty) return 0.0;

    final detectedMap = {for (final k in detected) k.name: k};
    double total = 0.0;
    int count = 0;

    for (final t in templateKeypoints) {
      final name = t['name'] as String?;
      if (name == null) continue;
      final d = detectedMap[name];
      if (d == null) continue;

      final tx = (t['x'] as num).toDouble();
      final ty = (t['y'] as num).toDouble();
      final dist = math.sqrt(math.pow(d.x - tx, 2) + math.pow(d.y - ty, 2));

      total += math.max(0.0, 1.0 - dist / _maxDist);
      count++;
    }

    return count == 0 ? 0.0 : total / count;
  }
}
